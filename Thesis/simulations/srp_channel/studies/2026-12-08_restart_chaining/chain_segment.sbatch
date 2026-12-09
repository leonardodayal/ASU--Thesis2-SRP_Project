#!/bin/bash
#SBATCH --job-name=srp-chain
#SBATCH --qos=public
#SBATCH --account=grp_mherrma1
#SBATCH --cpus-per-task=1
#SBATCH --export=NONE
# One piece of a chained (checkpoint/restart) run. Do not submit directly;
# launch_chain.sh creates the run directory and submits piece 1.
#
# Each piece: build once (piece 1 only), resume from restart/latest if it
# exists, stop cleanly with a checkpoint shortly before the Slurm time limit,
# then submit the next piece with the same resources unless the run reached
# its Max time or the piece limit.
set -euo pipefail
run_dir="${1:?usage: chain_segment.sbatch RUN_DIR}"
cd "$run_dir"
source chain.env   # repo, sbatch_args (array), max_segments, margin_s
piece=$(( $(wc -l < chain_log.csv) ))   # header + one line per earlier piece

module purge
module load gcc/15.2.0
module load openmpi/5.0.8-gcc-15.2.0
module load hypre/2.32.0
export HYPRE_DIR=/packages/apps/hypre/2.32.0

exe="$run_dir/bin/nga.dp.gnu.opt.mpi.exe"
if [ ! -x "$exe" ]; then
  echo "Building from $repo ($(git -C "$repo" rev-parse HEAD))"
  mkdir -p build bin
  rsync -ah --exclude .git "$repo/" build/
  ( cd build/Thesis/simulations/srp_channel
    make clean USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE >/dev/null
    make -j4 USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE >/dev/null
    cp nga.dp.gnu.opt.mpi.exe "$exe" )
  rm -rf build
fi

# Stop margin_s before the time limit (at most a fifth of the piece).
left_s=$(squeue -h -j "$SLURM_JOB_ID" -o %L | awk -F'[-:]' '{n=NF; s=$n+60*$(n-1); if(n>2) s+=3600*$(n-2); if(n>3) s+=86400*$(n-3); print s}')
stop_s=$(awk -v l="$left_s" -v m="$margin_s" 'BEGIN{print int(l - (m < 0.2*l ? m : 0.2*l))}')
cp input input.piece$piece
echo "Max wallclock time : $stop_s" >> input.piece$piece
if [ -s restart/latest ]; then
  echo "Restart from : $(cat restart/latest)" >> input.piece$piece
fi
echo "Piece $piece (job $SLURM_JOB_ID): ${left_s}s left, stopping after ${stop_s}s; resume from: $(cat restart/latest 2>/dev/null || echo start)"

srun --export=ALL "$exe" -i input.piece$piece > log.piece$piece 2>&1

# Keep the two newest checkpoints.
ls -1dt restart/data_* 2>/dev/null | tail -n +3 | xargs -r rm -rf
last=$(awk 'END{print $1, $2, $3}' monitor/simulation)
echo "$piece,$SLURM_JOB_ID,$(date -Iseconds),$last" | tr ' ' ',' >> chain_log.csv
tmax=$(awk -F: '/^Max time[[:space:]]*:/ {print $2+0}' input)
if awk -v l="$last" -v T="$tmax" 'BEGIN{split(l,a," "); exit !((T-a[2]) < 0.5*a[3])}'; then
  echo "Run finished at step/t = $last"
  touch FINISHED
elif [ "$piece" -ge "$max_segments" ]; then
  echo "Piece limit ($max_segments) reached at step/t = $last; resubmit with launch_chain.sh --resume" >&2
  exit 1
else
  next=$(sbatch --parsable "${sbatch_args[@]}" --job-name="$SLURM_JOB_NAME" \
         --output="$run_dir/slurm-%j.out" "$run_dir/chain_segment.sbatch" "$run_dir")
  echo "Submitted piece $((piece+1)) as job $next"
fi

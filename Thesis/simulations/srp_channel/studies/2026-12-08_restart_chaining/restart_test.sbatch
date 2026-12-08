#!/bin/bash
#SBATCH --job-name=srp-restart-test
#SBATCH --partition=htc
#SBATCH --qos=public
#SBATCH --account=grp_mherrma1
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --time=01:00:00
#SBATCH --export=NONE
# Restart must not change the answer. Same input, same 16 ranks:
#   A  continuous to t*=0.01 (checkpoints at 0.005 and 0.01)
#   B  stop at t*=0.005, restart from its checkpoint, continue to 0.01
#   C  stop on a 20 s wallclock limit, restart, continue to 0.01
# Pass if B and C monitors equal A's and their t*=0.01 checkpoints are
# byte-identical to A's.  Usage: sbatch restart_test.sbatch /path/to/repo
set -euo pipefail
repo="${1:?usage: sbatch restart_test.sbatch /path/to/repo}"
module purge
module load gcc/15.2.0
module load openmpi/5.0.8-gcc-15.2.0
module load hypre/2.32.0
export HYPRE_DIR=/packages/apps/hypre/2.32.0
study="$repo/Thesis/simulations/srp_channel/studies/2026-12-08_restart_chaining"
echo "Source commit: $(git -C "$repo" rev-parse HEAD)"
cd "$repo/Thesis/simulations/srp_channel"
make clean USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE >/dev/null
make -j4 USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE >/dev/null
exe="$PWD/nga.dp.gnu.opt.mpi.exe"
root="$SCRATCH/srp_benchmark/restart_test_${SLURM_JOB_ID}"
run() { srun --export=ALL "$exe" -i "$1" >> log.txt 2>&1; }
for c in A B C; do mkdir -p "$root/$c"; cp "$study/input.restart_test" "$root/$c/input"; done

cd "$root/A"; run input
cd "$root/B"; sed 's/^Max time.*/Max time : 0.005/' input > input.1; run input.1
              { cat input; echo "Restart from : $(cat restart/latest)"; } > input.2; run input.2
cd "$root/C"; { cat input; echo "Max wallclock time : 20"; } > input.1; run input.1
              echo "C stopped at: $(awk 'END{print $1, $2}' monitor/simulation)"
              { cat input; echo "Restart from : $(cat restart/latest)"; } > input.2; run input.2

cd "$root"; status=0
for c in B C; do
  for m in simulation flow_balance flow_split cfl; do
    if cmp -s "A/monitor/$m" "$c/monitor/$m"; then echo "$c monitor/$m identical"
    else echo "$c monitor/$m DIFFERS"; diff "A/monitor/$m" "$c/monitor/$m" | head -6; status=1; fi
  done
  if cmp -s A/restart/data_1.00000E-02 "$c/restart/data_1.00000E-02"; then echo "$c final checkpoint identical"
  else echo "$c final checkpoint DIFFERS"; status=1; fi
done
ls -l A/restart
echo "Test root: $root"
[ $status -eq 0 ] && echo "RESTART TEST PASSED" || { echo "RESTART TEST FAILED"; exit 1; }

#!/bin/bash
#SBATCH --job-name=srp-stagger-smoke
#SBATCH --partition=public
#SBATCH --qos=public
#SBATCH --account=grp_mherrma1
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --time=02:00:00
#SBATCH --export=NONE
# Build the given checkout with HYPRE and run each smoke input in this folder.
# Usage: sbatch smoke.sbatch /path/to/repo-checkout [input names, default: staggered aligned regress_g1]
set -euo pipefail
repo="${1:?usage: sbatch smoke.sbatch /path/to/repo}"
module purge
module load gcc/15.2.0
module load openmpi/5.0.8-gcc-15.2.0
module load hypre/2.32.0
export HYPRE_DIR=/packages/apps/hypre/2.32.0
study="$repo/Thesis/simulations/srp_channel/studies/2026-12-08_three_sheet_stagger"
echo "Source commit: $(git -C "$repo" rev-parse HEAD)"
cd "$repo/Thesis/simulations/srp_channel"
make clean USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
make -j4 USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
exe="$PWD/nga.dp.gnu.opt.mpi.exe"
for name in ${2:-staggered aligned regress_g1}; do
  run="$SCRATCH/srp_benchmark/three_sheet_smoke_${name}_${SLURM_JOB_ID}"
  mkdir -p "$run"; cp "$study/input.smoke.$name" "$run/input"; cd "$run"
  n="$(awk -F: '/^Partition[[:space:]]*:/ {split($2,p," "); print p[1]*p[2]*p[3]}' input)"
  echo "== $name ($n ranks) in $run"
  srun --export=ALL -n "$n" "$exe" -i input > log.txt 2>&1 || echo "$name FAILED"
  grep -h "audit" log.txt || true
done

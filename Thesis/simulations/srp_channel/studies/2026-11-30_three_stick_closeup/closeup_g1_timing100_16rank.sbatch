#!/bin/bash
#SBATCH --job-name=srp-closeup-t16
#SBATCH --partition=htc
#SBATCH --qos=public
#SBATCH --account=grp_mherrma1
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --time=00:15:00
#SBATCH --exclude=sc047
#SBATCH --export=NONE

set -euo pipefail

module purge
module load gcc/15.2.0
module load openmpi/5.0.8-gcc-15.2.0
module load hypre/2.32.0
export HYPRE_DIR=/packages/apps/hypre/2.32.0

repo="$HOME/ASU--Thesis2-SRP_Project"
case_dir="$repo/Thesis/simulations/srp_channel"
study_dir="$case_dir/studies/2026-11-30_three_stick_closeup"
input_name="${1:-input.g1.timing100.16rank}"
run_tag="${2:-timing100_16rank}"
build_root="$SCRATCH/srp_benchmark/three_stick_closeup_timing16_build_${SLURM_JOB_ID}"
build_case="$build_root/Thesis/simulations/srp_channel"
exe="$build_case/nga.dp.gnu.opt.mpi.exe"

mkdir -p "$build_root"
rsync -ah --exclude .git "$repo/" "$build_root/"
cd "$build_case"
make clean USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
make -j4 USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
test -x "$exe"

run_dir="$SCRATCH/srp_benchmark/three_stick_closeup_g1_${run_tag}_${SLURM_JOB_ID}"
mkdir -p "$run_dir"
cp "$study_dir/$input_name" "$run_dir/input"
cd "$run_dir"

sha256sum "$exe"
srun --export=ALL "$exe" -i input

test -s monitor/simulation
test "$(awk 'END {print $1}' monitor/simulation)" = "100"
if grep -q 'it/maxit = 0/0' monitor/log; then
  echo "Pressure solver performed zero iterations." >&2
  exit 1
fi
if ! awk 'NR > 2 && $11 > 1.0e-10 {exit 1}' monitor/simulation; then
  echo "Pressure solver exceeded the requested relative tolerance." >&2
  exit 1
fi
if ! awk 'NR > 2 && $1 > 0 && $9 > 1.0e-7 {exit 1}' monitor/simulation; then
  echo "Divergence exceeded 1e-7." >&2
  exit 1
fi
if ! awk 'NR > 2 {e=($5<0 ? -$5 : $5); if (e>1.0e-10) exit 1}' monitor/flow_balance; then
  echo "Mass-flow error exceeded 1e-10." >&2
  exit 1
fi
if grep -RqiE 'nan|infinity|fatal|solver failure|error:' monitor; then
  echo "Failure marker found in monitor output." >&2
  exit 1
fi

echo "Run directory: $run_dir"

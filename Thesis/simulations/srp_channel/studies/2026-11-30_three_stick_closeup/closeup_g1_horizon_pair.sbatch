#!/bin/bash
#SBATCH --job-name=srp-closeup-g1pair
#SBATCH --partition=public
#SBATCH --qos=public
#SBATCH --account=grp_mherrma1
#SBATCH --nodes=1
#SBATCH --ntasks=32
#SBATCH --cpus-per-task=1
#SBATCH --mem=64G
#SBATCH --time=06:00:00
#SBATCH --exclude=sc047
#SBATCH --export=NONE

set -euo pipefail

module purge
module load gcc/15.2.0
module load openmpi/5.0.8-gcc-15.2.0
module load hypre/2.32.0
export HYPRE_DIR=/packages/apps/hypre/2.32.0

repo="$HOME/ASU--Thesis2-SRP_Project"
study="$repo/Thesis/simulations/srp_channel/studies/2026-11-30_three_stick_closeup"
build_root="$SCRATCH/srp_benchmark/three_stick_closeup_horizon_build_${SLURM_JOB_ID}"
build_case="$build_root/Thesis/simulations/srp_channel"
exe="$build_case/nga.dp.gnu.opt.mpi.exe"
pair_root="$SCRATCH/srp_benchmark/three_stick_closeup_g1_horizon_pair_${SLURM_JOB_ID}"

mkdir -p "$build_root" "$pair_root/active" "$pair_root/control"
rsync -ah --exclude .git "$repo/" "$build_root/"
cd "$build_case"
make clean USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
make -j4 USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
test -x "$exe"
sha256sum "$exe"

cp "$study/input.g1.horizon.active" "$pair_root/active/input"
cp "$study/input.g1.horizon.control" "$pair_root/control/input"

(cd "$pair_root/active" && srun --exact --exclusive --nodes=1 --ntasks=16 --export=ALL "$exe" -i input) &
active_pid=$!
(cd "$pair_root/control" && srun --exact --exclusive --nodes=1 --ntasks=16 --export=ALL "$exe" -i input) &
control_pid=$!

active_status=0
control_status=0
wait "$active_pid" || active_status=$?
wait "$control_pid" || control_status=$?
test "$active_status" -eq 0
test "$control_status" -eq 0

for member in active control; do
  monitor="$pair_root/$member/monitor"
  test -s "$monitor/simulation"
  test "$(awk 'END {print $1}' "$monitor/simulation")" = "40000"
  # Same gates as closeup_g1_horizon_member.sbatch.
  if ! awk 'NR > 2 && $11 > 1.0e-10 {exit 1}' "$monitor/simulation"; then
    echo "$member pressure solve exceeded tolerance." >&2
    exit 1
  fi
  if ! awk 'NR > 2 && $1 > 0 && $9 > 1.0e-7 {exit 1}' "$monitor/simulation"; then
    echo "$member divergence exceeded 1e-7." >&2
    exit 1
  fi
  if ! awk 'NR > 2 {e=($5<0 ? -$5 : $5); if (e>1.0e-10) exit 1}' "$monitor/flow_balance"; then
    echo "$member mass-flow error exceeded 1e-10." >&2
    exit 1
  fi
  if grep -RqiE 'nan|infinity|fatal|solver failure|error:' "$monitor"; then
    echo "$member failure marker found." >&2
    exit 1
  fi
done

test -s "$pair_root/active/ensight/srp_channel/nga.case"
test -s "$pair_root/active/ensight/srp_channel/geometry"

echo "Pair directory: $pair_root"

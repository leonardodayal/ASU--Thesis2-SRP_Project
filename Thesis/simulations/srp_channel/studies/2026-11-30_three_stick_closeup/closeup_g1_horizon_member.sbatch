#!/bin/bash
#SBATCH --job-name=srp-closeup-g1
#SBATCH --partition=public
#SBATCH --qos=public
#SBATCH --account=grp_mherrma1
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --time=06:00:00
#SBATCH --exclude=sc047
#SBATCH --export=NONE

set -euo pipefail

member="${1:?usage: sbatch closeup_g1_horizon_member.sbatch active|control}"
grid="${2:-g1}"
input_name="${3:-input.${grid}.horizon.${member}}"
expected_steps="${4:-40000}"
case "$grid" in g1|g2|g3) ;; *) echo "grid must be g1, g2 or g3" >&2; exit 2 ;; esac
case "$member" in
  active|control) ;;
  *) echo "member must be active or control" >&2; exit 2 ;;
esac

module purge
module load gcc/15.2.0
module load openmpi/5.0.8-gcc-15.2.0
module load hypre/2.32.0
export HYPRE_DIR=/packages/apps/hypre/2.32.0

repo="$HOME/ASU--Thesis2-SRP_Project"
study="$repo/Thesis/simulations/srp_channel/studies/2026-11-30_three_stick_closeup"
build_root="$SCRATCH/srp_benchmark/three_stick_closeup_horizon_${member}_build_${SLURM_JOB_ID}"
build_case="$build_root/Thesis/simulations/srp_channel"
exe="$build_case/nga.dp.gnu.opt.mpi.exe"
run_dir="$SCRATCH/srp_benchmark/three_stick_closeup_${grid}_horizon_${member}_${SLURM_JOB_ID}"

# The rank count must match the input decomposition (override --ntasks for
# grids other than G1, e.g. sbatch --ntasks=64 ... for G2's 4x4x4).
partition_ranks="$(awk -F: '/^Partition[[:space:]]*:/ {split($2,p," "); print p[1]*p[2]*p[3]}' "$study/$input_name")"
if [ "$SLURM_NTASKS" -ne "$partition_ranks" ]; then
  echo "Input $input_name needs $partition_ranks ranks; job has $SLURM_NTASKS." >&2
  exit 2
fi
# Record the exact source so matched active/control runs can be compared.
echo "Source commit: $(git -C "$repo" rev-parse HEAD) $(git -C "$repo" status --porcelain --untracked-files=no -- Thesis/simulations/srp_channel/src Thesis/simulations/srp_channel/GNUmakefile | grep -q . && echo '(modified)')"

mkdir -p "$build_root" "$run_dir"
rsync -ah --exclude .git "$repo/" "$build_root/"
cd "$build_case"
make clean USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
make -j4 USE_FFTW=FALSE USE_HYPRE=TRUE PRESSURE_SOLVER=HYPRE
test -x "$exe"
sha256sum "$exe"

cp "$study/$input_name" "$run_dir/input"
cd "$run_dir"
srun --export=ALL "$exe" -i input

test -s monitor/simulation
test "$(awk 'END {print $1}' monitor/simulation)" = "$expected_steps"
pressure_limit=1.0e-10
if ! awk -v limit="$pressure_limit" 'NR > 2 && $11 > limit {exit 1}' monitor/simulation; then
  echo "Pressure solve exceeded tolerance." >&2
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
  echo "Failure marker found." >&2
  exit 1
fi
if [ "$member" = active ]; then
  test -s ensight/srp_channel/nga.case
  test -s ensight/srp_channel/geometry
fi

echo "Run directory: $run_dir"

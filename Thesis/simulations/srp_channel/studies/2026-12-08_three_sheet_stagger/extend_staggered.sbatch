#!/bin/bash
#SBATCH --partition=public
#SBATCH --qos=public
#SBATCH --account=grp_mherrma1
#SBATCH --nodes=1
#SBATCH --ntasks=64
#SBATCH --cpus-per-task=1
#SBATCH --mem=128G
#SBATCH --time=12:00:00
#SBATCH --exclude=sc044,sc047
#SBATCH --export=NONE
# Continue a finished four-sheet run from its t* = 1 checkpoint to t* = 1.5
# (10,000 more steps, about 6-7 h), in a new run folder, with the executable
# the original job built. The original run folder is only read.
# Usage (on Sol): sbatch --job-name=srp-flat4-staggered-active-ext extend_staggered.sbatch active 4114101
set -euo pipefail
member="${1:?active|control}"; from="${2:?original job id}"
module purge
module load gcc/15.2.0
module load openmpi/5.0.8-gcc-15.2.0
module load hypre/2.32.0
export HYPRE_DIR=/packages/apps/hypre/2.32.0
root="$SCRATCH/srp_benchmark"
old="$root/three_stick_closeup_g3_horizon_${member}_$from"
exe="$root/three_stick_closeup_horizon_${member}_build_$from/Thesis/simulations/srp_channel/nga.dp.gnu.opt.mpi.exe"
run="$root/three_stick_closeup_g3_horizon_${member}_ext_$SLURM_JOB_ID"
echo "2faa2a18288a8891dd9801dbdd92ae2ae5e9824d26339210044f5a4db90cbd4a  $exe" | sha256sum -c
mkdir -p "$run/restart"
cp -r "$old/monitor" "$run/"
[ "$member" = control ] || cp -r "$old/ensight" "$run/"
cp -r "$old/restart/data_1.00000E+00" "$run/restart/"
sed 's/^Max time[[:space:]]*:.*/Max time : 1.5/' "$old/input" > "$run/input"
echo "Restart from : restart/data_1.00000E+00" >> "$run/input"
cd "$run"
srun --export=ALL "$exe" -i input

# Same end-of-run gates as closeup_g1_horizon_member.sbatch.
test "$(awk 'END {print $1}' monitor/simulation)" = 30000
awk 'NR > 2 && $11 > 1.0e-10 {exit 1}' monitor/simulation || { echo "Pressure solve exceeded tolerance." >&2; exit 1; }
awk 'NR > 2 && $1 > 0 && $9 > 1.0e-7 {exit 1}' monitor/simulation || { echo "Divergence exceeded 1e-7." >&2; exit 1; }
awk 'NR > 2 {e=($5<0 ? -$5 : $5); if (e>1.0e-10) exit 1}' monitor/flow_balance || { echo "Mass-flow error exceeded 1e-10." >&2; exit 1; }
if grep -RqiE 'nan|infinity|fatal|solver failure|error:' monitor; then echo "Failure marker found." >&2; exit 1; fi
echo "Run directory: $run"

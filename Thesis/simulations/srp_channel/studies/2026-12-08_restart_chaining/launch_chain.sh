#!/bin/bash
# Run a long simulation as a chain of short Slurm jobs (run on Sol login node).
#
#   launch_chain.sh NAME INPUT [sbatch resource options...]
#   launch_chain.sh --resume RUN_DIR
#
# Example (G3-sized run in 3-hour pieces on htc):
#   launch_chain.sh closeup-g3-active ../2026-11-30_three_stick_closeup/input.gci.g3.active \
#       --partition=htc --nodes=2 --ntasks=128 --ntasks-per-node=64 --mem=128G --time=03:00:00
#
# Add "Restart output period : <t*>" to the input for periodic checkpoints
# (a checkpoint is always written when a piece runs out of time).
# Environment: MAX_SEGMENTS (default 40), MARGIN_S (default 600).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(git -C "$here" rev-parse --show-toplevel)"
if [ "${1:-}" = "--resume" ]; then
  run_dir="${2:?usage: launch_chain.sh --resume RUN_DIR}"
  source "$run_dir/chain.env"
else
  name="${1:?usage: launch_chain.sh NAME INPUT [sbatch options...]}"
  input="${2:?usage: launch_chain.sh NAME INPUT [sbatch options...]}"; shift 2
  sbatch_args=("$@")
  run_dir="$SCRATCH/srp_benchmark/chain_${name}_$(date +%Y%m%d_%H%M%S)"
  mkdir -p "$run_dir"
  cp "$input" "$run_dir/input"
  cp "$here/chain_segment.sbatch" "$run_dir/"
  { echo "repo=$(printf %q "$repo")"
    echo "sbatch_args=($(printf '%q ' "${sbatch_args[@]}"))"
    echo "max_segments=${MAX_SEGMENTS:-40}"
    echo "margin_s=${MARGIN_S:-600}"; } > "$run_dir/chain.env"
  echo "piece,job,finished_at,step,t,dt" > "$run_dir/chain_log.csv"
  echo "Source commit: $(git -C "$repo" rev-parse HEAD)" > "$run_dir/source.txt"
fi
name_tag="srp-chain-$(basename "$run_dir" | sed 's/^chain_//; s/_[0-9]*_[0-9]*$//')"
job=$(sbatch --parsable "${sbatch_args[@]}" --job-name="$name_tag" \
      --output="$run_dir/slurm-%j.out" "$run_dir/chain_segment.sbatch" "$run_dir")
echo "Run directory: $run_dir"
echo "First piece: job $job"

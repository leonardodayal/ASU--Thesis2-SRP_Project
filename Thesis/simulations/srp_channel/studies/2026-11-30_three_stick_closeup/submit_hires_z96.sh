#!/bin/bash
# z-resolution check: the high-res close-up (768x192x48, pair 3420830/3420831)
# with nz doubled to 96. NOTE (2026-12-08): pair 3431375/3431376 failed (the
# pressure solve breaks down on this grid) and the premise was wrong: the
# separators and sticks are z-invariant, so nz does not resolve them. Kept for
# the record; see HANDOFF.md. Same 128 ranks (8x4x4) as the
# nz=48 pair, so the cost roughly doubles (about 6 h). Checkpoints every
# t*=0.25 let an interrupted run be resumed with 'Restart from'.
# Run on Sol from this directory; do not pull until both jobs have started compiling.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
r=(--nodes=2 --ntasks=128 --ntasks-per-node=64 --mem=128G --time=1-00:00:00)
for m in active control; do
  echo "hires z96 $m: $(sbatch --parsable --job-name="srp-closeup-z96-$m" "${r[@]}" closeup_g1_horizon_member.sbatch $m g3 "input.hires.z96.$m" 10000)"
done

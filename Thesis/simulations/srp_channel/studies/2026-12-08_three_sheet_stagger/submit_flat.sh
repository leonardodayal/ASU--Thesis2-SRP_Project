#!/bin/bash
# Flat three-sheet production (2026-12-09): sheets parallel to the flow, stacked
# in y 10 mm centre to centre (user choice), 3 original ellipse sticks per sheet
# along x, aligned and staggered (middle sheet 6.25 mm downstream), each with its
# own control. 768x160x48 on 128 ranks, t*=1, checkpoints every t*=0.25. Reuses
# the close-up member script (builds the checkout, checks steps, residuals,
# divergence and mass balance at the end).
# Run on Sol from this directory; do not pull until all four have started compiling.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
member=../2026-11-30_three_stick_closeup/closeup_g1_horizon_member.sbatch
r=(--nodes=2 --ntasks=128 --ntasks-per-node=64 --mem=128G --time=10:00:00)
for lay in aligned staggered; do
  for m in active control; do
    echo "flat $lay $m: $(sbatch --parsable --job-name="srp-flat-$lay-$m" "${r[@]}" "$member" $m g3 "../2026-12-08_three_sheet_stagger/input.flat.$lay.$m" 10000)"
  done
done

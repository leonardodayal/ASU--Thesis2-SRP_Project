#!/bin/bash
# Three-sheet production (2026-12-08): original ellipse sheets, 10 mm centre to
# centre (user choice), aligned and staggered, each with its own control (the
# staggered seals sit elsewhere). 768x192x48 on 128 ranks, t*=1, as the
# single-sheet high-res pair 3420830/3420831 (2:49 each). Checkpoints every
# t*=0.25. Reuses the close-up member script, which builds the checkout and
# checks steps, residuals, divergence and mass balance at the end.
# Run on Sol from this directory; do not pull until all four have started compiling.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
member=../2026-11-30_three_stick_closeup/closeup_g1_horizon_member.sbatch
r=(--nodes=2 --ntasks=128 --ntasks-per-node=64 --mem=128G --time=10:00:00)
for lay in aligned staggered; do
  for m in active control; do
    echo "3sheet $lay $m: $(sbatch --parsable --job-name="srp-3sheet-$lay-$m" "${r[@]}" "$member" $m g3 "../2026-12-08_three_sheet_stagger/input.prod.$lay.$m" 10000)"
  done
done

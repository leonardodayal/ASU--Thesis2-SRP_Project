#!/bin/bash
# Four-sheet periodic stacks (2026-12-14): sticks along the flow (xsticks4) and
# across the flow (flat4, aligned and staggered), active and control each, with
# the arcs-between-walls stick shape (3.81 mm centre, 0.74 mm seals,
# provisional). 64 ranks on one node; smoke 4112028 ran 2.3-2.7 s per step, so
# 20,000 steps (t* = 1) take 13-15 h. The 20 h limit leaves margin.
# Run on Sol from this directory in ~/ASU--Thesis2-SRP_Project. Each job copies
# the checkout when it starts: do not pull until all six have started.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
member=../2026-11-30_three_stick_closeup/closeup_g1_horizon_member.sbatch
r=(--nodes=1 --ntasks=64 --mem=128G --time=20:00:00)
for m in active control; do
  echo "xsticks4 $m: $(sbatch --parsable --job-name="srp-xsticks4-$m" "${r[@]}" "$member" $m g3 "../2026-12-08_three_sheet_stagger/input.xsticks4.$m" 20000)"
  for s in aligned staggered; do
    echo "flat4 $s $m: $(sbatch --parsable --job-name="srp-flat4-$s-$m" "${r[@]}" "$member" $m g3 "../2026-12-08_three_sheet_stagger/input.flat4.$s.$m" 20000)"
  done
done

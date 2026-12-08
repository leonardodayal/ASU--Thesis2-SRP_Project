#!/bin/bash
# Submit the separator-channel Poiseuille benchmark: two wall placements
# (aligned with cell faces, and the production placement that cuts cells)
# on G1/G2/G3 (ny=48/96/192, quasi-2D with nz=4), t*=1, 10000 steps.
# Evaluate with poiseuille_check.py RUN_G1 RUN_G2 RUN_G3 --plot out.png.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
declare -A ranks=([g1]=8 [g2]=32 [g3]=64)
for geo in aligned cut; do
  for grid in g1 g2 g3; do
    echo "$geo $grid: $(sbatch --parsable --job-name="srp-closeup-pois-$geo-$grid" \
      --ntasks="${ranks[$grid]}" --mem=32G --time=04:00:00 \
      closeup_g1_horizon_member.sbatch active "$grid" "input.pois.$geo.$grid" 10000)"
  done
done

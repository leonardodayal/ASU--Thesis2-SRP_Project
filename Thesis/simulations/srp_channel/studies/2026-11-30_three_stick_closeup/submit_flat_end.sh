#!/bin/bash
# Submit the G1 flat-end test (rectangular sticks, same area; t*=1, 10000 steps).
# Tests whether the separator jets come from the ellipse shape: with equal stick
# thickness at every height, Darcy flow through the sticks should be uniform.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
for m in active control; do
  echo "flat $m: $(sbatch --parsable --job-name="srp-closeup-sens-flat-$m" --ntasks=16 --mem=32G --time=08:00:00 \
    closeup_g1_horizon_member.sbatch $m g1 "input.sens.g1.flat.$m" 10000)"
done

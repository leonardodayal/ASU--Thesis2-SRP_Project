#!/bin/bash
# Measured-geometry close-up (2026-12-07): fully packed 5 g packet, tapered sticks
# 3.81 mm max / 3.175 mm edge, 10.5 mm tall, 2 mm seals; 540x75x75 (10.3 cells
# across the stick, all wall faces on cell faces). Two seal depths bracket the
# unknown seal geometry. Alpha is still the provisional November 5 fit.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
r=(--ntasks=60 --mem=128G --time=2-00:00:00 --exclude=sc013,sc047,sc052)
for v in thinseal fullseal; do
  for m in active control; do
    echo "$v $m: $(sbatch --parsable --job-name="srp-closeup-meas-$v-$m" "${r[@]}" closeup_g1_horizon_member.sbatch $m g2 "input.meas.$v.$m" 10000)"
  done
done

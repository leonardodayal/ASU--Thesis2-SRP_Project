#!/bin/bash
# Measured-geometry close-up (2026-12-07): fully packed 5 g packet, tapered sticks
# 3.81 mm max / 3.175 mm edge, 10.5 mm tall, 2 mm seals; 540x75x75 (10.3 cells
# across the stick, all wall faces on cell faces). Two seal depths bracket the
# unknown seal geometry; 'pinched' is a superellipse that closes to the seal line.
# alpha* 3.849e-8 from the 5 g fit; dt 5e-5 keeps the explicit drag stable
# (dt*mu/alpha = 0.98), t*=0.5 in 10000 steps.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
r=(--ntasks=60 --mem=128G --time=2-00:00:00 --exclude=sc013,sc047,sc052)
for v in thinseal fullseal pinched; do
  for m in active control; do
    echo "$v $m: $(sbatch --parsable --job-name="srp-closeup-meas-$v-$m" "${r[@]}" closeup_g1_horizon_member.sbatch $m g2 "input.meas.$v.$m" 10000)"
  done
done

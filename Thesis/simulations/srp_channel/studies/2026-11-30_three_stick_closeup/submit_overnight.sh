#!/bin/bash
# Overnight set (2026-12-07): grid-aligned walls at G1/G2 and a G1 inlet-speed sweep.
# Aligned grids (nx=200/400, ny=75/150) put every separator and closure face on a
# cell face, isolating the cut-wall error from resolution. The speed sweep (Inlet
# velocity 0.5 and 2) checks whether the model's drop is linear in U, like the
# November 5 calibration line, and whether the jets depend on speed.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
x=(--exclude=sc013,sc047)
g1=(--ntasks=16 --mem=32G --time=08:00:00 "${x[@]}")
g2=(--ntasks=64 --mem=128G --time=2-00:00:00 "${x[@]}")
for m in active control; do
  echo "align g1 $m: $(sbatch --parsable --job-name="srp-closeup-align-g1-$m" "${g1[@]}" closeup_g1_horizon_member.sbatch $m g1 "input.align.g1.$m" 10000)"
  echo "align g2 $m: $(sbatch --parsable --job-name="srp-closeup-align-g2-$m" "${g2[@]}" closeup_g1_horizon_member.sbatch $m g2 "input.align.g2.$m" 10000)"
  for u in 0.5 2; do
    echo "speed $u $m: $(sbatch --parsable --job-name="srp-closeup-speed$u-$m" "${g1[@]}" closeup_g1_horizon_member.sbatch $m g1 "input.speed$u.g1.$m" 10000)"
  done
done

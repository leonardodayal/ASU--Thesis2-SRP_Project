#!/bin/bash
# Alpha recalibration for the arcs-between-walls stick (2026-12-14): the single-sheet
# measured-geometry close-up (as submit_measured.sh, thin 0.74 mm seal) with the
# stick closing onto the seal (Rod edge thickness = 0.74 mm, 29.3 mm2 per stick).
# alpha* 3.849e-8 was fitted for 37.8 mm2; compare the net drop with 32.8 Pa at
# 0.2 m/s (p* 681.1) and rescale. The ny=150 active checks resolution of the thin
# region near the seal (reuses the ny=75 control). About 2 h each.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
r=(--mem=128G --time=12:00:00 --exclude=sc013,sc047,sc052)
for m in active control; do
  echo "arcs $m: $(sbatch --parsable --job-name="srp-closeup-arcs-$m" --ntasks=60 "${r[@]}" closeup_g1_horizon_member.sbatch $m g2 "input.meas.arcs.$m" 10000)"
done
echo "arcs ny150 active: $(sbatch --parsable --job-name=srp-closeup-arcs-ny150 --ntasks=120 "${r[@]}" closeup_g1_horizon_member.sbatch active g2 input.meas.arcs.ny150.active 10000)"

#!/bin/bash
# Alpha recalibration with the measured 0.076 mm seal thickness (2026-12-21): the
# arcs close-up (submit_arcs_cal.sh) with the stick thinning onto a 0.076 mm edge
# (Rod edge thickness, 26.9 mm2 per stick). The seal walls stay 0.74 mm deep, the
# thinnest solid wall this grid keeps; seal representation pending the advisor.
# Compare the net drop with 32.8 Pa at 0.2 m/s (p* 681.1) and rescale alpha*.
# The ny=150 active checks resolution of the thin edges (reuses the ny=75 control).
# About 2 h each.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
r=(--mem=128G --time=12:00:00 --exclude=sc013,sc047,sc052,sc044)
for m in active control; do
  echo "thinedge $m: $(sbatch --parsable --job-name="srp-closeup-thinedge-$m" --ntasks=60 "${r[@]}" closeup_g1_horizon_member.sbatch $m g2 "input.meas.thinedge.$m" 10000)"
done
echo "thinedge ny150 active: $(sbatch --parsable --job-name=srp-closeup-thinedge-ny150 --ntasks=120 "${r[@]}" closeup_g1_horizon_member.sbatch active g2 input.meas.thinedge.ny150.active 10000)"

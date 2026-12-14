#!/bin/bash
# Streamwise-stick flat stack, periodic in y and z (2026-12-14, SupportingDocuments/Dec14Meeting.md):
# three flat sheets 10 mm apart (provisional), sticks along x, 100 mm long with
# 10 mm linear end tapers into a 0.2 mm solid sheet (provisional), measured 5 g
# cross-section and alpha. Active and control, 400x159x64 on 64 ranks (one node; the smoke ran
# about 1.25 s per step, so about 7 h), t* = 1
# (20,000 steps at dt 5e-5), checkpoints every t* = 0.25. Reuses the close-up
# member script (builds the checkout, checks steps, residuals, divergence and
# mass balance at the end).
# Run on Sol from this directory after smoke.sbatch passes with input.smoke.xsticks_periodic;
# do not pull until both have started compiling.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
member=../2026-11-30_three_stick_closeup/closeup_g1_horizon_member.sbatch
r=(--nodes=1 --ntasks=64 --mem=128G --time=10:00:00)
for m in active control; do
  echo "xsticks periodic $m: $(sbatch --parsable --job-name="srp-xsticks-per-$m" "${r[@]}" "$member" $m g3 "../2026-12-08_three_sheet_stagger/input.xsticks.periodic.$m" 20000)"
done

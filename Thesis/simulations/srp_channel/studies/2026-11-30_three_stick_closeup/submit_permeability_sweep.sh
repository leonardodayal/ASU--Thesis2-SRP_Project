#!/bin/bash
# Submit G1 permeability sweep (alpha x10, x100, x1000; t*=1, 10000 steps).
# Porous material is off in the control, so all three reuse GCI G1 control 3351853.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
for f in 10 100 1000; do
  echo "perm x$f: $(sbatch --parsable --job-name="srp-closeup-sens-perm$f" --ntasks=16 --mem=32G --time=08:00:00 \
    closeup_g1_horizon_member.sbatch active g1 "input.sens.g1.perm$f.active" 10000)"
done

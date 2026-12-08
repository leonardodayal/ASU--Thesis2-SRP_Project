#!/bin/bash
# G1 full-depth separator test: separators as deep (x) as the sticks, so no open
# pockets beside the walls. Flat-ended and elliptical sticks, each with a control.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
g1=(--ntasks=16 --mem=32G --time=08:00:00 --exclude=sc013,sc047)
for c in flatfull ellipsefull; do
  for m in active control; do
    echo "$c $m: $(sbatch --parsable --job-name="srp-closeup-sens-$c-$m" "${g1[@]}" closeup_g1_horizon_member.sbatch $m g1 "input.sens.g1.$c.$m" 10000)"
  done
done

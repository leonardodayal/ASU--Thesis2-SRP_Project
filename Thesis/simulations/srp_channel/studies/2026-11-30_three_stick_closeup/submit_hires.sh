#!/bin/bash
# Dec 8 advisor request: original ellipse close-up refined 4x over G1 in x and y
# (768x192x48, z unchanged since the z-directed sticks and slip walls make the
# flow nearly z-uniform). Same geometry and t*=1 horizon as the GCI set.
# Run on Sol from this directory; do not pull until both jobs have started compiling.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
r=(--nodes=2 --ntasks=128 --ntasks-per-node=64 --mem=128G --time=3-00:00:00)
for m in active control; do
  echo "hires $m: $(sbatch --parsable --job-name="srp-closeup-hires-$m" "${r[@]}" closeup_g1_horizon_member.sbatch $m g3 "input.hires.$m" 10000)"
done

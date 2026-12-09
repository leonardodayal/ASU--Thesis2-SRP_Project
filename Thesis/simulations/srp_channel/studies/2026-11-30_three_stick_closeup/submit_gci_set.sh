#!/bin/bash
# Submit the close-up G1/G2/G3 active/control GCI set (t*=1, 10000 steps).
# Run on Sol from this directory after the branch is pulled.  All six jobs
# build from the same Sol checkout, so do not pull again until all have
# started compiling.  Time limits are about 2-4x the estimated run time.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD

submit() { # name grid member resources...
  local name=$1 grid=$2 member=$3; shift 3
  sbatch --parsable --job-name="srp-closeup-gci-$name" "$@" \
    closeup_g1_horizon_member.sbatch "$member" "$grid" "input.gci.$grid.$member" 10000
}

g1=(--ntasks=16 --mem=32G --time=08:00:00)
g2=(--ntasks=64 --mem=128G --time=2-00:00:00)
g3=(--nodes=2 --ntasks=128 --ntasks-per-node=64 --mem=128G --time=5-00:00:00)

for member in active control; do
  echo "g1 $member: $(submit "g1-$member" g1 "$member" "${g1[@]}")"
  echo "g2 $member: $(submit "g2-$member" g2 "$member" "${g2[@]}")"
  echo "g3 $member: $(submit "g3-$member" g3 "$member" "${g3[@]}")"
done

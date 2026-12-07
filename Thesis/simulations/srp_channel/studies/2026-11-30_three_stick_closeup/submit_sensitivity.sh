#!/bin/bash
# Submit the G1 tip-jet sensitivity runs (t*=1, 10000 steps), compared with
# the GCI G1 pair 3351850/3351853.  The Ergun case reuses control 3351853
# (porous material is off in the control, so its geometry is unchanged).
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD

submit() { # name input member
  sbatch --parsable --job-name="srp-closeup-sens-$1" --ntasks=16 --mem=32G --time=08:00:00 \
    closeup_g1_horizon_member.sbatch "$3" g1 "$2" 10000
}

echo "ergun active: $(submit ergun-active input.sens.g1.ergun.active active)"
echo "seal active:  $(submit seal-active input.sens.g1.seal.active active)"
echo "seal control: $(submit seal-control input.sens.g1.seal.control control)"

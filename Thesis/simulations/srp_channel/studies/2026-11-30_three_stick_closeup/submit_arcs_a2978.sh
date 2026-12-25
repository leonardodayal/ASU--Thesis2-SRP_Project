#!/bin/bash
# Verification of alpha* 2.978e-8 for the arcs stick (2026-12-25). Active only: the
# control (permeability 1e30) does not depend on alpha, so arcs control 4117763 is
# reused. The run's final checkpoint (restart/) is the frozen flow for the CO2
# sorption design (docs/superpowers/specs/2026-12-25-co2-sorption-scalars-design.md).
# Expected net drop about 32.8 Pa at 0.2 m/s (p* 681.1) if the drop scales as 1/alpha.
set -euo pipefail
cd "$(dirname "$0")"
git -C ../../../../.. rev-parse --short HEAD
r=(--mem=128G --time=12:00:00 --exclude=sc013,sc047,sc052,sc044)
echo "arcs a2978 active: $(sbatch --parsable --job-name=srp-closeup-arcs-a2978 --ntasks=60 "${r[@]}" closeup_g1_horizon_member.sbatch active g2 input.meas.arcs.a2978.active 10000)"

#!/bin/bash
# Queue-wait comparison: one long job versus a chain of short jobs.
# Run on the Sol login node. Every probe asks for the same nodes as a
# production 768x192x48 run (2 nodes, 128 ranks, 128G per node) but only
# sleeps 60 s, so the probes cost almost nothing; Slurm schedules on the
# requested time limit, so the wait reflects what a real job would see.
#
#   queue_probe.sh [TOTAL_HOURS=36] [PIECE_HOURS=3]
#
# Submits at the same moment:
#   long    one job on public asking for TOTAL_HOURS
#   pub     TOTAL/PIECE jobs on public asking for PIECE_HOURS, each eligible
#           only after the previous one ends
#   htc     the same chain on htc (4 h limit)
# Read the result later with queue_report.py <probe file>.
set -euo pipefail
total="${1:-36}"; piece="${2:-3}"
n=$(( (total + piece - 1) / piece ))
res=(--account=grp_mherrma1 --qos=public --nodes=2 --ntasks=128 --ntasks-per-node=64
     --mem=128G --export=NONE --output=/dev/null)
dir="$SCRATCH/srp_benchmark/queue_probes"; mkdir -p "$dir"
file="$dir/probe_$(date +%Y%m%d_%H%M%S).txt"
echo "# queue probe $(date -Iseconds): total ${total} h, pieces ${piece} h x ${n}" > "$file"
j=$(sbatch --parsable "${res[@]}" --partition=public --time="${total}:00:00" \
     --job-name=srp-qprobe-long --wrap="sleep 60")
echo "long public $j" >> "$file"
for part in public htc; do
  prev=""
  for i in $(seq 1 "$n"); do
    dep=(); [ -n "$prev" ] && dep=(--dependency="afterany:$prev")
    prev=$(sbatch --parsable "${res[@]}" "${dep[@]}" --partition="$part" \
           --time="${piece}:00:00" --job-name="srp-qprobe-${part}-$(printf %02d "$i")" \
           --wrap="sleep 60")
    echo "chain $part $prev" >> "$file"
  done
done
echo "Probe file: $file"
cat "$file"

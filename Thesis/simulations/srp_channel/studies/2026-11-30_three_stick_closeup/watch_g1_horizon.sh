#!/bin/bash

set -u

socket="${SOL_SOCKET:-/tmp/sol-codex-ldayal/master}"
host="${SOL_HOST:-ldayal@login.sol.rc.asu.edu}"
refresh="${REFRESH_SECONDS:-15}"
requested_jobs="$*"

while true; do
  clear
  job_ids="$requested_jobs"
  if [ -z "$job_ids" ]; then
    if ! job_ids="$(ssh -S "$socket" -o BatchMode=yes -o ConnectTimeout=5 "$host" "squeue -u ldayal -h -t PENDING,RUNNING -o '%A|%j' | awk -F '|' '\$1 ~ /^[0-9]+$/ && \$2 ~ /^srp-(closeup|cutcell)/ && !seen[\$1]++ {print \$1}'")"; then
      printf 'Unable to connect to Sol. Check the SSH connection.\n'
      sleep "$refresh"
      continue
    fi
  fi

  printf 'SOL MULTI-JOB DASHBOARD | %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')"
  printf '%s\n' '=============================================================================='

  if [ -z "$job_ids" ]; then
    printf 'No running or pending close-up jobs.\n'
  fi

  for job_id in $job_ids; do
    ssh -S "$socket" "$host" bash -s -- "$job_id" <<'REMOTE'
job_id="$1"
pair_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_horizon_pair_${job_id}"
active_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_horizon_active_${job_id}"
[ -d "$active_root" ] || active_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g2_horizon_active_${job_id}"
[ -d "$active_root" ] || active_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g3_horizon_active_${job_id}"
control_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_horizon_control_${job_id}"
[ -d "$control_root" ] || control_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g2_horizon_control_${job_id}"
[ -d "$control_root" ] || control_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g3_horizon_control_${job_id}"
timing_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_g2_timing100_${job_id}"
[ -d "$timing_root" ] || timing_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_g2_timing100_32rank_${job_id}"
[ -d "$timing_root" ] || timing_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_g2_timing100_64rank_${job_id}"
[ -d "$timing_root" ] || timing_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_g3_timing100_64rank_${job_id}"
[ -d "$timing_root" ] || timing_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_g3_timing100_128rank_${job_id}"
[ -d "$timing_root" ] || timing_root="/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_g3_startup_tight_128rank_${job_id}"

printf 'Job %s\n' "$job_id"
printf '%s\n' '----------------------------------------------------------------------'

queue="$(squeue -j "$job_id" -h -o '%T|%M|%N|%R' 2>/dev/null)"
if [ -n "$queue" ]; then
  IFS='|' read -r state elapsed node reason <<EOF
$queue
EOF
  printf 'Slurm: %-10s  elapsed: %-10s  node: %-8s  reason: %s\n' "$state" "$elapsed" "$node" "$reason"
else
  sacct -j "$job_id" -n -X --format=State,Elapsed,NodeList,ExitCode | awk 'NF {printf "Slurm: %-10s  elapsed: %-10s  node: %-8s  exit: %s\n",$1,$2,$3,$4; exit}'
fi
printf '%s\n' '----------------------------------------------------------------------'

members="active control"
if [ -d "$timing_root" ]; then
  members="timing"
elif [ -d "$active_root" ]; then
  members="active"
elif [ -d "$control_root" ]; then
  members="control"
elif [ ! -d "$pair_root" ]; then
  printf 'Waiting for a recognized run directory or monitor output.\n'
  printf '\n%s\n' '----------------------------------------------------------------------'
  exit 0
fi

for member in $members; do
  member_root="$pair_root/$member"
  [ "$member" = active ] && [ -d "$active_root" ] && member_root="$active_root"
  [ "$member" = control ] && [ -d "$control_root" ] && member_root="$control_root"
  target_steps=40000
  max_dt=0.0001
  [ "$member" = timing ] && member_root="$timing_root" && target_steps=100
  if [ -s "$member_root/input" ]; then
    configured_steps="$(awk -F: '/^Max time[[:space:]]*:/ {t=$2+0} /^Max timestep size[[:space:]]*:/ {dt=$2+0} END {if (t>0 && dt>0) printf "%.0f",t/dt}' "$member_root/input")"
    [ -n "$configured_steps" ] && target_steps="$configured_steps"
    configured_dt="$(awk -F: '/^Max timestep size[[:space:]]*:/ {print $2+0}' "$member_root/input")"
    [ -n "$configured_dt" ] && max_dt="$configured_dt"
  fi
  simulation="$member_root/monitor/simulation"
  flow="$member_root/monitor/flow_balance"
  label="$(printf '%s' "$member" | tr '[:lower:]' '[:upper:]')"

  if [ ! -s "$simulation" ]; then
    printf '\n%-7s waiting for monitor output...\n' "$label"
    continue
  fi

  sim_row="$(tail -1 "$simulation")"
  flow_row="$(tail -1 "$flow" 2>/dev/null || true)"
  awk -v label="$label" -v flow="$flow_row" -v target="$target_steps" -v dt="$max_dt" '
    BEGIN {
      split(flow,f)
    }
    {
      step=$1; time=$2; cfl=$4; div=$9; iterations=$10; residual=$11
      pct=100.0*step/target
      filled=int(pct*40.0/100.0)
      bar=""
      for (i=0;i<40;i++) bar=bar (i<filled ? "#" : "-")
      printf "\n%-7s [%s] %6.2f%%\n",label,bar,pct
      printf "        step %5d / %d   t*=%.5f / %.5f\n",step,target,time,target*dt
      printf "        CFL %.6g   divergence %.6g\n",cfl,div
      printf "        pressure iterations %d   residual %.6g\n",iterations,residual
      if (length(flow)>0) {
        printf "        mass error %.6g   pressure drop %.6g\n",f[5],f[8]
      }
    }
  ' <<<"$sim_row"
done

printf '\n%s\n' '----------------------------------------------------------------------'
REMOTE
  done

  printf 'Refreshes every %s s. Press Ctrl-C to exit.\n' "$refresh"
  sleep "$refresh"
done

#!/bin/bash
# Compact Sol dashboard: one line per srp-* job (running, pending, and those
# finished in the last $HOURS hours).
#   ./watch_g1_horizon.sh            all srp-* jobs
#   ./watch_g1_horizon.sh 3351851 …  only these job IDs
# Environment: REFRESH_SECONDS (15), HOURS (12), ONCE=1 to print once and exit.

set -u

socket="${SOL_SOCKET:-/tmp/sol-codex-ldayal/master}"
host="${SOL_HOST:-ldayal@login.sol.rc.asu.edu}"
refresh="${REFRESH_SECONDS:-15}"
hours="${HOURS:-12}"

while true; do
  if ! table="$(ssh -S "$socket" -o BatchMode=yes -o ConnectTimeout=5 "$host" \
      bash -s -- "$hours" "$@" <<'REMOTE'
hours="$1"; shift
wanted=" $* "
user="$(id -un)"
scratch="/scratch/$user/srp_benchmark"
study="$HOME/ASU--Thesis2-SRP_Project/Thesis/simulations/srp_channel/studies/2026-11-30_three_stick_closeup"
now="$(date +%s)"

{
  squeue -u "$user" -h -o '%A|%j|%T|%M'
  sacct -u "$user" -X -n -P -S "now-${hours}hours" --format=JobID,JobName,State,Elapsed |
    awk -F'|' '$3 !~ /RUNNING|PENDING/'
} | awk -F'|' '$1 ~ /^[0-9]+$/ && $2 ~ /^srp-/ && !seen[$1]++' |
while IFS='|' read -r id name state elapsed; do
  [ "$wanted" = "  " ] || [[ "$wanted" == *" $id "* ]] || continue
  state="${state%% *}"
  run=""
  for d in "$scratch"/*_"$id"; do
    [[ "$d" == *_build_* ]] && continue
    [ -s "$d/monitor/simulation" ] && run="$d" && break
  done
  step=0; target=0; tstar=""; drop=""; miss=""; eta=""
  if [ -n "$run" ]; then
    read -r step tstar <<<"$(tail -n 1 "$run/monitor/simulation" | awk '{print $1, $2}')"
    target="$(awk -F: '/^Max time[[:space:]]*:/ {t=$2+0} /^Max timestep size[[:space:]]*:/ {dt=$2+0}
                       END {if (t>0 && dt>0) printf "%.0f", t/dt}' "$run/input")"
    drop="$(tail -n 1 "$run/monitor/flow_balance" 2>/dev/null | awk '{printf "%.2f", $8}')"
    miss="$(awk 'NR>2 && $11>1e-10 {m++} END {print m+0}' "$run/monitor/simulation")"
    if [ "$state" = RUNNING ] && [ "${step:-0}" -gt 0 ] && [ "${target:-0}" -gt "$step" ]; then
      started="$(stat -c %Y "$run/input")"
      # A run continued from a checkpoint did not compute the steps before it.
      first="$(awk -F: '/^Restart from[[:space:]]*:.*data_/ {sub(/.*data_/, "", $2); t=$2+0} /^Max timestep size[[:space:]]*:/ {dt=$2+0} END {printf "%.0f", (dt>0) ? t/dt : 0}' "$run/input")"
      eta="$(awk -v s="$step" -v T="$target" -v f="$first" -v dt="$((now - started))" \
        'BEGIN {if (dt>0 && s>f) {r=(T-s)*dt/(s-f); printf "%dh%02dm", r/3600, (r%3600)/60}}')"
    fi
  fi
  note=""
  log="$study/slurm-$id.out"
  if [ "$state" != RUNNING ] && [ "$state" != PENDING ] && [ -f "$log" ]; then
    note="$(grep -v Timetracker "$log" | grep -m1 -oE 'Pressure solve exceeded tolerance|Mass-flow error exceeded[^.]*|[Dd]ivergence[^.]*exceeded[^.]*|error stop.*|Segmentation fault' )"
    [ "$note" = "Pressure solve exceeded tolerance" ] && note="residual gate only"
  fi
  printf '%s|%s|%s|%s|%s|%s|%s|%s|%s|%s\n' \
    "$id" "${name#srp-}" "$state" "$elapsed" "${step:-0}" "${target:-0}" "$tstar" "$drop" "$miss" "${eta:-$note}"
done
REMOTE
  )"; then
    clear; printf 'Unable to connect to Sol. Check the SSH connection.\n'
    sleep "$refresh"; continue
  fi

  clear
  printf 'SOL srp JOBS | %s | finished jobs from the last %s h\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')" "$hours"
  printf '%-8s %-26s %-9s %-11s %-22s %-13s %-7s %-9s %-5s %s\n' \
    JOB NAME STATE ELAPSED PROGRESS STEP/TARGET 't*' DROP MISS 'ETA / NOTE'
  printf '%.0s-' {1..125}; printf '\n'
  if [ -z "$table" ]; then
    printf 'No srp jobs running, pending, or finished in the last %s h.\n' "$hours"
  else
    # Running first, then pending, then finished (newest job IDs first).
    printf '%s\n' "$table" |
      awk -F'|' '{o=($3=="RUNNING")?0:($3=="PENDING")?1:2; print o "|" $0}' |
      sort -t'|' -k1,1n -k2,2nr | cut -d'|' -f2- |
      awk -F'|' '
        BEGIN {g="\033[32m"; y="\033[33m"; r="\033[31m"; c="\033[36m"; n="\033[0m"}
        {
          pct = ($6>0) ? 100*$5/$6 : 0; if (pct>100) pct=100
          bar=""; for (i=0;i<15;i++) bar = bar ((i < int(pct*15/100+0.5)) ? "#" : ".")
          col = ($3=="RUNNING") ? g : ($3=="PENDING") ? y : ($3=="COMPLETED") ? c : r
          prog = ($6>0) ? sprintf("%s %5.1f%%", bar, pct) : "-"
          st = ($6>0) ? sprintf("%d/%d", $5, $6) : "-"
          printf "%-8s %-26.26s %s%-9s%s %-11s %-22s %-13s %-7s %-9s %-5s %s\n",
            $1, $2, col, $3, n, $4, prog, st, ($7=="" ? "-" : sprintf("%.3f", $7)),
            ($8=="" ? "-" : $8), ($9=="" ? "-" : $9), $10
        }'
  fi
  [ "${ONCE:-0}" = 1 ] && break
  printf '\nRefreshes every %s s. Ctrl-C to exit. DROP = latest sample pressure drop; MISS = steps with residual > 1e-10.\n' "$refresh"
  sleep "$refresh"
done

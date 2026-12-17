#!/usr/bin/env python3
"""Snapshot Sol job progress for the phone dashboard.

Writes OUT_DIR/jobs.json (one row per srp-* job running, pending or finished
in the last 12 h, as in watch_g1_horizon.sh) and OUT_DIR/history.json (sample
pressure drop against t*, every 100 steps, plus the net drop active - control
where a pair is given). Pressure is converted to Pa with rho_ref U_ref^2 =
0.04816 Pa (U_ref = 0.20 m/s). Uses the existing SSH control socket.

Usage: sol_progress.py OUT_DIR [LABEL=JOBID ...] [--pair ACTIVE_LABEL,CONTROL_LABEL]
(the LABEL=JOBID runs get a pressure history for the chart). With no LABEL=JOBID,
the newest batch of started srp jobs (IDs within BATCH_SPAN of the newest, smoke
tests and queue probes excluded) gets a history, labelled by job name, and every
NAME-active with a NAME-control in the batch gets a net curve.
"""
import argparse
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path

PA = 0.04816
SSH = ["ssh", "-S", "/tmp/sol-codex-ldayal/master", "-o", "BatchMode=yes",
       "ldayal@login.sol.rc.asu.edu", "bash", "-s"]
REMOTE = r'''
hours=12
user="$(id -un)"; scratch="/scratch/$user/srp_benchmark"
study="$HOME/ASU--Thesis2-SRP_Project/Thesis/simulations/srp_channel/studies/2026-11-30_three_stick_closeup"
now="$(date +%%s)"
{
  squeue -u "$user" -h -o '%%A|%%j|%%T|%%M'
  sacct -u "$user" -X -n -P -S "now-${hours}hours" --format=JobID,JobName,State,Elapsed | awk -F'|' '$3 !~ /RUNNING|PENDING/'
} | awk -F'|' '$1 ~ /^[0-9]+$/ && $2 ~ /^srp-/ && !seen[$1]++' |
while IFS='|' read -r id name state elapsed; do
  state="${state%%%% *}"; run=""
  for d in "$scratch"/*_"$id"; do
    [[ "$d" == *_build_* ]] && continue
    [ -s "$d/monitor/simulation" ] && run="$d" && break
  done
  step=0; target=0; tstar=""; drop=""; miss=""; eta=""; note=""
  if [ -n "$run" ]; then
    read -r step tstar <<<"$(tail -n 1 "$run/monitor/simulation" | awk '{print $1, $2}')"
    target="$(awk -F: '/^Max time[[:space:]]*:/ {t=$2+0} /^Max timestep size[[:space:]]*:/ {dt=$2+0} END {if (t>0 && dt>0) printf "%%.0f", t/dt}' "$run/input")"
    drop="$(tail -n 1 "$run/monitor/flow_balance" 2>/dev/null | awk '{print $11}')"
    miss="$(awk 'NR>2 && $11>1e-10 {m++} END {print m+0}' "$run/monitor/simulation")"
    if [ "$state" = RUNNING ] && [ "${step:-0}" -gt 0 ] && [ "${target:-0}" -gt "$step" ]; then
      started="$(stat -c %%Y "$run/input")"
      # A run continued from a checkpoint did not compute the steps before it.
      first="$(awk -F: '/^Restart from[[:space:]]*:.*data_/ {sub(/.*data_/, "", $2); t=$2+0} /^Max timestep size[[:space:]]*:/ {dt=$2+0} END {printf "%%.0f", (dt>0) ? t/dt : 0}' "$run/input")"
      eta="$(awk -v s="$step" -v T="$target" -v f="$first" -v dt="$((now - started))" 'BEGIN {if (dt>0 && s>f) {r=(T-s)*dt/(s-f); printf "%%dh%%02dm", r/3600, (r%%3600)/60}}')"
    fi
  fi
  log="$study/slurm-$id.out"
  if [ "$state" != RUNNING ] && [ "$state" != PENDING ] && [ -f "$log" ]; then
    note="$(grep -v Timetracker "$log" | grep -m1 -oE 'Pressure solve exceeded tolerance|Mass-flow error exceeded[^.]*|[Dd]ivergence[^.]*exceeded[^.]*|error stop.*|Segmentation fault')"
    [ "$note" = "Pressure solve exceeded tolerance" ] && note="residual gate only"
  fi
  echo "@row|$id|${name#srp-}|$state|$elapsed|${step:-0}|${target:-0}|$tstar|$drop|$miss|${eta:-$note}"
done
for j in %s; do
  d=$(ls -d $scratch/*_$j 2>/dev/null | grep -v _build_ | head -1)
  [ -f "$d/monitor/flow_balance" ] && awk -v j=$j 'NR>2 && ($1%%100==0) {print "@h", j, $1, $2, $11}' "$d/monitor/flow_balance"
done
true  # a job without a run folder yet (still pending) is not an error
'''


BATCH_SPAN = 50   # jobs submitted together get nearly consecutive Slurm IDs


def auto_batch(text):
    """Pick the newest batch of started srp jobs from a first snapshot."""
    rows = [l.split("|") for l in text.splitlines() if l.startswith("@row|")]
    started = {r[1]: r[2] for r in rows if int(r[5]) > 0
               and not r[2].startswith("qprobe") and "smoke" not in r[2]}
    if not started:
        return {}, []
    newest = max(map(int, started))
    jobs = {j: {"label": n} for j, n in started.items() if int(j) >= newest - BATCH_SPAN}
    labels = {v["label"] for v in jobs.values()}
    pairs = [(l, l[:-len("active")] + "control") for l in sorted(labels)
             if l.endswith("-active") and l[:-len("active")] + "control" in labels]
    return jobs, pairs


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("jobs", nargs="*")
    ap.add_argument("--pair")
    a = ap.parse_args()
    jobs = {}
    for spec in a.jobs:
        label, jid = spec.split("=")
        jobs[jid] = {"label": label}

    text = subprocess.run(SSH, input=REMOTE % " ".join(jobs), capture_output=True,
                          text=True, check=True).stdout
    pairs = [a.pair.split(",")] if a.pair else []
    if not jobs:
        jobs, pairs = auto_batch(text)
        if jobs:
            text = subprocess.run(SSH, input=REMOTE % " ".join(jobs), capture_output=True,
                                  text=True, check=True).stdout
    now = datetime.now(timezone.utc)
    rows, hist = [], []
    for j in jobs.values():
        j["hist"] = []
    for line in text.splitlines():
        if line.startswith("@row|"):
            _, jid, name, state, elapsed, step, target, t, drop, miss, note = line.split("|")
            step, target = int(step), int(target)
            rows.append({"job": jid, "name": name, "state": state, "elapsed": elapsed,
                         "step": step, "target": target,
                         "percent": round(min(100, 100 * step / target), 1) if target else None,
                         "t_star": float(t) if t else None,
                         "drop_pa": round(float(drop) * PA, 3) if drop else None,
                         "miss": int(miss) if miss else None, "note": note})
        elif line.startswith("@h "):
            _, jid, step, t, d = line.split()
            jobs[jid]["hist"].append((int(step), float(t), float(d)))
    # Queue-wait probes (queue_probe.sh) are many tiny jobs: show them as one row.
    probes = [r for r in rows if r["name"].startswith("qprobe")]
    if probes:
        rows = [r for r in rows if not r["name"].startswith("qprobe")]
        count = {s: sum(r["state"] == s for r in probes) for s in {r["state"] for r in probes}}
        state = next((s for s in ("RUNNING", "PENDING") if s in count), "COMPLETED")
        ids = sorted(int(r["job"]) for r in probes)
        rows.append({"job": f"{ids[0]}-{ids[-1]}", "name": f"queue probes ({len(probes)})",
                     "state": state, "elapsed": "", "step": 0, "target": 0, "percent": None,
                     "t_star": None, "drop_pa": None, "miss": None,
                     "note": ", ".join(f"{n} {s.lower()}" for s, n in sorted(count.items()))})
    order = {"RUNNING": 0, "PENDING": 1}
    rows.sort(key=lambda r: (order.get(r["state"], 2), -int(r["job"].split("-")[-1])))
    for j in jobs.values():
        hist += [{"run": j["label"], "t_star": t, "drop_pa": round(d * PA, 4)} for _, t, d in j["hist"]]

    by = {j["label"]: {s: d for s, _, d in j["hist"]} for j in jobs.values()}
    times = {s: t for j in jobs.values() for s, t, _ in j["hist"]}
    for act, ctl in pairs:
        name = "net (active - control)" if len(pairs) == 1 else f"net {act.removesuffix('-active')}"
        for s in sorted(set(by[act]) & set(by[ctl])):
            hist.append({"run": name, "t_star": times[s],
                         "drop_pa": round((by[act][s] - by[ctl][s]) * PA, 4)})

    meta = [{"label": "sol_progress.py", "value": Path(__file__).read_text(), "type": "code", "lang": "python"},
            {"label": "Input", "value": "Slurm squeue/sacct, monitor/simulation (step, t*, residual misses > 1e-10) and monitor/flow_balance (column 11, sample pressure drop) on Sol"},
            {"label": "Snapshot", "value": now.isoformat(timespec="seconds")}]
    out = Path(a.out); out.mkdir(parents=True, exist_ok=True)
    (out / "jobs.json").write_text(json.dumps({"rows": rows, "meta": meta}))
    (out / "history.json").write_text(json.dumps({"rows": hist, "meta": meta}))
    print(now.isoformat(timespec="seconds"), len(rows), "jobs,", len(hist), "history points")


if __name__ == "__main__":
    main()

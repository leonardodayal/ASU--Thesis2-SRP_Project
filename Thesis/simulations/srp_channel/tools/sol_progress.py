#!/usr/bin/env python3
"""Snapshot Sol job progress for the phone dashboard.

Writes OUT_DIR/jobs.json (one row per job) and OUT_DIR/history.json (sample
pressure drop against t*, every 100 steps, plus the net drop active - control
where a pair is given). Pressure is converted to Pa with rho_ref U_ref^2 =
0.04816 Pa (U_ref = 0.20 m/s). Uses the existing SSH control socket.

Usage: sol_progress.py OUT_DIR LABEL=JOBID:STEPS [...] [--pair ACTIVE_LABEL,CONTROL_LABEL]
"""
import argparse
import json
import subprocess
from datetime import datetime, timedelta, timezone
from pathlib import Path

PA = 0.04816
SSH = ["ssh", "-S", "/tmp/sol-codex-ldayal/master", "-o", "BatchMode=yes",
       "ldayal@login.sol.rc.asu.edu", "bash", "-s"]
REMOTE = r'''
for j in %s; do
  echo "@job $j"
  sacct -j $j -X -n -P -o State,ElapsedRaw,Start | head -1 | sed 's/^/@acct /'
  d=$(ls -d /scratch/ldayal/srp_benchmark/*_$j 2>/dev/null | grep -v _build_ | head -1)
  f=$d/monitor/flow_balance
  [ -f "$f" ] && awk 'NR>2 && ($1%%100==0) {print "@h", $1, $2, $11} END {print "@last", $1, $2, $11}' "$f"
done
'''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("jobs", nargs="+")
    ap.add_argument("--pair")
    a = ap.parse_args()
    jobs = {}
    for spec in a.jobs:
        label, rest = spec.split("=")
        jid, steps = rest.split(":")
        jobs[jid] = {"label": label, "steps": int(steps)}

    text = subprocess.run(SSH, input=REMOTE % " ".join(jobs), capture_output=True,
                          text=True, check=True).stdout
    now = datetime.now(timezone.utc)
    rows, hist, cur = [], [], None
    for line in text.splitlines():
        tag, *f = line.split()
        if tag == "@job":
            cur = jobs[f[0]]; cur.update(job=f[0], hist=[], last=None, state="UNKNOWN", elapsed=0)
        elif tag == "@acct":
            state, elapsed, _ = " ".join(f).split("|")
            cur["state"] = state.split()[0]; cur["elapsed"] = int(elapsed or 0)
        elif tag == "@h":
            cur["hist"].append((int(f[0]), float(f[1]), float(f[2])))
        elif tag == "@last":
            cur["last"] = (int(f[0]), float(f[1]), float(f[2]))

    for j in jobs.values():
        step, t, drop = j["last"] or (0, 0.0, 0.0)
        eta = None
        if j["state"] == "RUNNING" and step > 0:
            eta = (now + timedelta(seconds=j["elapsed"] / step * (j["steps"] - step))).isoformat(timespec="minutes")
        rows.append({"job": j["job"], "run": j["label"], "state": j["state"],
                     "elapsed_h": round(j["elapsed"] / 3600, 2), "step": step, "steps": j["steps"],
                     "percent": round(100 * step / j["steps"], 1), "t_star": t,
                     "sample_drop_pa": round(drop * PA, 3), "eta_utc": eta})
        hist += [{"run": j["label"], "t_star": t, "drop_pa": round(d * PA, 4)} for _, t, d in j["hist"]]

    if a.pair:
        act, ctl = a.pair.split(",")
        by = {j["label"]: {s: d for s, _, d in j["hist"]} for j in jobs.values()}
        times = {s: t for j in jobs.values() for s, t, _ in j["hist"]}
        for s in sorted(set(by[act]) & set(by[ctl])):
            hist.append({"run": "net (active - control)", "t_star": times[s],
                         "drop_pa": round((by[act][s] - by[ctl][s]) * PA, 4)})

    meta = [{"label": "sol_progress.py", "value": Path(__file__).read_text(), "type": "code", "lang": "python"},
            {"label": "Input", "value": "Slurm sacct and monitor/flow_balance (column 11, sample pressure drop) on Sol"},
            {"label": "Snapshot", "value": now.isoformat(timespec="seconds")}]
    out = Path(a.out); out.mkdir(parents=True, exist_ok=True)
    (out / "jobs.json").write_text(json.dumps({"rows": rows, "meta": meta}))
    (out / "history.json").write_text(json.dumps({"rows": hist, "meta": meta}))
    print(now.isoformat(timespec="seconds"), json.dumps(rows))


if __name__ == "__main__":
    main()

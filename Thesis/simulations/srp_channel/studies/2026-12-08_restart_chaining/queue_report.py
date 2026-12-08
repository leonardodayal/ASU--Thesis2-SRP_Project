#!/usr/bin/env python3
"""Summarise a queue probe: wait = Start - Eligible for every job (hours).

    python3 queue_report.py PROBE_FILE

For the long job the wait is the whole delay before 36 h of compute could
start; for a chain it is the sum of the waits of all its pieces (the time a
chained run would lose to queueing).  Unstarted jobs are counted up to now
and marked '+'.
"""
import subprocess, sys
from datetime import datetime

def when(s):
    return None if s in ("Unknown", "None", "") else datetime.strptime(s, "%Y-%m-%dT%H:%M:%S")

rows = [l.split() for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
ids = ",".join(r[2] for r in rows)
out = subprocess.run(["sacct", "-X", "-n", "-P", "-j", ids, "-o",
                      "JobID,JobName,Partition,Timelimit,Eligible,Start,State"],
                     stdout=subprocess.PIPE, universal_newlines=True, check=True).stdout
info = {l.split("|")[0]: l.split("|") for l in out.splitlines() if l}
now = datetime.now()
groups = {}
print(f"{'job':>9} {'name':<20} {'limit':>10} {'eligible':<19} {'start':<19} {'wait h':>8}")
for kind, part, job in rows:
    _, name, _, limit, elig, start, state = info.get(job, [job, "?", "", "", "", "", "?"])
    e, s = when(elig), when(start)
    wait = None if e is None else ((s or now) - e).total_seconds() / 3600
    flag = "" if s else "+"
    g = groups.setdefault(f"{kind} {part}", {"wait": 0.0, "open": False, "jobs": 0, "done": 0})
    g["jobs"] += 1; g["done"] += bool(s)
    if wait is not None: g["wait"] += wait
    if not s: g["open"] = True
    print(f"{job:>9} {name:<20} {limit:>10} {elig[:19]:<19} {start[:19]:<19} "
          f"{'' if wait is None else f'{wait:8.2f}'}{flag}")
print()
for k, g in groups.items():
    print(f"{k:<14} jobs started {g['done']}/{g['jobs']}, total queue wait "
          f"{g['wait']:.2f} h{' (still waiting)' if g['open'] else ''}")

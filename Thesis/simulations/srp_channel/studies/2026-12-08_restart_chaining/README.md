# Checkpoint/restart and chained Slurm runs (2026-12-08)

Long runs (for example 36 h of compute) are hard to schedule on Sol in one
piece. The driver can now save its state and resume. A long run can then be
split into short jobs, such as twelve 3 h pieces on `htc`, which has a 4 h
limit.

## Driver inputs (`src/simulation.f90`)

| Input | Default | Meaning |
|---|---|---|
| `Restart output period` | 0 (off) | Write a checkpoint every this many t*. |
| `Max wallclock time` | unlimited | Seconds after start-up. The run writes a checkpoint and exits normally. |
| `Restart from` | empty | A checkpoint to resume from, e.g. `restart/data_5.00000E-03`. |

- **What a checkpoint holds:** U, V, W, P, t, dt and the step number. Each rank writes its own block, ghost cells included, to `restart/data_<t>/rank_<n>`. `restart/latest` names the newest checkpoint.
- **Why not NGA2's own checkpoint format:** it stores only interior cells. A restart then refills the ghost cells at the slip walls, inflow and outflow differently for one step. That gave a visible jolt (Wmax ×2.3 at the first restarted step, test 3426225).
- **Rebuilt on every start:** geometry, masks and audits, from the input.
- **Monitor files:** on restart they are appended, not replaced. A chained run therefore has one continuous history.
- **Ensight output:** NGA2 keeps the case file's earlier times on restart.
- **Same grid and rank count:** use the same grid and the same `Partition` as the run that wrote the checkpoint. The driver stops with an error otherwise.

## Chained runs

```bash
# On the Sol login node, from this folder:
./launch_chain.sh NAME INPUT --partition=htc --nodes=2 --ntasks=128 \
    --ntasks-per-node=64 --mem=128G --time=03:00:00
./launch_chain.sh --resume RUN_DIR     # restart a stopped chain
```

- **Run directory:** `$SCRATCH/srp_benchmark/chain_<NAME>_<date>`.
- **Piece 1** builds the executable once into `bin/`.
- **Every piece:**
  - resumes from `restart/latest`;
  - stops `MARGIN_S` seconds before its time limit (default 600, at most a fifth of the piece) and writes a checkpoint;
  - keeps the two newest checkpoints;
  - logs to `chain_log.csv`;
  - submits the next piece.
- **When it ends:** the chain stops at the input's `Max time` (it writes `FINISHED`) or after `MAX_SEGMENTS` pieces (default 40).
- **If a piece fails,** the chain stops. Resume it with `--resume`.

## Verification: `restart_test.sbatch`

- **Case:** G1 active close-up on 16 ranks, to t* = 0.01.
- **Runs, all with the same input:**
  - A runs straight through.
  - B stops at t* = 0.005 and resumes.
  - C stops on a wallclock limit of half A's run time and resumes.
- **Pass condition:** B's and C's monitor files and their t* = 0.01 checkpoints are byte-identical to A's.
- **Result:**
  - 3425935 and 3426119 were invalid; the test script had bugs.
  - 3426225 (NGA2 checkpoint format): restarts worked but were not identical. The pressure drop agreed to 6 digits by t* = 0.01.
  - **3426437 (per-rank checkpoints): PASSED.** B stopped at step 50 and C at step 55 (wallclock). All monitor files and the final checkpoints are byte-identical to A's. Checkpoint size: 20 MB at G1 (192x48x48).
- **Chain test** (`input.chain_test`, t* = 0.1, 4-minute htc pieces): passed.
  - Piece 1 (`3426594`) built the code, ran to step 624, checkpointed and queued piece 2.
  - Piece 2 (`3426776`) started at once and finished step 1000.
  - The monitor history is continuous.
  - Run directory: `$SCRATCH/srp_benchmark/chain_chaintest_20261208_160540`.

## Queue-wait comparison: `queue_probe.sh`, `queue_report.py`

Each probe asks for production resources (2 nodes, 128 ranks, 128G per
node) but only sleeps for 60 s. Slurm schedules on the requested time
limit, so the wait matches what a real job would see, at almost no cost.

All three were submitted at the same moment:

- one 36 h job on `public`;
- a chain of twelve 3 h jobs on `public`, each eligible when the previous one ends;
- the same chain on `htc`.

The wait is Start − Eligible. A chain's cost is the sum of its pieces'
waits.

Limitation: the probes end almost at once, so the chain's waits are sampled
over a shorter stretch of time than a real 36 h chain would span. One probe
is a single sample. Repeat it at different times for a fair answer.

| Probe | Submitted | File | 36 h job wait | public chain wait (12 pieces) | htc chain wait (12 pieces) |
|---|---|---|---|---|---|
| 1 | 2026-12-08 15:51 MST (Tuesday evening) | `$SCRATCH/srp_benchmark/queue_probes/probe_20261208_155148.txt` | 0.09 h | 2.26 h (largest piece 1.28 h) | 0.87 h (largest piece 0.55 h) |

Probe 1 result: on a quiet evening the single 36 h job started first (5 min).
Splitting added queue time instead of saving it: most pieces started within a
minute, but a few waited 20–80 min. The chains' last pieces started at 18:19
(public) and 16:56 (htc), so they sampled only about 2.5 h and 1 h of queue
history. Chaining still matters for runs longer than the 7-day limit; whether
it shortens waits when Sol is busy needs a probe at a busy time.

Report: `python3 queue_report.py <probe file>` (on Sol).

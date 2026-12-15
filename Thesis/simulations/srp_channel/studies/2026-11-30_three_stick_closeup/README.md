# Three-Stick Close-Up Study

This advisor-directed study isolates three recentered sticks to resolve the flow at the downstream porous edge more finely. It is a new configuration intended to explain the `u_x` peak near `x=2.03`; it is not expected to reproduce the prior eight-stick solution.

## Frozen geometry and boundaries

- Streamwise domain: `x = 1` to `3` (`X origin = 1`, `Lx = 2`).
- Square cropped cross-section: `Ly = Lz = 0.375`.
- Stick centers: `y = -0.125, 0, +0.125` (`Rod count = 3`, `Rod center span = 0.25`).
- Provisional stick axes: `0.105` in `y` and `0.060` in `x`.
- Two complete internal separators plus one half-separator at each cropped side boundary. Their full `y` width and `x` depth are provisionally `0.020` (2 mm with `L_ref=0.10 m`); each boundary retains the physical 1 mm half that lies inside the crop.
- Slip boundaries on both artificial transverse pairs (`y` and `z`); prescribed inflow at `x=1` and outflow at `x=3`.
- True transverse slip requires the HYPRE pressure solver. Build with `PRESSURE_SOLVER=HYPRE`; the historical wall cases continue to default to FFT.

## Constant-ratio grid sequence

| Grid | Cells | `dx` | `dy` | `dz` |
|---|---:|---:|---:|---:|
| G1 | `192 x 48 x 48` | `0.0104167` | `0.0078125` | `0.0078125` |
| G2 | `384 x 96 x 96` | `0.00520833` | `0.00390625` | `0.00390625` |
| G3 | `768 x 192 x 192` | `0.00260417` | `0.001953125` | `0.001953125` |

Every direction refines by `r=2`. The G3 streamwise spacing is twice as fine as the previous eight-stick G3 case. Production horizons remain pending smoke timing and a close-up convergence check; the tracked inputs deliberately stop after two steps.

## Visualization and pressure outputs

Use `../2026-11-11_eight_stick_gci/render_advisor_xcuts.py`. It filters to `wall_vf >= 0.5`, omits padding/outer-wall cells, renders `u_x`, `u_y`, and `porous_mask`, shows the visible `y-z` coordinate scale, and marks `(y,z)=(0,0)`. Add tightly spaced downstream-edge cuts before production rendering.

Pressure convergence must use matched active/control runs and physical conversion `Delta p = Delta p* rho_ref U_ref^2`, with `rho_ref=1.204 kg/m^3` and `U_ref=0.20 m/s`, so the current pressure scale is `0.04816 Pa`. The packed-filter measurements used to set permeability are a calibration cross-check, not independent validation.

## Verification gates

1. Build the unchanged historical FFT configuration and pass existing tests.
2. Build the close-up configuration with HYPRE.
3. Run `input.g1.smoke`; verify three equal represented areas, two internal walls, four transverse slip boundaries, finite diagnostics, and negligible mass imbalance.
4. Only after the smoke passes, create mature active/control runs with useful 3D final states.

## Superseded rectangular-domain evidence — 2026-11-30

The jobs below used `Ly=0.375`, `Lz=1.0`. They established the nonperiodic HYPRE/GMRES implementation and plotting mechanics, but they do **not** validate the corrected square close-up geometry and cannot be used for production timing or physical interpretation. The corrected inputs use `Ly=Lz=0.375` and require a new smoke and timing run.

Corrected square-domain smoke job `2768073` passed numerical and visual checks. Corrected 16-rank timing job `2768237` completed 100 steps in 34 solver seconds with every pressure residual below `1e-10`; its linear 40,000-step projection is approximately 3.8 solver-hours.

- Initial job `2766472` exposed an invalid HYPRE default (`maxit=0`) and is not accepted as solver evidence.
- Corrected job `2766598` used executable SHA-256 `e124bebe7d19434c850a469312f7f8e64a0c61dec8b3caf2ec8db8dd78237eff`, four ranks, `Pressure iteration=100`, and `Pressure tolerance=1e-8`.
- It completed two steps with exit code `0`; HYPRE converged in 19-20 iterations, final mass-flow error was `8.88178e-16`, and no failure markers were found.
- All three represented areas are equal at `4.9475034078e-3`, each `-0.0102066%` from the analytic ellipse. The three flow bands are exactly `0.125` wide over `y=-0.1875` to `0.1875`.
- The grid reports `periodic = FxFxF`, confirming true transverse slip rather than periodic wrapping.
- The 26 MB Ensight dataset contains two states with geometry, wall volume fraction, porous mask, mesh mask, pressure, and velocity. It is retained locally under ignored `paraview_data/g1_smoke` and in Sol scratch at `/scratch/ldayal/srp_benchmark/three_stick_closeup_g1_smoke_2766598`.
- Visual QA confirms three centered porous bands, two internal thin separators, no outer walls, coordinate scales, and the origin marker. The final time `t*=0.0002` is startup-only.
- Four-rank PCG timing job `2767035` completed 100 steps but stalled above the requested pressure tolerance on some projections (final residual `6.65674e-4` versus `1e-10`); it is rejected as pressure-convergence evidence.
- The close-up HYPRE factory now uses PFMG-preconditioned GMRES. Validation job `2767257` completed 100 steps in 67 solver seconds: maximum evolved CFL `0.127576`, evolved divergence `1.56211e-9`, mass-flow error `7.84558e-15`, pressure residual `9.81491e-11`, and pressure iterations `28`. Those residuals were independently checked from monitor column 11. The batch gate was corrected to use that column before 16-rank timing job `2767596`; the executable SHA-256 is `ac16018fe2526607a1375e894d3526fdd343809c44ff9f52620937870af63906`.
- Sixteen-rank job `2767596` started after 18 seconds in queue and completed 100 steps in 18 solver seconds (`1:24` batch). It passed the corrected residual gate with maximum pressure error `9.81408e-11`, evolved divergence `1.56213e-9`, and mass error `4.58892e-15`. This rate projects to about two solver-hours for 40,000 steps.

## Cut-cell porous weighting check — 2026-12-07

`measure_separator_flux.py` splits the x-flux at the stick sheet by cell type. On the existing mature fields at `x≈2`:

| Run | Bypass cells | Share of flow | Mean u | Sample drop |
|---|---|---|---|---|
| G1 `2887304` | wall-edge cut cells, 0.5<VF<1, mean chi 0.44 | 41.5% | 2.49 | 179.57 |
| G1 `2887304` | divider cells, VF 0.26-0.34 (no cell is solid) | 4.6% | 0.56 | |
| G2 `3027107` | wall-edge cut cells, VF 0.45-0.49, chi forced to 0 | 10.1% | 1.62 | 243.65 |
| G2 `3027107` | solid divider cells | 0.4% | 0.03 | |

The jets behind the separators are this bypass flow. Projection leakage through solid cells is negligible.

Fix 1 (`simulation.f90`): porous and mesh fractions are now applied in every cut cell, divided by the cell's fluid fraction and capped at 1. On a local G2-resolution mask check, all VF=1 cells were bit-identical to before, and the 24 cut-cell columns changed. The 12 former open-slot columns now carry chi 0.76-0.82, and porous plus mesh fills each cell (sum 1.00). On G1 no cell had both VF<=0.5 and stick inside, so fix 1 only renormalises (for example 0.58 to about 0.62). The G1 bypass is dominated by sharp-IB under-representation of the 0.02 walls (fix 2, not yet implemented).

Comparison runs (submit from the updated branch on Sol):

- G2, the real test of fix 1: `sbatch --ntasks=64 --time=04:00:00 closeup_g1_horizon_member.sbatch active g2 input.g2.cutcell.t025.active 2500`. This matches the first 2500 steps of `3027107`, which reported a drop of 243.596 at `t*=0.25` and was already steady at monitor precision. The strict pressure gate is expected to fail as it did for `3027107` (871 misses); judge the run on fields, divergence and mass balance.
- G1 no-regression check: `sbatch closeup_g1_horizon_member.sbatch active g1 input.g1.horizon.active 40000`. This is identical to `2887304` apart from the code; expect only a small change.

Pass criterion for fix 1: on G2 the `cut, VF<=0.5` flux falls well below 10% and the jets behind separators weaken. A higher sample drop is expected as bypass is removed.

Result (`3348297`): the `cut, VF<=0.5` flux fell from 10.1% to 7.8% (mean u 1.62 to 1.24, chi 0 to 0.79) and the sample drop rose from 243.60 to 249.97 at step 2500. This only partly meets the criterion, because the sharp-IB fluid fraction in those cells is still wrong; see the solid-wall and exact-fraction sections below. Pressure-gate misses were unchanged (929 against 871), as expected for a mask-only change.

Result (`3348298`, G1 to t*=4): the t*=3-4 sample drop is 181.60 against 179.66 for `2887304` (+1.1%), flat from t*=1 onward. At x≈2 the flux split barely moves: solid-free divider cells (VF<=0.5) 4.6%, wall-edge rows (0.5<VF<1) 41.0% against 41.5% (chi 0.44 to 0.46), porous interior 54.4%. On G1 the bypass is through unresolved walls and overestimated wall-edge VF, which fix 1 does not touch. Like `2887304` it failed only the strict pressure gate (5586 misses against 5219).

## Review fixes — 2026-12-07

These apply to runs built after commit `bcc19be`. The two comparison jobs above (`3348297`, `3348298`) were built from `bcc19be` and do not include them.

- **Solid separators:** HYPRE builds make every cell whose centre lies inside a separator fully solid (VF=0), which NGA2 removes from the momentum and pressure systems. This gives staircase walls that block flow on every grid. Before, the G1 separators had no solid cell (minimum VF 0.26). FFT builds keep the old behaviour, because the FFT solver cannot handle solid cells.
- **Pressure solve:** HYPRE builds subtract the mean of the pressure right-hand side before each solve. The pressure problem is pure Neumann, so only a zero-sum right-hand side is solvable. This targets the residual floor near `1e-10`.
- **Mesh skin:** the horizon inputs now set `Mesh layer thickness : 0.0078125` (the G1 cell size) instead of `Mesh layer cells : 1`, so every grid models the same skin. `input.g1.horizon.active` therefore no longer matches `2887304`.
- **Audits:** `monitor/separator_audit.csv` records requested and modelled separator heights, and `monitor/porous_area_audit.csv` reports the area that actually carries porous resistance.
- **Batch scripts:** `closeup_g1_horizon_member.sbatch` stops if `--ntasks` differs from the input Partition and logs the source commit. `closeup_g1_horizon_pair.sbatch` uses the same gates as the member script. `input.g2.horizon.control` was added.

### Review-fix smoke `3348774` — 2026-12-07

`input.g1.review.smoke` (G1, t*=0.25, commit `b6c4781`) completed with exit code 0 and passed every gate: 0 residual misses, divergence `7.84e-10`, mass error `1.56e-14`. Separator and porous-area audits match the requested geometry. At `x≈2`, compared with the same G1 grid:

| Run | Solid wall cells | Wall-edge cut cells | Sample drop at step 2500 | Mean pressure iterations |
|---|---|---|---|---|
| `2887304` (original) | none solid; 4.6% through walls | 41.5% at u 2.49 | 179.0 | — |
| `3348298` (fix 1 only) | — | — | 181.0 | 32.8 |
| `3348774` (all fixes) | 0.0% | 31% at u 2.5, chi 0.61 | 227.6 | 68.5 |

The walls now block flow. Solid cells roughly double the HYPRE iteration count. A junction fix (full porous resistance in cells where a stick tip meets a wall) was implemented and tested locally on 2026-12-07, then rejected. Smeared porosity already sums the stick chord in series along each cell row, and with the true wall fraction the G1-G3 tip rows come out at about 0.75 of the exact point-contact conductance; the fix lowered this to 0.62-0.74 and also over-resisted 672 interior eight-stick cells. High flow at the tips is largely physical for an idealised ellipse touching a wall at a point (the chord goes to zero). The remaining numerical error is the fluid fraction in wall cut cells: on G1 the sharp reconstruction gives VF 0.94-0.95 where about 28% of the cell is wall (true VF about 0.72), which raises the junction-row conductance by roughly 1.4-1.9x. Candidate next fix: exact rectangle-overlap fluid fraction in separator cut cells. Rejected patch kept outside the repo.

### Exact separator fluid fraction — 2026-12-07

In cells cut by a separator or closure, `geometry.f90` now sets VF to 1 minus the exact rectangle-overlap fraction, replacing NGA2's sharp reconstruction there. HYPRE builds still make cells whose centre lies inside a wall fully solid. On G1 the junction cell next to each stick tip goes from VF 0.939 to the exact 0.731, and its porous weighting from 0.62 to 0.80. Local initialization checks match the analytic overlap to 1e-5; all cells away from separators are unchanged. Not yet run on Sol.

## Close-up GCI set — prepared 2026-12-07

Inputs `input.gci.g{1,2,3}.{active,control}` define the three-grid set (G1 `192x48x48`, G2 `384x96x96`, G3 `768x192x192`, refinement ratio 2). Every grid models the same geometry: separators 0.02 and closures 0.01 are resolved without the minimum-thickness floor on all three grids (G1 `1.1*dy = 0.0086`), the mesh skin is a fixed `0.0078125`, and HYPRE builds make centre-inside wall cells solid with exact fluid fractions elsewhere. Active and control differ only in permeability; active runs write final 3D fields.

The horizon is `t*=1` (10,000 steps), with the GCI quantity averaged over `t*=0.75-1`. This replaces the earlier `t*=4` plan because G3 at `t*=4` is estimated at 190-210 h on 128 ranks, beyond Sol's 7-day limit, and the driver cannot restart. Justification: G2 `3027107` reported a sample drop of 243.596 at `t*=0.25` against a 243.635 mean over `t*=3-4`. Each pair must still pass `check_ellipse_horizon.py --final-time 1` (final-quarter range within 1%).

Submit only after G2 `3349306` (pressure fix) and the G1 exact-fraction smoke pass. Then, on Sol from this directory:

```sh
./submit_gci_set.sh
```

This submits the six jobs (G1: 16 ranks, 8 h; G2: 64 ranks, 2 days; G3: 2 nodes/128 ranks, 5 days). Estimated run times are about 1.5 h, 14 h, and 50 h. All jobs copy the Sol checkout when they start, so do not pull new code until every job has started compiling. G3 may fail the startup divergence gate at `1e-10`, as the older G3 timing runs did at step 1; judge it on the evolved fields. Evaluate with:

```sh
python3 -I ../2026-11-11_eight_stick_gci/check_ellipse_horizon.py <g*-active> <g*-control> --final-time 1
python3 -I ../2026-11-11_eight_stick_gci/calculate_ellipse_gci.py \
  --g1-active ... --g1-control ... --g2-active ... --g2-control ... \
  --g3-active ... --g3-control ... --window-start 0.75 --final-time 1
```

The GCI calculator refuses the set if the runs' `separator_audit.csv` heights differ. Copy each active run's final fields to durable storage after verification.

Preconditions met on 2026-12-07: G2 `3349306` (0 residual misses, all flow through the sticks at x≈2) and G1 `3350658` (0 misses, junction-row flow 31% to 19%). Submitted from `e1fa38c`: active G1/G2/G3 `3351850`/`3351851`/`3351852`, control `3351853`/`3351854`/`3351855`.

## High-resolution original close-up (Dec 8 advisor request) — prepared 2026-12-08

`input.hires.{active,control}` run the original ellipse geometry of the GCI set (6.0 mm ellipses, 2 mm full walls, single sheet, `alpha*=1.359e-7`) on `768 x 192 x 48`, which is 4x G1 in `x` and `y` with `z` unchanged (`dx=0.0026`, `dy=0.00195`, `dz=0.0078`). This is the G3 grid in the sheet plane at a quarter of its cost: the sticks are `z`-directed and both `z` boundaries are slip, so the flow is nearly uniform in `z`. Horizon and outputs match the GCI set (`t*=1`, 10,000 steps, final fields at `t*=1` for the active run). The 3D G3 pair (`768 x 192 x 192`) was cancelled and never rerun.

Submit on Sol from this directory with `./submit_hires.sh` (128 ranks, 3-day limit). Submitted 2026-12-08 from `4a9b7ab`: active `3420830`, control `3420831`. Then check the pair with `check_ellipse_horizon.py --final-time 1` and compare the net drop with G1 265.70 and G2 282.42.

## Durable data

Verified generated data are archived at `/Volumes/AppleONLY/ThesisData/ASU--Thesis2-SRP_Project/2026-11-30_three_stick_closeup/<category>/<run>_<job>/` when that SSD is mounted (one folder per run since 2026-12-14; `README.md` at the archive root indexes every run; before that the layout was `three_stick_closeup/{datasets,monitors,figures}`). If it is absent, write to the Git-ignored local `paraview_data` tree and synchronize later. The 2026-11-30 archive contains 91 files and an independently verified `SHA256SUMS.txt`; do not commit the generated fields to Git.

2026-12-07 archive update (archive now 862 files, 1.7 GB, every file passes `SHA256SUMS.txt`; new copies also verified against the local sources):
- `datasets/` (full Ensight fields):
  - GCI G1 pairs, original and fixed: `3351850`/`3351853`, `3373198`/`3373199`;
  - GCI G2 pair `3351851`/`3351854`;
  - mature G2 half-separator `3027107`;
  - tip-jet sensitivity runs (Ergun, seal, perm x10/x100/x1000);
  - fixed Poiseuille set `3372963`-`3372968`;
  - pre-fix Poiseuille G1 `3370664`/`3370667` (the "before" in the wall-fix figures).
- `monitors/` (monitor histories and run input): all of the above, plus superseded runs kept for provenance only:
  - review and exact-VF smokes;
  - cut-cell fix runs;
  - the pcg solver test;
  - pre-fix Poiseuille G2/G3.
- `figures/2026-12-07_jet_study/`: all renders, plus the jet study guide (PDF and TeX).

### GCI G1 pair result — 2026-12-07

`3351850`/`3351853` passed `check_ellipse_horizon.py --final-time 1`: net drop 265.696 over t*=0.75-1 (active 268.208, control 2.512), 0% range in the window. Both Slurm jobs are marked FAILED by the strict 1e-10 residual gate only (45 late misses active, 2026 control, max `4.25e-10`), while divergence after t*=0.01 stayed at or below `1.6e-12`.

G2 pair `3351851`/`3351854` (gmres_pfmg2, run before the wall-face fix, which does not affect this geometry) also passed: net drop 282.417 over t*=0.75-1 (active 284.846, control 2.429), 0% range. Slurm FAILED by the residual gate only (36 misses active, 1096 control). G1 to G2: +6.3%. Local copies: `paraview_data/g2_gci_active_3351851` (225 MB), `g2_gci_control_3351854`. The G3 pair is still needed for the GCI.

## Tip-jet sensitivity runs (G1, t*=1) — 2026-12-07

The GCI G1 field shows jets of u≈2.2 behind each separator and u≈0.5 behind each stick centre. Away from the tips the sheet velocity matches a 1D Darcy estimate `u = dp/((mu/alpha) chord)` to within 5-10%, so the jets come from the model inputs, not the solver. The sticks are nearly impermeable (sheet drop about 268 dynamic heads), the ellipse tips touch the walls at a point (chord falls to 0.013 in the tip rows), and `C2=0` leaves fast tip flow unpenalised. Two G1 runs test the two input choices against the GCI G1 pair `3351850`/`3351853` (`submit_sensitivity.sh`):

- **Ergun inertia** (`input.sens.g1.ergun.active`, control reuses `3351853`): Ergun with assumed `eps=0.4` and the bead size implied by the current alpha (`d=1.07 mm`) gives `C2=30640 1/m` (`C2*=3064`). Alpha is refit to `1.7156e-9 m^2` (`alpha*=1.7156e-7`) so that Darcy+Ergun best matches the November 5 line `dp=139.83 U Pa` over 0-0.2 m/s (least squares on the line; deviations about 1-2 Pa, slightly above the data RMSE 0.83 Pa, which is why the free quadratic fit rejected curvature). The uniform-flow drop is therefore similar, and the run isolates how much inertial resistance suppresses fast tip flow.
- **Finite seal** (`input.sens.g1.seal.{active,control}`): new optional input `Separator seal overlap : 0.005` (0.5 mm) extends every divider and closure into the adjacent sticks, so each stick meets its seal over a finite chord. Local G1 init: the narrowest porous path rises from a chord of 0.013 to 0.034, and the effective porous area falls 3% (1.4843e-2 to 1.4387e-2). The control changes with the walls, so it needs its own run.

Compare net drop over t*=0.75-1, the flux split at x≈2 (`measure_separator_flux.py`), and the jet peak at x=2.1.

Submitted 2026-12-07 from `188e4b3`: Ergun active `3358333`, seal active `3358334`, seal control `3358335`.

Results (t*=0.75-1, G1; all three pass `check_ellipse_horizon.py`, Slurm FAILED only on the strict residual gate):

| Run | Net drop | Change | Tip-row flux at x=2 | Jet peak downstream | Stick-centre wake at x=2.1 |
|---|---|---|---|---|---|
| Baseline `3351850`/`3351853` | 265.70 | — | 19.4% | 2.23 | 0.48 |
| Ergun `3358333`/`3351853` | 291.43 | +9.7% | 18.9% | 2.15 | 0.52 |
| Seal 0.005 `3358334`/`3358335` | 333.16 | +25.4% | 0% (rows solid) | 1.82 | 0.64 |

Ergun barely changes the tip flow; most of its +9.7% is the inertial term at the operating speed (at 0.2 m/s the refit line is 7% above the Darcy-only line). The seal closes the tip rows and raises the drop by a quarter, but jets of about 1.8 remain, because an elliptical stick still passes more flow near its thin ends and that flow merges behind each wall. The jets are therefore mainly set by the stick cross-section shape, and the pressure drop is sensitive to the seal geometry. Comparison image: ignored `paraview_data/renders/g1_tipjet_sensitivity_xy_t1.png`; fields in ignored `paraview_data/g1_sens_*` (49/48/23 MB) and Sol scratch.

**Permeability sweep:** `input.sens.g1.perm{10,100,1000}.active` (`submit_permeability_sweep.sh`) scale alpha by 10, 100 and 1000 with everything else as the GCI G1 input; submitted 2026-12-07 as `3368769`, `3368770`, `3368771`. Hypothetical cases to show how the jet strength depends on stick resistance.

**Flat-end test (setup vs solver):** new optional input `Rod cross section : rectangle` (default `ellipse`) makes each stick a rectangle with exact cell-overlap fractions. `input.sens.g1.flat.{active,control}` use rectangular sticks of the same area (thickness `pi/4*0.060=0.04712`, height 0.105), so the Darcy chord is equal at every height; everything else is the GCI G1 input. If the jets come from the ellipse shape, the flow leaving the sticks should be nearly uniform; if they persist, the solver is suspect. Local G1 init: represented stick area matches the nominal to 1e-13. Submitted 2026-12-07 from `583692c`: active `3378101`, control `3378102` (stuck in MPI start-up on node sc013, cancelled; resubmitted as `3378435` with `--exclude=sc013`).

**Flat-end result (G1 `3378101`/`3378435`):**
- The pair passes `check_ellipse_horizon.py --final-time 1` with net drop 286.584 (active 289.082, control 2.498), +7.9% over the ellipse (265.696) at equal stick area.
- The rectangular sticks pass nearly uniform flow (u 1.10 to 1.27 across each stick, against 1.04 to 1.55 for the ellipse).
- The centre wakes disappear (u 1.00 against 0.48 at x=2.1).
- The jets behind the walls drop from 2.22 to 1.60 at x=2.06. The flow share within 0.02 of the walls at x=2.1 falls from 0.65 to 0.42 (0.32 uniform).
- A residual streak remains: the 0.020-deep separators leave open pockets in front of and behind each wall in the thicker sticks. Flow turns sideways from the upstream pocket into the stick end (v about 0.74), crosses only 0.02 of porous material, and exits into the downstream pocket (v about 0.68). The ellipse case shows the same path, stronger (v 1.13 in, 0.92 out).
- Conclusion: both jet mechanisms are modelled geometry (the taper and the pocket shortcut); the solver is not the cause. The flat-end G2 run was not submitted.
- Figure: ignored `paraview_data/renders/g1_ellipse_vs_flat_xy_t1.png`.

**Full-depth separators (`submit_full_depth.sh`, from `7a29b48`):** `Separator wall depth` set equal to the stick thickness, so no pockets remain. Local init confirms a 4-cell-deep wall across the whole stick end.
- Flat sticks: `3398851`/`3398852`.
- Elliptical sticks: `3398853`/`3398854`.

Flat sticks with full-depth separators (`3398851`): no jets.
- Behind each wall there is an ordinary wake: u 0.29 at x=2.04, recovering to 0.96 by x=2.9.
- The maximum u downstream is 1.22, against 1.66 with pockets and 2.22 for the ellipse.
- The flow share within 0.02 of the walls is 0.30 at x=2.1, close to uniform (0.32).
- So taper plus pockets fully explain the jets.

Elliptical sticks with full-depth separators (`3398853`): the jets move rather than disappear.
- Directly behind each wall there is now a wake (u 0.39 at x=2.06).
- Two streams form along the sides of each wall instead (maximum 2.95, in a one-cell gap on G1, so not a reliable magnitude) and merge behind it by x=2.2 (u 1.6).
- The near-wall flow share at x=2.1 stays at 0.65, as in production. The stick rows still follow Darcy's law.
- For ellipses the taper alone produces the jets, and wall depth hardly matters. For flat sticks the pockets are the only source of the residual streak. This corrects an earlier verbal estimate that the pockets carried about a third of the elliptical jet.
- Four-panel figure: ignored `paraview_data/renders/g1_four_panel_shape_depth_xy_t1.png`. Added to the study guide as T8/T9.

Full-depth net drops (all pairs pass `check_ellipse_horizon.py --final-time 1`, 0% range):
- flat sticks: 314.468 (`3398851`/`3398852`), +9.7% over thin walls;
- elliptical sticks: 308.976 (`3398853`/`3398854`), +16.3% over thin walls.

Deeper walls lengthen the solid blockage, so the drop rises even where the flow pattern is unchanged.

**Aligned-wall G1 result (`3378486`/`3378491`, 200x75x48, ellipse geometry):**
- Net drop 254.344 (passes `check_ellipse_horizon.py --final-time 1`), against 265.696 on the cut-wall G1 (-4.3%) and 282.417 on the cut-wall G2.
- Peak u behind the wall at x=2.06 is 2.41, against 2.22 (G1) and 2.09 (G2). The near-wall flow share at x=2.1 is 0.61.
- The change mixes wall alignment with finer y resolution (dy 0.005 vs 0.0078), so it cannot be split. The elliptical-geometry drop and jet peak move by about 5-10% with wall placement and tip resolution.
- This supports resolving the thin stick ends before the final GCI (y-refined pinched check `3399831`).

**Inlet-speed sweep result (G1, all pairs pass):**

| U | Net drop | Net drop / U | Pairs |
|---|---|---|---|
| 0.5 | 132.617 | 265.23 | `3378488`/`3378493` |
| 1 | 265.696 | 265.70 | `3351850`/`3351853` |
| 2 | 532.937 | 266.47 | `3378490`/`3378494` |

The drop is linear in U to within 0.5% over 0.1-0.4 m/s, like the measured lines. Dimensionally the model gives `dp = 64.0 U` Pa (with p_ref = rho U_ref^2 = 0.04816 Pa). The Nov 5 measurement is `139.8 U`, 2.2 times higher: the old alpha came from an assumed 10.5 mm thickness but was applied to a 6 mm stick. The measured-geometry set corrects this.

Aligned G2 active `3378487` runs about 3 times slower than its control (9 steps/min, ETA about 19 h): node `sc052` is shared and overloaded (CPU load 131 of 128). Exclusive-node copy `3399121` was submitted, then the aligned G2 pair (`3378487`/`3378492`) and the copy were cancelled at user direction to free the queue for the measured-geometry set. Their question, the cut-wall error, is covered by the Poiseuille benchmark and the aligned G1 pair, and the measured-geometry inputs already place every wall face on a cell face.

**Overnight set (`submit_overnight.sh`, from `506073b`):**
- Grid-aligned walls (`input.align.g{1,2}.*`; nx=200/400, ny=75/150, other settings as GCI G1/G2): every separator and closure face lies on a cell face. The local G1 init has 0 cut cells. Separates cut-wall error from resolution in the G1 to G2 change (+6.3%) and in the jet peak. Jobs: G1 `3378486`/`3378491`, G2 `3378487`/`3378492`.
- Inlet-speed sweep (`input.speed{0.5,2}.g1.*`, Inlet velocity 0.5 and 2 = 0.1 and 0.4 m/s): tests whether the drop scales linearly with U, like the November 5 line, and whether the jets change with speed. Jobs: 0.5 `3378488`/`3378493`, 2 `3378490`/`3378494`.

## Measured-geometry close-up (provisional) — 2026-12-07

New optional input `Rod cross section : tapered` (`5d840e2`), with `Rod edge thickness`: flat stick ends, with a parabolic streamwise thickness from `Rod thickness` at the centre to `Rod edge thickness` at the ends. The default path (`ellipse`) is unchanged.

Inputs `input.meas.{thinseal,fullseal}.{active,control}` use Ramesh's fully packed 5 g packet:
- stick thickness 0.0381 (3.81 mm) at the centre and 0.03175 (3.175 mm) at the ends;
- height 0.105 (12.5 mm pitch minus the 2 mm seal);
- 2 mm seals (wall thickness 0.020).

The grid is 540x75x75: dx=0.0037, so 10.3 cells across the stick (the advisor's at-least-10-cells criterion), and every wall face lies on a cell face.

The seal depth is unknown, so two values bracket it:
- `thinseal`: 0.74 mm (2 cells), with open pockets beside the seal;
- `fullseal`: 3.175 mm, the seal spanning the stick end.

Local init: the represented area error is 9e-4%, and each row's chord matches the measured profile to better than 0.1%.

Assumptions that remain provisional:
- the parabolic taper between the two measured thicknesses;
- the flat stick end at the seal;
- alpha from the November 5 effective fit, since the 5 g pressure series has not been received;
- the mesh skin unchanged.

First submission from `5d840e2` (`3399323`-`3399326`) was cancelled: it still used the Nov 5 alpha, which assumed a 10.5 mm thickness although that packet is 2.03 mm thick, so it was 3-5 times too permeable.

Resubmitted from `38f6d8f`:
- alpha* 3.849e-8, from the 5 g fit `dp = 164.23 U` Pa (1D slab at the mean thickness 3.49 mm);
- dt 5e-5, keeping the explicit drag stable (dt*mu/alpha = 0.98), and t*=0.5 in 10000 steps;
- new option `Rod cross section : pinched` (superellipse, `Rod pinch exponent` 4.944): 3.81 mm at the centre and 3.175 mm at 0.5 mm from the seal, closing to the seal line, as in the slide sketch. Local init area error is 0.008%. The pinch lies in the outermost cell row at ny=75, so it is only averaged.

Jobs: thinseal `3399408`/`3399409`, fullseal `3399410`/`3399411`, pinched (thin seal) `3399412`/`3399413`. The pair check needs `--final-time 0.5`.

Y-refined pinched check `3399831` (`input.meas.pinched.ny150.active`, 540x150x75, 120 ranks): two cells across the 0.5 mm pinch. It uses the ny=75 pinched control `3399413`; the control drop is about 3 against a net drop in the hundreds, so the mismatch is under 0.1%.

### Results — 2026-12-08

All four pairs pass `check_ellipse_horizon.py --final-time 0.5` (window t*=0.375-0.5): net drift at or below 6e-6%, mass error ≤ 2e-14, divergence ≤ 1.4e-8. The target is 32.8 Pa at 0.2 m/s, i.e. p* = 681.1.

| Case | Net p* | Pa at 0.2 m/s | vs 32.8 Pa | alpha* to match |
|---|---|---|---|---|
| tapered, thin seal (`3399408`/`09`) | 720.32 | 34.7 | +5.8% | 4.07e-8 |
| tapered, full seal (`3399410`/`11`) | 832.39 | 40.1 | +22.2% | 4.70e-8 |
| pinched, thin seal (`3399412`/`13`) | 725.64 | 34.9 | +6.5% | 4.10e-8 |
| pinched, ny=150 (`3399831`/`13`) | 716.45 | 34.5 | +5.2% | 4.05e-8 |

- With the measured geometry and the 1D alpha from the 5 g fit, the CFD lands within 6% of the measurement (thin seal). The shape of the end (tapered vs pinched) moves the drop by under 1%; the seal depth moves it by 16%.
- Doubling ny changes the pinched drop by -1.3%, so the stick ends are adequately resolved at ny=75 for the pressure drop.
- The modelled mesh skin (`Mesh linear resistance : 1`) adds only about 2 to p* (0.1 Pa), so the CFD drop is effectively stick-only. The alphas above fold the mesh into the sticks. If the 5 g packet uses the two-layer MT40 mesh (10.4 Pa at 0.2 m/s), the stick target falls to p* = 465 and alpha* to about 6.0e-8 (thin seal), with the mesh modelled separately (about 216 p*). This waits on Ramesh's answer about the mesh.
- The alpha estimates are a linear rescaling (drop ∝ 1/alpha). Bypass flow makes the true response slightly sub-linear, so they slightly under-correct.
- These runs wrote only the t=0 Ensight state: their `Ensight output period : 1` was inherited from the G1 template while `Max time` was cut to 0.5. Fixed in `4fa76d8` (period 0.25). The three ny=75 actives were rerun for fields as `3416058` (thinseal), `3416059` (fullseal) and `3416060` (pinched). Their drops reproduce the table exactly.

Jets with the measured sticks (field reruns, t*=0.5, `jet_grid.py`):

| Case | Peak u at x=2.04 / 2.06 | u behind wall at x=2.06 | Near-wall share at x=2.1 |
|---|---|---|---|
| tapered, thin seal (`3416058`) | 1.86 / 1.72 | 1.72 | 0.41 |
| pinched, thin seal (`3416060`) | 2.11 / 1.96 | 1.96 | 0.44 |
| tapered, flush seal (`3416059`) | 1.21 / 1.17 | 0.71 (wake) | 0.30 |

- Uniform flow gives a near-wall share of 0.32.
- With the measured near-flat sticks, a thin seal still produces jets: the open pockets beside the 0.74 mm seal let air bypass most of the 3.8 mm stick. A flush seal removes them. The jets decay to the inlet speed by x≈2.6-2.9.
- This corrects the earlier expectation that near-flat measured sticks would make the jets weak: that holds only if the seal fills the stick depth. **The seal depth and profile now decide whether the real device has jets.**
- Renders and the advisor deck are in `advisor_meeting_2026-12-08/`.

Pending exclusive copy `3399121` (aligned G2 active) will build from `5d840e2` instead of `506073b`. The only source change is the new tapered option, so the elliptical path is unchanged.

## Separator-channel Poiseuille benchmark — 2026-12-07

Verifies the interior separators (no-slip, impermeability and position) against an exact solution. The separators are extended to x=1.5-2.5 (`Separator wall depth : 1.0`) with no sticks (`alpha=1e30`, no mesh skin), so they form three parallel-plate channels of width h. Fully developed flow must give `u(y)=1.5 Ubar (1-(2(y-yc)/h)^2)` and `dp/dx=-12 mu Ubar/h^2`, with `Ubar=Uin Ly/(3h)` and one third of the flow in each channel. At fixed flow rate dp/dx scales as 1/h^3, so a 1% error in wall position gives about a 3% gradient error, and any leakage or slip shows up directly.

- `input.pois.aligned.g{1,2,3}`: h=0.09375, walls on cell faces at every grid (no cut cells; expect near-exact agreement).
- `input.pois.cut.g{1,2,3}`: the production placement (h=0.105, 0.02 dividers, 0.01 closures), which cuts cells and tests the exact-fraction cut-cell treatment.
- `mu*=0.01` (Re_h≈12.5) so the flow develops within about 0.12 of the channel entrance; gradients are fitted over x=1.8-2.2. The walls do not vary in z, so z uses 4 cells with slip faces (G1/G2/G3 = ny 48/96/192, same as the GCI grids).
- Local init (FFT, G1) confirmed the geometry: aligned open width exactly 0.28125 with 12 solid and 0 cut rows; cut open width exactly 0.315 with 6 solid and 6 cut rows.

Submit with `submit_poiseuille.sh`; evaluate each geometry with `python3 -I poiseuille_check.py RUN_G1 RUN_G2 RUN_G3 --plot out.png`, which reports flux shares, dp/dx error, profile errors, leakage in solid cells and observed orders.

Submitted 2026-12-07 from `23ac629`: aligned `3369414`/`3369415`/`3369416`, cut `3369417`/`3369418`/`3369419` (G1/G2/G3).

The first submission (`3369414`-`3369419`) was cancelled: with the production solver `gmres_pfmg2` the G1/G2 pressure solves hit the 200-iteration cap from step 1 (residual about 1e-3), while G3 converged. Ten-step tests showed the z layout was not the cause; 200-step G1 tests of other HYPRE methods all converged every step (0 misses, divergence below 1e-13): `pcg_pfmg` 34 iterations and 8 s, `gmres_pfmg` 56 and 14 s, `pcg_smg` 11 and 32 s, `gmres_smg` 14 and 45 s. `gmres_pfmg2` forces a non-Galerkin 7-point coarse stencil, which stalls when long solid regions are mixed into coarse cells. The new optional input `Pressure method` (default `gmres_pfmg2`, so production is unchanged) selects the solver; the benchmark inputs now use `pcg_pfmg`. The converged solution does not depend on the solver.

## Production pressure-solver test (G1, pcg_pfmg) — 2026-12-07

`input.solver.g1.pcg_pfmg.{active,control}` repeat the GCI G1 pair (`3351850`/`3351853`, `gmres_pfmg2`) with `Pressure method : pcg_pfmg`. Pass: no residual misses, net drop over t*=0.75-1 equal to 265.696 within solver tolerance, and run time no worse. If it passes, use `pcg_pfmg` for future production runs; the running G2/G3 GCI jobs keep `gmres_pfmg2`.

Submitted 2026-12-07 from `bb8de2e`: active `3371133`, control `3371134`.

First `pcg_pfmg` set (`3370664`-`3370669`) leaked flow through the wall ends (frozen wall faces, fixed in `c620bdc`). Fixed set `3372963`-`3372968`: flux share exactly 1/3 per channel; aligned dp/dx error -1.37%/-0.35%/-0.087% (order 2.00); cut +8.6%/+10.2%/-0.24% (staircase snap at G2, cut-cell forcing at G1). `render_wall_fix_proof.py BEFORE AFTER out.png [XMIN XMAX]` draws the before/after contour, streamlines and flow-per-plane check.

## Arcs-between-walls recalibration — 2026-12-14

Inputs `input.meas.arcs.*` (submit `submit_arcs_cal.sh`): the thin-seal measured close-up with the stick closing onto the 0.74 mm seal (`Rod edge thickness : 0.0074074`, 29.3 mm2 per stick; local init area -0.0009%). Pair `4117762`/`4117763` passes `check_ellipse_horizon.py --final-time 0.5`: net p* 526.85 (active 529.46, control 2.61) = 25.4 Pa at 0.2 m/s, -22.6% against 32.8 Pa. alpha* to match (linear rescale, slightly under-corrects): 2.978e-8. The y-refined check `4117764` (ny=150) is pending.

# Project Execution and Problem Log

Last updated: 2026-11-30

## Purpose

This is the concise thesis-ready record of major implementation steps, verified results, problems, and resolutions for the SRP porous bead-rod airflow model. Values labeled **provisional** depend on dimensions or resistance data that have not been experimentally confirmed.

## Model development

### Baseline and open channel — October 2026

- Compiled NGA2 and verified the stock channel example with four MPI ranks.
- Created the thesis-owned 3D open-channel case with explicit inlet/outlet boundaries, immersed walls, finite stopping time, pressure monitoring, and mass-conservation checks.
- Verified `32 x 12 x 12` and `256 x 64 x 64` meshes. The target smoke run reached `t=0.02` with CFL `0.142256`, divergence about `2.1e-13`, and mass-flow error about `7e-15`.
- Ran the provisional target mesh to one flow-through time, `t=4`. The final-window pressure variation was `0.123082%`, with stable CFL, divergence, and conservation.

### Porous resistance and packet geometry

- Implemented Darcy and Forchheimer momentum resistance. Uniform-slab tests reproduced the analytical excess pressure drop within printed precision.
- Added configurable porous rods, stacked sheets, sheet-pressure sampling, downstream flow splits, and maldistribution monitoring.
- Added a separate retaining-mesh annulus and integrated mesh-resistance inputs. A corrected G1 audit retained `4,200` mesh-only cells outside the bead mask.
- Added seven internal separator walls and two outer closures. A four-rank smoke test found all nine wall segments and remained stable and conservative.

### Verification and reproducibility tooling

- Added automated checks for geometry, finite diagnostics, CFL, divergence, mass balance, Darcy/Forchheimer pressure loss, convergence windows, and completed timestep count.
- Verified nine uniform-slab analytical cases spanning Darcy-only, Forchheimer-only, and combined resistance at three velocities.
- Added a calibration tool that subtracts matched baselines, carries measurement uncertainty, separates calibration/validation points, and passed a synthetic coefficient-recovery test.
- Hardened the GCI calculator to align timestep and physical time and reject invalid ratios, zero values, oscillatory sequences, and undefined denominators. Six focused GCI tests and two porous-resistance regressions passed.
- Built a multi-stage Docker review package with macOS Apple Silicon support. Native x86-64 verification remains pending because local QEMU builds failed nondeterministically in `gfortran`.

### Experimental evidence and provisional calibration

- Transcribed the two-layer 125-micrometre mesh measurements: 29 measured points from `0.1–2.9 m/s`. The reproduced fit was `Delta p = 13.3676 U + 4.42639 U^2 Pa`, with `RMSE=0.313 Pa` and `R^2=0.999805`.
- Recovered the November 5 packed 40-micrometre-filter data: 21 points from `0–0.20 m/s` and `0–28.4 Pa`.
- The physically constrained Darcy fit was `Delta p = 139.8293 U Pa`, with `RMSE=0.8344 Pa` and `R^2=0.98934`. A free quadratic fit produced a nonphysical negative coefficient, so the provisional model uses `C2=0`.
- Assuming an unverified `10.5 mm` filled thickness gives permeability `1.35916e-9 m^2`, or nondimensional `1.35916e-7`. This is an effective packed-filter assembly value, not an independently validated bead coefficient.

## Grid and geometry study

- Adopted the constant-ratio sequence G1 `192 x 48 x 48`, G2 `384 x 96 x 96`, G3 `768 x 192 x 192`, and conditional G4 `1536 x 384 x 384`, with refinement ratio `r=2`.
- Replaced the circular stick approximation with fractional ellipse coverage. `Rod diameter` is the long `y` axis; input-controlled `Rod thickness` is the short streamwise `x` axis.
- The provisional ellipse uses axes `0.105 x 0.060`. With 4,096 cut-cell samples, G1 area error was `0.0187043%`, and the change from 1,024 samples was `0.0467246%`.
- The combined ellipse/mesh/wall smoke verified eight separate sticks, `4,564` mesh-only cells, all nine walls, CFL `0.00561629`, divergence `3.11723e-13`, and mass error `6.77761e-15`.
- ParaView rendering distinguishes the fractional solver mask from the display-only `0.5` contour and separately renders mesh, walls, pressure, and velocity when available.

## Convergence and production runs

### Startup tests

- Matched 100-step G1–G3 active/control jobs all completed stably. Their early net pressure drops were approximately `4.12`, `2.94`, and `1.75 Pa`.
- These values were rejected for GCI because `t*=0.01` is a startup transient. A longer horizon was required before production.
- A G3 visualization rerun produced a verified 1.4 GB Ensight dataset. It is retained as startup-flow visualization, not a converged result.

### G1 horizon and visualization — November 20

- Active job `2121903` and control `2121904` completed 40,000 steps to `t*=4` in `25:25` and `25:43` on 64 cores.
- Over 10,001 aligned samples from `t*=3–4`, the net mean sheet drop was `223.512215474` nondimensional, about `10.7643 Pa` provisionally. Net range/mean was `0.000447403%`.
- This established `t*=4` and the `t*=3–4` averaging window for all production grids.
- Visualization job `2122903` completed in `24:42` and produced a 26 MB final-time dataset. Rendered views confirmed eight ellipses, separate contours, mesh/walls, pressure drop, and downstream jets.

### G2 production — November 20

- Active job `2123042` and control `2123043` completed in `4:43:01` and `4:47:15` on 64 cores with exit code `0`.
- The aligned `t*=3–4` net mean drop was `286.715485141` nondimensional, about `13.8082 Pa` provisionally. Net range/mean was `0.000233681%`.
- Maximum CFL was `0.028604`, divergence `6.5682e-13`, and mass error `1.2659e-14`. Geometry and failure-marker checks passed.

### G3 production — November 20–22

- Timing job `2123044` completed 100 steps on 128 cores in `2:17` solver time. It indicated about 57 GiB aggregate memory and initially projected a 15.2-hour full run.
- Active job `2128356` completed on node `sc110` in `20:58:35` with exit code `0`. Final CFL was `0.0808682`, divergence `1.05178e-11`, and stick-area error about `-0.00232178%`; no failure markers were found.
- Original control `2128357` was numerically stable but ran about 2.6 times slower on `sc047` (`4.93 s/step`) than the active case (`1.89 s/step`). Its projected runtime was about 55 hours, beyond the 36-hour limit.
- Sol rejected an in-place time-limit extension because the job was already running. Replacement control `2219204` was submitted separately with `sc047` excluded.
- The replacement sustained the expected rate on `sc050` and completed in `20:59:10` with exit code `0`. The slow original was cancelled after `19:17:51` at step 14,068.
- The valid G3 pair passed the `t*=3-4` checks. Net mean drop was `280.380090557` nondimensional, about `13.5031 Pa`, with `0.000356659%` range/mean.
- G1/G2/G3 net drops were `223.512215474`, `286.715485141`, and `280.380090557`. The sign reversal makes standard monotonic GCI invalid. The calculator correctly rejected the oscillatory sequence.
- At the November 23 advisor meeting, G4 was paused in favor of G3 flow-field inspection. Production history showed that `t*=3` is sufficient for visualization (`0.000293%` pressure and `0.127%` transverse-velocity-maximum difference from the mature state). Job `2314557` completed on 64 cores in `32:58:22` and produced a verified 1.6 GB two-state dataset. It was copied locally and rendered; the 128-core hedge was cancelled after `1:03:02`.
- The G3 renders show eight distinct ellipses, continuous retaining mesh and separator walls, a sharp pressure drop across the packet, and eight downstream high-speed jets separated by slower wakes. No obvious asymmetry or field corruption is visible.
- On November 25, Marcus requested five x-normal cuts upstream, at the start, middle, and end of the sticks, and downstream. Final-time contours were generated at `x = 1.00`, `1.97`, `2.00`, `2.03`, and `3.00` for both `u_x` and `u_y`; the outer cuts match the pressure-sampling planes. All ten images passed visual inspection and use identical framing and shared within-component scales.

### Three-stick close-up direction — November 30

- The advisor questioned the large velocity peak at `x=2.03`, particularly whether the Cartesian representation is producing a stairstepping artifact.
- The next study will crop to three central sticks over `x=1-3`, increase local resolution, reduce the separator-wall representation, use slip on the artificial cropped boundary, render the porous mask on the same cuts, exclude ghost/padding and outer-wall cells from contour views, and emphasize `u_x`.
- The study will generate its own pressure-convergence table, convert values to physical units only from stated reference quantities, and compare against available experimental measurements. Close-up figures and the table will enter the slides only after the runs are verified.
- The close-up is recentered at `y=-0.125,0,0.125` with slip on both transverse boundary pairs. This requires the nonperiodic HYPRE path rather than the historical periodic FFT pressure solver.
- The existing x-cut renderer was updated to threshold on `wall_vf >= 0.5` before slicing, emit matching `porous_mask` contours, show global `y-z` coordinate rulers, and mark `(y,z)=(0,0)` in red. This is a post-processing change only; regenerated images remain pending.
- The implementation now supports an input-controlled `X origin`, a wall-preserving FFT pressure-solver path for historical cases, and an isolated HYPRE path for genuinely nonperiodic transverse slip. Both HYPRE and FFT variants compiled successfully on Sol.
- Corrected G1 smoke job `2766598` ran the recentered `192 x 48 x 48` close-up for two steps on four ranks. HYPRE converged in 19-20 iterations below `1e-8`; final mass-flow error was `8.88178e-16`, maximum divergence was `1.65160e-5` at this startup horizon, and no failure markers were found. All three represented areas were equal with `-0.0102066%` analytic-area error.
- The 26 MB, two-state smoke dataset was copied locally and rendered. Visual inspection confirms three centered porous bands, only two thin internal separators, no outer solid walls, interior-cell contours, coordinate rulers, and a red `(y,z)=(0,0)` marker. The observed startup `u_x` range (`0.855-1.718`) is not mature evidence about the former `x=2.03` peak.
- Four-rank 100-step timing job `2767035` completed but exposed PCG residual stalls as the pressure right-hand side evolved; its final reported residual was `6.65674e-4` against the requested `1e-10`, so it was rejected despite good conservation.
- The close-up HYPRE factory was changed to PFMG-preconditioned GMRES. Job `2767257` completed 100 steps in 67 solver seconds; an independent column-11 audit verified every `1e-10` pressure solve (maximum residual `9.81491e-11`, maximum 28 iterations). Maximum evolved CFL was `0.127576`, evolved divergence `1.56211e-9`, and mass-flow error `7.84558e-15`. The executable SHA-256 is `ac16018fe2526607a1375e894d3526fdd343809c44ff9f52620937870af63906`. The batch residual gate initially referenced empty column 12; it was corrected to pressure-error column 11 before 16-rank timing job `2767596` was submitted.
- Job `2767596` started 18 seconds after submission and completed 100 steps on 16 ranks in 18 solver seconds (`1:24` batch). The corrected gate passed: maximum pressure residual `9.81408e-11`, maximum evolved CFL `0.127576`, evolved divergence `1.56213e-9`, and mass error `4.58892e-15`. Linear projection is about two solver-hours for a 40,000-step `t*=4` run.
- External preservation directories were created under `/Volumes/AppleONLY/ThesisData/ASU--Thesis2-SRP_Project/three_stick_closeup` for verified datasets, monitors, and figures. The SSD had `839 GiB` free on 2026-11-30; large generated fields remain outside Git.
- All close-up artifacts available on 2026-11-30 were archived to that SSD: 91 files including the two-state G1 smoke fields, 27 rendered cuts, accepted and rejected-solver monitor histories, Slurm logs, inputs, scripts, and study notes. Dataset/figure dry-run comparisons found no differences and all archive files passed `SHA256SUMS.txt`. If the SSD is unmounted, new results remain in the Git-ignored local study data path until later synchronization.
- Subsequent visual review found the archived smoke domain was rectangular (`Ly=0.375`, `Lz=1.0`) rather than the required square crop. The tracked inputs were corrected to `Ly=Lz=0.375`; prior jobs and timing projections are superseded for the final geometry. The SSD directories were renamed with `rectangular_superseded`, checksums were regenerated, and corrected smoke job `2768073` was submitted.
- Corrected square smoke `2768073` completed with exit code `0`; numerical geometry checks and visual renders confirm the required square `0.375 x 0.375` cross-section. Its complete 26 MB fields, monitors, and 27 figures were copied locally and to the SSD and passed the refreshed scientific-file checksum manifest. Corrected 16-rank timing job `2768237` was then submitted.
- Square-domain timing job `2768237` completed 100 steps on 16 ranks in 34 solver seconds (`1:32` batch), with maximum pressure residual `9.97804e-11`, evolved CFL `0.127577`, divergence `3.69634e-9`, and mass error `1.53951e-14`. Its monitor archive passed the refreshed SSD checksum manifest; the measured rate projects to about 3.8 solver-hours for 40,000 steps.
- Mature pair `2768419` was cancelled after 12 minutes because the terminal dashboard showed that Slurm serialized the two job steps and the control stalled at 200 pressure iterations with residual `4.78415e-10` above tolerance. The invalid run produced no active fields. Exact step allocation and a 500-iteration allowance were added; short control validation is required before resubmission.
- `watch_g1_horizon.sh` was extended to auto-discover the live queue or display any number of explicit job IDs in one terminal dashboard. The queue was empty at the 2026-11-30 14:51 MST check.
- Square-domain 100-step control validation job `2768967` was submitted on 16 ranks with a 500-iteration pressure allowance and strict `1e-10` residual gate; its result gates mature-pair resubmission.
- Control validation `2768967` finished all 100 steps but failed the batch gate because three solves reached 500 iterations with residuals `1.06588e-10-1.34273e-10`. Final-step residual was `7.73096e-11`; CFL, divergence, and conservation remained acceptable. A 1000-iteration repeat is required.
- Repeat `2769051` stalled at 1000 iterations on the identical three steps and nearly identical `1.06-1.33e-10` residuals. This demonstrates a practical nullspace/roundoff floor rather than slow convergence. A `1e-9` tolerance with a 500-iteration ceiling will be validated against divergence, conservation, and pressure before production.
- Control validation `2769301` passed the `1e-9` gate in at most 32 iterations; maximum divergence was `7.88322e-9`, mass error `1.55925e-14`, and final pressure drop `2.38451`, unchanged at recorded precision from the stalled tighter solves. Corrected mature pair `2769460` was submitted and is pending on priority.
- Job `2769460` was cancelled after Slurm continued to serialize its two exclusive job steps. Mature active `2770135` and control `2770136` were submitted as independent 16-rank jobs and both started on `sc017`; this avoids step-level resource blocking while preserving matched inputs.
- Active `2770135` failed before timestep 1 because Ensight output was enabled without its required output period. The input was corrected to write only at period `4`; running control `2770136` was not interrupted.
- Corrected active `2770290` was submitted and started on `sc033`; control `2770136` continued without interruption on `sc017`.
- Control `2770136` was cancelled after `54:40`: at step 2,614 it used all 500 pressure iterations and reported `4.26311e-9` relative residual, but divergence `6.51218e-14` and mass error `1.04608e-14` showed the absolute projection was already excellent. The steady control RHS makes the relative ratio inefficient. Control settings were changed to `1e-8`, 200 iterations, with independent divergence and mass gates; active `2770290` continued.
- Replacement control `2772665` reached the same inefficiency at step 20,282: 200 iterations and `2.55514e-7` relative residual versus divergence `5.26995e-14`, mass error `1.97373e-16`, and stable drop `2.34341`. Its projected runtime exceeded six hours, so it was cancelled after `3:44:09`. A `1e-6`, 100-iteration stopping sensitivity was prepared without changing the equations; active `2770290` continued at 95%.
- Sensitivity `2783257` completed 100 steps with pressure drop `2.38451`, mass error `1.38161e-15`, final divergence `1.00478e-9`, and at most 19 iterations, but maximum startup divergence `1.30628e-5` failed the predeclared `1e-7` gate. No replacement control was launched pending an explicit stopping/acceptance decision.
- Active `2770290` completed 40,000 steps and mature output despite exit `1` from the post-run `1e-9` residual check. Final/max divergence were `4.48149e-13`/`2.25834e-8`, maximum mass error `1.38161e-14`, and final drop `116.403`. Complete 115 MB local/SSD fields and 27 renders passed checksum preservation. Mature cuts show the highest `u_x` at artificial slip crop edges, a diagnostic boundary-effect concern rather than a validated physical spike.
- The crop-edge spike was traced to missing 1 mm boundary half-separators: the selected domain ends at separator centerlines, but slip mode had omitted the separator material between `|y|=0.1775` and `0.1875`. The exclusion was removed, restoring the two half-separators without changing the square crop or slip condition. User directed restoration of strict `1e-10` pressure tolerance and 200 iterations. Replacement smoke `2786827` was submitted.
- Smoke `2786827` verified the corrected half-separators with exit `0`, residual `7.83442e-11`, divergence `2.39371e-10`, mass error `2.96059e-15`, complete fields, and visual removal of the side jets. The checksum-verified local/SSD archive is complete. Strict 100-step timing `2787205` was submitted before any mature rerun.
- The initial smoke render still included partially solid cells because its wall-volume threshold was `0.5`. Tightening the interior-fluid criterion to `wall_vf>=0.999999` removes the separator-edge red bands and reduces the same-state shared `u_x` maximum from `1.49649` to `1.28300`; this is a plotting correction, not a solver change.
- Timing `2787205` completed 100 strict-tolerance half-separator steps with maximum residual `9.97660e-11`, evolved divergence `1.58285e-9`, and mass error `1.53951e-14`. The batch exit `1` was traced to the divergence gate including timestep 0; the gate now applies only after integration begins.
- Strict mature half-separator active `2887304` was submitted on 16 ranks with `t*=4`, final fields, `1e-10` pressure tolerance, 200 iterations, and corrected post-initialization gates; it is pending.

## Problems and resolutions

| Problem | Effect | Resolution |
|---|---|---|
| Stock channel had no finite stopping time | Baseline required manual interruption | Thesis case added a finite end time and completion checks |
| `16 x 4 x 2` decomposition violated the FFT requirement | Job `1105006` failed before solver initialization | Changed to `16 x 8 x 1`, leaving one direction undecomposed |
| Earlier G2 result used the wrong topology | Could not support the eight-stick GCI sequence | Repeated G2 with the correct single-layer, eight-stick geometry |
| Initial 128-core jobs waited excessively | Delayed smoke testing | Used 64 cores where measured runtime allowed it; retained 128 cores for G3 |
| Early G1–G3 pressure values changed strongly with grid | Startup transient could be mistaken for grid convergence | Established `t*=4` and averaged only over `t*=3–4` |
| Binary/circular geometry did not represent bulged sticks | Geometry was not physically representative | Added fractional ellipse coverage and input-controlled thickness |
| Walls thinner than a G1 cell were under-resolved | Physical `2 mm` separators could disappear numerically | Enforced a one-cell minimum until the physical thickness is resolved |
| GCI post-processing could misalign samples or accept invalid sequences | Risk of misleading convergence results | Aligned timestep and physical time, added validation, and added six focused tests |
| ParaView pressure/velocity arrays were not always present | Renderer could fail on geometry-only output | Made those renders conditional on array availability |
| G3 timing smoke underestimated full runtime | Initial 15.2-hour estimate was optimistic | Used a 36-hour production limit and monitored sustained throughput |
| Node `sc047` ran G3 control about 2.6 times too slowly | Original control would time out | Submitted isolated retry `2219204` excluding `sc047`; cancelled the slow duplicate only after the retry proved faster |
| The 64-core G3 visualization temporarily projected beyond its allocation | Mature 3D output was at risk | Submitted hedge `2356718`; the original rate recovered and completed, then the hedge was cancelled |
| Highest-fidelity G3 production disabled spatial output | Monitors survived, but flow-field inspection required a full rerun | Added a project rule requiring mature 3D fields and durable off-scratch preservation for each new highest-fidelity milestone |
| G1-G3 net pressure sequence was oscillatory | Standard monotonic GCI was mathematically invalid | Calculator rejected the sequence; advisor decision on G4 or alternative uncertainty treatment is pending |
| Interactive ParaView slice widgets repeatedly exhausted the macOS OpenGL texture path | GUI warnings accumulated and ParaView became unstable | Generated the advisor cuts non-interactively with `pvpython`, disabled scalar interpolation, and visually verified all outputs |
| SSH control sockets became stale or were created from inside Sol | Remote monitoring temporarily failed | Removed stale local socket and created the multiplexed connection from the Mac |
| PCG stalled on the nonperiodic close-up pressure system | A run could finish while violating its requested residual tolerance | Switched the close-up HYPRE solver to PFMG-preconditioned GMRES and made the batch script fail on any over-tolerance recorded solve; job `2767257` passed |

## Current interpretation and limitations

- Active/control pressure differences behave qualitatively as intended: the control removes bead resistance while retaining matched geometry.
- Current pressure results are **calibration-informed, not independent experimental validation**. The permeability was derived from the same packed-filter series used for comparison.
- Filled pocket thickness, seal airtightness, holder/test-section geometry, tap locations, run-to-configuration mapping, air properties, and measurement uncertainty remain incomplete.
- Standard monotonic GCI cannot be reported from the present G1-G3 sequence.
- G4 is on hold while the converged G3 flow fields are inspected. Grid independence remains unclaimed.

## Evidence locations

- Current state and run evidence: `HANDOFF.md`
- Milestones and remaining work: `Thesis/leo_todo_list.md`
- Phase 2 method and completion criteria: `Thesis/Phase2plan.md`
- GCI inputs, scripts, tests, and study notes: `Thesis/simulations/srp_channel/studies/2026-11-11_eight_stick_gci/`
- Equation provenance: `Thesis/SRP_CO2_COLLECTOR_EQUATION_SHEET.md`
- Experimental evidence review: `SupportingDocuments/EVIDENCE_SUMMARY.md`
# 2026-12-02: Three-stick G2 smoke

On 2026-12-03 G2 active job `3027107` reached `t*=4` and wrote a 203 MB Ensight dataset, but failed its strict pressure gate on 9686 steps (maximum residual `2.72216e-9`). Maximum evolved divergence was `1.18126e-8`. Reported total pressure averaged `243.635` over `t*=3-4`, constant at printed precision. Final-field transfer and external backup require verification; no matched control is available.

The matched G2 cap test `3040183` reached `t*=0.25` but failed the strict pressure gate: 892 steps exceeded `1e-10` with 500 iterations, versus 871 in the 200-iteration case. The 2500 aligned total-pressure values match at monitor precision. This demonstrates pressure-history insensitivity at reported precision for this interval, not field equivalence or pressure-solver convergence.

G2 sensitivity job `3040183` was submitted to compare a 500-iteration cap against the running 200-iteration case through `t*=0.25`. The existing run has no visible restart checkpoint and currently retains only its initial field. Sol reports a seven-day public partition maximum.

G3 diagnostic `3035497` completed 100 steps at pressure tolerance `1e-11`, exit 0, with maximum divergence `9.89249e-9` and pressure residual `9.97561e-12`. The corresponding `1e-10` case exceeded the divergence gate at step 1; the tighter case took 16:02 versus 14:10 solver time. This supports projection accuracy as a contributor to startup divergence, without establishing mature-flow convergence.

G3 128-rank job `3033310` completed 100 steps in 14:10 solver time and failed the same step-1 divergence gate (`2.35777e-7`) observed on 64 ranks. Maximum pressure residual `9.94897e-11` and mass error `1.53951e-14` passed. The 94.4-hour linear 40,000-step projection remains provisional.

G3 64-rank smoke `3027108` completed 100 steps but failed the `1e-7` divergence gate at step 1 (`2.35777e-7`); all pressure residuals met `1e-10`. Solver elapsed 31:13 implies roughly 208 hours under a naive linear 40,000-step projection. Startup divergence and resource scaling require investigation before G3 production.

The 64-rank comparison `3026313` passed with a 1:51 solver step for 100 steps. It was 1.60 times faster than 32 ranks at about 25% greater solver core-hour cost. Maximum residual was `9.94952e-11`, evolved divergence `1.18126e-8`, and mass error `1.55925e-14`. A 12.3-hour linear mature projection does not account for later solver behavior.

The corrected gate passed in 32-rank job `3025656` (exit 0). The 100-step solver time fell from 8:20 on 16 ranks to 2:58 on 32, with maximum pressure residual `9.94952e-11`, evolved divergence `1.18126e-8`, and mass error `1.53951e-14`. The resulting 19.8-hour linear mature-run projection is provisional.

G2 job `3024506` completed 100 steps on 16 ranks in 8:20 solver time. Its batch failed because the submitted Sol script checked the initial timestep's divergence; evolved maximum divergence was `1.18126e-8`, maximum pressure residual `9.94967e-11`, and maximum mass error `1.46056e-14`. The corrected local gate must be synchronized before further timing runs. These startup results are not a mature pressure-convergence result.

On 2026-12-07 the jets behind the close-up separators were traced to bypass flow through immersed-boundary cut cells, not to projection leakage through solid cells. Measured on the mature fields: G1 `2887304` passes 41.5% of the flow through wall-edge cut cells whose 0.02 walls are under-represented (minimum VF 0.26). G2 `3027107` passes 10.1% through one-cell slots where the VF>0.5 rule removed porous resistance. The bypass explains much of the grid dependence of the sample drop (179.6 on G1 versus 243.6 on G2). The porous mask now applies in cut cells, normalised by fluid fraction. Matched G2 and G1 reruns are prepared; the under-resolved G1 walls remain open.

Also on 2026-12-07, review findings were fixed in the driver. HYPRE builds now make separator cells fully solid (staircase) and remove the pressure right-hand-side mean before each solve. The mesh skin can be given a fixed physical thickness, so the modelled geometry no longer changes with the grid. New audits record modelled separator heights and effective porous area, and the GCI calculator refuses grids with different separator geometry. The eight-stick G1 audit shows its 0.02 dividers and 0.01 closures were modelled 0.025 thick, confirming that the rejected eight-stick GCI compared different geometries. The HYPRE-only changes still need a runtime smoke test on Sol.

G1 HYPRE smoke `3348774` (t*=0.25) was the first strict close-up run to pass every gate, with no pressure-residual misses. Staircase walls removed all flow through the separators (4.6% before) and the sample drop rose from 181.0 to 227.6, closer to G2's 243.6. One-cell rows beside each wall still carry 31% of the flow. Solid cells roughly doubled the mean pressure iterations (32.8 to 68.5). The effect of the RHS-mean fix on residual misses still needs a G2 run, because G1 had none before.

A junction fix (full porous resistance in cells where a stick tip meets a wall) was implemented and tested locally on 2026-12-07, then rejected. Smeared porosity already sums the stick chord in series along each cell row, and with the true wall fraction the G1-G3 tip rows come out at about 0.75 of the exact point-contact conductance; the fix lowered this to 0.62-0.74 and also over-resisted 672 interior eight-stick cells. High flow at the tips is largely physical for an idealised ellipse touching a wall at a point (the chord goes to zero). The remaining numerical error is the fluid fraction in wall cut cells: on G1 the sharp reconstruction gives VF 0.94-0.95 where about 28% of the cell is wall (true VF about 0.72), which raises the junction-row conductance by roughly 1.4-1.9x. Candidate next fix: exact rectangle-overlap fluid fraction in separator cut cells. Rejected patch kept outside the repo.

The matched G1 rerun with fix 1 only (`3348298`, t*=4) confirmed that the porous-mask change cannot repair under-resolved walls. Its t*=3-4 sample drop was 181.6 against 179.7, and the wall-edge rows still carried 41% of the flow, because on G1 the bypass runs through cells the walls should block and through wall-edge cells whose fluid fraction is overestimated. The drop was already flat by t*=1, which supports the shorter GCI horizon.

The fluid fraction in separator cut cells is now computed exactly from the rectangle overlap. NGA2's sharp reconstruction had misjudged thin separators on coarse grids by up to 0.80 in VF (G1: 0.94 in a junction cell that is 27% wall, 0.26-0.34 inside 0.02 walls). Local initialization checks match the analytic overlap to single precision and leave all other cells unchanged. A Sol smoke test is pending.

The close-up G1/G2/G3 GCI set was prepared with identical modelled geometry on all grids and a t*=1 horizon. The horizon was shortened from t*=4 because G3 would exceed Sol's 7-day job limit and the driver cannot restart; G2 evidence shows the sample drop steady to 0.02% by t*=0.25. Submission waits on the pending pressure-fix and exact-fraction tests.

Both review-fix tests passed every strict gate. On G2, solid walls plus RHS-mean removal eliminated the pressure-residual misses (0 against 929 for the fix-1-only run) and cut the mean pressure iterations from 94 to 59, while the walls stopped carrying flow. On G1 the exact separator fluid fraction cut junction-row flow from 31% to 19%. The sample drop rose with each correction (G2: 243.6, 250.0, then 284.6 at t*=0.25), showing how much the earlier leakage had lowered the reported resistance. The close-up G1/G2/G3 GCI set was then submitted (`3351850`-`3351855`).

The close-up GCI G1 field (t*=1, all wall fixes) still shows jets of u≈2.2 behind each separator. A row-by-row check showed that the sheet velocity follows a 1D Darcy estimate within 5-10% away from the tips. The jets therefore follow from the model inputs: nearly impermeable sticks, point contact between each elliptical stick and its seal, and no inertial resistance. Two G1 sensitivity runs test the last two choices: an Ergun-based Forchheimer coefficient with refit permeability, and a 0.5 mm seal overlap (a new optional geometry input). The Ergun case raised the net drop by 9.7% with almost no change to the tip flow; the 0.5 mm seal closed the tip rows and raised it by 25.4%, while jets of about 1.8 remained behind the walls. The jets therefore come mainly from the elliptical cross-section, and the pressure drop is more sensitive to the seal geometry than to the inertial term.

A separator-channel Poiseuille benchmark (2026-12-07) verified the interior walls against the exact laminar solution. With walls on cell faces the pressure gradient and profile converge at second order to within 0.09% on the finest grid, and each channel carries exactly one third of the flow. The benchmark exposed a driver bug: wall-masked faces kept a nonzero starting velocity, letting flow tunnel through the long benchmark walls; it was fixed, and the production G1 run was shown to be unaffected. With the production wall placement the channel resistance errs by up to about 10% on G1/G2, because the staircase and cut-cell treatment shift the effective wall by a fraction of a cell. Switching the pressure solver to Galerkin PFMG removed the residual misses and made runs about 2.5 times faster with identical results.

On 2026-12-08 the close-up was rerun with the measured fully packed (5 g) stick geometry: 3.81 mm thick at the centre, about 3.175 mm near the seals, 10.5 mm tall with 2 mm seals, on a 540x75x75 grid with every wall face on a cell face. The permeability came from a 1D fit of the new pressure series. With a thin seal, both a flat-ended taper and a superellipse that pinches to the seal give 34.7-34.9 Pa at 0.2 m/s, within 6% of the measured 32.8 Pa, and doubling the cross-stream resolution changes the drop by 1.3%. A full-depth seal raises it to 40.1 Pa, so the seal geometry is the largest remaining uncertainty. Final calibration depends on whether the packet's mesh (a two-layer MT40 mesh would be about 10 Pa) is modelled separately. Matched field reruns (the first set wrote no mature field because of an output-period setting) show that with the measured sticks a thin seal still produces separator jets of about twice the inlet speed, because open pockets beside the seal bypass the porous medium, while a seal flush with the stick faces gives uniform flow and ordinary wakes. The real seal depth therefore decides whether the device concentrates flow at the separators.

Following the 2026-12-08 advisor meeting, the next study stacks three stick sheets in series and compares an aligned stack with a staggered one, in which the middle sheet is shifted half a stick pitch so that its seals sit behind the neighbouring sheets' sticks. A new geometry option shifts every even-numbered sheet; with slip side boundaries a half stick sits on each boundary as a mirror image. A short smoke run confirmed the layout and exact stick areas, and the existing single-sheet input reproduced an earlier run exactly. The sheet spacing (provisionally 10 mm centre to centre) and the sheet geometry are still to be decided.

The high-resolution close-up (768x192x48: four times G1 in the streamwise and cross-stream directions, G1's spanwise resolution) passed every check at t* = 1. Its net pressure drop of 12.20 Pa (t* = 0.75-1 average) is 4.7% below G1 and 10.3% below G2. The sticks, separators and slip spanwise walls are all invariant in the spanwise direction, so the flow is spanwise-uniform (largest spanwise velocity about 1e-4 of the inlet speed) and spanwise resolution should not matter; the separator 'depth' is their streamwise thickness. The difference from G2 therefore reflects streamwise and cross-stream resolution. A 768x192x96 check was attempted but its pressure solve broke down from the first step on that grid (the cause lies in the solver on that grid, not in later code changes) and it was abandoned.

The three-sheet stacks (2026-12-09; 10 mm centre-to-centre spacing, original ellipse sheets, 768x192x48, t* = 1) passed every end-of-run check. Their net pressure drops over t* = 0.75-1 are 36.45 Pa aligned and 36.57 Pa staggered, against 36.59 Pa for three independent single sheets. At this spacing the sheets barely interact: the second and third aligned sheets, which sit in the first sheet's wake, each carry 0.3-0.5% less drop, and staggering removes that shortfall, raising the stack drop by 0.34%. The single-sheet check script reads only the first sheet's drop, so stack values come from the per-sheet sum, which matches the directly sampled stack drop to machine precision.

These stacked the sheets across the flow, which turned out not to be the design: the real sheets lie flat, parallel to the flow, stacked on top of one another with air passing in the gaps between them. A flat-stack geometry was added (three sheets 10 mm apart, three sticks per sheet along the flow, staggered case with the middle sheet shifted half a pitch downstream). Its smoke test reproduced the intended sticks and seals to within 0.0004% in area and left every existing geometry bit-for-bit unchanged. The flat-stack production pairs (768x160x48, t* = 1) gave a net drop of 0.294 Pa aligned and 0.205 Pa staggered, about 1/125 of the transverse stack, because nearly all the air passes through the open gaps between the sheets: the sticks carry under 1.1% of the flow and the gap jets reach about four times the inlet speed. Staggering bends the gap jets around the shifted middle sheet and lowers the drop by 30%. With so little flow through the sticks, the real sheet spacing and seal geometry, still provisional, control the result.

The four-sheet periodic stacks (2026-12-15; sheets 10 mm apart and 0.74 mm seals, both provisional; 3.81 mm thick sticks; t* = 1) gave net drops over t* = 0.75-1 of 0.0225 Pa with sticks along the flow and 0.0171 Pa with aligned sticks across it. The staggered value was still rising at t* = 1, so that pair was continued from its checkpoints to t* = 1.5. It did not level off: it swung between 0.0067 and 0.0088 Pa (mean 0.0071 Pa over t* = 1.25-1.5), less than or about half the aligned value. Velocities around the sheets did not change over the extension (at most 0.0003 m/s rms up to 16 mm behind them); only the wake further downstream did, and the downstream pressure sample lies in that wake, the probable cause of the swing. These used the earlier permeability, which under-predicts the measured single-sheet drop by 23% for this stick shape. One control run hit its 20 h limit on an overloaded node; an identical replacement completed.

Further analysis of these fields (2026-12-16; inlet 0.20 m/s, same provisional seals and permeability) shows how little air enters the beads. The mean speed inside the sticks is 0.19 mm/s in the aligned stack and 0.17 and 0.15 mm/s in the unshifted and shifted staggered sheets, about 15% lower overall; the local maximum is 1.9 mm/s. At most 0.064% of the air passes through the beads when aligned, 0.040% when staggered and 0.017% with sticks along the flow. Staggering instead deflects the air in the gaps: the rms vertical speed around the sheets rises about threefold, from 0.0066 to 0.0216 m/s. The lower pressure drop of the staggered stack therefore does not come with more flow through the sorbent.

The presentation's grid-convergence figure uses the earlier eight-stick sequence (10.76, 13.81 and 13.50 Pa), which is not monotonic, so a formal GCI is still not available. Its fine-mesh estimate (13.40 Pa) and 0.9% error bar assume second-order accuracy that the runs do not confirm; the supported result is a 2.3% change over the last refinement.

On 2026-12-08 the driver gained checkpoint/restart, so that runs longer than one Slurm job (or easier to schedule as short jobs) can be split into a chain of pieces. NGA2's own checkpoint format stores only interior cells, and restarting from it disturbed the solution for one step through the ghost cells at the slip walls, inflow and outflow (the largest spanwise velocity jumped 2.3-fold). Each rank therefore saves its full block including ghost cells. A test on the G1 close-up then reproduced an uninterrupted run byte for byte, both when stopped at a set time and when stopped by a wallclock limit, and a two-piece chained run finished with one continuous monitor history. A queue-wait probe the same evening, on a quiet cluster, found that a single 36 h job started after 5 min, while chains of twelve 3 h pieces waited 2.26 h (public) and 0.87 h (htc) in total; splitting saved no queue time then, and a probe at a busy time is still needed.

On 2026-12-21 the experimental team's seal measurement (about 0.076 mm, ten times thinner than modelled) was carried into the single-sheet calibration by letting each stick thin onto a 0.076 mm edge; the solid seal walls stayed 0.74 mm because a thinner wall falls between cell centres on this grid and would vanish, a representation question left to the advisor. The runs (2026-12-22, all numerical gates passed) gave 18.2 Pa at 0.2 m/s against the measured 32.8 Pa, 28% below the thicker-edged sticks although the bead area fell only 8%: air passes preferentially through the thin edges beside the seals. Refining the grid along the stick height lowered the drop a further 4.7%, so these edges are only marginally resolved. A linear rescale suggests a bead permeability of about 2.1e-10 m², to be confirmed by a verification run because the drop need not scale linearly with permeability when flow concentrates at the edges.

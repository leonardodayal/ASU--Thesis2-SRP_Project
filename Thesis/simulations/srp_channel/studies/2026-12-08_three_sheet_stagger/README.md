# Three-Sheet Aligned and Staggered Study

Advisor direction of 2026-12-08 (`SupportingDocuments/Dec08Meeting.md`): stack three stick sheets in series along the flow. Compare an aligned stack with a staggered one, in which the middle sheet is shifted half a stick pitch, to see whether flow leaving one sheet passes through the next.

## Geometry option

`Porous geometry : stacked_aligned_rods_z` with `Sheet count`, `Sheet spacing` and `Stack center x`, plus `Staggered sheets : T` (default `F`). Every even-numbered sheet is shifted by half the rod pitch in `y`. For the close-up (pitch 12.5 mm, cross-section 37.5 mm) the middle sheet then has sticks at y = ±6.25 mm, a half stick centred on each slip boundary (±18.75 mm), and seals at -12.5, 0 and +12.5 mm, directly behind the outer sheets' sticks. The run stops unless `Ly` equals `Rod count` pitches, the lateral boundary is slip, and there are at least two sheets; under these conditions the half sticks are exact mirror halves. The rod-area audit checks each half against half the nominal area.

## Smoke `3421329` — 2026-12-08 (passed)

Built from `2216db7` in a separate Sol scratch clone. All three inputs ran 100 steps (t* = 0.01, G1 resolution in `x`-`y`) with exit code 0.

- `input.smoke.staggered`: sheet 2 has two full sticks and two half sticks (area error -0.0102%, the same as an unshifted G1 stick) and three full seals at -12.5, 0, +12.5 mm. Total porous area equals that of the aligned stack. Mass error 3e-13; pressure residual 7.7e-11.
- `input.smoke.aligned`: three identical sheets at x = 190, 200, 210 mm.
- `input.smoke.regress_g1` (the GCI G1 input): separator and porous-area audits are byte-identical to `3373198`, and the step-100 monitor line matches exactly. The rod audit's percent column differs only in the 14th digit. Existing inputs are unaffected.

Layout plot: `render_sheet_layout.py` (mm and m/s), output in ignored `paraview_data/smoke_layout.png`.

## Production — 2026-12-08 (finished 2026-12-09)

Spacing 10 mm centre to centre and the original ellipse sheets with full walls, both chosen by the user (the real spacing is still to be confirmed). `input.prod.{aligned,staggered}.{active,control}`: 768 x 192 x 48 on 128 ranks (as the single-sheet high-res pair `3420830`/`3420831`), t* = 1, checkpoints every t* = 0.25, Ensight at t* = 0 and 1 for the active runs. Each layout has its own control, because the staggered seals sit elsewhere. `submit_production.sh` runs the close-up member script, which checks steps, residuals, divergence and mass balance at the end.

| Layout | Active | Control | Net drop |
|---|---|---|---|
| aligned | `3433500` | `3433501` | 756.85 (36.45 Pa) |
| staggered | `3433502` | `3433503` | 759.41 (36.57 Pa) |

All four runs finished in about 2:55 with exit 0 and passed the member script's end-of-run gates (all 10,000 steps, every pressure residual below 1e-10, divergence below 1e-7, mass error below 1e-10, Ensight written). Net drop = whole-stack drop (`sheet_pressure` column 12, sum of the three sheet drops; it equals the stack-sample column 13, closure < 4e-16), active minus control, averaged over t* = 0.75-1 (2501 samples, range/mean 0 at monitor precision). `check_ellipse_horizon.py` reads column 5, which is sheet 1 only; it gives 252.96 (aligned) and 252.84 (staggered) and passes every gate, but it is not the stack value.

Per-sheet net drops (sheet 1, 2, 3): aligned 252.96, 252.13, 251.76 (12.18, 12.14, 12.12 Pa); staggered 252.84, 253.40, 253.17 (12.18, 12.20, 12.19 Pa).

- The stacks behave like three independent sheets: three times the single sheet (`3420830`/`3420831`, 253.228, 12.20 Pa) is 759.68 (36.59 Pa). Aligned is 0.37% below, staggered 0.04% below.
- Staggering raises the stack drop by 0.34% (0.12 Pa). In the aligned stack the second and third sheets sit in the wake of the first and lose slightly (0.3-0.5%); in the staggered stack they do not.
- The `sheet_flow_split` bands are the three walled compartments, so their split is exactly one third behind every sheet in all runs; that monitor cannot show flow shifting between sticks and gaps. That question needs the fields (next step: velocity slices through the stack).
- Picture: `render_stack_closeup.py` → `figures/stack_closeup_streamlines.png` (u_x at z = 0, t* = 1, equal-flow streamlines): aligned streamlines run straight through; staggered ones weave around the shifted middle sheet.

Fields and monitors: ignored `paraview_data/{aligned,staggered}_{active,control}_*` (active 456-461 MB each, controls 26 MB; restarts left on Sol scratch), archived on the SSD at `/Volumes/AppleONLY/ThesisData/ASU--Thesis2-SRP_Project/2026-12-08_three_sheet_stagger/production/` (one folder per run with its own `SHA256SUMS.txt`; layout since 2026-12-14, first verified 2026-12-09).

## Flat stack — 2026-12-09 (the actual design)

The user clarified that the real sheets lie flat, parallel to the flow, stacked on top of one another, with air passing in the gaps between them; the transverse stacks above are not the design. Sketch approved by the user: `render_flat_stack_layout.py` (`figures/flat_stack_layout_proposed.png`).

New option `Porous geometry : flat_stacked_rods_z` (`src/geometry.f90`, `src/simulation.f90`): `Sheet count` sheets centred on y = 0, `Sheet spacing` apart in y; each has `Rod count` sticks along x around `Stack center x` (`Rod diameter` along x, `Rod thickness` along y, ellipse or rectangle only) joined by seals `Separator wall thickness` long in x and `Separator wall depth` thick in y; no end closures. `Staggered sheets : T` shifts even sheets half a pitch downstream. There are no per-sheet pressure planes; the drop is the upstream/downstream sample (`flow_balance` column 11). Other geometries are unchanged.

Smoke `3465207` (scratch clone of `94a302f` plus these changes, 2026-12-09) passed: both flat inputs ran 20 steps on the production grid (768x160x48, `Ly` 30 mm) with residuals below 1e-10; all nine sticks within 0.0004% of nominal area, six 2 mm x 2 mm seals at y = -10, 0, +10 mm. The transverse `staggered`, `aligned` and `regress_g1` smoke inputs reproduced `3421329` byte for byte (all monitors and audits). Solver geometry: `render_sheet_layout.py` output `figures/flat_smoke_layout_3465207.png`, approved by the user.

Production: `input.flat.{aligned,staggered}.{active,control}` via `submit_flat.sh` (128 ranks, t* = 1, about 3 h each). Net drop = active minus control `flow_balance` sample drop over t* = 0.75-1.


### Flat stack results (2026-12-09)

Jobs `3466683`-`3466686` all COMPLETED at t* = 1 (2:07-2:16 h each, 128 ranks) with no pressure-residual misses. Net drop = active minus control `flow_balance` column 11, mean over t* = 0.75-1, 1 p* = 0.04816 Pa:

| Layout | Active (Pa) | Control (Pa) | Net (Pa) | Net, t* 0.5-0.75 / 0.75-0.875 / 0.875-1 (Pa) |
|---|---|---|---|---|
| Aligned (`3466683`/`3466684`) | 0.545 | 0.251 | **0.294** | 0.290 / 0.294 / 0.294 |
| Staggered (`3466685`/`3466686`) | 0.448 | 0.243 | **0.205** | 0.202 / 0.204 / 0.205 |

- Both are level by t* = 1: the last two eighths differ by 0.07% (aligned) and 0.5% (staggered, still creeping up slightly).
- The flat stack drops about 1/125 of the transverse stack (36.5 Pa): almost all the air goes through the open gaps between the sheets (4 mm between sheets, 2 mm to each wall), not through the sticks. At the stick centres the sticks carry 0.8-1.1% of the flow (aligned) and 0.05-0.5% (staggered); peak speed in the gaps is 0.75-0.84 m/s, about four times the 0.20 m/s inlet.
- Staggering lowers the net drop by 30% (0.205 against 0.294 Pa). In the aligned stack each gap carries a straight jet past all three sticks; with the middle sheet shifted, the gap jets bend around it and spread towards the walls behind the stack (`figures/flat_stack_streamlines.png`, `render_stack_closeup.py ... --flat`).
- Archive: `/Volumes/AppleONLY/ThesisData/ASU--Thesis2-SRP_Project/2026-12-08_three_sheet_stagger/production/flat_*` (fields at t* = 0 and 1 for the active runs, monitors and inputs for the controls), each run passing its own `SHA256SUMS.txt`; smoke runs are under `smoke_and_timing/`. Local copies: ignored `paraview_data/flat_*`.

### Tiled view and symmetry check (2026-12-14)

`render_stack_closeup.py ... --flat --tile` repeats the domain 30 mm up and down (`figures/flat_stack_streamlines_tiled.png`). The y boundaries are slip (mirror planes) and both fields are mirror-symmetric about y = 0 to monitor precision, so a shifted copy equals the mirrored continuation. Inside the stack (x <= 215 mm) the three sheets carry the same flow to within 0.035 m/s; downstream, the wakes behind the outer sheets are lopsided (up to 0.15 m/s about their own centrelines) while the middle wake is pinned symmetric, so the wakes differ by up to 0.24 m/s. In the staggered case the three sheets between mirror walls repeat as unshifted-shifted-unshifted-unshifted-shifted-unshifted: two unshifted sheets meet across each wall. A true alternating stagger needs an even number of sheets per period (for example half sheets centred on the slip walls). See `SupportingDocuments/Dec14Meeting.md`.

## Streamwise sticks — 2026-12-14 (advisor direction, `SupportingDocuments/Dec14Meeting.md`)

New option `Porous geometry : flat_stacked_rods_x` (`src/simulation.f90`, `src/geometry.f90`; other geometries unchanged). Flat sheets stacked in y as before, but each stick runs along x for `Rod length` around `Stack center x`, with `Rod thickness` in y and `Rod diameter` in z (`ellipse`, `pinched` or `rectangle` cross-section). Over `Rod taper length` at each end the thickness falls linearly to zero, so the stick flattens into its sheet (user choice: taper to a flat sheet; the tray mount is not modelled). `Sheet plate thickness` adds a solid sheet (at least one cell) over the stick length wherever the stick is thinner than the plate: the seals between sticks and the flattened ends. Sticks are spaced `Rod center span` apart in z; staggering is not supported. The geometry audit reports stick volumes (nominal = section area × (length − taper)).

Inputs `input.xsticks.aligned.{active,control}`: three sheets 10 mm apart (provisional), one stick per 12.5 mm z period between slip z walls (the 2 mm seal is split across them), measured 5 g pinched section (3.81 mm × 10.5 mm, exponent 4.944), 100 mm long with 10 mm tapers (provisional), 0.2 mm sheet, 5 g alpha* 3.849e-8, dt 5e-5, 400x159x64 (dy = 0.189 mm puts every sheet on a cell centre), t* = 1. Smoke: `input.smoke.xsticks` (20 steps) with `smoke.sbatch`; production with `submit_xsticks.sh`.

Local check (FFT build, coarse wall-mode grid, init only): stick volumes within 0.22% of nominal; x-y and z-y slices show the tapered sticks, pinched section and mesh skin. The local FFT build crashes at step 1 for the existing flat-stack smoke input as well, so the run test is the Sol HYPRE smoke.

Sol smoke `4097280` (2026-12-14, 64 ranks at 4x4x4): 20 steps, stick volumes +0.040% from nominal, divergence 3.2e-11, sheets present at y = -10, 0, +10 mm over x = 150-250 mm, about 1.25 s per step. Production runs on one node (64 ranks, 10 h): active `4098799`, control `4098800`.

## Four-sheet periodic stacks (2026-12-14)

The slip runs above were cancelled. Inputs `input.flat4.{aligned,staggered}.{active,control}` (sticks across the flow, 768x256x32) and `input.xsticks4.{active,control}` (sticks along the flow, 400x256x64) use `Lateral boundary : periodic`, four sheets 10 mm apart (provisional) in a 40 mm y period, and the arcs-between-walls stick shape (`Rod cross section : tapered`, 3.81 mm centre, 0.74 mm edge = seal thickness, provisional; 29.3 mm2). ny must be a power of two for HYPRE PFMG (ny=159 stalled; 128 and 256 converge). Smoke `4112028` (64 ranks): area/volume within 0.005%, divergence about 2e-11, 2.3-2.7 s/step. Production via `submit_four.sh` (64 ranks, 20 h): xsticks4 `4114098`/`4114102`, flat4 aligned `4114100`/`4114103`, flat4 staggered `4114101`/`4114104` (active/control). Per-stick close-ups: `render_stick_closeups.py <ensight dir> <png> [vmax]`.

### Four-sheet results (2026-12-15)

Net drop = active minus control `flow_balance` column 11, mean over t* = 0.75-1, 1 p* = 0.04816 Pa, alpha* 3.849e-8:

| Case | Jobs (active/control) | Active (Pa) | Control (Pa) | Net (Pa) | Net, t* 0.75-0.875 / 0.875-1 (Pa) |
|---|---|---|---|---|---|
| Along flow (xsticks4) | `4114098`/`4136002` | 0.2023 | 0.1798 | 0.0225 | 0.0225 / 0.0224 |
| Across flow, aligned | `4114100`/`4114103` | 0.1335 | 0.1163 | 0.0171 | 0.0171 / 0.0172 |
| Across flow, staggered | `4114101`/`4114104` | 0.1201 | 0.1122 | 0.0079 (not settled) | 0.0072 / 0.0087 |

All six completed t* = 1. The first along-flow control, `4114102`, timed out at t* = 0.786 and is not used. Local copies: ignored `paraview_data/{xsticks4,flat4}_*`, SHA-256 verified; not yet on the SSD.

Staggered extension to t* = 1.5: `extend_staggered.sbatch`, active `4204344`, control `4204345` (completed 2026-12-15): net drop swings between 0.0067 and 0.0088 Pa, mean 0.0071 over t* = 1.25-1.5; flow around the sheets is unchanged from t* = 1, only the wake beyond x = 240 mm varies. Advisor request 2026-12-16: `figures/pres_{staggered,aligned}_closeups_zoom.png` show the flow inside the sticks on a 0-0.5 mm/s scale (averages 0.08-0.27 mm/s per stick, local maximum 1.9 mm/s at the first shifted stick's front tip); they replace the full-scale close-ups in the presentation. `render_presentation_extras.py` makes the images for Justin's slide comments of 2026-12-16: grid graph, 3D and end-on layouts (`pres_3d_*`, `pres_end_view_*`), table of in-stick speeds (sheet average 0.19 aligned, 0.17/0.15 mm/s staggered unshifted/shifted). At most 0.064% (aligned) and 0.040% (staggered) of the air passes through the beads. Figures at t* = 1: `figures/{xsticks4_stack,flat4_aligned_stick_closeups,flat4_stack_streamlines_tiled}.png`.

Presentation versions (2026-12-15): `render_presentation.py` → `figures/pres_*.png` (0-0.54 m/s; stacks blue-to-red, close-ups viridis with white flow lines; staggered close-up panels offset half a stick). The staggered panels use the extended run at t* = 1.5.
`pres_vertical_velocity.png` (same script) shows u_y in both stacks; `render_presentation_charts.py` makes `pres_thickness_vs_pressure.png` and `pres_bead_mass.png` from the measured values.

`pres_grid_convergence.png` plots the 2026-11-11 eight-stick sequence (10.76, 13.81, 13.50 Pa at 2.08, 1.04, 0.52 mm). That sequence is not monotonic and standard GCI was rejected. The 13.40 Pa fine-mesh estimate and the 0.9% error bar assume second-order accuracy, which the runs do not confirm; the figure does not say so, so state it wherever the figure is used. The supported statement is that the last refinement changed the drop by 2.3%.

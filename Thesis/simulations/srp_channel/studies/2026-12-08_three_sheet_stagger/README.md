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

Fields and monitors: ignored `paraview_data/{aligned,staggered}_{active,control}_*` (active 456-461 MB each, controls 26 MB; restarts left on Sol scratch), archived on the SSD at `/Volumes/AppleONLY/ThesisData/ASU--Thesis2-SRP_Project/three_sheet_stagger/{datasets,monitors}` (74 files, 913 MB, `SHA256SUMS.txt` verified 2026-12-09).

## Flat stack — 2026-12-09 (the actual design)

The user clarified that the real sheets lie flat, parallel to the flow, stacked on top of one another, with air passing in the gaps between them; the transverse stacks above are not the design. Sketch approved by the user: `render_flat_stack_layout.py` (`figures/flat_stack_layout_proposed.png`).

New option `Porous geometry : flat_stacked_rods_z` (`src/geometry.f90`, `src/simulation.f90`): `Sheet count` sheets centred on y = 0, `Sheet spacing` apart in y; each has `Rod count` sticks along x around `Stack center x` (`Rod diameter` along x, `Rod thickness` along y, ellipse or rectangle only) joined by seals `Separator wall thickness` long in x and `Separator wall depth` thick in y; no end closures. `Staggered sheets : T` shifts even sheets half a pitch downstream. There are no per-sheet pressure planes; the drop is the upstream/downstream sample (`flow_balance` column 11). Other geometries are unchanged.

Smoke `3465207` (scratch clone of `94a302f` plus these changes, 2026-12-09) passed: both flat inputs ran 20 steps on the production grid (768x160x48, `Ly` 30 mm) with residuals below 1e-10; all nine sticks within 0.0004% of nominal area, six 2 mm x 2 mm seals at y = -10, 0, +10 mm. The transverse `staggered`, `aligned` and `regress_g1` smoke inputs reproduced `3421329` byte for byte (all monitors and audits). Solver geometry: `render_sheet_layout.py` output `figures/flat_smoke_layout_3465207.png`, approved by the user.

Production: `input.flat.{aligned,staggered}.{active,control}` via `submit_flat.sh` (128 ranks, t* = 1, about 3 h each). Net drop = active minus control `flow_balance` sample drop over t* = 0.75-1.


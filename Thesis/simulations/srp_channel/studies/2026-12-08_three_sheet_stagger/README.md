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

## Production — 2026-12-08 (submitted)

Spacing 10 mm centre to centre and the original ellipse sheets with full walls, both chosen by the user (the real spacing is still to be confirmed). `input.prod.{aligned,staggered}.{active,control}`: 768 x 192 x 48 on 128 ranks (as the single-sheet high-res pair `3420830`/`3420831`), t* = 1, checkpoints every t* = 0.25, Ensight at t* = 0 and 1 for the active runs. Each layout has its own control, because the staggered seals sit elsewhere. `submit_production.sh` runs the close-up member script, which checks steps, residuals, divergence and mass balance at the end.

| Layout | Active | Control | Net drop |
|---|---|---|---|
| aligned | `3433500` | `3433501` | pending |
| staggered | `3433502` | `3433503` | pending |

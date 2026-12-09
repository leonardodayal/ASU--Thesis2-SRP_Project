# November 30 Advisor Meeting Direction

**Direction reported:** 2026-11-30, from Leonardo's advisor meeting

## Motivation

- The advisor reviewed the existing five `x`-normal velocity slices after the emailed images arrived without usable attachments.
- The large velocity peak at `x = 2.03` was not physically convincing from the current views. The immediate question is whether Cartesian stairstepping or insufficient local resolution is driving the peak at the downstream stick edge.

## Agreed near-term study

- Replace the full eight-stick production domain with a close-up of three central sticks so the local mesh can be refined at lower total cost.
- Use a streamwise domain from `x = 1` to `x = 3`.
- Replace the cropped-domain wall treatment with slip boundaries. The exact affected directions still require confirmation because the current FFT pressure solver uses periodic transverse directions and immersed no-slip walls.
- Make the separator walls thinner than the current representation; the close-up input should not reuse the provisional `0.060` streamwise separator depth that matches the full stick thickness.
- Render the porous-medium field on the same slice planes as the velocity results.
- Provide an interior-only visualization mode that excludes the outer immersed walls, and exclude ghost/padding cells from all contour plots.
- Add coordinate rulers to the slices and visibly mark the in-plane origin. Because the cuts are normal to global `x`, the plotted in-plane coordinates are `y` and `z`; retain the fixed `x` location in each caption.
- Focus the velocity discussion primarily on the streamwise component `u_x`; velocity magnitude is secondary.
- Evaluate pressure-drop convergence and add a convergence table to the advisor slides.
- Report physical units where the reference quantities support a defensible conversion; retain explicit provisional labels where dimensions remain unverified.
- Cross-check the pressure table against the available experimental measurements without presenting calibration data as independent validation.
- Add the close-up figures and pressure comparison table to the slide deck after verified runs are available.

## Resolved implementation decisions

1. Recenter the equivalent mirrored subsets as three sticks at `y=-0.125,0,0.125`.
2. Apply slip on both artificial transverse boundary pairs (`y` and `z`); do not retain periodic wrapping in the close-up.
3. Use the constant-ratio sequence documented in the close-up study README, subject to timing evidence before production.
4. Use provisional separator width and depth `0.020` (2 mm under current scaling). These dimensions still require physical confirmation.

## Evidence boundary

The current G1-G3 pressure sequence is oscillatory and does not establish standard monotonic GCI. The close-up study is a new configuration, so its convergence and experimental comparison must be established from its own matched runs. No close-up numerical result existed when this direction was recorded.

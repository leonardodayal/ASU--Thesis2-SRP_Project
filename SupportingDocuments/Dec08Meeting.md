# December 8 Advisor Meeting Direction

**Direction reported:** 2026-12-08, from Leonardo's advisor meeting (after the measured-geometry close-up deck in `Thesis/simulations/srp_channel/studies/2026-11-30_three_stick_closeup/advisor_meeting_2026-12-08/`).

## Notes as given

> Higher resolution in the y-direction (4x in x and y).
>
> Start doing the actual design with three sheets stream in transverse direction (slip on all walls)
> - Do them aligned
> - Do them staggered to see if the flow goes through
>
> Absorption concentration next

## Interpretation (Leonardo, 2026-12-08)

1. **Resolution:** 4x the original close-up G1 in `x` and `y`, `z` unchanged: `768 x 192 x 48` over `x=1-3`, `Ly=Lz=0.375` (`dx=0.0026`, `dy=0.00195`, `dz=0.0078`). The sticks are `z`-directed and both `z` boundaries are slip, so the flow is nearly uniform in `z`.
2. **Three sheets:** three stick sheets stacked one after another along the flow, with a gap between them. The air must cross all three in series.
3. **Slip:** "slip on all walls" refers to the outer `y` and `z` boundaries, which are already slip in the close-up. The internal seals keep their current treatment.
4. **Aligned vs staggered:** aligned means all three sheets have sticks at the same `y`. In the staggered case the middle sheet is shifted by half the stick pitch (`0.0625`, 6.25 mm) so its sticks sit behind the seals of the first sheet. The question is whether flow leaving one sheet's jets passes through the next sheet's sticks or is redirected.
5. **Adsorption:** CO2 concentration/adsorption transport comes after the three-sheet hydrodynamics.

## Open inputs

- **Sheet spacing:** unknown; to be obtained (advisor or Ramesh). Until then it is provisional and labelled as such.
- **Sheet geometry:** undecided between the original ellipses with full-depth walls and the measured tapered sticks with a flush full-depth seal. The measured thin-seal case matched the experiment best (within 6%), but whether the real seal is thin or full depth is still the main open measurement.

## Implementation notes

- The solver already stacks several sheets in `x` (`Sheet count`, `Sheet spacing`, `Stack center x`). It has no per-sheet `y` offset, so the staggered case needs a code change for both the porous mask and the separators. With slip `y` boundaries, a half-pitch shift places half sticks on the boundaries.
- At `ny=192` the 2 mm seals (`0.020`) span 10.24 cells and do not land on cell faces, unlike the `ny=75` measured runs. The exact-overlap fluid fraction handles cut wall cells, but this differs from the face-aligned measured runs.

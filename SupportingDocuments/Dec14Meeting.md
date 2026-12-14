# December 14 Advisor Meeting Direction

**Direction reported:** 2026-12-14, from Leonardo's advisor meeting (after the 2026-12-10 progress deck with the flat three-sheet stack and the grid-convergence slide). Presentation on Thursday 2026-12-17.

## Notes as given

> make a copy of the domain and shift up and down by 30 and then plot that to help make it clearer what the flow for stacked sheets is.
>
> some weird asymmetry in the stacked sheet flows even though symmetry should occur due to periodic walls
>
> still do xdirection sticks (need to taper the edges of the sticks so its not a flat face)
>
> Look at percentage change of thickness from less packed to fully and see impact on pressure.
>
> Other thing that might be asked for the presentation on thursday: whats the total weight of the sticks simulated vs reality how do they compare? this is to check the realism.
>
> the fact that the fully packed simulation is more packed than the reality AND that there is no taper in the model might be enough to explain the pressure difference.

## Interpretation and status (2026-12-14)

1. **Tiled plot:** done. `render_stack_closeup.py --flat --tile` repeats the 30 mm flat-stack domain above and below (`studies/2026-12-08_three_sheet_stagger/figures/flat_stack_streamlines_tiled.png`). The slip walls are mirror planes and the fields are exactly mirror-symmetric about y = 0, so a 30 mm shifted copy equals the mirrored continuation.
2. **Asymmetry:** the outer `y` boundaries are slip (mirror) walls, not periodic. Measured on the t* = 1 fields:
   - Both flat-stack fields are mirror-symmetric about y = 0 to monitor precision (max |u_x(y) - u_x(-y)| < 1e-4 m/s).
   - Inside the stack (x <= 215 mm) the three sheets carry the same flow to within 0.035 m/s.
   - Downstream of the stack the wakes differ. The middle sheet's wake is held symmetric by the y = 0 symmetry. The outer sheets' wakes are lopsided about their own centrelines (up to 0.15 m/s at x = 260 mm), and the outer and middle wakes differ by up to 0.24 m/s. The wake between two gap jets (gap Reynolds number about 210) is free to break symmetry, and only the middle one is pinned. The net pressure drop is steady (last two eighths of the window agree to 0.07%).
   - The staggered case has a set-up problem as well. With three sheets between mirror walls, the stack repeats as unshifted-shifted-unshifted-unshifted-shifted-unshifted, so two unshifted sheets sit next to each other across each wall; the tiled plot shows it. A true alternating stagger needs an even number of sheets per period, for example half sheets centred on the slip walls with one shifted sheet between them.
3. **x-direction sticks:** sticks whose long axis runs along the flow, with tapered (not flat) leading and trailing ends. Needs a new geometry option; taper shape and length to be chosen.
4. **Thickness vs pressure (less packed vs fully packed):**

   | Packet | Fill | Max thickness | Measured slope | dp at 0.2 m/s |
   |---|---|---|---|---|
   | Normal pack (Nov 5) | 2.4 g (0.3 g per pocket) | 2.032 mm | 139.83 U Pa | 28.0 Pa |
   | Fully packed (Dec 1) | 5 g | 3.810 mm | 164.23 U Pa | 32.8 Pa |
   | Change | +108% | +87.5% | +17.4% | +17.4% |

   A bed with fixed permeability would give a drop proportional to thickness (+87.5%). The measured rise is +17.4%. A straight line through the two points gives 111.9 U Pa (22.4 Pa at 0.2 m/s) independent of thickness plus 13.7 U Pa per mm of thickness (10.5 Pa for the 3.81 mm packet). The thickness-independent part (mesh, fabric, frame) would then carry about two thirds of the fully packed drop. Two points only, and the Nov 5 series may use a different mesh (the 40 micrometre filter vs CMS25 mapping is unresolved), so this is provisional.
5. **Stick weight, simulated vs real:** eight sticks, 100 mm long, 10.5 mm high.

   | Model stick | Cross-section | Stick volume (8 sticks) | Mass at 0.60 g/cm3 | Density needed for 5 g |
   |---|---|---|---|---|
   | Original ellipse, 6.0 mm | 49.5 mm2 | 39.6 cm3 | 23.8 g | 0.13 g/cm3 |
   | Measured tapered, 3.81 to 3.175 mm | 37.8 mm2 | 30.2 cm3 | 18.1 g | 0.17 g/cm3 |
   | Measured pinched | 38.0 mm2 | 30.4 cm3 | 18.2 g | 0.17 g/cm3 |
   | Real packet | — | — | 5 g | — |

   Purolite lists A501P at a 590-610 g/L shipping weight (moist, 67-75% moisture, Cl form). At that density 5 g fills only about 8.3 cm3, a quarter of the measured stick envelope. If the 5 g is dried resin, its moist-equivalent mass is roughly 15-20 g, which would fill the envelope. So the realism check depends on whether the 5 g is dry or moist mass and on the bulk density of the beads as packed. The ellipse model holds 31% more volume than the measured sticks. The measured-geometry runs use a permeability fitted to the same 5 g data, so their 6% match already absorbs any packing difference.
6. **Advisor hypothesis** (overpacked model plus no taper explains the pressure difference): consistent with the volume comparison for the original ellipse runs. The measured-geometry runs already include a taper (tapered and pinched) and land within 6%.

## Open inputs (for Ramesh)

- Is the 5 g (and the 0.3 g per pocket) dry or as-received resin mass?
- Bulk density of the beads as packed (weigh a tapped graduated cylinder of the same beads in the same condition).
- Stick length inside the seals and whether all eight pockets are filled evenly.
- Which mesh each packet uses (40 micrometre filter or CMS25), so the thickness comparison compares like with like.
- Seal depth and profile (unchanged open question).

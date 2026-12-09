# Fully packed (5 g) packet: pressure drop and provisional fit

Received 2026-12-07 (the experimental team's email of 2026-12-03 forwarding Ramesh's data of 2026-12-01; FlexDAC slide deck of 2026-12-03). The series is `pressure_drop_fully_packed_2026-12-01_raw.csv`: 26 points over 0-0.25 m/s, 0-41.8 Pa. The workbook, slides, setup photos and email are kept locally in this folder and are not committed.

## Packet (slides, calipers)

| Field | Fully packed | Normal pack (Nov 5 series) |
|---|---|---|
| Sorbent fill | about 5 g total | about 0.3 g per stick, about 2.4 g total |
| Stick thickness | 3.175-3.810 mm (0.125-0.150 in) | 2.032 mm (0.080 in) maximum |
| Taper | "Tapers to all seals (ends and sides)" | "with taper to seals" |
| Sticks | 8, 1.25 cm wide (minus 2 mm seal), 10 cm long | same packet design |
| Max tested speed | 0.25 m/s | 0.2 m/s |

The slide sketch shows the stick cross-section as a chain of lens-shaped pockets that pinch to the seal lines. The calipers give 3.81 mm at maximum and about 3.175 mm "nearer to seals".

## Fits (wind speed U in m/s, dp in Pa)

- Zero-intercept Darcy, all 26 points: `dp = 164.232 U`, RMSE 0.602 Pa, R^2 0.99760.
- Darcy-Forchheimer, all points: `dp = 158.82 U + 28.32 U^2`, RMSE 0.567 Pa. The quadratic term is positive but only about 4% of the drop at 0.25 m/s.
- Affine check: intercept 0.06 Pa, slope 163.85, so the zero-intercept form is justified.
- Restricted to U <= 0.2 m/s (the Nov 5 range): `dp = 163.003 U`.

The fully packed packet is 17% more resistive than the Nov 5 packed series (`139.83 U`). At 0.2 m/s the drops are 32.8 Pa and 28.0 Pa.

## Effective permeability (1D slab, mu = 1.81e-5 Pa s)

`alpha = mu L / k` with `k = 164.232`:

| Assumed L | alpha (m^2) | CFD alpha* (L_ref = 0.1 m) |
|---|---|---|
| 3.810 mm (maximum) | 4.20e-10 | 4.20e-8 |
| 3.493 mm (mean of max and edge) | 3.85e-10 | 3.85e-8 |
| 3.175 mm (near seals) | 3.50e-10 | 3.50e-8 |

For comparison, the Nov 5 fit used `L = 10.5 mm` (the provisional stick height inherited from the circular-stick geometry). With the measured normal-pack thickness `L = 2.032 mm` it would be `alpha = 2.63e-10 m^2`, not `1.36e-9`. The `alpha* = 1.359e-7` used in every close-up CFD run so far is therefore 3-5 times too permeable for either packet.

## Caveats

- These are effective-assembly values: mesh, seal blockage (2 mm of every 12.5 mm) and frame are lumped in. A 1D slab estimate ignores the taper and the 16% seal blockage, so the CFD alpha should be calibrated by matching the CFD drop to the measured drop at the operating speed, not taken directly from this table.
- The same workbook has a two-layer MT40 filter series (10.4 Pa at 0.2 m/s, mesh only). If the fully packed packet uses that mesh, the mesh is about a third of the measured drop and must be represented separately (CFD mesh skin) rather than folded into alpha. Which mesh the 5 g packet uses is not stated.
- No uncertainty, air temperature or humidity, or pressure-tap positions are reported.

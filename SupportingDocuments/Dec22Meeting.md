# December 22 Advisor Meeting

**Direction reported:** 2026-12-22 advisor meeting (CFD advisor), notes given by Leonardo on 2026-12-25. Follows the questions in [`Dec17Meeting.md`](./Dec17Meeting.md).

## Notes as given

> Need to add CO2 mass fraction for gas and adsorbed
>
> Temperature
>
> mass fraction of water vapor or water vapor scalar (probably mass fraction)
>
> need a transfer model between them they are probably built on partial pressures and
>
> dont change anything with the set-up.
>
> no more than 100 pages (60-100)

## Clarifications from Leonardo (2026-12-25)

- **"Don't change anything with the set-up":** the advisor suggested that, since the seal is so small, the sticks can simply be fused together and the seal walls removed. Leonardo thinks he may have read the measured seal **thickness** (0.076 mm through the sheet) as the seal **width**. The seal is 2 mm wide in the sheet plane (confirmed 2026-11-06), so fusing the sticks would remove a 2 mm solid band between neighbouring sticks, not a 0.076 mm one. To be clarified with the advisor before the geometry changes.
- **First case for the new scalars:** the single-sheet three-stick close-up (540x75x75, about 2 h per run), not the four-sheet stack.

- **Decision (Leonardo, 2026-12-25):** keep the 0.74 mm seal walls and arcs sticks (`input.meas.arcs.*`, alpha* 2.978e-8 from the 2026-12-14 linear rescale, not verified) for now, as the set-up for developing and testing the CO2 model; the seal can be revisited later.

## Interpretation and status (2026-12-25)

1. **New transported fields:** CO2 mass fraction in the gas, adsorbed CO2 on the sorbent (a non-advected loading inside the sticks), water-vapour mass fraction, and temperature (energy equation).
2. **Gas-solid transfer model:** driven by partial pressures (CO2 and H2O partial pressure from mass fraction and absolute pressure). The literature review (`reports/Moisture swing sorbent kinetics models.md`) recommends a Kaneko-Lackner isotherm with affinity falling with sorbent water loading, a GAB water isotherm, and direction-dependent LDF rates; all parameters provisional (IRA900 analogue).
3. **Hydrodynamic set-up frozen:** no more geometry or grid campaigns. The seal question resolves either to the existing 0.74 mm walls or to fused sticks, pending the width/thickness clarification. The thin-edge recalibration (`4741966`-`4741968`, 18.2 Pa vs 32.8 Pa) and its verification run are on hold until then.
4. **Thesis length:** 60-100 pages.

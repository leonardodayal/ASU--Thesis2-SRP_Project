# December 17 FLEX-DAC Advisory Meeting

**Source:** Justin's summary email "Re: FLEX-DAC advisory meeting", 2026-12-18, after the advisory meeting on Thursday 2026-12-17 where the four-sheet results were presented. Recorded 2026-12-21.

## Schedule

- **Project end date: 2027-02-28.**
- Last advisor feedback round in early to mid February 2027; a final-report discussion in mid March 2027 (Justin to schedule both).

## Action items for Leo (as given)

1. Work with Avan to model how much airflow and moisture is needed to release CO2 during sorbent regeneration.
2. How does the product CO2 concentration change with void volume and pressure drop?
3. Research CO2 adsorption and desorption rates and models: Justin's ES&T paper, papers from Wade at NAU, and other literature.
4. Research thin packed-bed configurations (e.g. the Climeworks patent).
5. Research airflows near dry cooling towers (links in the email: Simbased "Dry Cooler CFD: Airflow and Heat Rejection"; ToneCooling TC-DC1000 data-centre dry cooler). The exhaust stream is fast, but putting DAC on top of the exhaust or redirecting the flow through the contactors may cost too much pressure drop. Consider using the ambient air the upward exhaust entrains (ambient, not dry and warm like the exhaust).

## Related items for Avan (shared work)

- Model the energetics of capture and regeneration against the CO2 concentration in the outlet stream, with Leo. A more compact sorbent spacing (higher pressure drop) during regeneration may give a higher product CO2 concentration, since the water content of the humid air stream is much higher than the CO2 content of ambient air. A switchable contactor configuration could be modelled.
- Moisture available from brine headspace vs needed for regeneration; waste heat needed for extra moisture; energy for spray/mist delivery with condensation recycle; cost of "free" waste heat.

## Implications for the CFD work

- About nine weeks remain. Close Phase 2 (hydrodynamics) with the measured seal thickness as a stated limitation rather than a grid-refinement campaign, then move to adsorption/regeneration modelling.
- "Compact spacing during regeneration" and "pressure drop vs void volume" connect directly to the existing sheet-spacing and stack results.

## Open question for the next CFD advisor meeting (Marcus)

The measured seal is about 0.076 mm thick (Samantha, 2026-12-15). The close-up calibration grid has 0.37 mm cells across the seal and the four-sheet grid 0.156 mm, so the seal is 0.2-0.5 cells thick. Resolving it with four cells would need about 8 times the cells of the four-sheet runs (ny=2048). How should it be represented: the thinnest solid wall the grid keeps (current choice, 0.74 mm on the close-up grid), a zero-thickness wall on cell faces, or folded into the stick resistance? Is a sensitivity bound acceptable instead of grid refinement?

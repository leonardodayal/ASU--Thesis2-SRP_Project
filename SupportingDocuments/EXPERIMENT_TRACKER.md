# Wind Tunnel Experiment Tracker

Last reviewed: 2026-12-21

## Quick reference (fully packed 5 g packet)

Each value with where it came from and what the CFD uses now. "Provisional" means a modelling assumption that is waiting on the experimental team.

| Quantity | Physical value | Source / status | CFD uses (2026-12-14) |
|---|---:|---|---:|
| Packet opening | 100 x 100 mm | Reported 2026-11-05 | 100 mm stick length |
| Sticks per sheet | 8 | Reported 2026-11-05 | 3 per sheet (across-flow close-up), periodic |
| Stick pitch | 12.5 mm | Reported 2026-11-05 | 12.5 mm |
| Seal width | 2 mm | Confirmed 2026-11-06 | 2 mm |
| Seal thickness (through sheet) | about 0.003 in = 0.076 mm | Samantha, relayed 2026-12-15; calipers, approximate ("so flat I do not have a great way to measure them") | 0.74 mm in all runs to date, about 10 times too thick; the measured value is half a cell (dy 0.156 mm) in the four-sheet runs. A thin-edge variant (sticks onto a 0.076 mm edge, `input.meas.thinedge.*`, 2026-12-21) is on hold: the CO2 model is developed on the 0.74 mm geometry (user decision 2026-12-25) |
| Seal airtight? | unknown | Asked 2026-11; not answered | solid wall, provisional |
| Stick max thickness | 3.81 mm (0.150 in) | Ramesh, calipers, 2026-12-07; repeated by Samantha, relayed 2026-12-15 | 3.81 mm |
| Thickness near seal | about 3.175 mm (0.125 in) "nearer to seals" | Ramesh 2026-12-07; repeated by Samantha, relayed 2026-12-15; distance from seal still not given | arcs close onto the seal; reads 3.175 mm about 2.9 mm from it |
| Stick cross-section area | not measured | derived | 29.3 mm² ("arcs between walls", decided 2026-12-14) |
| Sorbent mass | 4.925 g for the whole packet (empty with pockets made 0.9925 g, filled 5.9179 g) | Samantha, relayed 2026-12-15; weighed. Dry mass (user, 2026-12-15) | not used yet |
| Implied packed density | 4.925 g / (8 x 29.3 mm² x 100 mm) = 0.21 g/cm³ (0.23 g/cm³ if the arcs close onto a 0.076 mm seal) | derived 2026-12-15; dry mass. The 0.59-0.61 g/cm³ wet shipping density less 67-75% water is 0.15-0.20 g/cm³ dry if the beads do not shrink, so the modelled stick volume is about right | — |
| Bead density / packed density | unknown | Samantha, relayed 2026-12-15: not known; the manufacturer is believed to give only the wet density; may find Emady lab data | — |
| Mesh on packed packet | CMS25 | Samantha, relayed 2026-12-15 ("Filled packets are the CMS25 mesh") | — |
| Mesh thickness | about 0.002 in = 0.051 mm | Samantha, relayed 2026-12-15; calipers, hesitant; data sheet to follow | 0.78 mm porous layer, about 15 times too thick (its resistance is folded into the stick permeability) |
| Pressure drop | dp = 164.23 U Pa (R² 0.998), 0-0.25 m/s | `fully_packed_2026-12-01/` | — |
| Bead permeability alpha | 3.5-4.2e-10 m² (1D slab estimate) | derived 2026-12-07 | 3.85e-10 m² in the 2026-12-14 production runs; recalibrated for the arcs shape to 2.98e-10 m² (single-sheet CFD 25.4 Pa vs 32.8 Pa, linear rescale; job 4117762/4117763). With sticks thinning onto the measured 0.076 mm edge (2026-12-22, 4741966/4741967): 18.2 Pa, linear rescale about 2.1e-10 m², on hold (2026-12-25) |
| Sheet spacing in a stack | not specified | — | 10 mm, provisional |
| Yellow mount dimensions | unknown | Samantha, relayed 2026-12-15: the jig in the picture is an old set-up; measurement of the current one promised for the next day | — |

Questions sent 2026-12-14 (to Samantha and Ramesh): what the 5 g covers, bead density, seal thickness, which mesh and its thickness, yellow mount dimensions. Still unasked: how far from the seal the 3.175 mm reading was taken. Answered by Samantha (relayed 2026-12-15): packet mass, seal thickness, mesh and its thickness; bead density and mount dimensions still to come.

Question sent 2026-12-25 (to Justin, by Leonardo): which CO2 sorption model to use for A501. Proposed placeholder: the Lopez-Marques et al. (ES&T 2026) and Guzzo, Wade & Schulze (CEJ 2025) models cited in his ES&T 2026 paper; asked whether anything better covers temperature dependence for resin beads, and whether he prefers another model or data. Awaiting reply.

Questions added 2026-12-21, not yet sent (the user will first raise them at the next advisor meeting, which decides whether air conditions and CO2 tests enter the model):
- **Air conditions during the 2026-12-01 fully packed runs:** tunnel air temperature, relative humidity and barometric pressure. The 32.8 Pa calibration absorbs whatever viscosity applied that day (20 to 45 °C changes air viscosity by about 7%).
- **Bead ionic form of the 5 g packets:** the 2026-11-05 packets held unexchanged chloride-form A501P. Chloride-form quaternary-ammonium resin is reported to sorb no CO2 (`reports/Moisture swing sorbent kinetics models.md`), so any CO2 test needs beads exchanged to bicarbonate (or hydroxide) form. Irrelevant for pressure drop.

## Purpose

This document tracks the wind-tunnel configurations needed to calibrate and validate the SRP airflow model. It separates measurements that exist from tests that are planned, records the metadata required for each run, and prevents data from different meshes, frames, fill levels, or humidity states from being combined accidentally.

## Current experimental conclusion

The physical packet contains eight horizontally stacked pockets that bulge in both directions like rods. Adjacent pockets are separated by nominally solid `2 mm` thermo-sealed lines. Pocket thickness depends on sorbent fill and has not yet been reported. The existing `0.3 g`-per-pocket packet is underfilled and visibly uneven, so it may support a proof-of-concept comparison but is not the preferred clean calibration geometry.

The preferred calibration experiment is a paired empty/filled measurement in which all flow is blocked except through a defined bead-filled aperture. This should isolate bead resistance from the frame and packet shape. A fully packed eight-stick packet and an empty eight-stick packet are also planned for geometry validation. Moisture-dependent testing is relevant because the beads swell when wet, but the wind tunnel's controllable maximum humidity is not yet known.

## Reported packet geometry

| Field | Current value | Evidence status |
|---|---:|---|
| Fill opening | `10 cm x 10 cm` | Reported 2026-11-05 |
| Pocket count | 8 horizontal pockets | Reported 2026-11-05 |
| Nominal pocket width | `1.25 cm` minus seal width | Reported 2026-11-05 |
| Cross-sectional shape | Rod-like, bulging in both directions | Confirmed 2026-11-06 |
| Separator width | `2 mm` or approximately `0.079 in` | Confirmed 2026-11-06 |
| Separator construction | Solid thermo-sealed line | Reported 2026-11-06; airtightness still awaiting confirmation |
| Filled thickness for `0.3 g` (normal pack, Nov 5 series) | `2.032 mm` (`0.080 in`) maximum, tapering to the seals | FlexDAC slides 2026-12-03 |
| Fully packed total fill | `5 g` (about `0.625 g` per pocket if split evenly over 8) | Reported by Ramesh, relayed 2026-12-07 |
| Fully packed maximum stick thickness | `3.810 mm` (`0.150 in`), calipers | Reported by Ramesh, relayed 2026-12-07 |
| Fully packed thickness near seals | About `3.175 mm` (`0.125 in`); "tapers to all seals (ends and sides)"; the slide sketch shows lens-shaped pockets pinching to the seal lines | Reported by Ramesh; slides 2026-12-03; the exact profile at the seal is not reported |
| Sorbent per pocket in existing run | Approximately `0.3 g` | Reported 2026-11-05 |
| Nominal total sorbent | Approximately `2.4 g` | Derived from 8 pockets x `0.3 g` |
| Sorbent | Unexchanged Purolite A501P, chloride form | Reported 2026-11-05 |
| Moisture behavior | Beads swell when wet | Confirmed 2026-11-06; quantitative swelling unknown |

## Mesh and packet configurations

These configurations must remain separate until the spreadsheet and photographs map every run to its specimen.

| Internal configuration label | Mesh/specimen | Known information | Calibration status |
|---|---|---|---|
| `MT125_TWO_LAYER` | Two MT125 polyester layers | `125 micrometre`, `32.98%` open; 29 pressure-drop points from `0.1-2.9 m/s` | Assembly evidence only; lacks matched blank and metadata |
| `CMS25_STICK_03G` | Eight-stick CMS25 nylon packet | `25 micrometre`, `12.02%` open; approximately `0.3 g` per pocket; visibly underfilled/uneven | Proof-of-concept only until spreadsheet, blank pairing, and thickness arrive |
| `FILTER40_PACKED` | Packed-bead packet using a `40-micrometre` filter | Mentioned by Ramesh; likely distinct from CMS25 | Cannot use until run mapping and data arrive |
| `STICK_FULL_5G` | Eight-stick packet, fully packed, `5 g` total | Max thickness `3.810 mm`, about `3.175 mm` near seals; 26 points 0-0.25 m/s, `dp = 164.23 U` Pa (R^2 0.998) | Received 2026-12-07 (`fully_packed_2026-12-01/`); mesh identity and blank pairing still to confirm |
| `EMPTY_FRAME` | Frame without packet resistance | Reported completed | Spreadsheet and exact pairing missing |
| `FILTER_ONLY` | One filter/mesh without packed beads | Reported completed | Mesh identity and spreadsheet mapping missing |

The labels above are project tracking labels, not names supplied by the experimental team.

## Requested and planned test matrix

| Priority | Test | Purpose | Status |
|---:|---|---|---|
| 1 | Defined-aperture empty fixture | Measure fixture, cover, and seal baseline | Proposed by Leonardo and Marcus on 2026-11-09 |
| 1 | Same defined aperture filled with beads | Isolate bead resistance by subtracting the paired empty fixture | Proposed; experimental feasibility awaiting response |
| 2 | Empty eight-stick packet | Measure mesh, seals, and stick structure without sorbent | Suggested by Justin; Samantha plans to run |
| 2 | Existing eight-stick packet at `0.3 g` per pocket | Preserve comparison to the completed underfilled case | Existing data referenced but spreadsheet missing |
| 2 | Fully packed eight-stick packet | Establish thickness and pressure drop for a repeatable filled geometry | Done: `5 g`, `3.175-3.810 mm`, `dp = 164.23 U` Pa; fit in `fully_packed_2026-12-01/fully_packed_fit.md` |
| 3 | Higher-humidity packet run | Test whether wet-bead swelling changes packet thickness and pressure drop | Beads confirmed to swell; tunnel humidity capability pending |
| 3 | Flow-parallel packet configuration | Validate later operating orientation and bypass channels | Later system-design experiment, not current calibration |

No new wind-tunnel pressure-drop tests were expected until the week after 2026-11-09 because Ramesh was attending AIChE.

## Required record for every run

Every experimental row or series should include:

- unique run identifier and date;
- operator;
- specimen label and photograph;
- mesh material, pore size, and percent openness;
- frame and exposed-flow dimensions;
- separator/seal geometry and whether it is airtight;
- pocket count, filled thickness, and clear spacing;
- dry sorbent mass per pocket and total dry mass;
- sorbent condition, exchange form, moisture content, and packing method;
- airflow orientation;
- wind-tunnel velocity definition and measurement location;
- pressure-tap locations and measured pressure difference;
- air temperature, pressure, humidity, density, and viscosity;
- repeated measurements or sensor uncertainty;
- matching blank/control run identifier;
- notes on leakage, settling, uneven fill, or deformation.

## Calibration readiness gates

A configuration is ready for Darcy-Forchheimer fitting only when:

1. velocity and pressure-drop values are available in machine-readable form;
2. a geometrically identical empty/control series is available;
3. the mesh, frame, aperture, fill, and humidity state are identified;
4. the effective porous length and flow area are defined;
5. calibration and validation velocities can be separated; and
6. uncertainty or repeatability information is available or explicitly marked unavailable.

The November 5 workbook is now local and supplies the packed-filter series,
filter-only series, MT125 series, and blank-stand series.  It still does not
pass the full calibration gates because the filled thickness, uncertainties,
pressure-tap/holder geometry, air properties, photographs, and unambiguous
specimen mapping are missing.  A provisional effective-assembly Darcy fit is
documented in `PhysicalMeasurments/nov5_packed_filter_fit.md`; it must not be
described as an isolated bead permeability.

## CFD mapping

**2026-12-07 calibration implication.** The Nov 5 alpha (`1.359e-9 m^2`, CFD `1.359e-7`) assumed a `10.5 mm` thickness, but the normal pack it came from is only `2.032 mm` thick. Every close-up CFD run so far is therefore 3-5 times too permeable for either packet. The fully packed fit (`dp = 164.23 U` Pa) gives effective alpha `3.5-4.2e-10 m^2` (1D slab). The CFD alpha must be recalibrated by matching the CFD drop to the measured 32.8 Pa at 0.2 m/s, with the mesh treated separately if its identity is confirmed.

**2026-12-07 geometry implication (fully packed `5 g` packet).** The close-up CFD currently models each stick as an ellipse `6.0 mm` thick (x) and `10.5 mm` tall, tapering to zero thickness where it touches the separator. The measured packet is thinner, `3.81 mm` at most and about `3.18 mm` near the seals, so it is fuller than an ellipse over most of its height. The slide sketch, however, shows each pocket pinching to the seal line. A short pinch zone with thin porous material next to each seal is therefore likely, and it is the feature that produced the separator jets in the G1 tests. The provisional `tapered` runs (flat ends at `3.175 mm`) omit the pinch and are a lower bound on near-seal flow. A pinched profile, for example a superellipse through `3.81 mm` at the centre and `3.175 mm` near the seal, would be the matching upper case. Needed from the experiment: the distance from the seal at which `3.175 mm` was measured, and the end profile.

- Use the defined-aperture paired experiment to fit porous coefficients with the simplest supported geometry.
- Use the empty and fully packed stick packets to validate explicit pocket geometry after calibration.
- Treat the underfilled `0.3 g` packet as an uneven-fill sensitivity case if its geometry can be reconstructed.
- Implemented provisional geometry: represent the bead-holding mesh as a one-computational-cell-thick porous annulus surrounding each bead-filled stick instead of lumping mesh and beads into one `alpha`. Its volumetric resistance is scaled to preserve an integrated mesh pressure loss as cell size changes. Separate mesh calibration is still pending.
- Implemented provisional geometry: seven inter-stick divider regions plus upper and lower closures to the channel walls are represented as solid walls. The `2 mm` requested thickness uses a one-cell minimum where under-resolved. This remains provisional until the thermo-sealed lines are confirmed airtight.
- Do not represent the thermo-sealed regions as porous until airtightness is confirmed. If airtight, model them as solid blockage.
- Resolve the confirmed filled thickness with at least the advisor-requested minimum cell count before production runs.
- Treat the later flow-parallel assembly with upper and lower bypass passages as a separate model.

## Open actions

- **Ramesh:** state which mesh the fully packed (`5 g`) packet uses (MT40, CMS25 or other) and whether a matching empty-packet run exists.
- **Ramesh/Samantha:** state where the `3.175 mm` near-seal thickness was measured (distance from the seal line), and describe the stick end profile at the seal (rounded, tapered or squared). This sets the CFD end shape.
- **Ramesh/Samantha:** confirm the separator (seal) depth in the flow direction relative to the stick thickness.

- **Samantha:** confirm whether the `2 mm` thermo-sealed lines are airtight.
- **Samantha:** provide filled thickness for the `0.3 g` packet and the fully packed packet.
- **Samantha/Ramesh:** assess the defined-aperture paired calibration fixture.
- **Samantha/Ramesh/Lindsey:** report the maximum controllable wind-tunnel humidity.
- **Experimental team:** provide `windTunnelHolder.pdf`, the openness-method deck, the two photographs, filled thickness, and measurement uncertainty.
- **Leonardo:** map each received series to the configuration labels above before fitting coefficients.

## Source files

- `PhysicalMeasurments/pressure_drop_email_thread_2026-10-19_to_2026-11-05.pdf`
- `PhysicalMeasurments/geometry_and_calibration_request_2026-11-02.pdf`
- `PhysicalMeasurments/experimental_geometry_followup_2026-11-06_to_2026-11-09.pdf`
- `PhysicalMeasurments/MT 125 micron Mesh dP data RK 10:19.docx`
- `PhysicalMeasurments/MT 125 micron Mesh dP data RK 10:19.pdf`
- `PhysicalMeasurments/mt_125_micron_two_layer_raw.csv`
- `PhysicalMeasurments/Pressure Drop of Filter.xlsx`
- `PhysicalMeasurments/pressure_drop_filter_2026-11-05_raw.csv`
- `PhysicalMeasurments/nov5_packed_filter_fit.md`
- `PhysicalMeasurments/fully_packed_2026-12-01/` (raw CSV and fit committed; workbook, slides, photos and email kept local)

# Thin packed-bed and low-pressure-drop sorbent contactors for DAC (focus: Climeworks patents; relevance to passive stacked-mesh "stick" contactors)

Research date: 2026-12-21. Sources were Google Patents full text (two Climeworks patents read in full or in part), search-result summaries for the other patents and papers, and one repository abstract. Patent statements are **claims or disclosures, not peer-reviewed measurements**, and are labelled that way below. Items marked "(search snippet only)" were not checked against the full text.

## Q1. Climeworks patents describing thin packed-bed or layered sorbent structures

### Takeaway
Climeworks' core layered-bed patent, US 9,751,039 B2 (priority 2013), claims loose sorbent held between two gas-permeable fabric sheets spaced 0.5-2.5 cm apart. Many of these layers are stacked with air channels of 0.5-5 cm between them. Its examples run very low through-bed velocities, about 0.03 m/s, for about 36-100 Pa, and regenerate by temperature-vacuum swing at 85-95 °C and about 100 mbar. The 2019-priority successor, US 12,268,983 B2, moves to thicker 5-50 mm sorbent layers between perforated or mesh strainers in a radial or channel geometry. It sets a design limit of 400-1000 Pa at 30-100 Nm³/h per kg of sorbent and regenerates by temperature swing with water, glycol or near-saturated steam in heat-exchange conduits.

### Cited Findings
**US 9,751,039 B2, "Low-pressure drop structure of particle adsorbent bed for adsorption gas separation process" (Climeworks AG)**
- Bibliographic data: priority EP 13 164 230.8 on 2013-04-18; PCT/EP2014/057185 filed 2014-04-09; granted 2017-09-05. Inventors are Gebald, Piatkowski, Rüesch and Wurzbacher. It is listed as active, with anticipated expiry 2034-04-09. Related publications are US 2016/0074803, US 2017/0326494 (continuation-in-part, "two sheets of a flexible fabric material which is gas permeable but impermeable to the loose sorbent"), US 2019/0255480 and US 10,427,086 — [Google Patents US9751039](https://patents.google.com/patent/US9751039); [Justia 20170326494](https://patents.justia.com/patent/20170326494)
- **Claim 1 (paraphrased; patent claim):** loose particulate sorbent sits in at least two stacked layers. Each layer is two gas-permeable fabric sheets on a stiff frame, or self-supporting with spacers, "arranged with a distance between the sheets in the range of 0.5-2.5 cm". Inlet and outlet channels have a mean spacing of 0.5-5 cm. Each face is at least 10× longer than the sheet distance. At least one layer contains tubing heat-exchange elements plus secondary heat-exchange elements — [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Dependent claims (patent claims):**
  - Face length is at least 40× d (claim 2) or at least 80× d (claim 13).
  - The fabric is woven or nonwoven textile or cellulose paper (claim 3), based on PET or PE (claim 14).
  - There are more than 5 layers at inclination angles of 0.2-15° (claim 4), or more than 20 layers at 0.5-10° (claim 15).
  - Sheet distance or channel distance is 0.5-1.5 cm (claim 12).
  - The sorbent is amine-modified nanofibrillated cellulose with "an average particle diameter in the range of 60 to 1200 μm" (claim 19).
  - Adsorption runs at −30 to 40 °C and 0.7-1.3 bar abs; desorption at 50-120 °C (claim 21).

  Source: [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Layout:** adjacent layers face each other in pairs, inlet face to inlet face and outlet face to outlet face, forming alternating inlet and outlet channels. Air therefore crosses each thin layer perpendicular to the sheets, a "flow-through" thin bed. The layers are slightly inclined (wedge channels) — [Justia 20160074803](https://patents.justia.com/patent/20160074803); [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Fabric:** 25-500 μm thick, PET or PE woven or nonwoven, or paper — [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Example stacks (patent examples):**
  - Example 1: 26 layers in 0.5 m × 0.6 m frames, 1 cm high.
  - Example 7: 88 frames, stack height 1.47 m, frame width 1.45 m, 1 m inlet channel length, 1 cm maximum layer thickness, 1 cm channel height, 2° between planes, 500-1000 kg sorbent.

  Source: [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Pressure drop (patent disclosure):**
  - "For a thickness of 1 cm, the resulting total pressure drop is around 36 Pa, while for a thickness of 5 cm it is around 900 Pa."
  - The fetch tool reconstructed the stated scaling as u_air = 0.03·d and Δp ≈ 1.2·u_air·d. That puts 1 cm at about 0.03 m/s and 5 cm at about 0.15 m/s. **This reconstruction is unverified** and should be checked against the patent text.

  Source: [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Example 2, measured pressure drop vs flow (patent data, not peer-reviewed):** 200 m³/h → 16 Pa; 400 → 31 Pa; 600 → 58 Pa; 800 → 98 Pa. The design flow is 800 m³/h over about 8 m² of filter area. The mean air velocity through the sorbent layers is 0.028 m/s, and the pressure drop stays "below 100 Pa" — [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Regeneration (Example 3):**
  - Cycle of about 6 h: 3 h adsorption and 3 h desorption at 35-40 % RH.
  - The bed is evacuated to about 100 mbar abs and heated to about 85 °C with hot water in the tubing. Steam is not mentioned.
  - About 1 kg CO2 is recovered per desorption at >99 % purity.
  - General desorption range: 50-120 °C and 1-250 mbar abs, and/or a purge gas.
  - Heat-transfer structure spacing is 4-15 mm, with a conduction distance in the sorbent of about 3-8 mm.
  - Thermal energy: 323 kJ/kg total, of which 211 kJ/kg is the specific heat of desorption.

  Source: [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- **Rationale stated in the patent:** "at least about 1,400,000 cubic meters of air have to be passed through" (the figure is tied to roughly one tonne of CO2). Capture systems "must have a very low pressure drop… Otherwise the energy requirements for air pumping will render the system uneconomical". Conventional packed or fluidized beds impose "several thousand Pascal up to several bars" — [Justia 20160074803](https://patents.justia.com/patent/20160074803) (search snippet only)

**US 12,268,983 B2, "Adsorber structure for gas separation processes" (Climeworks AG)**
- Bibliographic data: priority EP 19181818.6 (2019-06-21) and EP 19216398.8 (2019-12-16); PCT/EP2020/066340 filed 2020-06-12; granted 2025-04-08. Inventors are Suter, Tschense, Megerle, Repond, Gebald and Wurzbacher. It describes "low pressure drop adsorber structures for granular sorbent materials" — [Google Patents US12268983](https://patents.google.com/patent/US12268983)
- **Geometry (patent disclosure):**
  - Sorbent layer thickness at least 5 mm, preferably at least 7, 10 or 15 mm. Preferred ranges are 5-50, 10-30, 20-30, 5-25 and 7-18 mm.
  - Spacing between inlet and outlet channels is 5-150 mm, preferably 7-30 mm.
  - Mean particle size is 0.01-5 mm, preferably 0.1-3 mm.
  - The retention mesh is 150-250 µm with permeability 2000-10000 L/m²/s.
  - Channel hydraulic diameter is 10-350 mm and channel length 0.5-2 m. Taper angles are 0.5-10°.
  - Flow-area factor is >5:1, with 15:1-25:1 named the "optimum compromise".
  - Heat-exchanger conduits have an internal diameter of 2-10 mm and spacing of 10-50 mm. Fins are spaced 5-35 mm.

  Source: [Google Patents US12268983](https://patents.google.com/patent/US12268983)
- **Pressure-drop design target (patent):** DAC devices must handle 30-100 Nm³/h per kg of sorbent "without exceeding 400 to 1000 Pa" — [Google Patents US12268983](https://patents.google.com/patent/US12268983)
- **Example 2 (patent):** 100 inlet and 100 outlet channels, 28 mm sorbent spacing, 1.1 m length, flow-area ratio 19.3, 20,000 Nm³/h air. A second test ran 28,000 Nm³/h with a 21 mm layer. In Example 1, 80 kg of sorbent was filled in 10 min, compared with 140-280 min for 65 kg in the earlier fabric stack. Ease of filling is a stated motivation for leaving the fabric-sheet design — [Google Patents US12268983](https://patents.google.com/patent/US12268983)
- **Regeneration:** temperature swing using water, glycol-water, or "steam near saturation" in conduits, or electric heating. Pressure and humidity swing are mentioned in general terms — [Google Patents US12268983](https://patents.google.com/patent/US12268983)

**Other Climeworks family members (not read in full)**
- US 2024/0001284 and USPTO 12,558,647, "Structure with external support for particle adsorbent bed for adsorption gas separation process": a later variant of the layered bed with an external support structure. No numbers were retrieved — [Justia 20240001284](https://patents.justia.com/patent/20240001284); [USPTO 12558647](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12558647) (search snippet only)
- US 11,007,470: the amine-functionalized sorbent patent. Regeneration is "heated to about 50-110° C. and the partial pressure of carbon dioxide… reduced by applying a vacuum or… purge gas flow" — [Google Patents US11007470](https://patents.google.com/patent/US11007470) (search snippet only)

### Inferences
- Climeworks' thin-bed logic is to keep the bed thin (about 1 cm) and the velocity through it very low (about 0.03 m/s). The face area is made large by folding many layers into a stack with channels about 1 cm wide, so the frontal duct velocity is much higher than the bed velocity. The user's sticks are thinner (2-4 mm) and see ambient 0.2-2 m/s, which is roughly 7-70× Climeworks' bed velocity.
- From the patent's own numbers, Δp per unit thickness per unit velocity is about 36 Pa / (0.01 m × 0.03 m/s) ≈ 1.2×10⁵ Pa·s/m². This is my arithmetic, not a stated value. It is the same order as an Ergun estimate for ~0.5 mm beads (below), which supports using Ergun or Darcy-Forchheimer resistance for the user's sticks.
- The move from 0.5-2.5 cm fabric layers (2013) to 5-50 mm strainer-held layers (2019) suggests Climeworks traded a higher pressure drop (up to 400-1000 Pa) for manufacturability and sorbent loading. This is inferred from the stated motivations; the patent does not say so directly.

### Gaps
- The full claims of US 12,268,983 were not retrieved; the page was truncated before them.
- The claims of US 2019/0255480 ("improved") and of the external-support patent were not read; Justia returned 403.
- The exact velocity basis of the "36 Pa at 1 cm / 900 Pa at 5 cm" statement should be checked against the patent text.
- No Climeworks patent with numeric steam-regeneration conditions for these stacks was found. Climeworks' Gen-3 structured sorbent ("Mammoth" and later) is not described in these patents, and I found no public patent data on it.

## Q2. Other thin-bed, laminate, monolith, fiber and sheet contactors: pressure drop vs velocity and capture performance

### Takeaway
Monolith or honeycomb contactors such as Global Thermostat's run at about 3-5 m/s approach velocity with about 100-200 Pa across a contactor about 15 cm deep. Steam (TVSA) cycles of under 20 min are claimed. Passive or wind-driven designs (Lackner/ASU MechanicalTree, RTI/Creare) depend on very low flow resistance but publish almost no Pa-vs-velocity data. Peer-reviewed comparisons show monoliths give faster mass transfer than 3 mm pellet beds at 400 ppm, which cuts energy and raises productivity. Packed beds win on sorbent density.

### Cited Findings
- **Global Thermostat honeycomb (patent and DOE design values, not plant measurements):**
  - A patent application describes shallow honeycomb contactors about 15 cm deep that allow "low pressure drops (100th's of Pa) at gas approach velocities of 3-5 m s⁻¹".
  - A DOE/NETL module design lists a 5 m/s air approach velocity and an adsorber pressure drop of 0.002 bar (≈200 Pa).
  - Eisenberger and Realff (arXiv) model a contactor pressure drop "under 200 pascals", plus about 200 Pa for routing. At 5 m/s with an 80 %-efficient fan they get about 300 kWh/t.
  - Steam contacts the monolith directly in a temperature-vacuum swing, and "rapid cycles (less than 20 minutes)" are claimed.

  Sources: [NETL EDX design doc](https://edx.netl.doe.gov/dataset/b9d87ba4-437f-4230-b0fe-54ae7cf637bb/resource/e72aa826-bc64-489f-8f49-880e96603c85/download); [arXiv 2411.15369](https://arxiv.org/pdf/2411.15369); [NETL Novak 2021](https://netl.doe.gov/sites/default/files/netl-file/21CMOG_CDRR_Novak.pdf) (search snippets only)
- **Packed beds vs monoliths (peer-reviewed):** Stampi-Bombelli, Storione, Grossmann et al., *Ind. Eng. Chem. Res.* 63(26):11637-11653 (2024), doi:10.1021/acs.iecr.4c01392. The study compares amine-functionalized γ-alumina as 3 mm pellets in packed beds and as a wash-coated monolith.
  - Gas-film and pore mass-transfer resistances dominate.
  - Mass-transfer coefficients drop about two orders of magnitude going from 5.6 % to 400 ppm CO2.
  - At 400 ppm the monolith gave lower specific energy and higher productivity. At 5.6 % there was no significant gain.
  - The authors stress tailoring the contactor to the separation.

  Source: [ETH Research Collection](https://research-collection.ethz.ch/handle/20.500.11850/680352). Bed dimensions, velocities and Δp were not retrieved.
- **Packed-bed DAC geometry:** a search summary of the Stampi-Bombelli paper cites packed-bed geometries "resulting in thin packed bed configurations that reduce pressure drops". Most air contactors use a low length-to-cross-section aspect ratio "to minimize the pressure drop energetics" — [Stampi-Bombelli 2024 PDF](https://cris.unibo.it/retrieve/a9c71fd5-ab75-47ef-b3bc-00d0396a4cbf/stampi-bombelli-et-al-2024-on-comparing-packed-beds-and-monoliths-for-co2-capture-from-air-through-experiments-theory.pdf) (search snippet only)
- **Structured contactors (conference abstract):** Balasubramaniam and Rajendran (AIChE 2024) write that structured contactors "provide a significant advantage in air moving costs due to very low pressure drop" but "could be limited by a lower sorbent mass per unit volume" than packed beds — [AIChE 2024 227b](https://proceedings.aiche.org/conferences/aiche-annual-meeting/2024/proceeding/paper/227b-comparative-performance-evaluation-structured-and-packed-bed-contactors-solid-sorbent-direct) (search snippet only)
- **Techno-economics:** Sabatino et al., *Joule* 5(8):2047-2076 (2021), doi:10.1016/j.joule.2021.05.023. It compares two aqueous processes and one solid-sorbent process and concludes "capital cost is the main cost driver". I could not confirm its contactor pressure-drop assumptions — [TU/e repository](https://research.tue.nl/en/publications/a-comparative-energy-and-costs-assessment-and-optimization-for-di/) (search snippet only)
- **Lackner and ASU moisture-swing sheets:**
  - Sorbent is used as about 1 mm thick polypropylene membranes with embedded anion-exchange resin particles — [Lackner Lenfest slides](https://www.aiche.org/sites/default/files/docs/events/2_-_lackner_lenfestconference.pdf) (search snippet only)
  - The MechanicalTree is a stack of sorbent-filled disks driven by wind, not fans, and works whatever the wind direction. Wind passes through gaps between horizontal sorbent disks, which are then lowered into a chamber for moisture regeneration. The slides say a passive system must keep pressure drop very low — [Lackner Lenfest slides](https://www.aiche.org/sites/default/files/docs/events/2_-_lackner_lenfestconference.pdf) (search snippet only)
- **RTI/Creare passive contactor (DOE project):** its goals include assessing "flow versus the pressure drop" of a coated contactor. It states that "low flow resistance of contactor enables low-power, wind-driven operation". No numbers were retrieved — [NETL EDX RTI/Creare](https://edx.netl.doe.gov/dataset/92ed4f48-6993-4826-a215-90dd45c00fe9/resource/af206bee-853c-4b9e-80cb-b18daab325a9/download) (search snippet only)
- **Wind-assisted DAC (CFD):** a JPhys Energy 2024 study of DAC on an offshore wind turbine reports 390.62 Pa at 0.73 m/s through a 1.5 m × 1.5 m × 1.5 m contactor (2D simulations). High wind, at an average inlet of 17.5 m/s, could drive adsorption with fans off for some wind directions — [DOAJ JPhys Energy 2024](https://doaj.org/article/3553ccb2a63d47f7b55e38bcb7699180) (search snippet only). The related Foxall thesis gives pressure-loss curves per adsorbent — [UVic thesis](https://www.uvic.ca/research/centres/iesvic/assets/docs/dissertations/thesis-foxall)
- **Fan-energy benchmark:** a passive-DAC patent says maintaining about 100 Pa costs about 6 kJ/mol CO2 for fan-driven systems. It also notes that wind pressure is ½ρV² — [USPTO 12059648](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12059648) (search snippet only; patent claim)
- **Structured packings (solvent DAC, ORNL):** in crossflow, a gyroid packing matched packed-bed capture "with a significantly lower pressure drop of up to 77.8%". Geometry was the dominant factor in efficiency and Δp — [ORNL crossflow](https://ornl.gov/publication/direct-air-capture-amino-acid-solvent-operational-optimization-using-crossflow-air) (search snippet only)

### Inferences
- **Ergun estimate for the user's sticks (my calculation, not from sources):** assume beads d = 0.5 mm, ε = 0.4, air μ = 1.8×10⁻⁵ Pa·s, ρ = 1.2 kg/m³. The gradient is about 6.1×10⁴·u + 3.9×10⁴·u² Pa/m, with u the superficial velocity through the bed. For a 3 mm-thick stick:
  - Δp ≈ 41 Pa at u = 0.2 m/s.
  - Δp ≈ 300 Pa at u = 1 m/s.
  - Δp ≈ 840 Pa at u = 2 m/s.
- **Wind cannot push much air through the sticks.** The dynamic pressure available from wind is only ½ρV² ≈ 0.6 Pa at 1 m/s and 2.4 Pa at 2 m/s. In a passive stack of sticks, almost all air will therefore go *around* the sticks through the open gaps, not through them. Superficial velocity inside a stick will be a small fraction of the free-stream velocity. Uptake is then limited by external boundary-layer and film mass transfer plus whatever small flow seeps through. The geometry behaves like Global Thermostat or MechanicalTree "flow-past" channels, not like Climeworks' "flow-through" thin beds. This supports a CFD treatment with porous (Darcy-Forchheimer) sticks.
- Climeworks forces air through 1 cm beds at about 0.03 m/s for 36-100 Pa using fans. A passive design would need bed velocities well below 0.01 m/s to flow through a 3 mm, 0.5 mm-bead bed on wind pressure alone. That follows from the Ergun estimate above: about 0.6 Pa over 3 mm requires u of roughly 3 mm/s.

### Gaps
- No peer-reviewed Pa-vs-velocity data was found for Lackner/ASU disk or sheet contactors, or for wind-driven sheet stacks at 0.2-2 m/s.
- The Stampi-Bombelli full text (bed length, velocity, Δp, productivity numbers) could not be extracted; the PDF was downloaded, but no PDF-to-text tool was available locally.
- Skytree, Carbon Collect (commercial MechanicalTree) and Heirloom-adjacent designs: no quantitative contactor data was found within the search budget. An unread lead is "Topology optimisation of adsorption beds for cost-effective direct air capture", [arXiv 2609.14214](https://arxiv.org/pdf/2609.14214) (2026), which may contain bed-shape design rules.

## Q3. Trade-offs between bed thickness, pressure drop, breakthrough, capture rate and productivity; design rules

### Takeaway
Sources agree on the trade-off without giving a universal optimum. Pressure drop grows linearly with thickness, and also with velocity at low velocities, so thin beds cut fan energy. But thinner beds or lower sorbent density per unit volume raise capital cost per unit sorbent and shorten breakthrough time. Higher velocity lowers capital cost but raises electricity use. The concrete design numbers available are patent rules of thumb: Climeworks gives about 1 cm at <100 Pa (2013), 5-50 mm at ≤400-1000 Pa for 30-100 Nm³/h/kg (2019), and a 15:1-25:1 flow-area ratio. For monoliths, about 15 cm at about 200 Pa and 5 m/s.

### Cited Findings
- Climeworks' layer-thickness comparison is about 36 Pa at 1 cm and about 900 Pa at 5 cm. Pressure drop rises super-linearly when velocity is scaled with thickness at constant residence time — [Google Patents US9751039](https://patents.google.com/patent/US9751039)
- The 2019 Climeworks rule is 30-100 Nm³/h per kg sorbent at ≤400-1000 Pa, with a flow-area factor of 15:1-25:1 as the "optimum compromise" between pressure drop and compactness — [Google Patents US12268983](https://patents.google.com/patent/US12268983)
- "The air velocity choice is a compromise between capital cost, which is reduced as the airflow velocity increases, and operating costs, that increase as the airflow velocity increases" — [USPTO 10413866](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10413866) (search snippet only; patent statement)
- Structured contactors give a lower Δp but carry less sorbent per unit volume than packed beds — [AIChE 2024 227b](https://proceedings.aiche.org/conferences/aiche-annual-meeting/2024/proceeding/paper/227b-comparative-performance-evaluation-structured-and-packed-bed-contactors-solid-sorbent-direct) (search snippet only)
- At 400 ppm, shorter diffusion lengths in a monolith raise mass-transfer coefficients and productivity relative to 3 mm pellet beds. Diffusion length, not only Δp, is a design lever — [ETH Research Collection](https://research-collection.ethz.ch/handle/20.500.11850/680352)
- Surface features that create turbulence raise mass transfer but also pressure drop, so the two must be balanced — [USPTO 12214330](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12214330) (search snippet only; patent statement)
- Capital cost is the main DAC cost driver in Sabatino et al. (2021). This favours high productivity per unit of contactor over the lowest possible Δp — [TU/e repository](https://research.tue.nl/en/publications/a-comparative-energy-and-costs-assessment-and-optimization-for-di/) (search snippet only)

### Inferences
- In the user's passive concept the fan-energy term is zero, so the usual optimum (thin bed against fan energy) is replaced by thin stick against external mass transfer and air bypass. Thinner sticks (2 mm) and smaller beads shorten the internal diffusion path. With mostly flow-past air, the gaps between sticks and sheets set how much air contacts the sorbent and how fast the CO2-depleted boundary layer is refreshed.

### Gaps
- No peer-reviewed closed-form "optimal thickness" for DAC packed beds was found. The topology-optimisation preprint ([arXiv 2609.14214](https://arxiv.org/pdf/2609.14214)) is the most likely place for one but was not read.

## Q4. Configurations that change spacing or compaction between capture and regeneration

### Takeaway
The closest prior art comes from Lackner and ASU. US 12,377,380 B2 (ASU, Lackner and Page; granted 2025) claims a helical sorbent structure on a *collapsible* support. It moves from an open collection configuration to a compacted release configuration inside a sealed vessel, where the release spacing or pitch is smaller than the collection spacing. Regeneration options include moisture, fog or steam, heat and vacuum. A related "passive collection" application (US 2021/0387133) collapses a support carrying sorbent tiles into a release chamber. Neither publication gives numeric spacings or product CO2 concentrations. I found no Climeworks patent with switchable spacing; Climeworks beds are fixed.

### Cited Findings
- **US 12,377,380 B2, "Passive CO2 capture device with a helical sorbent structure":**
  - Assignee is the Arizona Board of Regents for ASU; inventors are Klaus Lackner and Robert Page.
  - Priority is provisional 63/255,943 (2021-10-14). It was filed 2022-10-14, published as US 2023/0119882 A1, and granted 2025-08-05.
  - The helical sorbent structure on a collapsible support "is movable between a collection configuration and a release configuration". In the panel and grooved embodiments the release spacing or pitch is smaller than the collection spacing or pitch.
  - The sorbent is coated onto or infused into fabric in flat, pleated, bristled or pocketed forms. It may be quaternary-ammonium anion-exchange resin (moisture swing) or amine (thermal swing).
  - Regeneration media are heat, fog or steam, gas, vacuum, moisture, or water immersion. Product leaves via sweep gas, as bicarbonate brine, by pump, or by water displacement.
  - No numeric spacing, wind speed, Δp or product concentration is given.

  Source: [Google Patents US12377380B2](https://patents.google.com/patent/US12377380B2/en)
- **US 2021/0387133, "Device, system, and method for passive collection of atmospheric carbon dioxide":** "the release configuration includes the at least one collapsible support of the capture structure being collapsed, the lid covering the opening of the release chamber, and the plurality of tiles being sufficiently enclosed inside the release chamber". An actuator lowers the structure into the chamber — [Justia 20210387133](https://patents.justia.com/patent/20210387133) (search snippet only; assignee not verified, likely the ASU/Lackner group)
- **Moving thin contactors between chambers:** US 10,413,866 and US 10,239,017 ("System and method for carbon dioxide capture and sequestration", Global Thermostat/Eisenberger family per the search context) move a thin contactor between adsorption and sealed regeneration locations. The family also discusses continuously moving flexible sheets on rollers, which depends on reliable seals — [USPTO 10413866](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10413866); [USPTO 10239017](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10239017) (search snippets only)
- **Moving panels:** Zero Carbon Systems, US 12,109,534 B2, "High throughput moving panel direct air capture system". Claims were not retrieved — [Google Patents US12109534](https://patents.google.com/patent/US12109534)
- **Continuous-motion monoliths:** a DOE project for a continuous-motion system notes the need for "careful consideration of movement and sealing methodologies to maximize adsorbent lifetime" — [NETL EDX continuous-motion](https://edx.netl.doe.gov/dataset/demonstration-of-a-continuous-motion-direct-air-capture-system/resource/0587da5f-3906-4217-8f47-f77282bc7a95/download) (search snippet only)

### Inferences
- The idea of compacting the sheets during humid regeneration is already covered in principle by ASU's own US 12,377,380 B2 (Lackner and Page), and possibly by US 2021/0387133. This is directly relevant if the user's team is the ASU/Lackner group. Claim scope and novelty should be checked with the inventors or the tech-transfer office.
- Physically, compaction shrinks the gas headspace per kg of sorbent. For a fixed amount of CO2 released, the CO2 partial pressure in the enclosed volume, and so the product concentration, rises roughly in inverse proportion to the void volume until it reaches the sorbent's wet-state equilibrium pressure. That raises concentration but slows further release, a trade-off no source quantified.

### Gaps
- No numeric collection vs release spacings, compaction ratios or resulting product CO2 concentrations were found in any source.
- The claims of US 2021/0387133 and US 12,109,534 were not read.
- No peer-reviewed study of switchable or compactable contactors was found.

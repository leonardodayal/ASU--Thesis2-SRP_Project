# ASU moisture-swing DAC literature (Flory ES&T papers; Lackner group isotherms and kinetics) for CFD model selection

Scope note: notes compiled 2026-12-21. Full text was read (author manuscripts on OSTI, MPG, PLOS/PMC) for: Flory et al. ES&T 2026 (design/demonstration); Lopez-Marques et al. ES&T 2026 (IRA900 isotherms + kinetics); Guzzo, Wade & Schulze CEJ 2025 (co-sorption isotherms); Kaneko & Lackner PCCP 2022 (isotherm model); Shi et al. PLoS ONE 2017 (kinetics). Wang/Lackner/Wright ES&T 2011 and PCCP 2013, and Shi et al. Joule 2020 could **not** be read in full (paywall / 403), so their numbers are only reported where a secondary source quotes them.

## 1. Justin Flory's ES&T papers on moisture-driven DAC

### Takeaway
Flory (ASU Center for Negative Carbon Emissions) is first author of two 2026 ES&T papers. Both are system demonstrations with Purolite A501 beads and Excellion sheets. Neither fits an isotherm or an intrinsic kinetic model. They report empirical times (drying/loading τ_air, release τ_liquid), a capacity of ~0.56 mmol CO2/g, the water uptake and degradation. The loading model is an empirical wind-speed curve fit in the SI.

### Cited Findings
**Paper A: Flory, J.; Taylor, S.; Li, S.; Tiwari, S.; Cole, G. M.; Lowe, A.; Hamblin, L.; Piorkowski, S.; Ryan, M.; Stangherlin Barbosa, T.; Kmon, J.; Lowery, N.; Eliston, J.; Quinn, J. C.; McGowen, J.; Green, M. D.; Lackner, K. S.; Vermaas, W. F. J. "Design and demonstration of a direct air capture system with moisture-driven CO2 delivery into aqueous medium." Environ. Sci. Technol. 2026. DOI 10.1021/acs.est.5c18177 (preprint arXiv:2508.02650)** — [OSTI author manuscript](https://www.osti.gov/servlets/purl/3408687)
- **Systems:** a bench system delivering ~1 g CO2/d (laminar flow hood) and a small pilot delivering ~100 g CO2/d outdoors into a 4.2 m² raceway pond. The sorbent is held in elongated mesh-tube packets, which cut drying and CO2-loading time 4.3-fold compared with larger mesh bags. — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Sorbent:** Purolite A501 AER, ~2 meq/g ion-exchange capacity (dry basis), bought in Cl⁻ form. It was converted by soaking overnight twice in 1.0 M NaHCO3 and then rinsing in DI water. Excellion (SnowPure) sheets were exchanged the same way. The A501 beads are ~420–1,200 µm in diameter. — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Mechanism as stated:**
  - Strong-base AERs with NR4⁺ sites balanced by HCO3⁻/CO3²⁻/OH⁻ capture CO2 from air when dry and release it when wet, "to increase the partial pressure of CO2 up to 500-fold" (citing Wang et al. 2011, 2013; Lackner 2009).
  - On drying, CO3²⁻ abstracts H⁺ from water to form HCO3⁻ + OH⁻, and the OH⁻ then captures CO2.
  — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Containment geometry:** nylon mesh with 25 µm pores, tubes 0.75 cm in diameter, 18 × 10 cm packets with 8 tubes, 1–2 g sorbent per packet. At 2 g a tube still has ~30% empty volume for swelling. — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Water uptake:**
  - Purolite specifies 67–75 wt% for A501 in Cl⁻ form, with ~30 wt% more expected in HCO3⁻ form.
  - The measured packet uptake was ~330 wt%, of which ~60 wt% was the mesh. A further 70 wt% dripped off in the first 5 min and was excluded. About 165 wt% is unaccounted for, possibly water trapped between clumped beads.
  — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Drying/loading kinetics (wind tunnel):** closed-loop tunnel of ~560 L with a 10 × 10 cm section, 5 m/s, 15% RH, 25 °C, 10 g A501.
  - Mesh-tube packets needed **30 min of drying before CO2 began to bind** and **80 min to reach 90% of capacity**.
  - The mesh bag needed ~50 min and ~275 min.
  - The maximum uptake rate was 4.3× higher for the tubes, which had ~5× more exposed area per gram.
  - Wind speeds tested were 0.7, 1.6, 2.5 and 5 m/s at ~15% RH (3–5 ppt H2O).
  — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **What controls τ_air:** τ_air (time to dry and reload) "is directly correlated with ambient air wind speed, temperature, and initial sorbent water loading and is inversely correlated with the air's RH". AERs release CO2 into solution quickly (<30 min) but take 2–4 h to dry and load in ambient air. — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Release into liquid (τ_liquid):** dry loaded A501 packets immersed in 1 L of 10 mM Na2CO3 delivered **90% of sorbed CO2 within ~15 min**. This is 3–4× faster than an Excellion sheet. — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Comparison data cited from other groups (not ASU):**
  - IRA-900 desorbed slowly (90 min) under 99.9% RH air but absorbed quickly (30 min).
  - D201 took 30 min for both absorption and desorption.
  - D201 ground to ~40 µm loaded in 5–6 min.
  - Sources: Wang et al. Ind. Eng. Chem. Res. 2020, 59, 16507; Song et al. Energy Fuels 2019, 33, 6562.
  — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Model and pilot results:**
  - The model of CO2 delivered versus wind speed is empirical (SI Eqs S1–S3, curve fits to wind-tunnel data).
  - It predicted 762 g over the 7-day trial, against 782 g measured (within 3%). Conditions were 24.4 °C, 16.7% RH and 3.8 ± 0.8 m/s mean wind.
  - Cycle times were 2 h by day and 4 h by night, with a 9:1 air:liquid packet ratio.
  - The belt holds ~10–15 g CO2 per full wet/dry cycle (256 → 376 packets).
  — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Techno-economic inputs and results:**
  - Practical-scenario capacity is **0.56 mmol CO2/g** (aspirational 1.6), lifetime 2 years (aspirational 5) and water uptake 100 wt% (aspirational 90).
  - Cost is $229/t into solution and $367/t compressed to 15 MPa. Energy is 109 kWh/t and 414 kWh/t respectively.
  - Ji et al. thin films reduce τ_air to 10–15 min.
  — [OSTI](https://www.osti.gov/servlets/purl/3408687)

**Paper B: Flory, J.; Li, S.; Taylor, S.; Tiwari, S.; Cole, G.; Velazco Medel, M.; Lowe, A.; Monroe, J.; Sarbaz, S.; Lowery, N.; Eliston, J.; Feigenbaum, H. P.; Emady, H.; Quinn, J. C.; Green, M. D.; McGowen, J.; Lackner, K. S.; Vermaas, W. F. J. "Moisture-driven CO2 direct air capture and delivery for cultivating cyanobacteria." Accepted at Environ. Sci. Technol. 2026 (preprint arXiv:2508.04547, Aug 2025). Final DOI not found.** — [arXiv](https://arxiv.org/abs/2508.04547); status from Paper A reference 60 ([OSTI](https://www.osti.gov/servlets/purl/3408687))
- **Delivery and fouling:**
  - Purolite A501 beads delivered ~2 g CO2/d into abiotic medium at bench scale (12 L), and ~0.5 g/d with *Synechocystis*.
  - The outdoor pilot delivered ~100 g CO2/d into abiotic medium.
  - Exopolysaccharide fouling cut capacity to ~25%. Washing restored it to ~70%, but delivery kinetics stayed 3–4× slower.
  — [arXiv](https://arxiv.org/abs/2508.04547)
- **Degradation:** after >300 days of outdoor wet/dry cycling, the beads showed significant mechanical fracturing. IR spectroscopy and TGA showed loss of NR4⁺ groups, which correlated with how long they had been used. — [arXiv](https://arxiv.org/abs/2508.04547)

**Related Flory items (not ES&T):**
- Rittmann, Lackner, Flory et al., "Atmospheric CO2 Capture and Membrane Delivery," DOE Final Report 2019, DOI 10.2172/1509489. This is a report, not peer-reviewed. Excellion sheets released CO2 into water and recovered capacity after a baking-soda wash. — cited in [OSTI](https://www.osti.gov/servlets/purl/3408687)
- Taylor, Flory, Lackner, Vermaas, Li, US patent application 63/589,910 (2023), on mesh-tube packets. This is a patent. — cited in [OSTI](https://www.osti.gov/servlets/purl/3408687)
- Barbosa, T. S., ASU thesis 2022, keep.lib.asu.edu/items/171967. It describes the wind tunnel. This is a thesis. — cited in [OSTI](https://www.osti.gov/servlets/purl/3408687)

### Inferences
- For CFD, the Flory data give whole-packet (or bed) lumped time scales: ~30 min lag (drying) and then ~50 min to 90% loading at 5 m/s, 15% RH, 25 °C. The lag shows that **water evaporation, not CO2 chemistry, controls the reload time** for wet-immersed beads. A coupled water-content model (drying), with CO2 uptake gated by sorbent water content, would represent this better than a single CO2 LDF.
- 0.56 mmol/g (practical) versus the ~2 meq/g IEC implies a working capacity of only ~28% of sites, or ~56% of the 1 CO2 : 2 sites carbonate→bicarbonate limit.

### Gaps
- SI Eqs S1–S3 and Figures S12/S16–S18 (the wind-speed loading curve fits) were not accessible, so the empirical equations and coefficients are unknown.
- The final DOI and page numbers for Paper B were not found.
- No equilibrium isotherm for A501 is reported in either paper.

## 2. Isotherm forms used for moisture-swing quaternary-ammonium sorbents (equations and parameters)

### Takeaway
There are three families:
- **Kaneko & Lackner (PCCP 2022) mass-action model.** It has a single effective constant K_eq,eff = K_eq·[H2O]^(−n) and loading between the carbonate (θ = ½) and bicarbonate (θ = 1) states. It reduces to a half-Langmuir in the high-K limit.
- **Lopez-Marques et al. (ES&T 2026) Langmuir with a water power law.** It is based on the full OH⁻ state: q = IEC·K q_H2O^(−n) p/(1 + K q_H2O^(−n) p), with n ≈ 3 for IRA900.
- **Per-RH empirical Langmuir/Toth fits.** Guzzo et al. CEJ 2025 also fitted Kaneko's model and gave Kaneko n = 5.4 (25 °C) and 4.6 (45 °C) for Fiban A1.

Wang et al. 2011 used Langmuir fits whose constant changes ~500× between 20% and 100% RH.

### Cited Findings
**Kaneko, Y.; Lackner, K. S. "Isotherm model for moisture-controlled CO2 sorption." Phys. Chem. Chem. Phys. 2022, 24, 14763–14771. DOI 10.1039/D2CP01131J** — [OSTI accepted manuscript](https://www.osti.gov/pages/servlets/purl/1869751)
- **Definitions:** loading θ ≡ [DIC]/[A], where [A] is alkalinity (IEC minus charges not from OH⁻/HCO3⁻/CO3²⁻). θ = ½ is the pure carbonate state and θ = 1 the pure bicarbonate state.
- **AEM reactions:** CO2(g) ⇌ CO2(AEM) [K_H(AEM)]; CO2 + OH⁻(H2O)_z ⇌ HCO3⁻(H2O)_x + n1 H2O [K1]; HCO3⁻(H2O)_x + OH⁻(H2O)_z + n2 H2O ⇌ CO3²⁻(H2O)_y [K2].
- **Net reaction:** 2HCO3⁻(H2O)_x + n H2O ⇌ CO3²⁻(H2O)_y + CO2, with **n = y − 2x − 1 > 0** needed for moisture swing.
- **Working isotherm (Eq. 47/48, valid for negligible [CO2], [H⁺], [OH⁻]):**
  θ = (K_eq,eff·P_CO2 / 4)·(√(1 + 4/(K_eq,eff·P_CO2)) − 1) + ½
  - K_eq,eff = K_eq(AEM)·[H2O]^(−n)
  - K_eq(AEM) = K1·K_H / (2·K2·[A])
- **Reference value:** K°_eq = 7.9 × 10⁻⁴ Pa⁻¹, for a 2 mol/L alkali liquid at 25 °C (Eq. 31). The aqueous Henry constant is K°_H = 3.3 × 10⁻⁷ mol L⁻¹ Pa⁻¹.
- **High-K limit:** θ ≈ ½·K_eq P/(1 + K_eq P) + ½, a Langmuir form between θ = 0.5 and 1.
- **Validity range:** the stated "area of interest" is a few tens of Pa (absorption) up to >10 kPa (desorption).
  — [OSTI](https://www.osti.gov/pages/servlets/purl/1869751)
- **Fits to literature AEM data (IEC 1.90 mmol/g; data digitized from the group's earlier paper, ref. 3), as K_eq(AEM),eff / K°_eq:**
  - wet at 45 °C: 2.0
  - wet at 35 °C: 3.3
  - wet at 24 °C: 5.3
  - **dry at 23 °C: 3400**
  — [OSTI](https://www.osti.gov/pages/servlets/purl/1869751)
- **Link to Wang et al.:** Kaneko & Lackner restate that Wang et al. (ref. 4) found the empirical Langmuir constant "changes by a factor of roughly 500 as the relative humidity is varied from 20% to 100%". The model attributes that change entirely to the [H2O]^(−n) factor, with constant intrinsic K's. — [OSTI](https://www.osti.gov/pages/servlets/purl/1869751)

**Lopez-Marques, H.; Wade, J. L.; Reimund, K. K.; Sinyangwe, S. K.; Guzzo, S.; Smith, L. A.; Chamoun-Farah, A.; Oh, H.; Wang, W.; Gupta, P. R.; Mullins, C. B.; Kumar, M.; Freeman, B. D. "CO2 sorption in moisture swing anion exchange resins for direct air capture: experimental isotherm determination and modeling." Environ. Sci. Technol. 2026, 60, 1781–1790. DOI 10.1021/acs.est.5c11862.** This is a UT Austin/NAU group, not ASU. It is cited by Flory as the thermodynamic basis for A501-like resins. — [OSTI author manuscript](https://www.osti.gov/servlets/purl/3016913)
- **Sorbent:** IRA900 (macroporous polystyrene-DVB, quaternary ammonium) in HCO3⁻ form. The IEC is **1.87 ± 0.03 mmol/g**. Apparent BET area is 37.7 m²/g (HCO3⁻ form) and pore volume 0.08 cc/g. — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Capacity:** total CO2 uptake equals the IEC (one CO2 per site), which implies the resin returns fully to the OH⁻ state after exhaustive humid desorption. This held at 31 and 67 Pa CO2 and at 15, 25 and 35 °C. — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Shape:** >96% of uptake happens between ~100% and ~20% RH, and below ~20% RH (saturation ~10% RH) uptake is negligible. Uptake rises as RH falls, as T falls and as pCO2 rises. — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Model (Eq. 10):** q_CO2 = IEC · K·q_H2O^(−n)·p_CO2 / (1 + K·q_H2O^(−n)·p_CO2).
  - Fit at 25 °C: **K = 324 ± 140 "g mmol⁻¹ Pa⁻¹" (units as printed)** and **n = 2.98 ± 0.15** (95%), i.e. ~3 H2O released per CO2 bound.
  - Fit quality: 95% CI of 0.04 mmol/g and corrected R² of 0.998.
  - q_H2O(RH) comes from a Stern model. The Stern parameters are in SI Table S4 (not retrieved).
  — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Water uptake:** IRA900 takes up 0.52 g/g at 85% RH and 25 °C. The water isotherm is sigmoidal, nearly independent of T between 15 and 35 °C, and shows slight hysteresis. — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Speciation:** OH⁻ + CO2 → CO3²⁻ (wet, "full-wet"), then CO3²⁻ + CO2 + H2O → 2HCO3⁻ on drying ("full-dry"). The overall reaction is CO2 + OH⁻ ⇌ HCO3⁻. — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Breakthrough cross-check:** 1.88 mmol/g at 400 ppm, 25 °C and 20% RH, stable over 10 cycles (Y. Wang et al., ACS Sustain. Chem. Eng. 2025, 13, 6554). — cited in [OSTI](https://www.osti.gov/servlets/purl/3016913)

**Guzzo, S.; Wade, J.; Schulze, P. "Experimental investigation and modeling of CO2–water co-sorption isotherms on a moisture-swing sorbent for CO2 direct air capture." Chem. Eng. J. 2025, 514, 163024. DOI 10.1016/j.cej.2025.163024.** Groups are MPI Magdeburg and NAU. Schulze is a Lackner co-inventor on the "autothermal vacuum moisture swing" patent. — [MPG PDF](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **Sorbent and method:** mainly Fiban A1 fibrous AER (IEC 1.68 mmol/g in carbonate form), with IRA-900 as a comparison. Data come from dynamic column breakthrough at 25 and 45 °C, 15% and 80% RH. — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **H2O isotherm: GAB model**
  - Form: q = q_m·b·k·y/[(1 − k y)(1 + (b − 1) k y)], with b = b0·exp((E1 − EL)/RT), k = exp((EML − EL)/RT) and EL = −44.38·T + 57220 J/mol.
  - At 25 °C: q_m = 6.1 mmol/g, b0 = 2.3, E1 = 47,100 J/mol, EML = 43,301 J/mol (b = 8.2, k = 0.76).
  - At 45 °C: q_m = 4.9 mmol/g, b0 = 1.3, E1 = 46,874 J/mol, EML = 41,519 J/mol (b = 5.27, k = 0.55).
  - Temperature dependence: q_m(T) = −0.06 (mmol g⁻¹ K⁻¹)·T + 23.99 mmol/g.
  - Water saturation: ~19 mmol/g at 25 °C and 7.8 mmol/g at 45 °C. The net isosteric heat of water reaches up to ~−40 kJ/mol.
  — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **CO2 Langmuir fits, q = q_max·b·P/(1 + b·P) with P in Pa:**

  | Condition | q_max (mmol/g) | b (Pa⁻¹) |
  |---|---|---|
  | 25 °C, 15% RH | 0.82 | 3.5 |
  | 45 °C, 15% RH | 0.64 | 1.6 |
  | 25 °C, 80% RH | 0.31 | 0.05 |
  | 45 °C, 80% RH | 0.30 | 0.022 |

  — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **Toth fits** (q_max, b in Pa⁻¹, τ):

  | Condition | q_max (mmol/g) | b (Pa⁻¹) | τ |
  |---|---|---|---|
  | 25 °C, 15% RH | 0.82 | 3.30 | 1.00 |
  | 45 °C, 15% RH | 0.65 | 3.30 | 0.82 |
  | 25 °C, 80% RH | 0.40 | 0.70 | 0.38 |
  | 45 °C, 80% RH | 0.40 | 0.2 | 0.41 |

  Toth gave the best fit. — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **Langmuir surface in T and RH (Eqs 49–50):**
  - b(T, RH) = (γ0 + γ1·RH)·exp((ϑ0 + ϑ1·RH)/(R T))
  - q_max = σ0 + σ1·T + σ2·RH (T in K, RH as a fraction)
  - Table 5 (minus signs partly lost in PDF extraction): γ0·10⁵ = 1.12, γ1·10⁵ = (−)1.39, ϑ0 = 31,746, ϑ1 = 782.8, σ0 = 2.097 mmol/g, σ1 = (−)0.00415 mmol g⁻¹ K⁻¹, σ2 = (−)0.6415 mmol/g.
  - **Signs should be checked against the published PDF before use.**
  — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **Kaneko model as implemented by Guzzo (starting from CO3²⁻):** 4q² + K_eq,eff·P·q − (IEC/2)·K_eq,eff·P = 0, with K_eq,eff = K_eq·[H2O]^(−n).
  - Fitted K_eq,eff (Pa⁻¹): 7.11 (25 °C, 15% RH), 0.273 (45 °C, 15% RH), 0.00195 (25 °C, 80% RH), 0.00093 (45 °C, 80% RH).
  - The fit is poor at 80% RH (adjusted R² of 0.59 and −0.097).
  - Solving across RH: **K_eq = 3415 (25 °C) and 6.011 (45 °C), units (mmol/g)^(n+1)/Pa; n = 5.379 (25 °C) and 4.638 (45 °C).**
  — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **Saturation and heats:**
  - At 15% RH, CO2 loading saturates by ~200 ppm. At 80% RH, saturation needs ~60,000 ppm and the maximum stays below 0.4 mmol/g.
  - The net isosteric heat of CO2 is −50 to −85 kJ/mol at low RH and about −20 kJ/mol at high RH.
  - The paper cites a ~5 H2O per CO2 thermodynamic requirement when cycling between water activity 0.3 and 1.0, from early Lackner/Wang free-energy estimates. It observed a ~15:1 H2O:CO2 ratio.
  — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)

**Wang, T.; Lackner, K. S.; Wright, A. "Moisture swing sorbent for carbon dioxide capture from ambient air." Environ. Sci. Technol. 2011, 45(15), 6670–6675. DOI 10.1021/es201180v** — [ACS](https://pubs.acs.org/doi/10.1021/es201180v)
- Equilibrium data were described well by a Langmuir isotherm. Wetting raises the equilibrium CO2 partial pressure over the resin by about two orders of magnitude. These are snippet-level claims from search results, not read in full. — [ResearchGate listing](https://www.researchgate.net/publication/51234196_Moisture_Swing_Sorbent_for_Carbon_Dioxide_Capture_from_Ambient_Air)
- Other papers cite the sorbent as Excellion I-200 (SnowPure). — [Shi et al. 2017 PLoS ONE](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0179828)
- **Wang, Lackner, Wright, PCCP 2013, 15, 504–514, DOI 10.1039/C2CP43124F:** a thermodynamic analysis in which hydration energies on resin surfaces change with water activity, which humidity sets. It notes that the process generates low-partial-pressure CO2. — [RSC](https://pubs.rsc.org/en/content/articlelanding/2013/cp/c2cp43124f)

### Inferences
- Converting the Kaneko & Lackner ratios with K°_eq = 7.9e-4 Pa⁻¹ (my arithmetic):
  - **dry, 23 °C:** K_eq,eff ≈ 2.7 Pa⁻¹
  - **wet, 24 °C:** ≈ 4.2e-3 Pa⁻¹
  - The ratio is ~640×, consistent with the quoted ~500× swing.
  - Guzzo's Fiban A1 values (7.11 Pa⁻¹ at 15% RH; 0.002 Pa⁻¹ at 80% RH) are the same order of magnitude.
- **Recommended CFD isotherm:** if the sorbent can be assumed to start from the OH⁻ state (exhaustive regeneration), use Lopez-Marques Eq. 10. Otherwise use Kaneko–Lackner Eq. 48 for carbonate↔bicarbonate cycling (practical moisture swing in humid air). Either needs a water isotherm (Stern or GAB) to supply q_H2O(RH, T). Practical cycles likely run carbonate↔bicarbonate, consistent with Flory's practical capacity (0.56 mmol/g) being well below the IEC.
- The fitted n varies across sources: ~3 (IRA900, OH⁻ basis), 4.6–5.4 (Fiban A1, Kaneko basis), and ~5 (early thermodynamic estimate). Treat n as material-specific and uncertain.

### Gaps
- The Wang 2011 Langmuir parameter values (per RH), and the 2013 PCCP hydration numbers and equilibrium pCO2 table, were not read; the full texts were inaccessible.
- The Lopez-Marques Stern parameters (SI) and the units/dimensional basis of K were not retrieved.
- Shi et al. Joule 2020 (hydration-number mechanism) and Shi et al. Angew. Chem. 2016 ("nanoconfined ion hydration," DOI 10.1002/ange.201507846) could not be read (403).

## 3. Kinetic models and rate data (absorption and humidity-driven release)

### Takeaway
Reported models include:
- intraparticle diffusion in a sphere with a time-varying surface condition (Lopez-Marques, IRA900), with apparent carbon D ≈ 10⁻⁸–10⁻⁷ cm²/s that increases as RH falls
- pseudo-first-order (Lagergren) and water-diffusion analysis (Shi et al. 2017)
- a modified shrinking-core model (Wang/Lackner)

Absorption is diffusion-limited (Da ~ 10⁸). Kinetics speed up as RH falls and slow at high RH. Desorption is limited by H2O uptake/diffusion. Thinner or smaller sorbent is faster.

### Cited Findings
- **Lopez-Marques et al. 2026, IRA900:**
  - Damköhler number Da = k_r/(D/l²) ~ 10⁸, i.e. strongly diffusion-limited.
  - Kinetics fitted with Crank's diffusion-in-a-sphere model with exponentially varying surface concentration (β time constant): q/q_e = 1 − (3D/(βR²))·e^(−βt)·[1 − (βR²/D)^½ cot((βR²/D)^½)] + (6βR²/(Dπ²))·Σ exp(−Dn²π²t/R²)/[n²(n²π² − βR²/D)].
  — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Lopez-Marques Table 2, apparent carbon diffusion coefficient D (× 10⁻⁸ cm²/s), ranges reflecting the particle-size distribution:**

  | RH step | 17 Pa CO2 | 31 Pa CO2 | 67 Pa CO2 |
  |---|---|---|---|
  | 100→71% | 1.0–3.3 | – | 0.52–2.3 |
  | 71→47% | 2.6–5.9 | 4.3–8.8 | 3.9–8.6 |
  | 47→24% | 2.8–6.3 | 5.2–11 | 6.7–15 |
  | 24→10% | 8.2–17 | 18–33 | – |

  D increases as RH falls and as pCO2 rises. The authors attribute this to water clustering and to bicarbonate (3.64 Å hydrated radius) being smaller than carbonate (3.94 Å). — [OSTI](https://www.osti.gov/servlets/purl/3016913)
- **Shi, X.; Li, Q.; Wang, T.; Lackner, K. S. "Kinetic analysis of an anion exchange absorbent for CO2 capture from ambient air." PLoS ONE 2017, 12(6), e0179828. DOI 10.1371/journal.pone.0179828:**
  - **Sorbent:** P-100 membrane (IER powder of 44–74 µm in a PVC binder at 1:1, 100 µm thick), compared with I-200 (SnowPure, polypropylene binder, 640 µm thick).
  - **Model:** Lagergren pseudo-first-order, dq/dt = k(q_e − q), q = q_e(1 − e^(−kt)), R² = 0.98. No k value appears in the text.
  - **Half-time:** P-100-90C (hot-water treated at 90 °C) reached **t½ = 31.8 min** at 30% RH and 400 ppm, ~3× faster than I-200.
  - **Desorption:** dried at dew point −18 °C, then exposed at dew point 15 °C. Equilibrium CO2 was 1900–2000 ppm.
  — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5480984/)
- **Shi et al. 2017 Table 1:** water diffusivity D (×10⁻¹² m²/s), H2O equilibrium time T_w (s), CO2 desorption equilibrium time T_c (s):

  | Sample | D (×10⁻¹² m²/s) | T_w (s) | T_c (s) |
  |---|---|---|---|
  | P-100-90C | 6.503 | 1020 | 1086 |
  | P-100-50C | 2.536 | 1740 | 2462 |
  | P-100-25C | 1.842 | 7200 | 10628 |
  | I-200 | 58.464 | 6300 | 8970 |

  Desorption kinetics are governed mainly by H2O and CO2 diffusion in the sorbent. — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5480984/)
- **Shi et al. 2017 capacity:** charge density ρc = 1.58 mol/kg. Capacity Q∞ = 16.4 L(STP)/kg at 1000 ppm, against an estimate of 17.69 L/kg. — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5480984/)
- **Wang/Lackner modified shrinking-core model:**
  - Applied to ultra-low CO2 with a revolving-bed reactor.
  - Absorption is controlled mostly by intraparticle diffusion.
  - Control shifts from diffusion to chemical reaction as humidity rises.
  - Reducing particles to a few µm avoids rate loss at low temperature.
  - This comes from search snippets of a Wang/Lackner "Thermodynamic and kinetic analysis" paper. Its full citation and parameters were not verified.
  — [ResearchGate listing](https://www.researchgate.net/publication/273193667_A_Moisture_Swing_Sorbent_for_Direct_Air_Capture_of_Carbon_Dioxide_Thermodynamic_and_Kinetic_analysis)
- **Guzzo et al. 2025 breakthrough comparison:** higher humidity appears to slow kinetics and higher temperature speeds them. Fiban A1 fibres were kinetically faster than spherical IRA-900 beads. No rate constants are given (qualitative comparison only). — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- **Flory et al. 2026, A501 in packets:** release into liquid reaches 90% in ~15 min. In air (5 m/s, 15% RH, 25 °C) the drying lag is ~30 min, with 90% loading at ~80 min. τ_air rises with RH and falls with wind speed and temperature. — [OSTI](https://www.osti.gov/servlets/purl/3408687)

### Inferences
- **Diffusion time scale for A501 beads (my estimate):** assume the IRA900 D range carries over (similar chemistry and morphology, as Flory states), with bead radius R ≈ 0.2–0.6 mm. Then R²/D with D ≈ 5e-8 cm²/s gives ~8e3–7e4 s. That is slower than the observed 50 min loading after drying in Flory's packets, so the IRA900 D may underestimate A501. Fit A501 directly if possible.
- **Practical CFD choice:** an LDF with k_LDF ≈ 15/R²·D (Glueckauf), or one fitted to measured t½, with a k that increases as RH falls. Couple it to a separate water-uptake/drying LDF, because CO2 uptake does not start until the sorbent dries.

### Gaps
- No ASU-reported LDF constants for A501 or Excellion were found.
- Shi 2017 S1 Table half-times and the Wang 2011 kinetic half-times were not retrieved.
- No quantitative particle-size scan for ASU resins was found.

## 4. Achievable CO2 product concentration and partial pressure from moisture swing

### Takeaway
Wetting raises the equilibrium pCO2 over the sorbent by ~2 orders of magnitude, quoted as up to ~500×. That takes ~40 Pa (400 ppm) at loading to a few thousand ppm to a few kPa. The product is dilute and humid unless vacuum or steam is used. One reported closed-chamber humid-release equilibrium is 1900–2000 ppm. The Kaneko model is stated to apply up to >10 kPa during desorption.

### Cited Findings
- "Up to 500-fold" increase in CO2 partial pressure on wetting (Flory citing Wang 2011/2013 and Lackner 2009). Guzzo states 500-fold when equilibrated to water activity 1. — [OSTI](https://www.osti.gov/servlets/purl/3408687); [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)
- Wang et al. 2011: wetting raises equilibrium pCO2 by about two orders of magnitude (snippet). — [ResearchGate](https://www.researchgate.net/publication/51234196_Moisture_Swing_Sorbent_for_Carbon_Dioxide_Capture_from_Ambient_Air)
- Kaneko & Lackner: the area of interest runs from a few tens of Pa (absorption) to more than 10 kPa (desorption). — [OSTI](https://www.osti.gov/pages/servlets/purl/1869751)
- Shi et al. 2017: humid desorption (dew point 15 °C) after drying reached an equilibrium of 1900–2000 ppm CO2 in the test loop. — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5480984/)
- Wang 2013 PCCP: the process "generat[es] CO2 with low partial pressures", suited to uses that need low-pressure CO2 gas. — [Semantic Scholar](https://www.semanticscholar.org/paper/Moisture-swing-sorption-for-carbon-dioxide-capture-Wang-Lackner/2dec80f42b5c2c998f4b20c8094e043b800c890d)
- **Flory avoids the gas-phase limit:** release goes into alkaline liquid (10–35 mM carbonate/bicarbonate, pH ~9.75–11). Concentrated gas is reached only by thermal extraction from ~1 M NaHCO3 brine (TEA). — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **Guzzo et al.:** the autothermal vacuum moisture swing (aVMS) evacuates and then strips with low-temperature vacuum steam to raise purity. Its quoted 15:1 H2O:CO2 ratio indicates high water use per CO2. — [MPG](https://pure.mpg.de/rest/items/item_3654004_2/component/file_3654631/content)

### Inferences
- In a closed release chamber, the final pCO2 is set by mass balance between the sorbent's released inventory and the gas void volume, capped by the wet-state isotherm. Larger void volume therefore lowers the product concentration but allows more release. The isotherms above (wet K_eq,eff ~10⁻³ Pa⁻¹) can be used to compute this.

### Gaps
- No ASU paper giving an explicit relation between product pCO2 and chamber/void volume or water vapour pressure was retrieved. Wang 2013 PCCP likely contains the thermodynamic pCO2 versus water-activity relation, but its full text was not accessible.

## 5. Data specific to Purolite A501(P) and other ASU resins

### Takeaway
The only peer-reviewed A501 data come from Flory et al. 2026: ~2 meq/g IEC, 420–1,200 µm beads, high water uptake, 0.56 mmol/g practical capacity, 90% release in ~15 min into liquid, and ~80 min loading at 5 m/s and 15% RH. They also report degradation (NR4⁺ loss, fracturing) over >300 days. No A501 isotherm or intrinsic rate constant was found. IRA900 (Lopez-Marques) is the closest characterized analogue (same polystyrene-DVB/quaternary ammonium chemistry, similar size). Excellion I-200 is the Lackner group's historical membrane.

### Cited Findings
- **A501:**
  - ~2 meq/g (dry), beads ~420–1,200 µm, microporous, stable at pH 9–11.
  - Water uptake 67–75 wt% in Cl⁻ form (Purolite datasheet), with ~30 wt% more in HCO3⁻ form.
  - Practical capacity 0.56 mmol CO2/g (TEA input).
  — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **A501 degradation:** capacity fell to ~25% with biofouling and was partly restored to ~70% by washing. There was NR4⁺ loss and bead fracturing after >300 days outdoors. — [arXiv 2508.04547](https://arxiv.org/abs/2508.04547)
- **Excellion versus A501:** Excellion sheets are more hydrophobic and dry faster, but release CO2 into liquid 3–4× more slowly than A501. — [OSTI](https://www.osti.gov/servlets/purl/3408687)
- **I-200 (Excellion) dimensions:** 640 µm thick, with water diffusivity 5.85e-11 m²/s from the Shi et al. 2017 table. — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5480984/)
- **IRA900 as analogue:** IEC 1.87 mmol/g, K = 324 and n = 2.98 at 25 °C, with D as in Table 2. — [OSTI](https://www.osti.gov/servlets/purl/3016913)

### Inferences
- **A provisional CFD parameter set for A501:**
  - IEC ≈ 2.0 mmol/g as the site density.
  - Isotherm: Lopez-Marques Eq. 10 with IRA900 K and n (OH⁻ basis), or Kaneko Eq. 48 with K_eq,eff ≈ 2.7 Pa⁻¹ dry and ≈ 4e-3 Pa⁻¹ wet (carbonate basis, Excellion-type AEM).
  - Working capacity capped near 0.56 mmol/g to match Flory.
  - All values should be flagged provisional until A501-specific isotherms are measured.

### Gaps
- No A501 or A501P isotherm, Langmuir/Toth fit, LDF constant or diffusion coefficient was found in the peer-reviewed literature.
- The ASU Barbosa (2022) thesis, which may contain wind-tunnel sorbent characterization, was not read.
- Tomaraei et al., ACS Appl. Mater. Interfaces 2025, 17, 53547 (NAU, Wade; IRA900 H2O/CO2 co-sorption, DOI 10.1021/acsami.5c12939) was identified but not read.

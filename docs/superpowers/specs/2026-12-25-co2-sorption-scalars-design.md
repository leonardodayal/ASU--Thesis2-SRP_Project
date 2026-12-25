# CO2 sorption scalars on the single-sheet close-up: design

Date: 2026-12-25. Status: draft for Leo's approval (revised after the builder check: half-loaded start, run order, alpha tolerance).

## Intent and why

The Dec 22 advisor meeting (`SupportingDocuments/Dec22Meeting.md`) asked for the
CFD to carry CO2 (in the gas and adsorbed on the beads), water vapour and
temperature, with a partial-pressure-driven transfer between gas and beads, and
**without changing the flow set-up**. Leo's end goal is to know **how much CO2
the packet absorbs over time**. The thesis (60-100 pages, project ends
2027-02-28) needs a loading curve from the CFD, not just a flow field.

The CFD's contribution over a 0D model: resolve where the CO2 reaches the beads.
The four-sheet runs show that at most 0.06% of the air passes through the
sticks (mean in-stick speed about 0.19 mm/s at 0.2 m/s), so CO2 reaches the
bead cores mostly by diffusion from the boundary layers. The cores may run
starved while the surfaces load.

## Goals

1. Gas fields on the existing close-up: CO2 mass fraction `Y_CO2`, water
   vapour mass fraction `Y_H2O`, temperature `T`.
2. Non-advected bead loadings inside the sticks: `q_CO2`, `q_H2O`
   (mol per kg dry sorbent).
3. A swappable gas-bead exchange routine (equilibrium plus rate), so Justin's
   answer to the 2026-12-25 model question can replace the placeholder
   without restructuring.
4. Two runs:
   - **Slow (real-time) run to 4 s** (Leo, 2026-12-25): bead clock not sped
     up. Reports how much CO2 the three sticks take up in the first 4 s and
     the starting uptake rate. It resolves the start-up, when the gas inside
     the sticks is first drawn down, in real time.
   - **Loading run with a sped-up bead clock**, started from the slow run's
     4 s state: follows loading to 80 min of physical time (the length of
     Justin's Fig. 3 uptake curve).
5. Outputs in physical units: CO2 taken up (mg and mmol, and mmol/g), uptake
   rate, outlet-average CO2 (ppm), capture fraction, field slices of CO2,
   loading and temperature.

## Non-goals

- No change to the flow set-up: same geometry (`input.meas.arcs.*`, 0.74 mm
  seals), grid 540x75x75, slip lateral walls, inlet 0.2 m/s.
- No regeneration (humid release) runs yet; the model structure must allow
  them later (direction-dependent rates already in the placeholder).
- No varying outdoor inlet (temperature, humidity, CO2, pressure history).
  Whether to include it is for the advisor meeting (`Dec17Meeting.md`
  further questions). Constant inlet only.
- No bead swelling or change in permeability with water loading.
- No buoyancy, no variable density. Mass fractions are small, so `incomp`
  with constant density stays valid.

## Anti-goals (would be a failure even if it runs)

- Touching the momentum or pressure solution path for the production flow
  cases, or changing any existing input file's behaviour.
- CO2 not conserved: gas lost must equal CO2 gained by beads plus outflow
  change, to round-off.
- A loading curve whose shape depends on the speed-up factor F.
- Plots in model units.

## Constraints

- Time step: the flow run caps dt* at 5e-5 (25 us). Coupled 80-min run would
  be about 1.9e8 steps: ruled out.
- Scalar-only step limit: CFL 0.8 with peak u* about 2.2 at dx = 0.37 mm gives
  dt* about 1.3e-3 (about 0.67 ms physical).
- Stiff exchange: where the stick core is depleted, gas relaxation can reach
  1e2-1e3 1/s (report section "Recommended model"), comparable to 1/dt.
- Sol: Slurm, scratch at `/scratch/ldayal/srp_benchmark`, Claude submits jobs.
- Restart files are per-rank and need the same partition (`4 3 5`, 60 ranks).
- All sorption parameters are provisional (analogue resins, preprint
  kinetics). The wind-tunnel beads are chloride form, which does not take up
  CO2 (Flory et al. ES&T 2026); the model represents bicarbonate-form A501.

## Approaches considered

| | Approach | Trade-off |
|---|---|---|
| A | **Freeze the flow, speed up the bead clock by F** | Short (about 70k scalar steps for 80 min at F=100), one time loop, mostly existing NGA2 parts. The speed-up must be justified; the F check and the real-time run do that. |
| B | Freeze the flow, step through steady gas states | No speed-up factor, but more code (steady test inside an outer loop) and an outer step to tune. Same answer as A. |
| C | Freeze the flow, march in real time | No assumption beyond frozen flow, but about 7 million scalar steps for 80 min. Too slow for a loading curve; fine for a few seconds. |
| - | Fully coupled flow and scalars | About 1.9e8 steps. Ruled out. |

**Picked (Leo, 2026-12-25): A for the loading curve, plus C as a slow run to
4 s** that reports early uptake and checks A.

Frozen flow assumes bead swelling and heat release do not change the airflow;
state this in the thesis.

## Design (decided parts)

### Frozen flow

- Flow source: the arcs close-up at the recalibrated alpha* 2.978e-8 (the
  value Leo chose, 2026-12-25; not yet verified). A new flow run at that
  alpha, from `input.meas.arcs.active` with only the permeability changed,
  to t* = 0.5, writing its final checkpoint (the solver already writes one at
  the end). This run doubles as the overdue verification of alpha* 2.978e-8
  against 32.8 Pa (needs a matched control, as in `submit_arcs_cal.sh`).
- The sorption run reads that checkpoint (`Restart from`), then never calls
  the momentum or pressure solvers. Velocity is constant.

### Gas transport

- Three NGA2 `scalar_class` instances (or one `multiscalar`), advected by the
  frozen face velocities (constant density, so `rhoU = U`).
- Inlet: Dirichlet values (constant). Outlet: outflow (zero gradient).
  Lateral slip walls and immersed walls: zero flux (scalar mask from
  `cfg%VF`, as the class already does).
- Molecular diffusivities, nondimensionalised by `L_ref U_ref = 0.02 m2/s`:
  CO2 1.6e-5 m2/s -> 8.0e-4; H2O 2.5e-5 -> 1.25e-3; heat (air) 2.2e-5 ->
  1.1e-3.
- Inside the sticks, effective diffusivity, set through the per-cell `diff`
  array weighted by the fractional mask `chi_p`.

### Exchange (placeholder, swappable)

From `reports/Moisture swing sorbent kinetics models.md`, "Recommended model":

- Partial pressures: `p_i = Y_i (M_air / M_i) P_abs` with `P_abs` constant.
- CO2 equilibrium: Kaneko theta isotherm (carbonate-referenced; Leo,
  2026-12-25, because humid regeneration leaves the resin as carbonate,
  theta = 1/2, not empty):
  `theta = (K_eff p_CO2/4) [sqrt(1 + 4/(K_eff p_CO2)) - 1] + 1/2`,
  `theta = q_CO2/[A]`, between 1/2 (all carbonate) and 1 (all bicarbonate),
  with `K_eff(T, q_H2O) = K_ref (q_H2O/q_H2O,ref)^(-n) exp[(dH/R)(1/T - 1/T_ref)]`
  using the current water loading. K_ref and n are the consistent Kaneko-basis
  pair from Guzzo, Wade & Schulze (CEJ 2025, Fiban A1); the n of about 3 belongs
  to the IEC-capped form and is not used.
- Water equilibrium: GAB in local RH and T.
- Rates: LDF per species, k switched by direction (uptake vs release).
- Exact exponential update of q each step; the gas loses exactly the moles the
  beads gain (`S_i = -rho_b dq_i/dt`), clipped so gas Y stays >= 0.
- Heat: sorption heat of CO2 and water released into T.
- All of this in one new module (e.g. `src/sorption.f90`) with a single entry
  point that takes local `(p_CO2, p_H2O, T, q_CO2, q_H2O, dt)` and returns new
  loadings and the heat released. Nothing else in the code knows the model.

Provisional parameters (from the report): [A] 2.0 mmol/g; K_ref 7.1 1/Pa at
25 C and 15% RH (q_H2O,ref = GAB loading at 15% RH, 25 C); n = 5.4; affinity
dH about -31 kJ/mol; GAB Fiban A1 (q_m
6.1 mmol/g, b 8.2, k 0.76); k_CO2 5.1e-4 / 4.0e-4 1/s (uptake/release);
k_H2O 1.4e-3 / 4.5e-4 1/s (drying/wetting), not rescaled for bead size
(the rates are for 640-800 um IRA900; A501 is 420-1,200 um, so the
(R_ref/R)^2 correction is unknown and the rates stay provisional); water
sorption heat about 50 kJ/mol; bed density 210 kg/m3 dry.

At 420 ppm and 15% RH these give theta of about 0.998 at equilibrium, so the
placeholder can take up at most about 1.0 mmol/g. Justin measured 0.43-0.5
mmol/g (Fig. 3), so the placeholder probably over-predicts final loading by
about 2 times. That is expected from analogue parameters and is a
calibration target, not a reason to change the structure.

### Speed-up factor F

- Every solid storage capacity is divided by F: bead loadings evolve with
  `dq/dt_sim = F k (q* - q)`, the gas sink stays `rho_b k (q* - q)`, and the
  solid heat capacity in the T equation is divided by F. Physical time of the
  loading is `t_phys = F t_sim`.
- Gas-side storage and transport are not scaled.
- F = 1 is the slow run. Production F = 100; check run F = 50.
- Start-up: inside the sticks the sink (`rho_b k [A]`, about 0.2 mol/m3/s)
  can empty the local gas CO2 (about 0.017 mol/m3) in under 0.1 s, while
  diffusion refills it over about 1 s. With unscaled gas and a sped-up bead
  clock, that start-up would be stretched to F times its real length. So the
  sped-up runs restart from the slow run's 4 s state (gas fields and
  loadings), and the start-up is computed only in real time.
- Valid while gas diffusion into the stick core (about 1 s for a 1.9 mm half
  thickness) stays well below the sped-up bead times (1/(F k): about 20 s for
  CO2, 7 s for drying at F = 100).

### Runs

1. Flow run at alpha* 2.978e-8 plus control (verification + checkpoint).
   Acceptance: net drop within 5% of 32.8 Pa (p* 681.1). If it misses, the
   sorption work still goes ahead on this flow field (it is a set-up to test
   the CO2 design; Leo, 2026-12-25) and the miss is recorded; alpha is refitted
   later. Submitted 2026-12-25 as `5129927`.
2. Slow run: F = 1 from the frozen flow to 4 s physical (t* = 8, about 6,000
   scalar steps). Writes its final state (gas fields and loadings).
3. Loading run: F = 100 from the slow run's 4 s state to 80 min physical
   (t_sim about 48 s, t* about 96, about 70,000 scalar steps).
4. Check run: F = 50 from the same 4 s state, to at least 20 min physical.

### Acceptance checks

- Conservation: CO2 in - CO2 out - gas inventory change = bead uptake,
  relative error below 1e-6 over each run.
- Passive limit: bed density 0 gives uniform inlet CO2 everywhere.
- 0D check: a single cell with fixed gas reproduces the analytic LDF curve.
- Speed-up check: F = 50 and F = 100 uptake curves in physical time agree
  within 2% over the overlap.
- Hand-over check: the F = 100 uptake rate just after the restart matches the
  slow run's rate at 4 s within 5%.
- Scalar CFL respected; q_CO2 stays within [[A]/2, [A]] and q_H2O >= 0.

## Calls made in this design (Leo to check)

1. Constant inlet: 420 ppm CO2, 25 C, 15% RH (Justin's Fig. 3 conditions),
   `P_abs` = 101.325 kPa. Tempe is about 97 kPa; Samantha was asked about
   tunnel conditions.
2. Initial bead state: half loaded, q_CO2 = [A]/2 = 1.0 mmol/g (all
   carbonate, as after humid regeneration; Leo, 2026-12-25), with q_H2O in
   equilibrium with inlet humidity ("regenerated and already dried"). This
   isolates CO2 uptake. A wet start, which would reproduce the 30-min drying
   lag in Fig. 3, is a second case.
3. Initial gas: inlet values everywhere.
4. Stick void fraction 0.4, Bruggeman effective diffusivity `eps^1.5 D`.
5. Gas storage inside sticks not weighted by void fraction (gas storage only
   affects the first second).
6. Bead-side resistance (LDF) lumps film and intraparticle resistance; the
   CFD resolves only the stick-scale gas transport.
7. One temperature field (local thermal equilibrium between gas and beads).
8. F = 100 production, F = 50 check.
9. Rates not rescaled for bead size (see parameters).

## Left to the builder

- `scalar_class` x3 vs `multiscalar`; implicit diffusion or not.
- How the frozen-flow mode is switched on (input flag in `simulation.f90`
  vs a separate driver), provided existing inputs behave unchanged.
- Point-implicit vs exponential treatment of the gas sink, given the
  stiffness above.
- Monitor file layout and Ensight fields, plotting scripts (physical units).
- Partition and wall-time settings for the Sol jobs.

## Rough sense of the 4 s result

At the placeholder values the three sticks (about 3.3e-6 m3 of bed, about
0.7 g dry) take up at most about 3.5e-7 mol/s from a half-loaded start (LDF
driving force about 1 mmol/g), less once the stick cores run short of CO2.
Over 4 s that is of the order of 1 umol (tens of micrograms), about 0.2% of
the remaining capacity, while
about 5e-6 mol/s of CO2 flows through the domain. The slow run gives the
starting rate and where the cores starve; the loading curve needs run 3.

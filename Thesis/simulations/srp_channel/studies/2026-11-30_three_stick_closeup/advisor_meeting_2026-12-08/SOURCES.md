# Sources for the separator-jet conclusion (2026-12-08)

Two kinds of source: the project's own data and runs, and the published methods the CFD relies on. Paths are relative to the repository root.

## 1. Project data and evidence

### Measurements (Ramesh's wind tunnel)
- Fully packed packet, pressure drop vs speed (2026-12-01). This gives the 32.8 Pa at 0.2 m/s target.
  - `SupportingDocuments/PhysicalMeasurments/fully_packed_2026-12-01/pressure_drop_fully_packed_2026-12-01_raw.csv`
  - Fit: `.../fully_packed_2026-12-01/fully_packed_fit.md`
  - Local only, not committed: the email, the FlexDAC slides, the photos and the xlsx.
- MT125 mesh, two layers (August run, sent 2026-10-19). Source of the 10.4 Pa mesh share.
  - `SupportingDocuments/PhysicalMeasurments/mt_125_micron_two_layer_raw.csv`
  - `MT 125 micron Mesh dP data RK 10:19.pdf`
- Packed filter, 2026-11-05:
  - `pressure_drop_filter_2026-11-05_raw.csv`
  - `nov5_packed_filter_fit.md`
- Mesh openness: `Mesh Openness Analysis - AUDACity report FY2023-Q3.pdf`

### Geometry and correspondence
These give the pocket width, the 2 mm seals and the stick thickness.
- `SupportingDocuments/PhysicalMeasurments/geometry_and_calibration_request_2026-11-02.pdf`
- `SupportingDocuments/PhysicalMeasurments/experimental_geometry_followup_2026-11-06_to_2026-11-09.pdf`
- `SupportingDocuments/PhysicalMeasurments/pressure_drop_email_thread_2026-10-19_to_2026-11-05.pdf`
- Summary with evidence labels: `SupportingDocuments/EVIDENCE_SUMMARY.md`
- Advisor feedback: `SupportingDocuments/Nov16Meeting.md`, `SupportingDocuments/Nov30Meeting.md`

### Project background
- `SupportingDocuments/Ultra-low energy DAC for load management.pdf`
- `SupportingDocuments/PhysicalMeasurments/Progress Report_ASU_Vermaas_EE0009274_FY2023-Q3 1.0.pdf`
- `SupportingDocuments/PhysicalMeasurments/Milestone 2.1.pdf`

### CFD runs (Sol job IDs)
Inputs and results: `Thesis/simulations/srp_channel/studies/2026-11-30_three_stick_closeup/README.md`

| Case | Job | Result |
|---|---|---|
| Measured sticks, thin seal | 3416058 | net p* 720.3, i.e. 34.7 Pa (+5.8%); jets 1.7–1.9× |
| Measured sticks, flush seal | 3416059 | net p* 832.4, i.e. 40.1 Pa; no jets (1.21×) |
| Measured sticks, pinched seal | 3416060 | net p* 725.6, i.e. 34.9 Pa; jets 2.0–2.1× |
| Pinched seal, refined grid (ny150) | 3399831 | −1.3% vs ny75 |
| Old geometry: flat sticks, flush full-depth walls (G1) | 3398851 | u = 1.21 inside the sticks; wake 0.48 |

- Solver verification and the GCI study: `Thesis/simulations/srp_channel/studies/2026-11-11_eight_stick_gci/`
- Running record: `Thesis/project_execution_log.md`
- Explanation: `study_guide/jet_study_guide.tex`
- Archived 3D fields (SSD): `/Volumes/AppleONLY/ThesisData/ASU--Thesis2-SRP_Project/2026-11-30_three_stick_closeup/` (reorganized 2026-12-14 into `<category>/<run>_<job>/`; formerly `three_stick_closeup/`)

## 2. Published methods

Check each citation against the publisher before it goes into the thesis.

### Solver
- NGA2 code: O. Desjardins, https://github.com/desjardi/NGA2. Local copy in `NGA2/`.
- Desjardins, O., Blanquart, G., Balarac, G., Pitsch, H. (2008). High order conservative finite difference scheme for variable density low Mach number turbulent flows. *Journal of Computational Physics*, 227(15), 7125–7159. This is the discretisation NGA is built on.
- Falgout, R. D., Yang, U. M. (2002). hypre: A library of high performance preconditioners. In *Computational Science — ICCS 2002*, Lecture Notes in Computer Science 2331, 632–641. Springer. This is the pressure solver.

### Porous-medium (Darcy–Forchheimer) model for the sticks and mesh
- Darcy, H. (1856). *Les fontaines publiques de la ville de Dijon*. Victor Dalmont, Paris.
- Forchheimer, P. (1901). Wasserbewegung durch Boden. *Zeitschrift des Vereines Deutscher Ingenieure*, 45, 1782–1788.
- Ergun, S. (1952). Fluid flow through packed columns. *Chemical Engineering Progress*, 48(2), 89–94.
- Whitaker, S. (1986). Flow in porous media I: A theoretical derivation of Darcy's law. *Transport in Porous Media*, 1, 3–25.
- Nield, D. A., Bejan, A. *Convection in Porous Media*. Springer. A general reference text.
- Idelchik, I. E. *Handbook of Hydraulic Resistance*. A standard reference for pressure loss through screens and grids, i.e. the mesh.

### Verification and grid convergence
- Roache, P. J. (1994). Perspective: A method for uniform reporting of grid refinement studies. *Journal of Fluids Engineering*, 116(3), 405–413.
- Celik, I. B., Ghia, U., Roache, P. J., Freitas, C. J., Coleman, H., Raad, P. E. (2008). Procedure for estimation and reporting of uncertainty due to discretization in CFD applications. *Journal of Fluids Engineering*, 130(7), 078001.
- Richardson, L. F. (1911). The approximate arithmetical solution by finite differences of physical problems involving differential equations. *Philosophical Transactions of the Royal Society A*, 210, 307–357.
- White, F. M. *Viscous Fluid Flow*. McGraw-Hill. The Poiseuille wall benchmark.

### Where the jet explanation comes from
The jet and blockage argument rests on mass conservation. With 84% of the cross-section open, the mean speed through the sticks is 1/0.84 ≈ 1.19× the inflow speed. Flow takes the lower-resistance path past thin tips and through gaps. The evidence for this explanation is the CFD comparison itself (section 1), not a published result.

# Advisor meeting, 2026-12-08: separator-jet conclusion

Everything for the meeting is in this folder. The slides, PDF and images are kept local (ignored by git). The scripts that make them are committed.

- `separator_jets_conclusion_2026-12-08.pptx`: 14-slide deck with speaker notes. `.pdf` is the same deck exported from Keynote.
- `figures/`: longitudinal (x-y) velocity contours used in the deck.
  - `figures/configuration_schematics/`: small sketches of each wall and stick configuration (stick outline, wall depth, and whether there are thin tips, gaps or a flush seal). `configurations_overview.png` shows all seven side by side. The `icon_*.png` versions have no text and are used on the slides. Made by `scripts/render_schematics.py`.
  - `g1_ellipse_thin_jets_xy_t1.png`: production G1, elliptical sticks with thin separators (jets).
  - `g1_four_panel_shape_depth_xy_t1.png`: ellipse vs flat sticks, thin vs full-depth walls.
  - `g1_flatfull_flush_xy_t1.png`: flat sticks with flush full-depth walls (no jets).
  - `measured_geometry_seal_xy_t05.png`: measured sticks, tapered thin seal, pinched thin seal and flush seal.
- `cross_sections/`: y-z slices of streamwise velocity at x = 1.0, 1.95, 1.98, 2.0, 2.02, 2.06, 2.1, 2.2, 2.5 and 2.9.
  - `overviews_all_stations/xsec_overview_<case>.png`: all ten stations for one case (`ellipse_thin`, `flat_flush`, `meas_thinseal`, `meas_pinched`, `meas_fullseal`).
  - `old_geometry_ellipse_vs_flush/xsec_compare_g1_x<X>.png`: elliptical thin walls vs flat flush walls at one station (G1, t*=1).
  - `measured_thin_vs_flush_seal/xsec_compare_measured_x<X>.png`: measured sticks, thin seal vs flush seal at one station (t*=0.5).
- `SOURCES.md`: data sources, run IDs and method references.
- `scripts/`: render and deck scripts. Run them with the study directory as the first argument. They need the local `paraview_data/` runs. The deck needs `pptxgenjs`.

## Conclusion shown

1. The solver is verified: mass conservation, the Poiseuille wall benchmark, pressure-solver independence and row-by-row Darcy consistency.
2. The jets are set by the geometry. Elliptical sticks with thin walls give 2.2× inlet speed. Flat sticks with flush walls give uniform flow at 1.2×, which is the blockage speed-up (1/0.84), with slow wakes behind the walls.
3. Measured 5 g sticks, field reruns `3416058`-`3416060` at t*=0.5:
   - Thin (0.74 mm) seal: jets of 1.7-2.1× (pinched ends are the worst case).
   - Flush seal: none (1.17×, wake 0.71).

   The seal depth therefore decides the jets in the real device.
4. Pressure drop with the measured geometry: 34.7-34.9 Pa (thin seal) and 40.1 Pa (flush seal), against the measured 32.8 Pa at 0.2 m/s.

const pptxgen = require("pptxgenjs");
const { applyTheme } = require("/Users/leonardodayal/.claude/skills/synced/002a0a74-c5e9-4d74-91f6-e5fa78c2af1f_fcaf043f-64b7-4a21-9ca1-65b0f338948c/pptx/scripts/apply_theme.js");

const D = "/Users/leonardodayal/Documents/Github/ASU--Thesis2-SRP_Project/Thesis/simulations/srp_channel/studies/2026-11-30_three_stick_closeup/advisor_meeting_2026-12-08";
const OUT = D + "/separator_jets_conclusion_2026-12-08.pptx";

// Slate for the setup, flow-red accent for jets, teal for "verified / fixed".
const THEME = {
  name: "SRP close-up",
  headFontFace: "Cambria",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "1F2A36", lt1: "FFFFFF", dk2: "2E4057", lt2: "EEF2F6",
    accent1: "C0392B", accent2: "1A8A7A", accent3: "5B7A99", accent4: "E8A33D",
    accent5: "8E9AAF", accent6: "3B5B7A", hlink: "1A8A7A", folHlink: "5B7A99",
  },
};
const HEX = THEME.colors;

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.33 x 7.5
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
pres.title = "Separator jets in the three-stick close-up";
pres.author = "Leonardo Dayal";
const C = pres.SchemeColor;

pres.defineSlideMaster({
  title: "DARK",
  background: { color: C.text2 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.8, y: 2.2, w: 11.7, h: 1.6, fontSize: 40, bold: true, color: C.background1, valign: "bottom", align: "left" }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.8, y: 4.0, w: 11.7, h: 2.2, fontSize: 18, color: C.background2, valign: "top" }, text: "" } },
  ],
});
pres.defineSlideMaster({
  title: "CONTENT",
  background: { color: C.background1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 0.35, w: 12.1, h: 0.9, fontSize: 32, bold: true, color: C.text2, valign: "middle" }, text: "" } },
  ],
  slideNumber: { x: 12.4, y: 7.0, w: 0.6, h: 0.3, fontSize: 10, color: "8E9AAF" },
});

function txt(slide, text, o) { slide.addText(text, Object.assign({ isTextBox: true, fontSize: 16, color: C.text1, valign: "top", margin: 0 }, o)); }
function badge(slide, x, y, label, color) {
  slide.addShape(pres.shapes.OVAL, { x, y, w: 0.55, h: 0.55, fill: { color }, line: { color } });
  slide.addText(label, { isTextBox: true, x, y, w: 0.55, h: 0.55, fontSize: 16, bold: true, color: C.background1, align: "center", valign: "middle", margin: 0 });
}
function card(slide, x, y, w, h) { slide.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.08, fill: { color: C.background2 }, line: { color: C.background2 } }); }
function stat(slide, x, y, w, big, small, color) {
  txt(slide, big, { x, y, w, h: 0.8, fontSize: 40, bold: true, color, fontFace: THEME.headFontFace });
  txt(slide, small, { x, y: y + 0.82, w, h: 0.8, fontSize: 14, color: C.text2 });
}

const SCH = D + "/figures/configuration_schematics/";
const ICON_LABEL = { ellipse_thin: "Elliptical sticks, thin wall", flat_thin: "Flat sticks, thin wall", ellipse_full: "Elliptical, full-depth wall",
  flat_flush: "Flat sticks, flush wall", meas_thinseal: "Measured, thin seal", meas_pinched: "Measured, pinched", meas_fullseal: "Measured, flush seal" };
function icon(slide, key, x, y, h, label) {
  const w = h * 240 / 450;
  slide.addImage({ path: SCH + "icon_" + key + ".png", x, y, w, h, altText: "Schematic: " + ICON_LABEL[key], objectName: "icon " + key });
  if (label) txt(slide, ICON_LABEL[key], { x: x - 0.35, y: y + h + 0.05, w: w + 0.7, h: 0.5, fontSize: 10, color: "5B7A99", align: "center" });
}

// 1. Title
pres.addSection({ title: "Conclusion" });
let s = pres.addSlide({ masterName: "DARK", sectionTitle: "Conclusion" });
s.addText("Separator jets in the three-stick close-up", { placeholder: "title" });
s.addText([
  { text: "Conclusion: the jets come from the geometry, not the solver; for the real device the seal depth decides", options: { breakLine: true } },
  { text: "Leonardo Dayal  ·  advisor meeting, 8 December 2026", options: { fontSize: 14 } },
], { placeholder: "body" });
s.addNotes("One-sentence version: the fast streaks behind the separators are a consequence of the modelled geometry, not a numerical error. With the measured stick shape, whether jets form depends on how deep the seal is: a thin seal leaves open pockets beside it and the jets return; a seal flush with the stick faces removes them. The pressure drop is within about 6% of the experiment.");

// 2. Bottom line
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Conclusion" });
s.addText("Bottom line", { placeholder: "title" });
const cards = [
  ["1", HEX.accent2, "Solver is verified", "Mass conserved to 1e-14, walls match an exact channel-flow solution to 0.09%, two pressure solvers agree, every stick row obeys Darcy's law."],
  ["2", HEX.accent1, "Jets come from geometry", "Change only the geometry and the jets appear or vanish. With the measured sticks, a thin seal still gives 1.7–2.1× jets; a flush seal gives none."],
  ["3", HEX.accent6, "Pressure drop matches", "With the measured 5 g stick shape the CFD gives 34.7 Pa at 0.2 m/s against the measured 32.8 Pa: within 6%, before any tuning."],
];
cards.forEach(([n, col, head, body], i) => {
  const x = 0.6 + i * 4.1;
  card(s, x, 1.6, 3.8, 4.1);
  badge(s, x + 0.35, 1.95, n, col);
  txt(s, head, { x: x + 0.35, y: 2.75, w: 3.1, h: 0.9, fontSize: 22, bold: true, color: C.text2, fontFace: THEME.headFontFace });
  txt(s, body, { x: x + 0.35, y: 3.75, w: 3.1, h: 2.6, fontSize: 16 });
});
s.addNotes("Three messages. (1) The numerical method is not the cause; we tested it directly. (2) The jets follow the geometry. For the measured sticks the remaining switch is the seal depth: thin seal, jets; flush seal, none. (3) The pressure drop with the measured geometry already lands close to the experiment.");

// 3. What we saw
pres.addSection({ title: "Evidence" });
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Evidence" });
s.addText("What we saw: fast streaks behind every separator", { placeholder: "title" });
icon(s, "ellipse_thin", 7.95, 1.6, 1.9, false);
s.addImage({ path: D + "/figures/g1_ellipse_thin_jets_xy_t1.png", x: 0.6, y: 1.4, w: 7.2, h: 7.2 * 784 / 1190, altText: "x-velocity contour with streamlines, elliptical sticks with thin separators, showing red jets behind each separator" });
stat(s, 9.2, 1.6, 3.6, "2.2×", "inlet speed just behind each separator", HEX.accent1);
stat(s, 9.2, 3.3, 3.6, "65%", "of the flow within 0.02 of the walls (uniform flow: 32%)", HEX.accent1);
txt(s, "G1 production run, elliptical sticks 6 mm thick, 0.02-deep separators, t* = 1.", { x: 9.2, y: 5.2, w: 3.6, h: 1.0, fontSize: 12, color: "5B7A99" });
s.addNotes("Production G1 run. Air speeds up to 2.2 times inlet just behind each separator and the streaks persist far downstream. Two thirds of the flow passes within 0.02 of the walls. The question was whether this is a solver bug or a consequence of the setup.");

// 4. Solver verified
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Evidence" });
s.addText("The solver passes every independent check", { placeholder: "title" });
const checks = [
  ["Mass conservation", "Inflow equals outflow to 1e-14; divergence ≤ 1e-8 in every run."],
  ["Walls: exact channel-flow benchmark", "Separators alone form three channels; pressure gradient and profile converge at 2nd order to 0.09% of the exact solution."],
  ["Pressure-solver independence", "PCG and Galerkin PFMG give the same answer; a wall-face bug found here was fixed and shown not to affect production."],
  ["Local Darcy consistency", "Each row through a stick carries the flow Darcy's law predicts for its thickness (within 5–15%)."],
];
checks.forEach(([h, b], i) => {
  const y = 1.55 + i * 1.3;
  badge(s, 0.7, y + 0.05, "✓", HEX.accent2);
  txt(s, h, { x: 1.5, y, w: 10.8, h: 0.45, fontSize: 20, bold: true, color: C.text2 });
  txt(s, b, { x: 1.5, y: y + 0.48, w: 10.8, h: 0.7, fontSize: 16 });
});
s.addNotes("If the jets were a solver problem, at least one of these would fail. Mass is conserved to machine precision; the separators reproduce an analytic Poiseuille solution; switching pressure solvers changes nothing; and the flow through each row of the stick is exactly what Darcy's law gives for that row's thickness. The thin rows near the seals carry more flow simply because they are thin.");

// 4b. Configurations
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Evidence" });
s.addText("The configurations we compared", { placeholder: "title" });
s.addImage({ path: SCH + "configurations_overview.png", x: 0.6, y: 1.45, w: 12.1, h: 12.1 * 813 / 2505, altText: "Top-view schematics of the seven stick and wall configurations, to scale" });
txt(s, "The first four use the provisional G1 dimensions (same stick area); the last three use the measured 5 g packet. Only the stick outline and the wall depth change between them.", { x: 0.6, y: 5.75, w: 12.1, h: 0.8, fontSize: 15 });
s.addNotes("Top view of one separator between two sticks, drawn to scale. Two ways for air to bypass the porous medium: a thin tip, where the stick thins towards the seal, and an open gap, where the wall is shallower than the stick end. Every configuration with either feature shows jets; the two flush cases show none.");

// 5. Geometry tests
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Evidence" });
s.addText("Changing only the geometry removes the jets", { placeholder: "title" });
s.addImage({ path: D + "/figures/g1_four_panel_shape_depth_xy_t1.png", x: 0.6, y: 1.35, w: 7.9, h: 7.9 * 1365 / 1950, altText: "Four-panel x-velocity: ellipse and flat sticks with thin and full-depth separators" });
s.addTable([
  [{ text: "Case", options: { bold: true, color: C.background1, fill: { color: C.text2 } } }, { text: "Peak u", options: { bold: true, color: C.background1, fill: { color: C.text2 }, align: "center" } }, { text: "Near-wall share", options: { bold: true, color: C.background1, fill: { color: C.text2 }, align: "center" } }],
  ["Ellipse, thin walls", { text: "2.23", options: { align: "center", color: C.accent1, bold: true } }, { text: "0.65", options: { align: "center" } }],
  ["Flat, thin walls", { text: "1.66", options: { align: "center" } }, { text: "0.42", options: { align: "center" } }],
  ["Ellipse, full-depth walls", { text: "jets move beside walls", options: { align: "center" } }, { text: "0.65", options: { align: "center" } }],
  ["Flat, flush walls", { text: "1.20", options: { align: "center", color: C.accent2, bold: true } }, { text: "0.30", options: { align: "center", color: C.accent2, bold: true } }],
], { x: 8.8, y: 1.5, w: 4.0, colW: [1.8, 1.1, 1.1], fontSize: 13, color: C.text1, border: { type: "solid", pt: 0.5, color: "C9D3DD" }, rowH: 0.5 });
["ellipse_thin", "flat_thin", "ellipse_full", "flat_flush"].forEach((k, i) => icon(s, k, 8.95 + i * 1.0, 5.25, 1.1, false));
["Ellipse thin", "Flat thin", "Ellipse full", "Flat flush"].forEach((l, i) => txt(s, l, { x: 8.75 + i * 1.0, y: 6.4, w: 1.0, h: 0.3, fontSize: 10, color: "5B7A99", align: "center" }));
txt(s, "Uniform flow gives a near-wall share of 0.32. Same stick area, permeability and grid in all four runs.", { x: 8.8, y: 4.3, w: 4.0, h: 0.8, fontSize: 12, color: "5B7A99" });
s.addNotes("Four runs that differ only in geometry. Flat ends of equal area cut the jets from 2.2 to 1.6; making the separators as deep as the stick removes them completely. For ellipses, deeper walls only move the jets alongside the wall, because the low-resistance path is the taper itself. Same solver, same grid: only geometry changed, and the jets follow the geometry.");

// 6. Flush case
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Evidence" });
s.addText("Flush walls: uniform flow and ordinary wakes", { placeholder: "title" });
icon(s, "flat_flush", 7.95, 1.6, 1.9, false);
s.addImage({ path: D + "/figures/g1_flatfull_flush_xy_t1.png", x: 0.6, y: 1.4, w: 7.2, h: 7.2 * 784 / 1190, altText: "x-velocity contour for flat sticks with flush full-depth separators: uniform flow, slow wakes behind walls" });
stat(s, 9.2, 1.5, 3.6, "< 1%", "velocity variation inside the sticks (1.209–1.221): equal path length, equal flow", HEX.accent2);
stat(s, 9.2, 3.2, 3.6, "1 / 0.84", "= 1.19: walls block 16% of the section, so all sticks speed up evenly — not a jet", HEX.accent2);
stat(s, 9.2, 4.9, 3.6, "0.48", "behind each wall: a slow wake, the opposite of the elliptical case", HEX.accent2);
s.addNotes("Row-by-row check confirms the model is truly flush: every row crosses the full stick depth right up to the wall. Inside the sticks the velocity is flat to within 1 percent. It is 1.2 rather than 1.0 because the walls block 16 percent of the cross-section, so mass conservation pushes the same flow through 84 percent of the area. Behind the walls the air is slow, an ordinary wake. Rounded corners in the outline are a plotting artefact of the coarse grid.");

// 7-8. Cross-sections
pres.addSection({ title: "Cross-sections" });
[["xsec_overview_ellipse_thin.png", "Cross-sections, elliptical sticks: jets form at the walls", "Red bands appear at every wall from x ≈ 1.98, peak at 2.2× by x = 2.06, and persist past x = 2.5.", "ellipse_thin"],
 ["xsec_overview_flat_flush.png", "Cross-sections, flush walls: flow stays uniform", "Through the sticks the section is one flat colour (1.2×); the walls leave slow blue wakes that fade by x = 2.9.", "flat_flush"]].forEach(([f, t, cap, k]) => {
  s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Cross-sections" });
  s.addText(t, { placeholder: "title" });
  icon(s, k, 0.75, 1.9, 2.4, true);
  s.addImage({ path: D + "/cross_sections/overviews_all_stations/" + f, x: 2.1, y: 1.35, w: 10.6, h: 10.6 * 988 / 2210, altText: "y-z cross-sections of streamwise velocity at ten x stations" });
  txt(s, cap + "  Sticks are straight in z, so each section is a set of horizontal bands. Stations x = 1.0 to 2.9; same colour scale on both slides.", { x: 0.6, y: 6.85, w: 11.6, h: 0.5, fontSize: 13, color: "5B7A99" });
  s.addNotes("Slices across the channel at x = 1.0 (inlet), 1.95, 1.98, 2.0 (stick centre), 2.02, 2.06, 2.1, 2.2, 2.5 and 2.9. Individual side-by-side comparisons for each station are in the cross_sections folder.");
});

// 9. Measured geometry
pres.addSection({ title: "Measured geometry" });
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Measured geometry" });
s.addText("With the measured stick shape, CFD is within 6% of experiment", { placeholder: "title" });
txt(s, "Pressure drop at 0.2 m/s (Pa)", { x: 0.6, y: 1.5, w: 7.6, h: 0.4, fontSize: 16, bold: true, color: C.text2 });
[["Measured (5 g packet)", 32.8, HEX.dk2], ["CFD tapered, thin seal", 34.7, HEX.accent2], ["CFD pinched, thin seal", 34.9, HEX.accent2],
 ["CFD pinched, 2× finer grid", 34.5, HEX.accent2], ["CFD tapered, full seal", 40.1, HEX.accent4]].forEach(([lab, v, col], i) => {
  const y = 2.2 + i * 0.9, x0 = 3.3, scale = 4.0 / 45;
  txt(s, lab, { x: 0.6, y, w: 2.6, h: 0.6, fontSize: 14, valign: "middle", align: "right" });
  s.addShape(pres.shapes.RECTANGLE, { x: x0, y: y + 0.05, w: v * scale, h: 0.5, fill: { color: col }, line: { color: col }, objectName: "bar " + lab });
  txt(s, v.toFixed(1), { x: x0 + v * scale + 0.1, y, w: 0.9, h: 0.6, fontSize: 15, bold: true, valign: "middle", color: col });
});
s.addShape(pres.shapes.LINE, { x: 3.3 + 32.8 * 4.0 / 45, y: 2.1, w: 0, h: 4.5, line: { color: HEX.dk2, width: 1, dashType: "dash" } });
const mg = [
  ["End shape barely matters", "Tapered vs pinched: under 1%."],
  ["Seal depth matters most", "Thin vs full-depth seal: 16%."],
  ["Resolution is adequate", "Twice the cross-stream cells: −1.3%."],
];
mg.forEach(([h, b], i) => {
  const y = 1.6 + i * 1.5;
  card(s, 8.6, y, 4.2, 1.3);
  txt(s, h, { x: 8.85, y: y + 0.18, w: 3.8, h: 0.45, fontSize: 18, bold: true, color: C.text2 });
  txt(s, b, { x: 8.85, y: y + 0.68, w: 3.8, h: 0.5, fontSize: 15 });
});
s.addNotes("Measured geometry from Ramesh: 3.81 mm thick at the centre, about 3.175 mm near the seals, 10.5 mm tall, 2 mm seals, 5 g fill. Permeability from a simple 1D fit of the new pressure series, no tuning against the CFD. Thin-seal runs land at 34.7 to 34.9 Pa against the measured 32.8. The seal depth is the largest remaining uncertainty. ");

// 9b. Seal decides the jets
s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Measured geometry" });
s.addText("With the measured sticks, the seal depth decides the jets", { placeholder: "title" });
s.addImage({ path: D + "/figures/measured_geometry_seal_xy_t05.png", x: 0.6, y: 1.35, w: 12.1, h: 12.1 * 623 / 2530, altText: "x-velocity for measured sticks: tapered thin seal, pinched thin seal, and flush full-depth seal" });
[["1.7–1.9×", "behind a thin (0.74 mm) seal: open gaps beside it feed a jet", HEX.accent1, 0.6, "meas_thinseal"],
 ["2.1×", "worst case: ends pinching to the seal line", HEX.accent1, 4.75, "meas_pinched"],
 ["1.17×", "flush seal: uniform flow, slow wake behind the wall (0.71)", HEX.accent2, 8.9, "meas_fullseal"]].forEach(([b, t, col, x, k]) => { icon(s, k, x, 4.6, 1.5, false); stat(s, x + 1.0, 4.55, 2.95, b, t, col); });
txt(s, "Peak u at x = 2.04–2.06; t* = 0.5; 540×75×75 grid with every wall face on a cell face. Jets decay to the inlet speed by x ≈ 2.6–2.9.", { x: 0.6, y: 6.55, w: 12.1, h: 0.5, fontSize: 12, color: "5B7A99" });
s.addNotes("Same measured sticks, only the seal changes. With a thin seal the sticks are 3.8 mm thick but the seal only 0.74 mm deep, so there are open pockets on both sides of it where the air bypasses most of the porous medium; that feeds a jet of about 1.7 to 2.1 times inlet. If the seal fills the full stick depth, the flow is uniform and there is only a wake. So the key physical measurement is the real seal depth and profile.");

// 9c. Measured cross-sections
[["xsec_overview_meas_thinseal.png", "Cross-sections, measured sticks with thin seal", "Jet bands at each wall from x ≈ 2.0, peak about 2× at x = 2.04, gone by x = 2.9.", "meas_thinseal"],
 ["xsec_overview_meas_fullseal.png", "Cross-sections, measured sticks with flush seal", "Uniform bands through the sticks; slow wakes behind the walls, no jets.", "meas_fullseal"]].forEach(([f, t, cap, k]) => {
  s = pres.addSlide({ masterName: "CONTENT", sectionTitle: "Measured geometry" });
  s.addText(t, { placeholder: "title" });
  icon(s, k, 0.75, 1.9, 2.4, true);
  s.addImage({ path: D + "/cross_sections/overviews_all_stations/" + f, x: 2.1, y: 1.35, w: 10.6, h: 10.6 * 988 / 2210, altText: "y-z cross-sections of streamwise velocity at ten x stations, measured geometry" });
  txt(s, cap + "  Stations x = 1.0 to 2.9; same colour scale as the G1 cross-sections.", { x: 0.6, y: 6.85, w: 11.6, h: 0.5, fontSize: 13, color: "5B7A99" });
  s.addNotes("Same ten stations as the G1 slides. The side-by-side thin vs flush comparison at each station is in the cross_sections folder (xsec_compare_measured_*).");
});

// 10. Next steps
pres.addSection({ title: "Next steps" });
s = pres.addSlide({ masterName: "DARK", sectionTitle: "Next steps" });
s.addText("Next steps", { placeholder: "title" });
s.addText([
  { text: "Most important: measure the real seal depth and profile (thin seal: jets; flush seal: none)", options: { bullet: true, breakLine: true } },
  { text: "Confirm with Ramesh which mesh the 5 g packet uses and where 3.175 mm was measured", options: { bullet: true, breakLine: true } },
  { text: "Calibrate permeability: ≈ 4.1e-8 if the mesh is folded into the sticks, ≈ 6.0e-8 if the MT40 mesh is modelled separately", options: { bullet: true, breakLine: true } },
  { text: "Freeze the geometry, then run the final G3 grid-convergence study", options: { bullet: true } },
], { placeholder: "body", paraSpaceAfter: 10 });
s.addNotes("Thesis wording proposal: the separator jets are a consequence of the modelled stick geometry, not of the numerical method; whether the physical device shows comparable flow concentration depends on the actual stick cross-section and seal, which the measured geometry now constrains.");

(async () => {
  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log("wrote", OUT);
})();

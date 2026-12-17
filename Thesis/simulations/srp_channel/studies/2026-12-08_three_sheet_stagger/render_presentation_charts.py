"""Presentation bar charts from measurements: thickness vs pressure drop, and real vs modelled bead mass.
Sources: SupportingDocuments/EXPERIMENT_TRACKER.md and Dec14Meeting.md. Usage: python3 render_presentation_charts.py OUT_DIR
"""
import sys
from pathlib import Path
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
out = Path(sys.argv[1]); BLUE, GREY, INK = "#2a78d6", "#9a9a94", "#333333"
plt.rcParams.update({"font.size": 15, "axes.spines.top": False, "axes.spines.right": False, "axes.spines.left": False})

def bars(a, names, vals, fmt, colors, top):
    b = a.bar(names, vals, width=0.5, color=colors)
    a.bar_label(b, [fmt % v for v in vals], padding=4, fontsize=18, color=INK)
    a.set_ylim(0, top); a.set_yticks([]); a.tick_params(axis="x", length=0)

fig, axs = plt.subplots(1, 2, figsize=(13.33, 7)); fig.subplots_adjust(top=0.76, bottom=0.2, left=0.06, right=0.96, wspace=0.15)
packs = ["Normal pack\n(2.4 g)", "Fully packed\n(4.9 g)"]
t, p = (2.032, 3.810), (139.83*0.2, 164.23*0.2)  # mm; Pa at 0.2 m/s from the fitted slopes
bars(axs[0], packs, t, "%.2f mm", BLUE, 4.6); axs[0].set_title(f"Thickest part of the stick: +{100*(t[1]/t[0]-1):.0f}%", pad=14)
bars(axs[1], packs, p, "%.1f Pa", BLUE, 39.6); axs[1].set_title(f"Pressure drop at 0.2 m/s: +{100*(p[1]/p[0]-1):.0f}%", pad=14)
fig.suptitle("Nearly twice as thick, but only 17% more pressure drop", fontsize=22, y=0.95)
fig.text(0.5, 0.03, "Measured with air forced through a single packet; pressure drops from straight-line fits to the wind tunnel data.\n"
         "Two packets only; not yet confirmed that both tests used the same mesh.", ha="center", fontsize=11.5)
fig.savefig(out / "pres_thickness_vs_pressure.png", dpi=180)

area = 10.5*(0.74074 + 2/3*(3.81-0.74074)); vol = 8*area*100/1000  # mm2; cm3 for eight 100 mm sticks
real = 5.9179-0.9925  # g, dry (user, 2026-12-15)
lo, hi = (vol*0.60*(1-w) for w in (0.75, 0.67))  # dry resin in the wet-packed volume: 67-75% of the wet mass is water
fig, a = plt.subplots(figsize=(13.33, 7)); fig.subplots_adjust(top=0.82, bottom=0.27, left=0.2, right=0.8)
mean = (lo+hi)/2
a.bar(["Real packet\n(weighed dry)", "Modelled sticks\n(estimated dry mass)"], (real, mean), width=0.5, color=[BLUE, GREY])
a.errorbar([1], [mean], yerr=[[mean-lo], [hi-mean]], color=INK, capsize=12, lw=2)
a.text(0, real+0.1, f"{real:.1f} g", ha="center", va="bottom", fontsize=18, color=INK)
a.text(1, hi+0.1, f"{lo:.1f}-{hi:.1f} g", ha="center", va="bottom", fontsize=18, color=INK)
a.set_ylim(0, 5.8); a.set_yticks([]); a.tick_params(axis="x", length=0)
fig.suptitle("The modelled sticks hold roughly the right amount of beads", fontsize=22, y=0.95)
fig.text(0.5, 0.03, f"Model: eight 100 mm sticks, {vol:.1f} cm³, at the manufacturer's wet density (0.60 g/cm³) minus 67-75% water.\n"
         "Assumes the beads do not shrink as they dry; shrinkage would raise the model estimate. Stick shape is provisional.", ha="center", fontsize=11.5)
fig.savefig(out / "pres_bead_mass.png", dpi=180)
print(f"volume {vol:.2f} cm3, model dry {lo:.2f}-{hi:.2f} g, real {real:.3f} g, ratio {lo/real:.2f}-{hi/real:.2f}")

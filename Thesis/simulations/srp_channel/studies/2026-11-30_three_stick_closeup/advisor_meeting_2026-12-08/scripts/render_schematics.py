"""To-scale top-view (x-y) schematics of each close-up configuration, zoomed on
one separator with half a stick above and below. Units mm; flow left to right."""
import sys
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon, Rectangle, FancyArrowPatch
out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
H, SEAL = 10.5, 2.0          # stick height, seal (separator) height
STICK, WALL, POCKET = "#D9B26F", "#2E4057", "#F4C7C3"

def ellipse(t):
    s = np.linspace(0, 2*np.pi, 200); return np.c_[t/2*np.cos(s), H/2*np.sin(s)]
def rect(t):
    return np.array([[-t/2, -H/2], [t/2, -H/2], [t/2, H/2], [-t/2, H/2]])
def tapered(tmax, tedge):
    y = np.linspace(-H/2, H/2, 200); d = H/2 - np.abs(y)            # distance from seal
    half = tedge/2 + (tmax-tedge)/2*(1-np.minimum(d/(H/2), 1)**2)
    half = tedge/2 + (tmax-tedge)/2*(1-(np.abs(y)/(H/2))**2)
    return np.r_[np.c_[half, y], np.c_[-half[::-1], y[::-1]]]
def pinched(tmax, p=4.943897984):
    s = np.linspace(0, 2*np.pi, 400); c, sn = np.cos(s), np.sin(s)
    return np.c_[tmax/2*np.sign(c)*np.abs(c)**(2/p), H/2*np.sign(sn)*np.abs(sn)**(2/p)]

# key: (title, outline, wall depth, max thickness, thickness at the seal, verdict)
CASES = {
 "ellipse_thin":  ("Elliptical sticks\nthin wall", ellipse(6.0), 2.0, 6.0, 0.0, "jets"),
 "flat_thin":     ("Flat sticks\nthin wall", rect(4.712), 2.0, 4.712, 4.712, "weak jets"),
 "ellipse_full":  ("Elliptical sticks\nfull-depth wall", ellipse(6.0), 6.0, 6.0, 0.0, "jets move\nbeside wall"),
 "flat_flush":    ("Flat sticks\nflush wall", rect(4.712), 4.712, 4.712, 4.712, "no jets"),
 "meas_thinseal": ("Measured, tapered\nthin seal", tapered(3.81, 3.175), 0.741, 3.81, 3.175, "jets"),
 "meas_pinched":  ("Measured, pinched\nthin seal", pinched(3.81), 0.741, 3.81, 0.0, "jets"),
 "meas_fullseal": ("Measured, tapered\nflush seal", tapered(3.81, 3.175), 3.175, 3.81, 3.175, "no jets"),
}

def draw(ax, key, small=False):
    title, shape, depth, tmax, edge, verdict = CASES[key]
    gap = edge > depth + 1e-6           # open pocket beside a wall thinner than the stick end
    tip = edge < 0.5*tmax               # stick thins towards the seal
    if gap:
        ax.add_patch(Rectangle((-edge/2, -SEAL/2), edge, SEAL, color=POCKET, lw=0))
    for yc in (SEAL/2 + H/2, -SEAL/2 - H/2):
        ax.add_patch(Polygon(shape + [0, yc], closed=True, fc=STICK, ec="#8A6A2F", lw=1, hatch=None if small else ".."))
    ax.add_patch(Rectangle((-depth/2, -SEAL/2), depth, SEAL, color=WALL, lw=0))
    ax.set_xlim(-4, 4); ax.set_ylim(-7.5, 7.5); ax.set_aspect("equal"); ax.axis("off")
    if small:
        return
    ax.add_patch(FancyArrowPatch((-3.9, 6.9), (-2.6, 6.9), arrowstyle="-|>", mutation_scale=12, color="#5B7A99"))
    ax.text(-3.9, 7.3, "flow", fontsize=8, color="#5B7A99")
    ax.set_title(title, fontsize=11, color="#1F2A36")
    red = "#C0392B"
    if gap:
        ax.annotate("open gap", xy=((edge/2 + depth/2)/2, 0), xytext=(3.0, 3.0), fontsize=8, color=red, ha="center",
                    arrowprops=dict(arrowstyle="-", color=red, lw=0.8))
    if tip:
        yt = SEAL/2 + 0.6
        ax.annotate("thin tip", xy=(0.25, yt), xytext=(3.0, 3.0 if not gap else 4.4), fontsize=8, color=red, ha="center",
                    arrowprops=dict(arrowstyle="-", color=red, lw=0.8))
    if not gap and not tip:
        ax.text(3.0, 3.0, "flush", fontsize=8, color="#1A8A7A", ha="center")
    ax.text(0, -8.6, f"stick {tmax:.2f} mm, wall {depth:.2f} mm deep", fontsize=7.5, ha="center", color="#5B7A99")
    col = "#1A8A7A" if verdict == "no jets" else red
    ax.text(0, -10.2, verdict, fontsize=10, ha="center", va="top", color=col, fontweight="bold")

for key in CASES:
    fig, ax = plt.subplots(figsize=(2.4, 4.0)); draw(ax, key)
    fig.savefig(out/f"schematic_{key}.png", dpi=200, bbox_inches="tight", transparent=False, facecolor="white"); plt.close(fig)
# legend sheet
order = ["ellipse_thin", "flat_thin", "ellipse_full", "flat_flush", "meas_thinseal", "meas_pinched", "meas_fullseal"]
fig, axes = plt.subplots(1, 7, figsize=(17, 5.0))
for ax, k in zip(axes, order): draw(ax, k)
fig.text(0.5, -0.04, "Top view, to scale, zoomed on one separator (dark) between two porous sticks (tan). Pink: open gap beside a wall thinner than the stick end. Thin tips and open gaps are low-resistance paths that feed the jets.",
         ha="center", fontsize=10, color="#2E4057")
fig.savefig(out/"configurations_overview.png", dpi=170, bbox_inches="tight", facecolor="white")
print("done")
# small text-free icons for slides (8 x 15 mm window, aspect 8:15)
for key in CASES:
    fig = plt.figure(figsize=(0.8, 1.5)); ax = fig.add_axes([0, 0, 1, 1]); draw(ax, key, small=True)
    fig.savefig(out/f"icon_{key}.png", dpi=300, facecolor="white"); plt.close(fig)

"""Extra presentation images (Justin Flory's slide comments, 2026-12-16): grid graph, 3D layouts, in-stick speed table.
Usage: python3 render_presentation_extras.py OUT_DIR"""
import sys
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
out = Path(sys.argv[1]); plt.rcParams.update({"font.size": 14})

# 1. Grid convergence (eight-stick sheet, 0.20 m/s; early bead permeability, 2026-11-11 study).
h, dp = [2.08, 1.04, 0.52], [10.76, 13.81, 13.50]
fig, a = plt.subplots(figsize=(8.3, 6))
a.plot(h, dp, "o-", color="#2a78d6", lw=2.5, ms=10, label="CFD result", clip_on=False)
a.errorbar([0.52], [13.50], yerr=[0.12], color="#b3400e", capsize=8, lw=2, capthick=2, ls="none", label="Estimated mesh error (±0.9%)", zorder=5)
a.plot([0], [13.40], "D", color="#b3400e", ms=10, label="Estimate for an infinitely fine mesh", clip_on=False, zorder=5)
for x, y, dx, dy, s in ((2.08, 10.76, -12, 4, "10.76"), (1.04, 13.81, 0, 14, "13.81"), (0.52, 13.50, 0, -26, "13.50"), (0, 13.40, 34, -22, "13.40")):
    a.annotate(s + " Pa", (x, y), (dx, dy), textcoords="offset points", ha="right" if x > 2 else "center", fontsize=13)
a.set_xlim(0, 2.5); a.set_ylim(10, 14.5); a.set_xlabel("CFD Mesh Resolution (mm)"); a.set_ylabel("Pressure drop (Pa)")
a.grid(axis="y", color="0.88"); a.set_axisbelow(True); a.spines[["top", "right"]].set_visible(False); a.legend(loc="lower left", frameon=False, fontsize=13)
fig.tight_layout(); fig.savefig(out / "pres_grid_convergence.png", dpi=200); plt.close(fig)

# 2. 3D layouts drawn with the modelled shape (mm): sheets 10 mm apart, sticks every 12.5 mm, 100 mm long.
def profile(n):
    """Half thickness across n sticks joined by the 0.74 mm seals."""
    s = np.linspace(0, n*12.5-2, n*24+1); d = abs((s+1) % 12.5 - 6.25)
    return s-s.mean(), np.where(d < 5.25, 0.37+1.535*(1-(d/5.25)**2), 0.37)

def sheet(along, yc, shift):
    s, t = profile(4 if along else 3); L = np.linspace(-50, 50, 41)
    taper = np.clip((50-abs(L))/10, 0, 1) if along else np.ones(L.size)
    H = 0.37+(t[:, None]-0.37)*taper[None, :]; S, LL = np.meshgrid(s, L, indexing="ij")
    P = lambda sg: np.stack([LL+shift, S, yc+sg*H] if along else [S+shift, LL, yc+sg*H], -1)
    T, B = P(1), P(-1); q = []
    for G in (T, B): q += [[G[i, j], G[i+1, j], G[i+1, j+1], G[i, j+1]] for i in range(s.size-1) for j in range(L.size-1)]
    for j in (0, -1): q += [[T[i, j], T[i+1, j], B[i+1, j], B[i, j]] for i in range(s.size-1)]
    for i in (0, -1): q += [[T[i, j], T[i, j+1], B[i, j+1], B[i, j]] for j in range(L.size-1)]
    return np.array(q)

def view(along, stagger, title, name, base=(0.93, 0.80, 0.50), air="#1f5fa8"):
    fig = plt.figure(figsize=(6, 5)); a = fig.add_axes([-0.12, -0.12, 1.24, 1.16], projection="3d", computed_zorder=False)
    elev, azim = 22, -62; light = np.array([-0.35, -0.6, 0.75]); light /= np.linalg.norm(light)
    for k in range(4):  # bottom sheet first: seen from above, higher sheets lie in front
        odd = stagger and k % 2; q = sheet(along, 10*k, 6.25 if odd else 0)
        nrm = np.cross(q[:, 1]-q[:, 0], q[:, 3]-q[:, 0]); nrm /= np.linalg.norm(nrm, axis=1)[:, None]+1e-12
        c = np.array([0.80, 0.52, 0.24] if odd else base)*(0.5+0.5*abs(nrm@light))[:, None]
        a.add_collection3d(Poly3DCollection(q, facecolors=np.clip(c, 0, 1), edgecolors=np.clip(c, 0, 1), linewidths=0.3, zorder=k+2))
    x0 = -50 if along else -18
    for y in (-40, -10) if along else (-30, 0, 30):
        a.quiver(x0-40, y, 15, 30, 0, 0, color=air, lw=3.5, arrow_length_ratio=0.35, zorder=1)
    a.set_xlim(-88, 62) if along else a.set_xlim(-65, 35); a.set_ylim(-50, 50); a.set_zlim(-10, 40)
    a.set_box_aspect((150 if along else 100, 100, 50), zoom=1.1 if along else 1.2); a.view_init(elev, -50 if along else azim); a.set_axis_off()
    fig.text(0.5, 0.93, title, ha="center", fontsize=18, weight="bold")
    fig.text(0.04, 0.80, "air in\n0.20 m/s", color=air, fontsize=15, weight="bold")
    if stagger: fig.text(0.5, 0.05, "Darker sheets are shifted 6.25 mm downstream", ha="center", fontsize=13)
    fig.savefig(out / name, dpi=200); plt.close(fig)
view(False, False, "Aligned sheets", "pres_3d_aligned.png")
view(False, False, "Aligned sheets", "pres_3d_aligned_blue.png", (0.20, 0.55, 0.97), "0.15")  # blue of the aligned bars
view(False, True, "Staggered sheets", "pres_3d_staggered.png")
view(True, False, "Sticks along the flow", "pres_3d_along_flow.png")

# 2b. The same two layouts seen end-on (stick ends facing the viewer), in the bar graph colours.
def end_view(stagger, title, name):
    fig, a = plt.subplots(figsize=(6, 5)); s, h = profile(3)
    for k in range(4):
        odd = stagger and k % 2; c = "#8f4a12" if odd else "#d99a2b" if stagger else "#2a78d6"
        a.fill_between(s+(6.25 if odd else 0), 10*k-h, 10*k+h, color=c, lw=0)
    a.set_title(title, fontsize=20, weight="bold"); a.set_aspect("equal"); a.set_xlim(-20, 26); a.set_ylim(-4, 34); a.axis("off")
    fig.savefig(out / name, dpi=200); plt.close(fig)
end_view(False, "Aligned sheets", "pres_end_view_aligned.png")
end_view(True, "Staggered sheets", "pres_end_view_staggered.png")

# 3. Average air speed inside each stick (mm/s); printed by render_presentation.py from the same runs.
A, U, S = [0.265, 0.152, 0.143], [0.179, 0.185, 0.148], [0.212, 0.144, 0.084]
rows = [[n, f"{A[i]:.2f}", f"{U[i]:.2f}", f"{S[i]:.2f}"] for i, n in enumerate(("1st stick (front)", "2nd stick", "3rd stick (back)"))]
rows.append(["Sheet average"] + [f"{np.mean(v):.2f}" for v in (A, U, S)]); print(rows, "stagger overall %.3f" % np.mean(U+S))
fig, a = plt.subplots(figsize=(11, 4.6)); a.axis("off")
a.set_title("Average air speed inside each stick (mm/s)", fontsize=20, pad=14)
tb = a.table(rows, colLabels=["", "Aligned\n(every sheet)", "Staggered\nunshifted sheet", "Staggered\nshifted sheet"], colWidths=[0.31, 0.23, 0.23, 0.23], cellLoc="center", bbox=[0, 0.12, 1, 0.88])
tb.auto_set_font_size(False)
for (i, j), c in tb.get_celld().items():
    c.set_fontsize(17); c.set_edgecolor("0.8")
    if i == 0: c.set_fontsize(14.5); c.set_facecolor("#1f3f66"); c.get_text().set(color="w", weight="bold")
    elif i == 4: c.set_facecolor("#e8eef6"); c.get_text().set_weight("bold")
    if j == 0 and i: c.get_text().set_ha("left"); c.PAD = 0.05
a.text(0.5, 0.02, "Incoming air: 200 mm/s. Provisional: seal thickness, sheet spacing and bead permeability are being updated.", ha="center", fontsize=12.5, transform=a.transAxes)
fig.savefig(out / "pres_stick_speed_table.png", dpi=200, bbox_inches="tight")

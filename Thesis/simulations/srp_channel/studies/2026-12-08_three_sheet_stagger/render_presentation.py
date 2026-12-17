"""Presentation versions of the four-sheet figures: 0 to 0.54 m/s (stacks blue-to-red; close-ups viridis with white flow lines), large text, short titles.
Usage: python3 render_presentation.py ALIGNED_RUN STAGGERED_RUN XSTICKS_RUN OUT_DIR
"""
import sys, struct
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt

args = sys.argv[1:]
out = Path(args[3]); U_REF, VMAX = 0.20, 0.54  # m/s
plt.rcParams.update({"font.size": 14, "axes.titlesize": 15})
LABEL = "air speed along the flow (m/s)"
SEAL = "Seals modelled at 0.74 mm; since measured at about 0.08 mm. 10 mm sheet spacing and bead permeability are provisional."

def load(run):
    """x, y, z faces (mm), stick mask, fluid mask, velocity (m/s), time (s) of the last Ensight step."""
    root = Path(run) / "ensight" / "srp_channel"
    g = (root / "geometry").read_bytes(); o = g.index(b"block rectilinear") + 80
    nx, ny, nz = struct.unpack("<3i", g[o:o+12]); o += 12
    ax = []
    for n in (nx, ny, nz): ax.append(np.frombuffer(g, "<f4", n, o).astype(float)*100); o += 4*n
    shape = (nz-1, ny-1, nx-1); n = int(np.prod(shape))
    step = sorted(p.suffix[1:] for p in (root / "porous_mask").iterdir())[-1]
    def field(name, nc=1):
        return np.frombuffer((root / name / f"{name}.{step}").read_bytes(), "<f4", nc*n, 244).astype(float).reshape((nc,)+shape)
    t = float((root / "nga.case").read_text().split("time values:")[1].split()[-1])*0.1/U_REF
    return (*ax, field("porous_mask")[0], field("wall_vf")[0] >= 0.5, field("velocity", 3)*U_REF, t)

mid = lambda A: 0.5*(A[1:]+A[:-1])

def slice_tiled(run):
    """z = 0 slice repeated one 40 mm period up and down."""
    X, Y, Z, chi, fl, u, t = load(run); k = int(np.searchsorted(Z, 0.0)) - 1; L = Y[-1]-Y[0]
    rep = lambda f: np.concatenate([f]*3)
    return X, np.concatenate([Y-L, Y[1:], Y[1:]+L]), rep(chi[k]), rep(fl[k]), rep(u[0, k]), rep(u[1, k]), t

def draw(a, X, Y, chi, fl, ux, uy, per_sheet=None, xr=None, lw=0.7):
    XC, YC = mid(X), mid(Y)
    m = a.pcolormesh(X, Y, np.ma.masked_where(~fl, ux), cmap="coolwarm", vmin=0, vmax=VMAX, rasterized=True)
    a.pcolormesh(X, Y, np.ma.masked_where(fl, np.ones(fl.shape)), cmap="Greys", vmin=0, vmax=1.3)
    a.contour(XC, YC, chi, [0.5], colors="k", linewidths=1.6)
    if per_sheet:  # even number per 10 mm sheet pitch, so no line starts on a stick centreline
        i = np.where((XC > xr[0]) & (XC < xr[1]))[0]
        XS = np.linspace(XC[i[0]], XC[i[-1]], i.size); YS = np.linspace(YC[0], YC[-1], YC.size)
        n = int(round((Y[-1]-Y[0])/10))*per_sheet; ys = Y[0] + (np.arange(n)+0.5)/n*(Y[-1]-Y[0])
        a.streamplot(XS, YS, np.where(fl, ux, np.nan)[:, i], np.where(fl, uy, np.nan)[:, i], color="k", linewidth=lw,
                     start_points=np.column_stack([np.full(n, XS[1]), ys]), density=20, maxlength=80,
                     integration_direction="forward", arrowsize=0)
    a.set_aspect("equal"); return m

def draw_close(a, X, Y, chi, fl, ux, uy, xc, yc, vmax=VMAX):
    """One stick: in-plane speed with evenly spread flow lines (style of render_stick_closeups.py --around)."""
    XC, YC = mid(X), mid(Y); ux, uy = np.where(fl, ux, np.nan), np.where(fl, uy, np.nan)
    m = a.pcolormesh(X, Y, np.ma.masked_invalid(np.hypot(ux, uy)), cmap="viridis", vmin=0, vmax=vmax, rasterized=True)
    a.pcolormesh(X, Y, np.ma.masked_where(fl, np.ones(fl.shape)), cmap="Greys", vmin=0, vmax=1.2)
    a.contour(XC, YC, chi, [0.5], colors="w", linewidths=2)
    i = np.where(abs(XC-xc) < 7.25)[0]; j = np.where(abs(YC-yc) < 6)[0]
    XS = np.linspace(XC[i[0]], XC[i[-1]], i.size); YS = np.linspace(YC[j[0]], YC[j[-1]], j.size)
    a.streamplot(XS, YS, ux[np.ix_(j, i)], uy[np.ix_(j, i)], density=1.3, color="w", linewidth=0.8, arrowsize=0.8)
    a.set_aspect("equal"); return m

def inflow(a):
    """Incoming air: arrows and speed in the undisturbed flow ahead of the stack."""
    for y in (-15, 0, 15): a.annotate("", (169.5, y), (160.5, y), arrowprops=dict(arrowstyle="-|>,head_width=0.45,head_length=0.8", color="k", lw=3))
    a.text(166, 5, "air in\n0.20 m/s", ha="center", va="center", fontsize=11, weight="bold", bbox=dict(fc="w", ec="none", pad=1))

def flow_arrow(fig, x, y):
    fig.text(x, y, "air in, 0.20 m/s", ha="center", va="center", fontsize=14,
             bbox=dict(boxstyle="rarrow,pad=0.35", fc="white", ec="k"))

A, S = slice_tiled(args[0]), slice_tiled(args[1])
note = lambda t: f" Staggered flow at {t:g} s (steady here)."

# 1. Stacks side by side.
fig, axs = plt.subplots(1, 2, figsize=(13.33, 7.5), sharey=True)
fig.subplots_adjust(left=0.07, right=0.88, top=0.88, bottom=0.15, wspace=0.06)
for a, D, name in zip(axs, (A, S), ("Aligned sheets", "Staggered sheets (alternate sheets shifted)")):
    m = draw(a, *D[:6], per_sheet=10, xr=(158, 250)); a.set_xlim(159, 240); a.set_ylim(-30, 30); a.set_xticks(range(160, 240, 20)); inflow(a)
    for yb in (-20, 20): a.axhline(yb, color="k", ls="--", lw=1.5)
    a.set_title(name); a.set_xlabel("x (mm)")
axs[0].set_ylabel("y (mm)")
fig.colorbar(m, cax=fig.add_axes([0.9, 0.2, 0.018, 0.6]), label=LABEL)
fig.suptitle("Nearly all the air flows through the gaps between the sheets", fontsize=21, y=0.965)
fig.text(0.5, 0.02, "Black outline: sticks; grey: seals; lines: paths of the air. Simulated stack lies between the dashed lines; above and "
         f"below are repeats.\n{SEAL}{note(S[6])}", ha="center", fontsize=10.5)
fig.savefig(out / "pres_stack_aligned_vs_staggered.png", dpi=180)

# 1b. Vertical velocity of the same two stacks (white = none).
VY = 0.10  # clipped on purpose: the full range (0.14) washes out the pattern inside the stack
fig, axs = plt.subplots(1, 2, figsize=(13.33, 7.5), sharey=True)
fig.subplots_adjust(left=0.07, right=0.88, top=0.88, bottom=0.15, wspace=0.06)
for a, D, name in zip(axs, (A, S), ("Aligned sheets", "Staggered sheets (alternate sheets shifted)")):
    X, Y, chi, fl, ux, uy, t = D
    m = a.pcolormesh(X, Y, np.ma.masked_where(~fl, uy), cmap="RdBu_r", vmin=-VY, vmax=VY, rasterized=True)
    a.pcolormesh(X, Y, np.ma.masked_where(fl, np.ones(fl.shape)), cmap="Greys", vmin=0, vmax=1.3)
    a.contour(mid(X), mid(Y), chi, [0.5], colors="k", linewidths=1.6)
    for yb in (-20, 20): a.axhline(yb, color="k", ls="--", lw=1.5)
    a.set_aspect("equal"); a.set_xlim(159, 240); a.set_ylim(-30, 30); a.set_xticks(range(160, 240, 20)); inflow(a)
    a.set_title(name); a.set_xlabel("x (mm)")
axs[0].set_ylabel("y (mm)")
fig.colorbar(m, cax=fig.add_axes([0.9, 0.2, 0.018, 0.6]), extend="both", ticks=np.arange(-0.10, 0.101, 0.05), format="%.2f", label="vertical air speed (m/s): red up, blue down")
fig.suptitle("Staggering keeps pushing the air up and down through the stack", fontsize=21, y=0.965)
peak = max(abs(D[5]).max() for D in (A, S))
fig.text(0.5, 0.02, f"Main flow is left to right. Darkest colours: {VY:.2f} m/s or faster (peak {peak:.2f} m/s, at the front tips of the shifted sheets). Simulated stack lies between "
         f"the dashed lines.\n{SEAL}{note(S[6])}", ha="center", fontsize=10.5)
fig.savefig(out / "pres_vertical_velocity.png", dpi=180)
rms = lambda D: float(np.sqrt(np.mean(D[5][:, (mid(D[0]) > 190) & (mid(D[0]) < 215)]**2)))
print("rms vertical speed, x = 190-215 mm (m/s): aligned %.4f, staggered %.4f" % (rms(A), rms(S)))

# 2, 3. Close-ups: panels one stick pitch wide, placed as the sticks sit in the stack (shifted sheet half a panel along).
def closeups(D, rows, title, fname, extra, zoom=None):
    """rows: (sheet centre y, x of first stick, label). zoom: top of the scale in mm/s, for the flow inside the sticks."""
    vmax = zoom or VMAX; unit = "mm/s" if zoom else "m/s"
    if zoom: D = (*D[:4], D[4]*1e3, D[5]*1e3, D[6])
    W = 13.33; pw, gap, left = 3.0, 0.16, 0.95; ph = pw*10/12.5; n = len(rows); x0 = min(r[1] for r in rows)
    H = 1.05 + n*(ph+0.75) + 0.85; fig = plt.figure(figsize=(W, H))
    if n == 1: pw, left = 3.45, 0.95; ph = pw*10/12.5; H = 1.05 + ph + 1.75; fig.set_size_inches(W, H)
    for r, (yc, xs, label) in enumerate(rows):
        bottom = H - 1.05 - 0.3 - (r+1)*ph - r*0.75; off = (xs-x0)/12.5*(pw+gap)
        for j in range(3):
            xc = xs + 12.5*j; a = fig.add_axes([(left+off+j*(pw+gap))/W, bottom/H, pw/W, ph/H])
            m = draw_close(a, *D[:6], xc, yc, vmax)
            if zoom:
                X, Y, chi, fl, ux, uy = D[:6]
                q = (chi > 0.99) & fl & (abs(mid(X)-xc) < 6.25)[None, :] & (abs(mid(Y)-yc) < 5)[:, None]; sp = np.hypot(ux, uy)[q]
                a.text(xc, yc+4.75, f"inside stick: average {sp.mean():.2f} mm/s", ha="center", va="top", fontsize=11, bbox=dict(fc="w", ec="none", pad=2))
                print(fname, xc, yc, "mean %.3f max %.3f mm/s, above scale %.1f%%" % (sp.mean(), sp.max(), 100*np.mean(sp > vmax)))
            a.set_xlim(xc-6.25, xc+6.25); a.set_ylim(yc-5, yc+5)
            a.set_xticks(np.arange(np.ceil((xc-6)/4)*4, xc+6, 4)); a.set_yticks(yc + np.array([-4, 0, 4])); a.tick_params(labelsize=11)
            if j: a.set_yticklabels([])
            else: a.set_ylabel("y (mm)", fontsize=12)
            if r == n-1: a.set_xlabel("x (mm)", fontsize=12)
        fig.text((left+off)/W, (bottom+ph+0.08)/H, label, fontsize=14, weight="bold")
    cb = fig.add_axes([(left + (3.5 if n > 1 else 3)*(pw+gap) + (0.05 if n > 1 else 0.1))/W, 0.3 if n > 1 else 0.28, 0.015, 0.45])
    fig.colorbar(m, cax=cb, extend="max" if zoom else "neither").ax.tick_params(labelsize=11); cb.set_ylabel(f"air speed ({unit})", fontsize=12)
    fig.suptitle(title, fontsize=21, y=1-0.22/H, va="top")
    fig.text(0.5, 0.12/H, f"White outline: sticks; grey: seals; arrows: flow direction (line spacing does not show speed).{extra}\n{SEAL}", ha="center", fontsize=10.5)
    fig.savefig(out / fname, dpi=180)
closeups(S, [(5, 187.5, "Unshifted sheet"), (-5, 193.75, "Shifted sheet (6.25 mm downstream)")],
         "Staggered sheets: the air weaves around the sticks", "pres_staggered_closeups.png", note(S[6]))
closeups(A, [(5, 187.5, "One sheet (all four look the same)")],
         "Aligned sheets: the air runs nearly straight past the sticks", "pres_aligned_closeups.png", "")
# Same close-ups zoomed on the slow flow inside the sticks (advisor request, 2026-12-16).
VIN = 0.5; top = f" Yellow: {VIN:g} mm/s or faster."
closeups(S, [(5, 187.5, "Unshifted sheet"), (-5, 193.75, "Shifted sheet (6.25 mm downstream)")],
         "Staggered sheets: air creeps through the sticks", "pres_staggered_closeups_zoom.png", top, VIN)
closeups(A, [(5, 187.5, "One sheet (all four look the same)")],
         "Aligned sheets: air creeps through the sticks", "pres_aligned_closeups_zoom.png", top, VIN)

# 4. Sticks along the flow: both views tiled in y like figure 1 and drawn at the same mm scale.
X, Y, Z, chi, fl, u, t = load(args[2]); i = int(np.argmin(abs(mid(X)-200)))
Lz = Z[-1]-Z[0]; two = lambda f: np.tile(f[:, :, i].T, (3, 2)); B = slice_tiled(args[2])
W, H, s = 13.33, 7.0, 0.0695  # figure size (in); panel scale (in per mm)
fig = plt.figure(figsize=(W, H))
a = fig.add_axes([0.95/W, 1.3/H, 2*Lz*s/W, 60*s/H]); b = fig.add_axes([3.55/W, 1.3/H, 120*s/W, 60*s/H])
draw(a, np.concatenate([Z, Z[1:]+Lz]), B[1], two(chi), two(fl), two(u[0]), None)
a.axvline(Z[-1], color="k", ls="--", lw=1.5); a.set_xlabel("z (mm)"); a.set_ylabel("y (mm)")
a.set_title("Looking along the flow:\ncross-section at mid-stick", pad=24)
for zc, w in ((0, "simulated"), (Lz, "repeat")): a.text(zc, 30.8, w, ha="center", va="bottom", fontsize=12, style="italic")
m = draw(b, *B[:6], per_sheet=10, xr=(135, 265))
b.set_xlim(140, 260); b.set_xlabel("x (mm)"); b.set_title("Side view: cut through the stick centres", pad=10)
for p in (a, b):
    p.set_ylim(-30, 30)
    for yb in (-20, 20): p.axhline(yb, color="k", ls="--", lw=1.5)
fig.colorbar(m, cax=fig.add_axes([0.915, 0.25, 0.016, 0.46]), label=LABEL)
flow_arrow(fig, 0.335, 0.83)
fig.suptitle("Sticks along the flow: the air runs in channels between the sheets", fontsize=21, y=0.97)
fig.text(0.5, 0.02, "Black outline: sticks; grey: seals; lines: paths of the air. Simulated stack lies between the dashed lines (not walls); the rest are repeats.\n"
         f"Stick length and end taper are provisional. {SEAL}", ha="center", fontsize=10.5)
fig.savefig(out / "pres_sticks_along_flow.png", dpi=180)
print("time (s)", A[6], S[6], t, "| max u_x", [round(float(v.max()), 3) for v in (A[4], S[4], u[0])],
      "| min u_x", [round(float(v.min()), 3) for v in (A[4], S[4], u[0])])

"""Close-up of every stick in a flat stack (sticks across the flow), in-plane speed with a low colour limit so the
slow flow inside the sticks shows; the open channels saturate. z = 0 slice, last Ensight step.
Usage: python3 render_stick_closeups.py paraview_data/flat4_aligned_active_<job> figures/flat4_aligned_stick_closeups.png [vmax m/s]
       add --around to show the flow around the sticks: full speed range and a window reaching past mid-gap
"""
import sys, struct
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt

# Same reader as render_stack_closeup.py (that script runs on import).
def load(run):
    root = Path(run) / "ensight" / "srp_channel"
    g = (root / "geometry").read_bytes(); o = g.index(b"block rectilinear") + 80
    nx, ny, nz = struct.unpack("<3i", g[o:o+12]); o += 12
    x = np.frombuffer(g, "<f4", nx, o); o += 4*nx
    y = np.frombuffer(g, "<f4", ny, o); o += 4*ny
    z = np.frombuffer(g, "<f4", nz, o)
    shape = (nz-1, ny-1, nx-1); n = int(np.prod(shape))
    step = sorted(p.suffix[1:] for p in (root / "porous_mask").iterdir())[-1]
    def field(name, nc=1):
        d = (root / name / f"{name}.{step}").read_bytes()
        return np.frombuffer(d, "<f4", nc*n, 244).astype(float).reshape((nc,)+shape)
    k = int(np.searchsorted(z, 0.0)) - 1
    return x*100, y*100, field("porous_mask")[0][k], field("wall_vf")[0][k], field("velocity", 3)[:, k]

def ens_time(run):
    """Time t* of the last Ensight step (the one load() reads)."""
    return float((Path(run) / "ensight" / "srp_channel" / "nga.case").read_text().split("time values:")[1].split()[-1])

around = "--around" in sys.argv; sys.argv = [a for a in sys.argv if a != "--around"]
U_REF = 0.20  # m/s per model unit of velocity
X, Y, chi, vf, u = load(sys.argv[1])           # mm, model velocity
XC, YC = 0.5*(X[1:]+X[:-1]), 0.5*(Y[1:]+Y[:-1])
fluid = vf >= 0.5
ux, uy = np.where(fluid, u[0]*U_REF, np.nan), np.where(fluid, u[1]*U_REF, np.nan)
speed = np.hypot(ux, uy)
stick = chi >= 0.5

# Sticks: connected runs of stick cells along x within each sheet row band.
rows = np.where(stick.any(1))[0]
sheets = np.split(rows, np.where(np.diff(rows) > 1)[0] + 1)
boxes = []
for r in sheets:
    cols = np.where(stick[r].any(0))[0]
    for c in np.split(cols, np.where(np.diff(cols) > 1)[0] + 1):
        boxes.append((XC[c].mean(), YC[r].mean()))
boxes.sort(key=lambda b: (-b[1], b[0]))
nrow = len(sheets); ncol = len(boxes)//nrow
inside = [speed[(abs(YC[:, None]-yc) < 4) & (abs(XC[None, :]-xc) < 6) & stick] for xc, yc in boxes]
vmax = float(sys.argv[3]) if len(sys.argv) > 3 else float(np.nanpercentile(np.concatenate(inside), 99))*1.2
hx, hy = (9.0, 6.0) if around else (7.0, 3.5)  # half window, mm
if around and len(sys.argv) <= 3: vmax = float(np.nanmax(speed[:, (XC > boxes[0][0]-20) & (XC < boxes[-1][0]+20)]))

fig, axs = plt.subplots(nrow, ncol, figsize=(4.2*ncol, (3.1 if around else 2.6)*nrow), constrained_layout=True, squeeze=False)
for a, (xc, yc), s in zip(axs.flat, boxes, inside):
    m = a.pcolormesh(X, Y, np.ma.masked_invalid(speed), cmap="viridis", vmin=0, vmax=vmax, shading="flat")
    a.pcolormesh(X, Y, np.ma.masked_where(fluid, np.ones_like(vf)), cmap="Greys", vmin=0, vmax=1.2, shading="flat")
    a.contour(XC, YC, chi, [0.5], colors="w", linewidths=0.8)
    # Streamlines on the panel's own window (float64, evenly spaced as streamplot requires).
    i = np.where(abs(XC-xc) < hx+1)[0]; j = np.where(abs(YC-yc) < hy+1)[0]
    XS = np.linspace(float(XC[i[0]]), float(XC[i[-1]]), i.size); YS = np.linspace(float(YC[j[0]]), float(YC[j[-1]]), j.size)
    a.streamplot(XS, YS, ux[np.ix_(j, i)], uy[np.ix_(j, i)], density=1.5, color="w", linewidth=0.4, arrowsize=0.5)
    a.set_xlim(xc-hx, xc+hx); a.set_ylim(max(yc-hy, Y[0]), min(yc+hy, Y[-1])); a.set_aspect("equal")
    a.set_title(f"stick at x = {xc:.1f}, y = {yc:.1f} mm\ninside: mean {np.nanmean(s):.4f}, max {np.nanmax(s):.4f} m/s",
                fontsize=8)
    a.tick_params(labelsize=7)
for a in axs[-1]: a.set_xlabel("x (mm)", fontsize=8)
for a in axs[:, 0]: a.set_ylabel("y (mm)", fontsize=8)
fig.colorbar(m, ax=axs, label="in-plane speed (m/s)" + ("" if around else ", clipped"), extend="neither" if around else "max", shrink=0.6)
fig.suptitle((f"Flow around each stick, colour scale 0 to {vmax:.2f} m/s" if around else f"Flow inside each stick, colour limit {vmax:.4f} m/s") + f" (inlet 0.20 m/s); white outline: stick, "
             f"grey: seal; z = 0, t* = {ens_time(sys.argv[1]):g}\narcs from 3.81 mm onto 0.74 mm seals (provisional), "
             "5 g permeability, 10 mm sheet spacing (provisional)",
             fontsize=10)
fig.savefig(sys.argv[2], dpi=150)
print("vmax m/s", vmax)

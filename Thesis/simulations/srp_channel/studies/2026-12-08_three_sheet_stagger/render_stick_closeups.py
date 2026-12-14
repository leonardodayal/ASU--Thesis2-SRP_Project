"""Close-up of every stick in a flat stack (sticks across the flow), in-plane speed with a low colour limit so the
slow flow inside the sticks shows; the open channels saturate. z = 0 slice, last Ensight step.
Usage: python3 render_stick_closeups.py paraview_data/flat4_aligned_active_<job> figures/flat4_aligned_stick_closeups.png [vmax m/s]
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
ncol = len({round(b[0]) for b in boxes}); nrow = len(boxes)//ncol
inside = [speed[(abs(YC[:, None]-yc) < 4) & (abs(XC[None, :]-xc) < 6) & stick] for xc, yc in boxes]
vmax = float(sys.argv[3]) if len(sys.argv) > 3 else float(np.nanpercentile(np.concatenate(inside), 99))*1.2

fig, axs = plt.subplots(nrow, ncol, figsize=(4.2*ncol, 2.6*nrow), constrained_layout=True, squeeze=False)
XS = np.linspace(XC[0], XC[-1], XC.size); YS = np.linspace(YC[0], YC[-1], YC.size)
for a, (xc, yc), s in zip(axs.flat, boxes, inside):
    m = a.pcolormesh(X, Y, np.ma.masked_invalid(speed), cmap="viridis", vmin=0, vmax=vmax, shading="flat")
    a.pcolormesh(X, Y, np.ma.masked_where(fluid, np.ones_like(vf)), cmap="Greys", vmin=0, vmax=1.2, shading="flat")
    a.contour(XC, YC, chi, [0.5], colors="w", linewidths=0.8)
    a.streamplot(XS, YS, ux, uy, density=2.5, color="w", linewidth=0.4, arrowsize=0.5)
    a.set_xlim(xc-7, xc+7); a.set_ylim(yc-3.5, yc+3.5); a.set_aspect("equal")
    a.set_title(f"stick at x = {xc:.1f}, y = {yc:.1f} mm: inside mean {1e3*np.nanmean(s):.2f}, "
                f"max {1e3*np.nanmax(s):.2f} mm/s", fontsize=8)
    a.tick_params(labelsize=7)
for a in axs[-1]: a.set_xlabel("x (mm)", fontsize=8)
for a in axs[:, 0]: a.set_ylabel("y (mm)", fontsize=8)
fig.colorbar(m, ax=axs, label="in-plane speed (m/s), clipped", extend="max", shrink=0.6)
fig.suptitle(f"Flow inside each stick, colour limit {vmax*1e3:.1f} mm/s (inlet 200 mm/s); white outline: stick, "
             "grey: seal; z = 0, t* = 1\nmeasured 5 g sticks and permeability, 10 mm sheet spacing (provisional)",
             fontsize=10)
fig.savefig(sys.argv[2], dpi=150)
print("vmax m/s", vmax)

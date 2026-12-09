"""Aligned vs staggered three-sheet stack: streamwise velocity (m/s) at z = 0 with equal-flow streamlines.
Usage: python3 render_stack_closeup.py paraview_data/aligned_active_3433500 paraview_data/staggered_active_3433502 figures/stack_closeup_streamlines.png
       add --flat for the flat stack (sheets parallel to the flow, 768x160x48, wider x window)
"""
import sys, struct
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt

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

flat = "--flat" in sys.argv; sys.argv = [a for a in sys.argv if a != "--flat"]
runs = [(load(sys.argv[1]), "Aligned"), (load(sys.argv[2]), "Staggered (middle sheet shifted 6.25 mm)")]
vmax = max(0.2*np.where(vf >= 0.5, u[0], 0).max() for (X, Y, chi, vf, u), _ in runs)
fig, axs = plt.subplots(2, 1, figsize=(10, 6.5 if flat else 8.5), constrained_layout=True)
for a, ((X, Y, chi, vf, u), name) in zip(axs, runs):
    fluid = vf >= 0.5
    ux = np.ma.masked_where(~fluid, u[0]*0.20)
    XC, YC = 0.5*(X[1:]+X[:-1]), 0.5*(Y[1:]+Y[:-1])
    XS = np.linspace(float(XC[0]), float(XC[-1]), XC.size); YS = np.linspace(float(YC[0]), float(YC[-1]), YC.size)
    i0 = 2; q = np.concatenate([[0], np.cumsum(np.where(fluid[:, i0], u[0][:, i0], 0)*np.diff(Y))])
    NL = 60; ys = np.interp((np.arange(NL)+0.5)/NL*q[-1], q, Y)
    seeds = np.column_stack([np.full(NL, XS[i0]), ys])
    us = np.where(fluid, u[0], np.nan); vs = np.where(fluid, u[1], np.nan)
    m = a.pcolormesh(X, Y, ux, cmap="coolwarm", shading="flat", vmin=0, vmax=vmax)
    a.pcolormesh(X, Y, np.ma.masked_where(fluid, np.ones_like(vf)), cmap="Greys", vmin=0, vmax=1.2, shading="flat")
    a.contour(XC, YC, chi, [0.5], colors="k", linewidths=0.7)
    a.streamplot(XS, YS, us, vs, start_points=seeds, density=20, integration_direction="forward", maxlength=80,
                 color="k", linewidth=0.5, arrowsize=0)
    a.set_xlim(*((168, 242) if flat else (178, 232))); a.set_aspect("equal"); a.set_ylabel("y (mm)"); a.set_title(name, fontsize=10)
axs[-1].set_xlabel("x (mm)")
fig.colorbar(m, ax=axs, label="$u_x$ (m/s)", shrink=0.8)
fig.suptitle(("Flat three-sheet stack (sheets parallel to the flow), 3 sticks per sheet, 10 mm spacing (provisional), 768×160×48"
              if flat else "Three-sheet stack, 10 mm spacing (provisional), 768×192×48") + ", z = 0, t* = 1, inlet 0.20 m/s\n"
             "Streamlines: equal flow between neighbours (closer = faster); grey: solid seals; black outline: sticks",
             fontsize=10)
fig.savefig(sys.argv[3], dpi=150)
print("vmax m/s", vmax)

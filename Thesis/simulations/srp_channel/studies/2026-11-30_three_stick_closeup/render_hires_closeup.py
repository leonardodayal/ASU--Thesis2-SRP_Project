"""Close-up of streamwise velocity (m/s) at z = 0 with equal-flow streamlines seeded at the inlet.
Usage: python3 render_hires_closeup.py paraview_data/hires_active_3420830 figures/hires_closeup_streamlines_3420830.png
"""
import sys, struct
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
root = Path(sys.argv[1]) / "ensight" / "srp_channel"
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
chi = field("porous_mask")[0][k]; vf = field("wall_vf")[0][k]
u = field("velocity", 3)[:, k]; p = field("pressure")[0][k]
X, Y = x*100, y*100
fluid = vf >= 0.5
ux = np.ma.masked_where(~fluid, u[0]*0.20)
pp = p*0.04816; pp = np.ma.masked_where(~fluid, pp - np.median(pp[:, -5:]))
xs = np.where(chi.max(axis=0) > 0)[0]; xc = 0.5*(X[xs[0]] + X[xs[-1]+1])
XC, YC = 0.5*(X[1:]+X[:-1]), 0.5*(Y[1:]+Y[:-1])
XS, YS = np.linspace(float(XC[0]), float(XC[-1]), XC.size), np.linspace(float(YC[0]), float(YC[-1]), YC.size)  # exact spacing for streamplot
# Seed at the inlet so each pair of neighbouring lines carries the same flow (equal-flux seeding)
i0 = 2; q = np.concatenate([[0], np.cumsum(np.where(fluid[:, i0], u[0][:, i0], 0)*np.diff(Y))])
NL = 60; ys = np.interp((np.arange(NL)+0.5)/NL*q[-1], q, Y)
seeds = np.column_stack([np.full(NL, XS[i0]), ys])
print("inlet u_x range (m/s):", 0.2*u[0][:, i0][fluid[:, i0]].min(), 0.2*u[0][:, i0][fluid[:, i0]].max())
us = np.where(fluid, u[0], np.nan); vs = np.where(fluid, u[1], np.nan)
fig, a = plt.subplots(figsize=(8, 7), constrained_layout=True)
m = a.pcolormesh(X, Y, ux, cmap="coolwarm", shading="flat", vmin=0)
a.pcolormesh(X, Y, np.ma.masked_where(fluid, np.ones_like(vf)), cmap="Greys", vmin=0, vmax=1.2, shading="flat")
fig.colorbar(m, ax=a, label="$u_x$ (m/s)", shrink=0.9)
a.contour(XC, YC, chi, [0.5], colors="k", linewidths=0.7)
a.streamplot(XS, YS, us, vs, start_points=seeds, density=20, integration_direction="forward", maxlength=50,
             color="k", linewidth=0.5, arrowsize=0)
a.set_xlim(xc-12, xc+28); a.set_aspect("equal"); a.set_xlabel("x (mm)"); a.set_ylabel("y (mm)")
a.set_title("High-res close-up (768×192×48), z = 0, t* = 1, inlet 0.20 m/s\n"
            "Streamlines: equal flow between neighbours (closer = faster); grey: solid seals", fontsize=10)
fig.savefig(sys.argv[2], dpi=150)
print(X[0], X[-1], Y[0], Y[-1], xc, ux.max(), pp.max())

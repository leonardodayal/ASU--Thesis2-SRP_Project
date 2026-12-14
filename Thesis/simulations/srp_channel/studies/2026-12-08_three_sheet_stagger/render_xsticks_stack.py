"""Along-flow four-sheet stack (sticks along x, periodic in y and z): streamwise velocity in m/s.
Left: y-z section at mid-stick (x = 200 mm), tiled two periods in z. Right: x-y cut through the stick centre (z = 0).
Last Ensight step. Usage: python3 render_xsticks_stack.py paraview_data/xsticks4_active_<job> figures/xsticks4_stack.png
"""
import sys, struct
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt

U_REF = 0.20  # m/s per model unit of velocity
root = Path(sys.argv[1]) / "ensight" / "srp_channel"
g = (root / "geometry").read_bytes(); o = g.index(b"block rectilinear") + 80
nx, ny, nz = struct.unpack("<3i", g[o:o+12]); o += 12
X = np.frombuffer(g, "<f4", nx, o)*100; o += 4*nx      # mm
Y = np.frombuffer(g, "<f4", ny, o)*100; o += 4*ny
Z = np.frombuffer(g, "<f4", nz, o)*100
shape = (nz-1, ny-1, nx-1); n = int(np.prod(shape))
step = sorted(p.suffix[1:] for p in (root / "porous_mask").iterdir())[-1]
t = float((root / "nga.case").read_text().split("time values:")[1].split()[-1])
def field(name, nc=1):
    d = (root / name / f"{name}.{step}").read_bytes()
    return np.frombuffer(d, "<f4", nc*n, 244).astype(float).reshape((nc,)+shape)
chi, vf, u = field("porous_mask")[0], field("wall_vf")[0], field("velocity", 3)
XC, YC, ZC = (0.5*(A[1:]+A[:-1]) for A in (X, Y, Z))
i = int(np.argmin(abs(XC-200))); k = int(np.argmin(abs(ZC)))
fluid = vf >= 0.5
ux = np.ma.masked_where(~fluid, u[0]*U_REF)
vmax = float(ux.max())

fig, (a, b) = plt.subplots(1, 2, figsize=(13, 7), constrained_layout=True, gridspec_kw={"width_ratios": [1, 2.4]})
# y-z section, two z periods side by side.
Lz = Z[-1]-Z[0]; Z2 = np.concatenate([Z, Z[1:]+Lz]); ZC2 = 0.5*(Z2[1:]+Z2[:-1])
sec = lambda f: np.concatenate([f[:, :, i].T]*2, axis=1)
m = a.pcolormesh(Z2, Y, np.ma.masked_where(~sec(fluid), sec(u[0]*U_REF)), cmap="coolwarm", vmin=0, vmax=vmax)
a.pcolormesh(Z2, Y, np.ma.masked_where(sec(fluid), np.ones((ny-1, 2*(nz-1)))), cmap="Greys", vmin=0, vmax=1.2)
a.contour(ZC2, YC, sec(chi), [0.5], colors="k", linewidths=0.7)
a.axvline(Z[-1], color="0.3", ls="--", lw=1)
a.set_aspect("equal"); a.set_xlabel("z (mm)"); a.set_ylabel("y (mm)")
a.set_title(f"Section at x = {XC[i]:.0f} mm (mid-stick), two z periods\n(dashed: period boundary)", fontsize=10)
# x-y cut through the stick centre, with streamlines.
fx = fluid[k]
b.pcolormesh(X, Y, np.ma.masked_where(~fx, u[0][k]*U_REF), cmap="coolwarm", vmin=0, vmax=vmax)
b.pcolormesh(X, Y, np.ma.masked_where(fx, np.ones((ny-1, nx-1))), cmap="Greys", vmin=0, vmax=1.2)
b.contour(XC, YC, chi[k], [0.5], colors="k", linewidths=0.7)
XS = np.linspace(float(XC[0]), float(XC[-1]), XC.size); YS = np.linspace(float(YC[0]), float(YC[-1]), YC.size)
b.streamplot(XS, YS, np.where(fx, u[0][k], np.nan), np.where(fx, u[1][k], np.nan), density=(3, 2), color="k",
             linewidth=0.4, arrowsize=0)
b.set_xlim(130, 270); b.set_aspect("equal"); b.set_xlabel("x (mm)")
b.set_title(f"Lengthwise cut through the stick centres (z = {ZC[k]:.1f} mm)", fontsize=10)
fig.colorbar(m, ax=(a, b), label="$u_x$ (m/s)", shrink=0.7)
fig.suptitle(f"Four-sheet stack, sticks along the flow, periodic in y (40 mm) and z (12.5 mm), t* = {t:g}, inlet 0.20 m/s\n"
             "arcs from 3.81 mm onto 0.74 mm sheet/seals, 100 mm sticks with 10 mm end tapers, 10 mm spacing "
             f"(all provisional), {nx-1}×{ny-1}×{nz-1}; grey: solid sheet; black outline: sticks", fontsize=10)
fig.savefig(sys.argv[2], dpi=150)
print("vmax m/s", vmax, "x section", XC[i], "z cut", ZC[k])

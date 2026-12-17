"""Full 8-stick packet, finest grid (G3, 768x192x192, t* = 3): mid-height slice in physical units.
Usage: python3 render_full_packet.py ENSIGHT_DIR OUT.png   (ENSIGHT_DIR = .../g3_ellipse_t3/ensight/srp_channel)"""
import sys, struct
from pathlib import Path
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
root, U_REF = Path(sys.argv[1]), 0.20  # m/s
g = (root / "geometry").read_bytes(); o = g.index(b"block rectilinear") + 80
nx, ny, nz = struct.unpack("<3i", g[o:o+12]); o += 12; ax = []
for n in (nx, ny, nz): ax.append(np.frombuffer(g, "<f4", n, o).astype(float)*100); o += 4*n
X, Y, Z = ax; shape = (nz-1, ny-1, nx-1); N = int(np.prod(shape)); k = int(np.searchsorted(Z, 0.5*(Z[0]+Z[-1])))
field = lambda name, c=0: np.array(np.memmap(root / name / f"{name}.000002", "<f4", "r", 244+4*c*N, shape)[k], float)
chi, vf, ux, uy = field("porous_mask"), field("wall_vf"), field("velocity", 0)*U_REF, field("velocity", 1)*U_REF
fl = vf >= 0.5; mid = lambda A: 0.5*(A[1:]+A[:-1]); XC, YC = mid(X), mid(Y)
print("shape", shape, "cell mm", np.diff(X)[0], np.diff(Y)[0], np.diff(Z)[0], "x", X[[0, -1]], "y", Y[[0, -1]], "z slice", mid(Z)[k])
print("fluid y", YC[fl[:, 0]][[0, -1]], "stick x", XC[(chi > .5).any(0)][[0, -1]], "sticks", int((np.diff((chi[:, abs(XC-200).argmin()] > .5).astype(int)) == 1).sum()), "ux", ux.min(), ux.max())
x0, x1 = 160, 270; i = np.where((XC > x0-1) & (XC < x1+1))[0]
plt.rcParams.update({"font.size": 15})
fig, a = plt.subplots(figsize=(9.6, 7.6))
m = a.pcolormesh(X, Y, np.ma.masked_where(~fl, ux), cmap="coolwarm", vmin=0, vmax=0.6, rasterized=True)
a.pcolormesh(X, Y, np.ma.masked_where(fl, np.ones(fl.shape)), cmap="Greys", vmin=0, vmax=1.3)
a.contour(XC, YC, np.where(fl, chi, 0), [0.5], colors="k", linewidths=1.6)
# Flow lines: equal share of the air between neighbours (contours of the cumulative flow across y), so none end at a seal.
psi = np.cumsum(np.where(fl, ux, 0)*np.diff(Y)[:, None], 0); psi /= psi[-1]
a.contour(XC[i], Y[1:], psi[:, i], (np.arange(32)+0.5)/32, colors="k", linewidths=0.7)
for y in (-26, 0, 26): a.annotate("", (176, y), (163, y), arrowprops=dict(arrowstyle="-|>,head_width=0.5,head_length=0.9", color="k", lw=3.5))
a.text(170, 8, "air in\n0.20 m/s", ha="center", va="center", fontsize=14, weight="bold", bbox=dict(fc="w", ec="none", pad=2))
a.set_aspect("equal"); a.set_xlim(x0, x1); a.set_ylim(-52, 52); a.set_xlabel("x (mm)"); a.set_ylabel("y (mm)")
fig.colorbar(m, ax=a, extend="max", shrink=0.8, pad=0.02, label="air speed along the flow (m/s)")
fig.savefig(sys.argv[2], dpi=220, bbox_inches="tight")

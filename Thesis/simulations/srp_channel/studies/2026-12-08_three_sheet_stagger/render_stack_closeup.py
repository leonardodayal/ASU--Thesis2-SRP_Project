"""Aligned vs staggered three-sheet stack: streamwise velocity (m/s) at z = 0 with equal-flow streamlines.
Usage: python3 render_stack_closeup.py paraview_data/aligned_active_3433500 paraview_data/staggered_active_3433502 figures/stack_closeup_streamlines.png
       add --flat for the flat stack (sheets parallel to the flow, 768x160x48, wider x window)
       add --tile (with --flat) to repeat the domain one height up and down, as in an infinite stack
       add --four for the periodic four-sheet stacks (2026-12-14: 768x256x32, 40 mm period, measured 5 g sticks)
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

def ens_time(run):
    """Time t* of the last Ensight step (the one load() reads)."""
    return float((Path(run) / "ensight" / "srp_channel" / "nga.case").read_text().split("time values:")[1].split()[-1])

flat = "--flat" in sys.argv; tile = "--tile" in sys.argv; four = "--four" in sys.argv
sys.argv = [a for a in sys.argv if a not in ("--flat", "--tile", "--four")]
def tiled(X, Y, chi, vf, u):
    # Copies of the domain shifted by its height Ly up and down. Periodic runs repeat exactly; in the slip runs the
    # walls are mirror planes and the fields are mirror-symmetric about y = 0, so a shifted copy equals the
    # mirrored continuation.
    L = Y[-1] - Y[0]
    return (X, np.concatenate([Y - L, Y[1:], Y[1:] + L]), np.concatenate([chi]*3), np.concatenate([vf]*3),
            np.concatenate([u]*3, axis=1))
runs = [(load(sys.argv[1]), "Aligned"),
        (load(sys.argv[2]), "Staggered (" + ("every other sheet" if four else "middle sheet") + " shifted 6.25 mm)")]
if tile: runs = [(tiled(*r), n) for r, n in runs]
vmax = max(0.2*np.where(vf >= 0.5, u[0], 0).max() for (X, Y, chi, vf, u), _ in runs)
fig, axs = plt.subplots(*((1, 2) if tile else (2, 1)), figsize=(12, 8.5) if tile else (10, 6.5 if flat else 8.5),
                        constrained_layout=True)
for a, ((X, Y, chi, vf, u), name) in zip(axs, runs):
    fluid = vf >= 0.5
    ux = np.ma.masked_where(~fluid, u[0]*0.20)
    XC, YC = 0.5*(X[1:]+X[:-1]), 0.5*(Y[1:]+Y[:-1])
    XS = np.linspace(float(XC[0]), float(XC[-1]), XC.size); YS = np.linspace(float(YC[0]), float(YC[-1]), YC.size)
    i0 = 2; q = np.concatenate([[0], np.cumsum(np.where(fluid[:, i0], u[0][:, i0], 0)*np.diff(Y))])
    NL = (168 if four else 180) if tile else 60  # four: even count per sheet, so no seed sits on a stick centreline
    ys = np.interp((np.arange(NL)+0.5)/NL*q[-1], q, Y)
    seeds = np.column_stack([np.full(NL, XS[i0]), ys])
    us = np.where(fluid, u[0], np.nan); vs = np.where(fluid, u[1], np.nan)
    m = a.pcolormesh(X, Y, ux, cmap="coolwarm", shading="flat", vmin=0, vmax=vmax)
    a.pcolormesh(X, Y, np.ma.masked_where(fluid, np.ones_like(vf)), cmap="Greys", vmin=0, vmax=1.2, shading="flat")
    a.contour(XC, YC, chi, [0.5], colors="k", linewidths=0.7)
    a.streamplot(XS, YS, us, vs, start_points=seeds, density=20, integration_direction="forward", maxlength=80,
                 color="k", linewidth=0.5, arrowsize=0)
    if tile:
        for yb in (Y[0] + (Y[-1] - Y[0])/3, Y[-1] - (Y[-1] - Y[0])/3): a.axhline(yb, color="0.3", ls="--", lw=1)
        a.set_xlabel("x (mm)")
        if four: a.set_ylim(Y[0] + 2.5, Y[-1] - 2.5)  # streamlines near the outer edges leave the tiled window
    a.set_xlim(*((168, 242) if flat else (178, 232))); a.set_aspect("equal"); a.set_ylabel("y (mm)"); a.set_title(name, fontsize=10)
if not tile: axs[-1].set_xlabel("x (mm)")
fig.colorbar(m, ax=axs, label="$u_x$ (m/s)", shrink=0.8)
fig.suptitle(("Four-sheet stack, periodic in y (40 mm period), sticks across the flow, 3 sticks per sheet\n"
              "arcs from 3.81 mm onto 0.74 mm seals (provisional), 10 mm spacing (provisional), 768×256×32" if four else
              "Flat three-sheet stack (sheets parallel to the flow), 3 sticks per sheet, 10 mm spacing (provisional), 768×160×48"
              if flat else "Three-sheet stack, 10 mm spacing (provisional), 768×192×48") + f", z = 0, t* = {ens_time(sys.argv[1]):g}, inlet 0.20 m/s\n"
             "Streamlines: equal flow between neighbours (closer = faster); grey: solid seals; black outline: sticks"
             + (f"\nSimulated domain between the dashed lines (y = {Y[0] + (Y[-1] - Y[0])/3:.0f} to "
                f"{Y[-1] - (Y[-1] - Y[0])/3:.0f} mm); copies above and below show the repeating stack" if tile else ""),
             fontsize=10)
fig.savefig(sys.argv[3], dpi=150)
print("vmax m/s", vmax)

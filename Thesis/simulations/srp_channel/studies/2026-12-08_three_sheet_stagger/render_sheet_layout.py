#!/usr/bin/env python3
"""Plot the x-y plane at z=0 for one or more three-sheet runs, in physical units.

Top row: porous mask (sticks) with solid seals in grey. Bottom row: u_x.
Lengths use L_ref = 0.10 m (mm on the axes) and velocity U_ref = 0.20 m/s.
Each RUN directory must contain ensight/srp_channel as copied from Sol.

Example:
  python3 -I render_sheet_layout.py out.png aligned=RUN_A staggered=RUN_B
"""
import argparse
import struct
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

L_MM = 100.0   # 1 model length unit = 100 mm
U_MS = 0.20    # 1 model velocity unit = 0.20 m/s


def read_last(root):
    root = Path(root) / "ensight" / "srp_channel"
    g = (root / "geometry").read_bytes()
    o = g.index(b"block rectilinear") + 80
    nx, ny, nz = struct.unpack("<3i", g[o:o + 12]); o += 12
    x = np.frombuffer(g, "<f4", nx, o); o += 4 * nx
    y = np.frombuffer(g, "<f4", ny, o); o += 4 * ny
    z = np.frombuffer(g, "<f4", nz, o)
    shape = (nz - 1, ny - 1, nx - 1)
    n = int(np.prod(shape))
    step = sorted(p.suffix[1:] for p in (root / "porous_mask").iterdir())[-1]

    def field(name, ncomp=1):
        d = (root / name / f"{name}.{step}").read_bytes()
        return np.frombuffer(d, "<f4", ncomp * n, 244).astype(float).reshape((ncomp,) + shape)

    k = int(np.searchsorted(z, 0.0)) - 1   # cell layer containing z=0
    return (x, y, field("porous_mask")[0][k], field("wall_vf")[0][k],
            field("velocity", 3)[0][k])


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("out")
    ap.add_argument("runs", nargs="+", help="label=RUN_DIR")
    ap.add_argument("--xlim", type=float, nargs=2, default=(170.0, 230.0), help="x range in mm")
    a = ap.parse_args()

    cols = [r.split("=", 1) for r in a.runs]
    fig, axes = plt.subplots(2, len(cols), figsize=(4.2 * len(cols), 7.5), squeeze=False,
                             constrained_layout=True)
    for c, (label, run) in enumerate(cols):
        x, y, chi, vf, ux = read_last(run)
        X, Y = x * L_MM, y * L_MM
        solid = np.ma.masked_where(vf >= 0.5, np.ones_like(vf))
        ax = axes[0, c]
        m0 = ax.pcolormesh(X, Y, chi, cmap="Greens", vmin=0, vmax=1)
        ax.pcolormesh(X, Y, solid, cmap="Greys", vmin=0, vmax=1.6)
        ax.set_title(f"{label}: sticks green, seals grey")
        ax = axes[1, c]
        m1 = ax.pcolormesh(X, Y, np.ma.masked_where(vf < 0.5, ux * U_MS), cmap="viridis")
        ax.set_title(f"{label}: $u_x$ at z = 0")
        fig.colorbar(m1, ax=ax, label="$u_x$ (m/s)")
        for ax in axes[:, c]:
            ax.set_xlim(*a.xlim); ax.set_aspect("equal")
            ax.set_xlabel("x (mm)"); ax.set_ylabel("y (mm)")
    fig.colorbar(m0, ax=axes[0, -1], label="porous fraction")
    fig.suptitle("Three sheets, provisional 10 mm centre-to-centre spacing")
    fig.savefig(a.out, dpi=160)


if __name__ == "__main__":
    main()

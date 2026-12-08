#!/usr/bin/env python3
"""Before/after figure for the wall-face fix: x-velocity with streamlines on
the z=0 slice, and the volume flow through every x plane divided by the inlet
flow (exactly 1 everywhere when no flow crosses the solid walls).

  python3 -I render_wall_fix_proof.py BEFORE_RUN AFTER_RUN out.png [XMIN XMAX]
"""
import sys
from pathlib import Path

import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

sys.path.insert(0, str(Path(__file__).resolve().parent))
from measure_separator_flux import read_case  # noqa: E402


def load(run):
    root = Path(run) / "ensight" / "srp_channel"
    step = sorted((root / "velocity").iterdir())[-1].suffix.lstrip(".")
    x, y, z, u, vf, chi = read_case(root, step)
    n = u.size
    v = np.frombuffer((root / "velocity" / f"velocity.{step}").read_bytes(), "<f4", 3 * n, 244)
    v = v.astype(float).reshape((3,) + u.shape)[1]
    area = np.outer(np.diff(z), np.diff(y))
    # Face velocities already carry the wall fraction (VF-scaled forcing), so
    # the flow is u*area; multiplying by VF again would undercount cut cells.
    flow = np.array([(u[:, :, i] * area).sum() for i in range(u.shape[2])])
    return x, y, z, u, v, vf, chi, flow / flow[0]


def main():
    before, after, out = sys.argv[1:4]
    x0, x1 = (float(v) for v in sys.argv[4:6]) if len(sys.argv) > 5 else (1.8, 2.6)
    runs = [("Before fix", before), ("After fix", after)]
    data = [load(r) for _, r in runs]
    fig = plt.figure(figsize=(13, 11), constrained_layout=True)
    grid = fig.add_gridspec(3, 1, height_ratios=[1, 1, 0.55])
    for row, ((label, _), (x, y, z, u, v, vf, chi, flow)) in enumerate(zip(runs, data)):
        ax = fig.add_subplot(grid[row])
        k = len(z) // 2 - 1 if len(z) % 2 else len(z) // 2
        xm, ym = 0.5 * (x[1:] + x[:-1]), 0.5 * (y[1:] + y[:-1])
        uk = np.ma.masked_where(vf[k] < 1e-6, u[k])
        mesh = ax.pcolormesh(x, y, uk, cmap="coolwarm", vmin=0.3, vmax=2.3, shading="flat")
        ax.pcolormesh(x, y, np.ma.masked_where(vf[k] >= 1e-6, np.ones_like(vf[k])),
                      cmap="Greys", vmin=0, vmax=1.2, shading="flat")
        ax.contour(xm, ym, chi[k], levels=[0.5], colors="k", linewidths=1.0)
        keep = (xm > x0 - 0.05) & (xm < x1 + 0.05)
        # streamplot needs exactly uniform coordinates (Ensight stores float32).
        xs = np.linspace(float(xm[keep][0]), float(xm[keep][-1]), int(keep.sum()))
        ys = np.linspace(float(ym[0]), float(ym[-1]), len(ym))
        ax.streamplot(xs, ys, u[k][:, keep], v[k][:, keep], color="white",
                      density=1.6, linewidth=0.7, arrowsize=0.6)
        worst = abs(flow - 1).max()
        ax.set_xlim(x0, x1); ax.set_aspect("equal"); ax.set_ylabel("y")
        ax.set_title(f"{label} ({Path(runs[row][1]).name}): flow through any x plane / inlet flow "
                     f"deviates by up to {100 * worst:.2f}%", loc="left", fontsize=10)
    fig.colorbar(mesh, ax=fig.axes, label="x velocity u/U_in (z=0, t*=1)", shrink=0.5)
    ax = fig.add_subplot(grid[2])
    for (label, _), d, style in zip(runs, data, ("r-", "k-")):
        xm = 0.5 * (d[0][1:] + d[0][:-1])
        ax.plot(xm, d[7], style, lw=1.5, label=label)
    ax.axhline(1.0, color="0.5", lw=0.8, ls=":")
    ax.set_xlim(x0, x1); ax.set_xlabel("x"); ax.set_ylabel("flow / inlet flow")
    ax.set_title("Flow through each x plane / inlet flow: must equal 1 everywhere if no flow crosses the walls",
                 loc="left", fontsize=10)
    ax.legend()
    fig.savefig(out, dpi=130)
    for (label, _), d in zip(runs, data):
        print(f"{label}: min flow ratio {d[7].min():.6f}, max {d[7].max():.6f}")


if __name__ == "__main__":
    main()

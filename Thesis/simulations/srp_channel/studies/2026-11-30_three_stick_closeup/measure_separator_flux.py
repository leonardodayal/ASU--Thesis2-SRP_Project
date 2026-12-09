#!/usr/bin/env python3
"""Split the streamwise flux at the stick sheet by cell type for one or more runs.

Each RUN directory must contain ensight/srp_channel and monitor/ as copied from
Sol. Velocity is NGA2's cell-centred Ensight field, so fluxes are close
estimates of the face fluxes, not exact values.

Example:
  python3 -I measure_separator_flux.py paraview_data/g2_half_separator_mature_active_3027107 \
      paraview_data/<new_run>
"""
import argparse
import struct
from pathlib import Path

import numpy as np


def read_case(root, step):
    g = (root / "geometry").read_bytes()
    o = g.index(b"block rectilinear") + 80
    nx, ny, nz = struct.unpack("<3i", g[o:o + 12]); o += 12
    x = np.frombuffer(g, "<f4", nx, o); o += 4 * nx
    y = np.frombuffer(g, "<f4", ny, o); o += 4 * ny
    z = np.frombuffer(g, "<f4", nz, o)
    shape = (nz - 1, ny - 1, nx - 1)
    n = int(np.prod(shape))

    def field(name, ncomp=1):
        d = (root / name / f"{name}.{step}").read_bytes()
        a = np.frombuffer(d, "<f4", ncomp * n, 244).astype(float)
        return a.reshape((ncomp,) + shape)

    return x, y, z, field("velocity", 3)[0], field("wall_vf")[0], field("porous_mask")[0]


def sample_drop(monitor, window):
    rows = [l.split() for l in (monitor / "flow_balance").read_text().splitlines()[2:]]
    rows = np.array([[float(v) for v in r] for r in rows if len(r) == 11])
    t_end = rows[-1, 1]
    keep = rows[:, 1] >= t_end - window
    return t_end, rows[keep, 10].mean()


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("runs", nargs="+", type=Path)
    p.add_argument("--sheet-x", type=float, default=2.0)
    p.add_argument("--window", type=float, default=0.05,
                   help="time window at the end of the run for the mean sample drop")
    a = p.parse_args()

    for run in a.runs:
        root = run / "ensight" / "srp_channel"
        step = sorted((root / "velocity").iterdir())[-1].suffix.lstrip(".")
        x, y, z, U, vf, chi = read_case(root, step)
        xm = 0.5 * (x[:-1] + x[1:])
        area = np.outer(np.diff(z), np.diff(y))
        t_end, drop = sample_drop(run / "monitor", a.window)
        print(f"\n{run.name}: grid {U.shape[2]}x{U.shape[1]}x{U.shape[0]}, "
              f"t*={t_end:g}, mean sample pressure drop {drop:.6g} (last {a.window:g})")
        print(f"  min wall_vf {vf.min():.3g}")
        # The two cell columns either side of the sheet centre.
        for i in sorted(np.argsort(np.abs(xm - a.sheet_x))[:2]):
            u, v, c = U[:, :, i], vf[:, :, i], chi[:, :, i]
            total = (u * area).sum()
            classes = {
                "solid (VF<1e-6)": v < 1e-6,
                "cut, VF<=0.5": (v >= 1e-6) & (v <= 0.5),
                "cut, 0.5<VF<1": (v > 0.5) & (v < 1.0 - 1e-6),
                "fluid, porous": (v >= 1.0 - 1e-6) & (c > 0),
                "fluid, open": (v >= 1.0 - 1e-6) & (c == 0),
            }
            print(f"  x={xm[i]:.4f}   {'cells':16s} area   flux   mean u  mean chi")
            for name, m in classes.items():
                if not m.any():
                    continue
                ar = area[m].sum()
                fl = (u * area)[m].sum()
                print(f"             {name:16s} {ar / area.sum():.3f}  {fl / total:.3f}  "
                      f"{fl / ar:6.3f}  {c[m].mean():.2f}")


if __name__ == "__main__":
    main()

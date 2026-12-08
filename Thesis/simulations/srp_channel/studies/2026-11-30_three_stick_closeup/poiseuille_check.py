#!/usr/bin/env python3
"""Compare the separator-channel benchmark with plane Poiseuille flow.

Each RUN is a copied run directory (input, monitor/, ensight/srp_channel) of an
input.pois.* case: the separators span x=1.5-2.5 and form three channels of
width h (the rod diameter), centred on the rod positions.  For fully developed
laminar flow with mean velocity Ubar = Uin*Ly/(3h):

  u(y)  = 1.5 Ubar (1 - (2 (y - yc)/h)^2)
  dp/dx = -12 mu Ubar / h^2

Pass the G1, G2 and G3 runs of one geometry, in that order, to get observed
orders of accuracy.

  python3 -I poiseuille_check.py RUN_G1 RUN_G2 RUN_G3 [--plot out.png]
"""
import argparse
import math
import sys
from pathlib import Path

import numpy as np

# Run with python3 -I, which drops the script directory from sys.path.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from measure_separator_flux import read_case  # noqa: E402


def read_input(run):
    values = {}
    for line in (run / "input").read_text().splitlines():
        if ":" in line and not line.lstrip().startswith("#"):
            key, value = line.split(":", 1)
            values[key.strip()] = value.split()[0] if value.split() else ""
    return values


def analyse(run, x_lo, x_hi):
    inp = read_input(run)
    mu, uin, ly = (float(inp[k]) for k in ("Dynamic viscosity", "Inlet velocity", "Ly"))
    h, span, n = float(inp["Rod diameter"]), float(inp["Rod center span"]), int(inp["Rod count"])
    root = run / "ensight" / "srp_channel"
    step = sorted((root / "velocity").iterdir())[-1].suffix.lstrip(".")
    x, y, z, u, vf, _ = read_case(root, step)
    count = u.size
    data = (root / "pressure" / f"pressure.{step}").read_bytes()
    p = np.frombuffer(data, "<f4", count, 244).astype(float).reshape(u.shape)
    # The flow is z-invariant: average over z.
    u, p, vf = u.mean(0), p.mean(0), vf.mean(0)
    xm, ym, dy = 0.5 * (x[1:] + x[:-1]), 0.5 * (y[1:] + y[:-1]), np.diff(y)
    i_mid = int(np.argmin(abs(xm - 2.0)))
    in_fit = (xm >= x_lo) & (xm <= x_hi)

    ubar = uin * ly / (n * h)
    exact_dpdx = -12.0 * mu * ubar / h**2
    umax = 1.5 * ubar
    result = {"run": run.name, "ny": len(ym), "h": h, "ubar": ubar,
              "exact_dpdx": exact_dpdx, "channels": []}
    solid = vf < 1e-6
    result["max_solid_u"] = float(abs(u[solid]).max()) if solid.any() else 0.0
    profiles = []
    for c in range(n):
        yc = -0.5 * span + c * span / max(n - 1, 1)
        rows = (ym > yc - 0.5 * h) & (ym < yc + 0.5 * h)
        full = rows & (vf[:, i_mid] > 1 - 1e-6)
        exact = umax * (1.0 - (2.0 * (ym - yc) / h) ** 2)
        err = (u[:, i_mid] - exact) / umax
        flux = float((u[rows, i_mid] * vf[rows, i_mid] * dy[rows]).sum())
        # Channel-mean pressure of fully fluid rows, fitted linearly in x.
        pline = p[full][:, in_fit].mean(0)
        dpdx = float(np.polyfit(xm[in_fit], pline, 1)[0])
        result["channels"].append({
            "flux_fraction": flux / (uin * ly),
            "dpdx": dpdx,
            "dpdx_err": dpdx / exact_dpdx - 1.0,
            "profile_l2": float(np.sqrt(np.mean(err[full] ** 2))),
            "profile_max": float(abs(err[full]).max()),
            "cut_rows": int((rows & ~full & (vf[:, i_mid] > 1e-6)).sum()),
        })
        profiles.append((ym[rows] - yc, u[rows, i_mid] / umax))
    result["profiles"] = profiles
    rows = [l.split() for l in (run / "monitor" / "flow_balance").read_text().splitlines()[2:]]
    rows = np.array([[float(v) for v in r] for r in rows if len(r) == 11])
    t_end = rows[-1, 1]
    late = rows[rows[:, 1] >= t_end - 0.25, 7]
    result["drop_drift"] = float((late.max() - late.min()) / abs(late.mean()))
    result["mass_err"] = float(abs(rows[:, 4]).max())
    return result


def order(e1, e2, e3):
    e1, e2, e3 = abs(e1), abs(e2), abs(e3)
    if min(e1, e2, e3) == 0:
        return float("nan")
    return math.log(e2 / e3) / math.log(2.0) if e2 != e3 else float("inf")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("runs", nargs="+", type=Path)
    ap.add_argument("--fit", nargs=2, type=float, default=(1.8, 2.2),
                    help="x range for the pressure-gradient fit (developed flow)")
    ap.add_argument("--plot", type=Path)
    a = ap.parse_args()
    results = [analyse(r, *a.fit) for r in a.runs]

    for r in results:
        print(f"\n{r['run']}: ny={r['ny']}, h={r['h']}, Ubar={r['ubar']:.6g}, "
              f"exact dp/dx={r['exact_dpdx']:.6g}")
        print(f"  max |u| in solid cells {r['max_solid_u']:.2e}; mass error {r['mass_err']:.1e}; "
              f"drop drift over last 0.25 {r['drop_drift']:.1e}")
        print("  channel  flux share  dp/dx       dp/dx err  profile L2  profile max  cut rows")
        for c, ch in enumerate(r["channels"]):
            print(f"  {c+1:7d}  {ch['flux_fraction']:10.6f}  {ch['dpdx']:10.6g}  {ch['dpdx_err']:+9.2e}"
                  f"  {ch['profile_l2']:10.2e}  {ch['profile_max']:11.2e}  {ch['cut_rows']:8d}")

    if len(results) == 3:
        print("\nObserved order (G1-G2-G3, middle channel):")
        mid = [r["channels"][len(r["channels"]) // 2] for r in results]
        for key in ("dpdx_err", "profile_l2", "profile_max"):
            e = [m[key] for m in mid]
            print(f"  {key:11s} {e[0]:+.2e} {e[1]:+.2e} {e[2]:+.2e}  p={order(*e):.2f}")

    if a.plot:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        fig, ax = plt.subplots(figsize=(6, 4.5), constrained_layout=True)
        r0 = results[0]
        eta = np.linspace(-0.5 * r0["h"], 0.5 * r0["h"], 200)
        ax.plot(eta / r0["h"], 1 - (2 * eta / r0["h"]) ** 2, "k-", label="analytic")
        for r, mark in zip(results, "os^"):
            yy, uu = r["profiles"][len(r["profiles"]) // 2]
            ax.plot(yy / r["h"], uu, mark, ms=4, mfc="none", label=f"ny={r['ny']}")
        ax.set_xlabel("(y - y_c)/h"); ax.set_ylabel("u / u_max at x=2")
        ax.legend(); ax.set_title("Separator channel vs plane Poiseuille")
        fig.savefig(a.plot, dpi=150)
        print(f"\nplot: {a.plot}")


if __name__ == "__main__":
    main()

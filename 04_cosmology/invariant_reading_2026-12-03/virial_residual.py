#!/usr/bin/env python3
"""Does the dispersion split survive after the virial mass is removed?

The registered sample splits. Its dynamical mass is mostly Sigma_Re and R_e.
Inside each baryonic-acceleration bin, subtract the linear dependence of
log a0 on log M_dyn and test the high-Sigma versus low-Sigma residual.
A second channel would still split. A match means the split was the mass
the route already uses.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
DYN = HERE.parent / "o4_dynpop_anchor_2026-12-03"
sys.path.insert(0, str(DYN))
sys.path.insert(0, str(DYN.parents[1] / "02_galaxy_dynamics"))

import highz_a0_method as M  # noqa: E402
import run_dynpop_anchor as D  # noqa: E402


def rows():
    d = D.load_extract(DYN / "dynpop_extract.csv")
    e = D.derive(d)
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= D.Z_MIN)
    q &= np.isfinite(d["Sigma_Re"]) & (d["Sigma_Re"] > 0)
    q &= np.isfinite(e["g_Re_PLcyl"]) & (e["Re_kpc"] > 0)
    idx = np.where(q)[0]
    view = D.route_B(d, e, idx)
    f = view["f"]
    g = np.exp(view["lng"])
    keep = np.isfinite(f) & (f > D.F_KEEP[0]) & (f < D.F_KEEP[1])
    keep &= np.isfinite(g) & (g > 0)
    idx, f, g = idx[keep], f[keep], g[keep]
    g_bar = (1.0 - f) * g
    a0 = M.a0_from_fdm(g, f)
    logm = d["logMt_Re_PLcyl"][idx]
    ok = np.isfinite(a0) & np.isfinite(g_bar) & (g_bar > 0) & np.isfinite(logm)
    return g_bar[ok], d["Sigma_Re"][idx][ok], a0[ok], logm[ok]


def main() -> None:
    g_bar, sigma, a0, logm = rows()
    order = np.argsort(g_bar)
    g_bar, sigma, a0, logm = g_bar[order], sigma[order], a0[order], logm[order]
    edges = np.quantile(g_bar, np.linspace(0.0, 1.0, 5))
    print(f"n = {len(a0)}")
    signs = []
    for i in range(4):
        sel = (g_bar >= edges[i]) & (
            g_bar < edges[i + 1] if i < 3 else g_bar <= edges[i + 1]
        )
        x = logm[sel]
        y = np.log10(a0[sel])
        design = np.column_stack([np.ones(len(x)), x])
        coef, *_ = np.linalg.lstsq(design, y, rcond=None)
        resid = y - design @ coef
        cut = np.median(sigma[sel])
        high = resid[sigma[sel] >= cut]
        low = resid[sigma[sel] < cut]
        delta = float(np.median(high) - np.median(low))

        # Gaussian-consistent MAD / sqrt(n), root-sum-square, same rule as the sample.
        def sem(v):
            med = np.median(v)
            mad = np.median(np.abs(v - med))
            return 1.4826 * mad / np.sqrt(len(v))

        err = float(np.sqrt(sem(high) ** 2 + sem(low) ** 2))
        sig = abs(delta) > err
        signs.append(np.sign(delta) if sig else 0.0)
        print(
            f"bin {i}: n {sel.sum():4d}  residual Δ log10 a0 {delta:+.4f}  err {err:.4f}  {'SPLIT' if sig else 'QUIET'}"
        )
    if all(s == 0.0 for s in signs):
        print("verdict MATCH")
    else:
        print("verdict RESIDUAL")
    print("virial_residual CHECK_OK")


if __name__ == "__main__":
    main()

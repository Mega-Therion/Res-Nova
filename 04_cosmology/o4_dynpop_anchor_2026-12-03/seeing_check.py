#!/usr/bin/env python3
"""Is the dark-fraction offset the instrument?

At fixed acceleration, a trend with angular size or with signal-to-noise is
the fiber and the seeing. A trend with physical size is the galaxy.
The sample is every late type in the RC100 window with a usable NFW fraction.
"""

from __future__ import annotations

import numpy as np
from scipy.stats import spearmanr

import run_dynpop_anchor as R


def partial_spearman(y, x, control):
    """Spearman of the rank residuals of y and x after a rank regression on control."""

    def resid(a, c):
        design = np.column_stack([np.ones(len(c)), c])
        coef, *_ = np.linalg.lstsq(design, a, rcond=None)
        return a - design @ coef

    ry = resid(
        np.argsort(np.argsort(y)).astype(float),
        np.argsort(np.argsort(control)).astype(float),
    )
    rx = resid(
        np.argsort(np.argsort(x)).astype(float),
        np.argsort(np.argsort(control)).astype(float),
    )
    rho, p = spearmanr(rx, ry)
    return float(rho), float(p)


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
    ref = R.A0_REF
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.isfinite(d["fdm_Re_NFWcyl"]) & np.isfinite(d["Re_arcsec_MGE"])
    q &= np.isfinite(d["SNR_Re_SPS"]) & (d["SNR_Re_SPS"] > 0)
    q &= np.isfinite(e["Re_kpc"]) & (e["Re_kpc"] > 0)
    q &= np.isfinite(e["g_Re_NFWcyl"]) & (e["g_Re_NFWcyl"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    idx = np.where(q & win & e["late"])[0]
    g = e["g_Re_NFWcyl"][idx]
    f = d["fdm_Re_NFWcyl"][idx]
    f_std = 1.0 - 1.0 / np.sqrt(1.0 + (ref / g) ** 2)
    ok = (f > 0) & (f < 1)
    idx, g, f, f_std = idx[ok], g[ok], f[ok], f_std[ok]
    ratio = f / f_std
    rows = {
        "Re arcsec": d["Re_arcsec_MGE"][idx],
        "SNR at Re": d["SNR_Re_SPS"][idx],
        "Re kpc": e["Re_kpc"][idx],
    }
    print(f"n {len(ratio)}  median ratio {np.median(ratio):.3f}")
    for name, x in rows.items():
        rho, p = partial_spearman(ratio, x, g)
        print(f"{name}: partial Spearman at fixed g {rho:+.3f}  p {p:.3e}")
    # Small versus large angular size inside acceleration quartiles.
    edges = np.quantile(g, np.linspace(0, 1, 5))
    ang = d["Re_arcsec_MGE"][idx]
    for i in range(4):
        sel = (g >= edges[i]) & (g <= edges[i + 1] if i == 3 else g < edges[i + 1])
        cut = np.median(ang[sel])
        small = float(np.median(ratio[sel][ang[sel] < cut]))
        large = float(np.median(ratio[sel][ang[sel] >= cut]))
        print(
            f"g bin {i}: small-angle {small:.3f}  large-angle {large:.3f}  gap {large - small:+.3f}"
        )
    print("seeing_check CHECK_OK")


if __name__ == "__main__":
    main()

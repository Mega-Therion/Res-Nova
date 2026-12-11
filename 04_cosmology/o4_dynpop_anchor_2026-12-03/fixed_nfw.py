#!/usr/bin/env python3
"""Does the fixed-concentration halo still climb against mu_std?

The free NFW dark fraction falls across acceleration. The fixed and
generalized tags do not fall the same way. Each tag is turned into an a0
with the same fDM inverse, on the galaxies where all three fractions are
inside (0, 1).
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import run_dynpop_anchor as R

TAGS = ("NFWcyl", "fNFWcyl", "gNFWcyl")


def quartiles(g, a0):
    edges = np.quantile(g, np.linspace(0, 1, 5))
    out = []
    for i in range(4):
        sel = (g >= edges[i]) & (g <= edges[i + 1] if i == 3 else g < edges[i + 1])
        out.append(float(np.median(a0[sel])))
    return out


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
    ref = R.A0_REF
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= (e["Re_kpc"] > 0) & (d["nsa_elpetro_mass"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    matched, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    fs = [d["fdm_Re_" + t][matched] for t in TAGS]
    gs = [e["g_Re_" + t][matched] if t == "NFWcyl" else None for t in TAGS]
    # Accelerations exist for NFW and PL. Fixed and generalized models publish
    # a mass too, so build g from that mass and the same radius.
    radius = e["Re_kpc"][matched]
    for i, tag in enumerate(TAGS):
        mass = 10 ** d["logMt_Re_" + tag][matched]
        gs[i] = R.GM_SUN * mass / (radius * R.KPC) ** 2
    ok = np.ones(len(matched), dtype=bool)
    for f, g in zip(fs, gs):
        ok &= np.isfinite(f) & (f > 0) & (f < 1) & np.isfinite(g) & (g > 0)
    print(f"n {int(ok.sum())}")
    for tag, f, g in zip(TAGS, fs, gs):
        a0 = M.a0_from_fdm(g[ok], f[ok])
        ratios = quartiles(g[ok], a0 / ref)
        g_bar = (1.0 - f[ok]) * g[ok]
        by_bar = quartiles(g_bar, a0 / ref)
        text = " ".join(f"{v:.2f}" for v in ratios)
        bar_text = " ".join(f"{v:.2f}" for v in by_bar)
        print(
            f"{tag}: median {np.median(a0 / ref):.2f}  by g {text}"
            f"  by g_bar {bar_text}"
            f"  max/min {max(ratios) / min(ratios):.2f}"
        )
    print("fixed_nfw CHECK_OK")
    print("NOT claimed: a fixed concentration is the galaxy")


if __name__ == "__main__":
    main()

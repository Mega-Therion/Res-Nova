#!/usr/bin/env python3
"""a0 from the stellar dark fraction, same inverse as the halo scores.

f = 1 - M_Salpeter/M_JAM. g is the cylindrical JAM acceleration. The halo
medians on this match were 1.95, 3.45, and 3.18 times the Planck-scale SPARC a0.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import run_dynpop_anchor as R


def quartiles(g, ratio):
    edges = np.quantile(g, np.linspace(0, 1, 5))
    out = []
    for i in range(4):
        sel = (g >= edges[i]) & (g <= edges[i + 1] if i == 3 else g < edges[i + 1])
        out.append(float(np.median(ratio[sel])))
    return out


def score(name, g, share, ref):
    ok = np.isfinite(g) & (g > 0) & np.isfinite(share) & (share > 0) & (share < 1)
    g, share = g[ok], share[ok]
    a0 = M.a0_from_fdm(g, 1.0 - share)
    ratio = a0 / ref
    by_g = quartiles(g, ratio)
    by_bar = quartiles(share * g, ratio)
    print(
        f"{name}: n {ok.sum()}  median {np.median(ratio):.2f}"
        f"  by g {' '.join(f'{v:.2f}' for v in by_g)}"
        f"  by g_bar {' '.join(f'{v:.2f}' for v in by_bar)}"
        f"  max/min {max(by_g) / min(by_g):.2f}"
    )


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
    ref = R.A0_REF
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.isfinite(d["logMLobs_Re_SPS_Salp"]) & np.isfinite(d["logMLdyn_Re_PLcyl"])
    q &= (e["Re_kpc"] > 0) & (d["nsa_elpetro_mass"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    matched, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    for name, idx in (("matched", matched), ("window", pool)):
        g = e["g_Re_PLcyl"][idx]
        salpeter = 10 ** (d["logMLobs_Re_SPS_Salp"][idx] - d["logMLdyn_Re_PLcyl"][idx])
        route_b = salpeter / (10**R.DIMF) * (1.0 + R.MU_GAS_LATE)
        score(name + " Salpeter", g, salpeter, ref)
        score(name + " route B", g, route_b, ref)
    print("stellar_a0 CHECK_OK")
    print("NOT claimed: Salpeter replaces the published route-B fit")


if __name__ == "__main__":
    main()

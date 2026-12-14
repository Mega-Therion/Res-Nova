#!/usr/bin/env python3
"""The missing receipt between two dark fractions.

f_stars = 1 - M_Salpeter/M_JAM. f_NFW is the halo fit. They are different
kinds of number. Quartiles of their difference, on the matched late types,
are the receipt the two legs did not have.
"""

from __future__ import annotations

import numpy as np

import run_dynpop_anchor as R


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.isfinite(d["fdm_Re_NFWcyl"]) & np.isfinite(d["logMLdyn_Re_PLcyl"])
    q &= np.isfinite(d["logMLobs_Re_SPS_Salp"]) & (e["Re_kpc"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    matched, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    g = e["g_Re_PLcyl"][matched]
    share = 10 ** (d["logMLobs_Re_SPS_Salp"][matched] - d["logMLdyn_Re_PLcyl"][matched])
    f_stars = 1.0 - share
    f_nfw = d["fdm_Re_NFWcyl"][matched]
    ok = (f_stars > 0) & (f_stars < 1) & (f_nfw > 0) & (f_nfw < 1) & np.isfinite(g)
    g, f_stars, f_nfw = g[ok], f_stars[ok], f_nfw[ok]
    gap = f_nfw - f_stars
    edges = np.quantile(g, np.linspace(0, 1, 5))
    print(
        f"n {ok.sum()}  median f_stars {np.median(f_stars):.3f}  median f_NFW {np.median(f_nfw):.3f}"
    )
    print(f"median gap f_NFW - f_stars {np.median(gap):+.3f}")
    for i in range(4):
        sel = (g >= edges[i]) & (g <= edges[i + 1] if i == 3 else g < edges[i + 1])
        print(
            f"bin {i}: f_stars {np.median(f_stars[sel]):.3f}"
            f"  f_NFW {np.median(f_nfw[sel]):.3f}"
            f"  gap {np.median(gap[sel]):+.3f}"
        )
    print("nfw_versus_stars CHECK_OK")
    print("NOT claimed: the halo fit is the baryon fraction")


if __name__ == "__main__":
    main()

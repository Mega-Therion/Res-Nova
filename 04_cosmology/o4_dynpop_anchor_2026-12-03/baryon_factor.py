#!/usr/bin/env python3
"""What stellar-mass factor would put these galaxies on mu_std?

factor = (baryon fraction the law allows) / (observed M_bar/M_JAM).
A constant missed component is flat across acceleration. A changing factor
is not a single mass correction.
"""

from __future__ import annotations

import numpy as np

import run_dynpop_anchor as R


def mu_std(x):
    return x / np.sqrt(1.0 + x * x)


def quartile_factors(g, share):
    ok = np.isfinite(g) & (g > 0) & np.isfinite(share) & (share > 0) & (share < 1.5)
    g, share = g[ok], share[ok]
    factor = mu_std(g / R.A0_REF) / share
    edges = np.quantile(g, np.linspace(0, 1, 5))
    out = []
    for i in range(4):
        sel = (g >= edges[i]) & (g <= edges[i + 1] if i == 3 else g < edges[i + 1])
        out.append(float(np.median(factor[sel])))
    return int(ok.sum()), float(np.median(factor)), out


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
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
    g = e["g_Re_PLcyl"][matched]
    salpeter = 10 ** (
        d["logMLobs_Re_SPS_Salp"][matched] - d["logMLdyn_Re_PLcyl"][matched]
    )
    route_b = salpeter / (10**R.DIMF) * (1.0 + R.MU_GAS_LATE)
    for name, share in (("Salpeter", salpeter), ("route B", route_b)):
        n, med, quarts = quartile_factors(g, share)
        text = " ".join(f"{v:.2f}" for v in quarts)
        print(f"{name}: n {n}  median factor {med:.2f}  quartiles {text}")
        if max(quarts) / min(quarts) < 1.25:
            print(f"{name} shape FLAT")
        else:
            print(f"{name} shape CHANGES")
    print("baryon_factor CHECK_OK")
    print("NOT claimed: the factor is unseen gas")


if __name__ == "__main__":
    main()

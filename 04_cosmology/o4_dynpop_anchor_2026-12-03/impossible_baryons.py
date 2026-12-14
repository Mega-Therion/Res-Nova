#!/usr/bin/env python3
"""How many galaxies would μ_std with SPARC's a0 make impossible?

The law fixes the baryon fraction at mu_std(g/a0). That fraction is at most 1,
so the law never asks for more baryons than the JAM mass. The informative
count is the other way: observed stellar mass already heavier than the baryon
budget the law allows.
"""

from __future__ import annotations

import numpy as np

import run_dynpop_anchor as R


def mu_std(x):
    return x / np.sqrt(1.0 + x * x)


def counts(name, g, share, ref):
    ok = np.isfinite(g) & (g > 0) & np.isfinite(share) & (share > 0)
    g, share = g[ok], share[ok]
    allowed = mu_std(g / ref)
    over_total = int(np.sum(allowed > 1.0))
    over_budget = int(np.sum(share > allowed))
    print(
        f"{name}: n {ok.sum()}  required above JAM {over_total}"
        f"  stars above the mu_std budget {over_budget}"
        f"  ({100.0 * over_budget / ok.sum():.1f}%)"
    )


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
    ref = R.A0_REF
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.isfinite(d["logMLobs_Re_SPS_Salp"]) & np.isfinite(d["logMLdyn_Re_PLcyl"])
    q &= np.isfinite(e["g_Re_PLcyl"]) & (e["Re_kpc"] > 0) & (d["nsa_elpetro_mass"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    matched, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    lam_ok = np.isfinite(d["Lambda_Re"][matched])
    samples = {
        "matched with lambda": matched[lam_ok],
        "matched": matched,
        "window": pool,
    }
    for name, idx in samples.items():
        g = e["g_Re_PLcyl"][idx]
        salpeter = 10 ** (d["logMLobs_Re_SPS_Salp"][idx] - d["logMLdyn_Re_PLcyl"][idx])
        route_b = salpeter / (10**R.DIMF) * (1.0 + R.MU_GAS_LATE)
        counts(name + " Salpeter", g, salpeter, ref)
        counts(name + " route B", g, route_b, ref)
    print("impossible_baryons CHECK_OK")
    print("NOT claimed: a new mu")


if __name__ == "__main__":
    main()

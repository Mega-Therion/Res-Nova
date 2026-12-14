#!/usr/bin/env python3
"""Forward a0 for the Salpeter stellar fraction.

The per-galaxy inverse drops every galaxy with f outside (0, 1) and then
takes a median. The registered estimator is the forward joint likelihood,
which keeps f down to -0.5. This runs that estimator on the matched late types.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import run_dynpop_anchor as R


def report(name, g, share):
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    ratio = out["a0"] / R.A0_REF
    lo68, hi68 = [None if x is None else x / R.A0_REF for x in out["ci68"]]
    lo95, hi95 = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    print(
        f"{name}: a0/A0_REF {ratio:.3f}"
        f"  ci68 {[None if x is None else round(x, 3) for x in (lo68, hi68)]}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo95, hi95)]}"
        f"  n_fit {out['n_fit']}  dropped {out['n_dropped_f']}"
        f"  sig {out['sig_best']:.3f}  at_edge {out['at_edge']}"
    )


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
    route_b = R.route_B(d, e, matched)
    report("Salpeter", g, salpeter)
    report("route B", np.exp(route_b["lng"]), 1.0 - route_b["f"])
    print("forward_salpeter CHECK_OK")
    print("NOT claimed: this replaces the published route-B number")


if __name__ == "__main__":
    main()

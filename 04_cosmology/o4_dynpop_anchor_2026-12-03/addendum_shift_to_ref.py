#!/usr/bin/env python3
"""POST-HOC addendum (not pre-registered; the verdict is unchanged).

D3 asked how far the route-B baryon masses must move to bring a0_loc down to the high-z level.
This asks the same about the local value itself: the uniform shift in log M_bar that brings route B
on the primary matched sample to A0_REF (SPARC on the Planck scale). It reuses the frozen functions
of run_dynpop_anchor.py unchanged, and only the bisection target and bracket differ.
It also does this per acceleration quartile (the D2 split). If one uniform shift brings every
quartile to A0_REF, the D2 climb needs no acceleration-dependent ingredient beyond a constant
baryon-mass offset. A Salpeter-like IMF instead of Chabrier corresponds to about +0.24 dex.
Writes ADDENDUM_SHIFT_TO_REF.json.
"""

import json
from pathlib import Path

import numpy as np

import run_dynpop_anchor as R

HERE = Path(__file__).resolve().parent


def shift_to_ref(d, e, idx, lo=-0.2, hi=1.2, n=10):
    """Bisection for the uniform log M_bar shift on route B that brings a0_loc to A0_REF."""
    trace = []
    for _ in range(n):
        mid = 0.5 * (lo + hi)
        r = R.fit(R.route_B(d, e, idx, shift=mid))
        trace.append({"shift_dex": mid, "a0_over_ref": r["a0"] / R.A0_REF, "n_dropped_f": r["n_dropped_f"]})
        lo, hi = (lo, mid) if r["a0"] < R.A0_REF else (mid, hi)
    return 0.5 * (lo + hi), trace


def main():
    _, lng_t, lm_t = R.rc100_level()
    d = R.load_extract(HERE / "dynpop_extract.csv")
    e = R.derive(d)
    need = ["logMLobs_Re_SPS_Salp", "logMLdyn_Re_PLcyl", "logMLdyn_Re_PLsph", "logMt_Re_PLcyl",
            "logMt_Re_PLsph", "logMt_rhalf_PLcyl", "rhalf_arcsec_PLcyl", "logMt_Re_NFWcyl",
            "nsa_elpetro_mass", "nsa_sersic_n", "DA", "Re_arcsec_MGE"] + ["fdm_Re_" + t for t in R.HALO_TAGS]
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.all([np.isfinite(d[k]) for k in need], axis=0) & (e["Re_kpc"] > 0) & (e["rhalf_kpc"] > 0)
    q &= d["nsa_elpetro_mass"] > 0
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    with np.errstate(invalid="ignore"):
        win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
        win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    prim, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    assert len(prim) == 500
    base = R.fit(R.route_B(d, e, prim))
    s, trace = shift_to_ref(d, e, prim)
    fin = R.fit(R.route_B(d, e, prim, shift=s))
    qs = np.percentile(lg[prim], [25, 50, 75])
    quart = np.digitize(lg[prim], qs)
    per_q = []
    for k in range(4):
        sub = prim[quart == k]
        sq, _ = shift_to_ref(d, e, sub)
        rq = R.fit(R.route_B(d, e, sub, shift=sq))
        per_q.append({"quartile": k + 1, "g_median_over_ref": float(np.exp(np.median(lg[sub]))) / R.A0_REF,
                      "n": int(len(sub)), "shift_dex_to_reach_a0_ref": sq,
                      "a0_over_ref_at_shift": rq["a0"] / R.A0_REF, "n_dropped_f_at_shift": rq["n_dropped_f"]})
    out = {
        "note": "POST-HOC, not pre-registered; verdict unchanged. Uniform log M_bar shift on route B "
                "(primary settings, primary matched sample) that brings a0_loc to A0_REF.",
        "a0_ref": R.A0_REF,
        "primary_a0_over_ref_check": base["a0"] / R.A0_REF,
        "shift_dex_to_reach_a0_ref": s,
        "salpeter_vs_chabrier_dex": 0.24,
        "at_solution": {"a0_over_ref": fin["a0"] / R.A0_REF, "n_fit": fin["n_fit"],
                        "n_dropped_f": fin["n_dropped_f"], "sig_best": fin["sig_best"]},
        "bisection": trace,
        "per_quartile": per_q,
    }
    (HERE / "ADDENDUM_SHIFT_TO_REF.json").write_text(json.dumps(out, indent=2) + "\n")
    print(json.dumps({k: out[k] for k in ("primary_a0_over_ref_check", "shift_dex_to_reach_a0_ref",
                                          "at_solution", "per_quartile")}, indent=1))


if __name__ == "__main__":
    main()

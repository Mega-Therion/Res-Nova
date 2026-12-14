#!/usr/bin/env python3
"""Does the RC100 match create the dark-fraction offset?

The matched late types were chosen to resemble RC100 in stellar mass and
cylindrical acceleration. The control is every other late type in that same
window. Both are scored with the NFW dark fraction over the mu_std fraction
at the NFW acceleration.
"""

from __future__ import annotations

import numpy as np

import run_dynpop_anchor as R


def ratio(g, f, ref):
    f_std = 1.0 - 1.0 / np.sqrt(1.0 + (ref / g) ** 2)
    ok = np.isfinite(g) & (g > 0) & np.isfinite(f) & (f > 0) & (f < 1) & (f_std > 0)
    return f[ok] / f_std[ok]


def report(name, values):
    near = float(np.mean(np.abs(values - 1.0) < 0.2))
    print(
        f"{name}: n {len(values)}  median {np.median(values):.3f}"
        f"  fraction within 0.2 of 1: {near:.3f}"
    )


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    hz, lng_t, lm_t = R.rc100_level()
    ref = R.A0_REF
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    need = ["logMt_Re_NFWcyl", "fdm_Re_NFWcyl", "nsa_elpetro_mass", "nsa_sersic_n"]
    fin = np.all([np.isfinite(d[k]) for k in need], axis=0) & (e["Re_kpc"] > 0)
    q &= fin & (d["nsa_elpetro_mass"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    m_lo, m_hi = np.percentile(lm_t, [5, 95])
    win = (e["g_Re_PLcyl"] >= g_lo) & (e["g_Re_PLcyl"] <= g_hi)
    win &= (e["logMstar_NSA"] >= m_lo) & (e["logMstar_NSA"] <= m_hi)
    pool = np.where(q & win & e["late"])[0]
    lg = np.log(e["g_Re_PLcyl"])
    matched, _ = R.nn_match(pool, lg[pool], e["logMstar_NSA"][pool], lng_t, lm_t)
    matched_set = set(matched.tolist())
    unmatched = np.array([i for i in pool if i not in matched_set])
    g = e["g_Re_NFWcyl"]
    f = d["fdm_Re_NFWcyl"]
    report("matched", ratio(g[matched], f[matched], ref))
    report("unmatched", ratio(g[unmatched], f[unmatched], ref))
    print(f"window late types {len(pool)}")
    print("match_control CHECK_OK")
    print(f"RC100 level kept for the match only: {hz['rescaled_h0p677']:.3e}")


if __name__ == "__main__":
    main()

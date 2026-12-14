#!/usr/bin/env python3
"""What is different about the lowest acceleration bin?

The NFW dark fraction exceeds the stellar fraction there and nowhere else
by a comparable amount. Compare the six halo tags, the NFW mass against the
cylindrical JAM mass, and the scatter among the halo tags.
"""

from __future__ import annotations

import numpy as np

import run_dynpop_anchor as R


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, lm_t = R.rc100_level()
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.isfinite(d["fdm_Re_NFWcyl"]) & np.isfinite(d["logMt_Re_PLcyl"])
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
    tags = R.HALO_TAGS
    f_tags = np.vstack([d["fdm_Re_" + t][matched] for t in tags])
    ok = (f_stars > 0) & (f_stars < 1) & np.all((f_tags > 0) & (f_tags < 1), axis=0)
    ok &= np.isfinite(g) & np.isfinite(d["logMt_Re_NFWcyl"][matched])
    g = g[ok]
    f_stars = f_stars[ok]
    f_tags = f_tags[:, ok]
    mass_dex = d["logMt_Re_NFWcyl"][matched][ok] - d["logMt_Re_PLcyl"][matched][ok]
    edges = np.quantile(g, np.linspace(0, 1, 5))
    print(f"n {ok.sum()}  tags {', '.join(tags)}")
    for i in range(4):
        sel = (g >= edges[i]) & (g <= edges[i + 1] if i == 3 else g < edges[i + 1])
        meds = " ".join(f"{np.median(f_tags[k, sel]):.3f}" for k in range(len(tags)))
        spread = float(np.median(np.std(f_tags[:, sel], axis=0)))
        print(
            f"bin {i}: n {sel.sum()}  f_stars {np.median(f_stars[sel]):.3f}"
            f"  mass NFW-PL {np.median(mass_dex[sel]):+.3f} dex"
            f"  tag scatter {spread:.3f}"
        )
        print(f"         f tags {meds}")
    print("lowest_bin CHECK_OK")


if __name__ == "__main__":
    main()

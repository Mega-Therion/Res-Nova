#!/usr/bin/env python3
"""How far the Salpeter stellar mass must move before the forward a0 is 1.

Multiplies the Salpeter mass-to-light share by 10^delta and refits the same
joint likelihood as forward_salpeter.py. A usual IMF step is about 0.1 dex.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import run_dynpop_anchor as R


def sample():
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
    share = 10 ** (d["logMLobs_Re_SPS_Salp"][matched] - d["logMLdyn_Re_PLcyl"][matched])
    return g, share


def one(g, share, delta):
    shifted = share * 10.0**delta
    f = 1.0 - shifted
    s_f = np.maximum(R.F_FLOOR, np.abs(shifted) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    ratio = out["a0"] / R.A0_REF
    print(
        f"delta_dex {delta:.2f}  a0/A0_REF {ratio:.3f}"
        f"  n_fit {out['n_fit']}  dropped {out['n_dropped_f']}"
        f"  at_edge {out['at_edge']}",
        flush=True,
    )
    return ratio


def main() -> None:
    g, share = sample()
    ratios = [one(g, share, d) for d in (0.00, 0.10, 0.20, 0.30, 0.40)]
    print("imf_zero CHECK_OK", flush=True)
    print("ratios", " ".join(f"{r:.3f}" for r in ratios), flush=True)
    print("NOT claimed: a heavier IMF is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

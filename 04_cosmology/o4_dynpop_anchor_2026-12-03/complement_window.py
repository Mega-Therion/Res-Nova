#!/usr/bin/env python3
"""Forward Salpeter fit for late types outside the RC100 acceleration window.

Quality cuts match imf_zero.sample. The window is the 5th to 95th percentile
of RC100 log acceleration. No mass shift. The registered keep gate is unchanged.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import run_dynpop_anchor as R


def outside():
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    _, lng_t, _ = R.rc100_level()
    q = (d["Qual"] >= 1) & (d["drp3qual"] == 1) & (d["z"] >= R.Z_MIN)
    q &= np.isfinite(d["logMLobs_Re_SPS_Salp"]) & np.isfinite(d["logMLdyn_Re_PLcyl"])
    q &= (e["Re_kpc"] > 0) & (d["nsa_elpetro_mass"] > 0) & (e["g_Re_PLcyl"] > 0)
    g_lo, g_hi = np.exp(np.percentile(lng_t, [5, 95]))
    late = q & e["late"]
    g = e["g_Re_PLcyl"]
    share = 10 ** (d["logMLobs_Re_SPS_Salp"] - d["logMLdyn_Re_PLcyl"])
    return g, share, late, g_lo, g_hi


def report(name, g, share):
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"{name}: n_in {len(g)}  joint {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {out['n_fit']}"
        f"  dropped {out['n_dropped_f']}  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    g, share, late, g_lo, g_hi = outside()
    below = late & (g < g_lo)
    above = late & (g > g_hi)
    print(
        f"below {int(below.sum())}  above {int(above.sum())}"
        f"  g_window [{g_lo:.3e}, {g_hi:.3e}]",
        flush=True,
    )
    report("outside", g[below | above], share[below | above])
    report("below", g[below], share[below])
    report("above", g[above], share[above])
    print("complement_window CHECK_OK", flush=True)
    print("NOT claimed: the window created the offset", flush=True)


if __name__ == "__main__":
    main()

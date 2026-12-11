#!/usr/bin/env python3
"""Forward Salpeter a0 on the galaxies inside the radius window.

The window is radius_match.common_window. One cut bins the Salpeter fraction
against SPARC stars. The other uses the gas-on fractions from the radius match,
then fits the Salpeter share of the galaxies that remain. Galaxies outside
every bin are not in the window.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import radius_match as W
import run_dynpop_anchor as R
import tide_compare as T


def select(f_m, rad_m, f_s, rad_s):
    keep = np.zeros(len(f_m), dtype=bool)
    for lo, hi in zip(T.EDGES[:-1], T.EDGES[1:]):
        mm = (f_m > lo) & (f_m <= hi)
        ss = (f_s > lo) & (f_s <= hi)
        window = W.common_window(rad_m[mm], rad_s[ss])
        if window is None:
            print(
                f"  f ({lo:.2f},{hi:.2f}]  manga {int(mm.sum())}  sparc {int(ss.sum())}"
                f"  no common radius",
                flush=True,
            )
            continue
        wlo, whi = window
        inside = mm & (rad_m >= wlo) & (rad_m <= whi)
        keep |= inside
        print(
            f"  f ({lo:.2f},{hi:.2f}]  manga {int(mm.sum())}->{int(inside.sum())}"
            f"  sparc {int(ss.sum())}",
            flush=True,
        )
    return keep


def report(name, g, share):
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"{name}: n_in {len(f)}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {out['n_fit']}"
        f"  dropped {out['n_dropped_f']}  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    g_m, rad_m, share = T.manga()
    f_salp = 1.0 - share
    f_gas = 1.0 - share * (1.0 + R.MU_GAS_LATE)
    g_star, f_star, r_star = T.sparc(False)
    g_gas, f_sgas, r_gas = T.sparc(True)
    print("Salpeter against SPARC stars", flush=True)
    keep_stars = select(f_salp, rad_m, f_star, r_star)
    report("stars window", g_m[keep_stars], share[keep_stars])
    print("gas-on window, Salpeter likelihood", flush=True)
    keep_gas = select(f_gas, rad_m, f_sgas, r_gas)
    report("gas window", g_m[keep_gas], share[keep_gas])
    del g_star, g_gas
    print("radius_refit CHECK_OK", flush=True)
    print("NOT claimed: a new mu", flush=True)


if __name__ == "__main__":
    main()

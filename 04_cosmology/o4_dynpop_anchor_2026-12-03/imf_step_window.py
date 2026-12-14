#!/usr/bin/env python3
"""A 0.10 dex heavier Salpeter share on the 50 radius-window galaxies.

The window is fixed from the gas-on radii. The shift multiplies the Salpeter
share by 10^0.10 and does not rebuild the window. Reports the one-point
quartiles and the joint likelihood before and after.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import radius_refit as RR
import run_dynpop_anchor as R
import tide_compare as T

DELTA = 0.10


def one_point(g, share):
    a0 = M.a0_from_fdm(g, 1.0 - share) / R.A0_REF
    ok = np.isfinite(a0)
    if ok.sum() == 0:
        return ok.sum(), None
    q = np.quantile(a0[ok], [0.25, 0.5, 0.75])
    return int(ok.sum()), q


def joint(g, share):
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    return out, lo, hi, covers


def main() -> None:
    g_m, rad_m, share = T.manga()
    f_gas = 1.0 - share * (1.0 + R.MU_GAS_LATE)
    _, f_sgas, r_gas = T.sparc(True)
    keep = RR.select(f_gas, rad_m, f_sgas, r_gas)
    g = g_m[keep]
    base = share[keep]
    print(f"window n {len(g)}  delta_dex {DELTA:.2f}", flush=True)
    for name, shifted in (("unshifted", base), ("plus 0.10 dex", base * 10.0**DELTA)):
        n_ok, q = one_point(g, shifted)
        out, lo, hi, covers = joint(g, shifted)
        allowed = M.mu_std(g / R.A0_REF)
        factor = allowed / shifted
        print(
            f"{name}: one_point_n {n_ok}"
            f"  quartiles {q[0]:.3f} {q[1]:.3f} {q[2]:.3f}"
            f"  joint {out['a0'] / R.A0_REF:.3f}"
            f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
            f"  covers_1 {covers}  n_fit {out['n_fit']}"
            f"  dropped {out['n_dropped_f']}"
            f"  factor_median {np.median(factor):.3f}",
            flush=True,
        )
    print("imf_step_window CHECK_OK", flush=True)
    print("NOT claimed: the 0.10 dex step is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

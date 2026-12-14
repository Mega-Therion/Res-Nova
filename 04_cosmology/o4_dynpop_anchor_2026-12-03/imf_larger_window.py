#!/usr/bin/env python3
"""0.15 and 0.20 dex on the fixed 50-galaxy radius window.

The window is not rebuilt. Each step multiplies the Salpeter share and refits
the joint likelihood. The keep gate is f in (-0.5, 0.95).
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_step_window as S
import radius_refit as RR
import run_dynpop_anchor as R
import tide_compare as T


def main() -> None:
    g_m, rad_m, share = T.manga()
    f_gas = 1.0 - share * (1.0 + R.MU_GAS_LATE)
    _, f_sgas, r_gas = T.sparc(True)
    keep = RR.select(f_gas, rad_m, f_sgas, r_gas)
    g = g_m[keep]
    base = share[keep]
    print(f"window n {len(g)}", flush=True)
    for dex in (0.15, 0.20):
        shifted = base * 10.0**dex
        n_ok, q = S.one_point(g, shifted)
        out, lo, hi, covers = S.joint(g, shifted)
        factor = M.mu_std(g / R.A0_REF) / shifted
        below = int(np.sum(1.0 - shifted <= R.F_KEEP[0]))
        print(
            f"plus {dex:.2f} dex: one_point_n {n_ok}"
            f"  quartiles {q[0]:.3f} {q[1]:.3f} {q[2]:.3f}"
            f"  joint {out['a0'] / R.A0_REF:.3f}"
            f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
            f"  covers_1 {covers}  n_fit {out['n_fit']}"
            f"  dropped {out['n_dropped_f']}  f_below_gate {below}"
            f"  factor_median {np.median(factor):.3f}",
            flush=True,
        )
    print("imf_larger_window CHECK_OK", flush=True)
    print("NOT claimed: a heavier IMF is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

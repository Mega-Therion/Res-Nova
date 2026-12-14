#!/usr/bin/env python3
"""One-point a0 and the baryon factor inside the radius window.

The gas-on window is the 50-galaxy cut from radius_refit.py. For each kept
galaxy the one-point a0 is g * sqrt(f(2-f)) / (1-f) with the Salpeter f.
The baryon factor is mu_std(g / A0_REF) divided by the Salpeter share.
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


def quartiles(x):
    q = np.quantile(x, [0.25, 0.5, 0.75])
    return q


def summarize(name, g, share):
    f = 1.0 - share
    a0 = M.a0_from_fdm(g, f) / R.A0_REF
    allowed = M.mu_std(g / R.A0_REF)
    ok_s = share > 0
    factor = np.full_like(share, np.nan)
    factor[ok_s] = allowed[ok_s] / share[ok_s]
    ok_a = np.isfinite(a0)
    ok_f = np.isfinite(factor)
    aq = quartiles(a0[ok_a])
    fq = quartiles(factor[ok_f])
    print(
        f"{name}: n {len(g)}  one_point_n {int(ok_a.sum())}"
        f"  a0/A0 quartiles {aq[0]:.3f} {aq[1]:.3f} {aq[2]:.3f}"
        f"  factor_n {int(ok_f.sum())}"
        f"  factor quartiles {fq[0]:.3f} {fq[1]:.3f} {fq[2]:.3f}",
        flush=True,
    )


def main() -> None:
    g_m, rad_m, share = T.manga()
    f_gas = 1.0 - share * (1.0 + R.MU_GAS_LATE)
    _, f_sgas, r_gas = T.sparc(True)
    print("gas-on window", flush=True)
    keep = RR.select(f_gas, rad_m, f_sgas, r_gas)
    summarize("gas window", g_m[keep], share[keep])
    print("one_point_window CHECK_OK", flush=True)
    print("NOT claimed: a new mu", flush=True)


if __name__ == "__main__":
    main()

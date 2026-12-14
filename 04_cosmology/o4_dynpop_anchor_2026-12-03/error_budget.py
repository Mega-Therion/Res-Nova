#!/usr/bin/env python3
"""Widen the Salpeter log-mass error and refit the forward a0.

The registered fit uses SIG_LOGR_SPS (~0.07 dex). This keeps the same matched
late types, the same f = 1 - share, and the same mu_std likelihood, and only
replaces that scatter. The question is whether a0 / A0_REF = 1 enters the
95% profile interval.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import imf_zero
import run_dynpop_anchor as R


def one(g, share, dex):
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * dex)
    out = R.fit(R.view(g, f, s_f))
    lo95, hi95 = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    lo68, hi68 = [None if x is None else x / R.A0_REF for x in out["ci68"]]
    covers = lo95 is not None and hi95 is not None and lo95 <= 1.0 <= hi95
    n_floor = int(np.sum(np.abs(share) * R.LN10 * dex < R.F_FLOOR))
    print(
        f"dex {dex:.3f}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
        f"  ci68 {[None if x is None else round(x, 3) for x in (lo68, hi68)]}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo95, hi95)]}"
        f"  covers_1 {covers}"
        f"  n_fit {out['n_fit']}  dropped {out['n_dropped_f']}"
        f"  n_at_floor {n_floor}  sig {out['sig_best']:.3f}"
        f"  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    g, share = imf_zero.sample()
    baseline = float(R.SIG_LOGR_SPS)
    print(f"baseline_dex {baseline:.4f}  n {len(share)}", flush=True)
    for dex in (baseline, 0.15, 0.25):
        one(g, share, dex)
    print("error_budget CHECK_OK", flush=True)
    print("NOT claimed: a wider mass error is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

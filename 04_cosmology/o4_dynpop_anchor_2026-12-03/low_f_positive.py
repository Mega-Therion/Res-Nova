#!/usr/bin/env python3
"""Forward Salpeter fit on the low-acceleration half with f > 0.

The half is g at or below the median of the RC100-matched late types. f is
the Salpeter dark fraction. No mass shift. The registered keep gate is unchanged.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import imf_zero
import run_dynpop_anchor as R


def main() -> None:
    g, share = imf_zero.sample()
    f = 1.0 - share
    low = g <= np.median(g)
    keep = low & (f > 0)
    print(
        f"low half n {int(low.sum())}  f>0 {int(keep.sum())}"
        f"  med_g {np.median(g[keep]):.3e}  med_f {np.median(f[keep]):.3f}",
        flush=True,
    )
    s_f = np.maximum(R.F_FLOOR, np.abs(share[keep]) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g[keep], f[keep], s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"low f>0: joint {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {out['n_fit']}"
        f"  dropped {out['n_dropped_f']}  at_edge {out['at_edge']}",
        flush=True,
    )
    print("low_f_positive CHECK_OK", flush=True)
    print("NOT claimed: the two halves share one a0", flush=True)


if __name__ == "__main__":
    main()

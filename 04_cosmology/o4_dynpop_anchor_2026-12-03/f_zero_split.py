#!/usr/bin/env python3
"""Forward Salpeter fit on the high-acceleration half, split at f = 0.

The half is g above the median of the RC100-matched late types. f is the
Salpeter dark fraction. No mass shift. The registered keep gate is unchanged.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import imf_zero
import run_dynpop_anchor as R


def report(name, g, share):
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"{name}: n_in {len(g)}  med_f {np.median(f):.3f}"
        f"  joint {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {out['n_fit']}"
        f"  dropped {out['n_dropped_f']}  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    g, share = imf_zero.sample()
    f = 1.0 - share
    high = g > np.median(g)
    print(
        f"high half n {int(high.sum())}  f>0 {int((high & (f > 0)).sum())}"
        f"  f<=0 {int((high & (f <= 0)).sum())}",
        flush=True,
    )
    report("f > 0", g[high & (f > 0)], share[high & (f > 0)])
    report("f <= 0", g[high & (f <= 0)], share[high & (f <= 0)])
    print("f_zero_split CHECK_OK", flush=True)
    print("NOT claimed: f = 0 is a new mu", flush=True)


if __name__ == "__main__":
    main()

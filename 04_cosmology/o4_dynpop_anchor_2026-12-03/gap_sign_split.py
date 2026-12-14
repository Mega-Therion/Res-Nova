#!/usr/bin/env python3
"""Joint fit of the high half, split at a gap of zero.

The prediction is the low half's joint a0, same fit as gap_high_all.py.
The high half is every galaxy above the median acceleration. A galaxy is
on the light side when its dark fraction is at or below that prediction,
and on the dark side when the gap is positive. No mass shift.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R


def report(name: str, g: np.ndarray, share: np.ndarray, gap: np.ndarray) -> None:
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"{name}: n {len(g)}  med_gap {np.median(gap):.3f}"
        f"  med_f {np.median(f):.3f}"
        f"  joint {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {out['n_fit']}"
        f"  dropped {out['n_dropped_f']}  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    g, share = imf_zero.sample()
    f = 1.0 - share
    med = np.median(g)
    low = (g <= med) & (f > 0)
    high = g > med
    s_low = np.maximum(R.F_FLOOR, np.abs(share[low]) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g[low], f[low], s_low))
    pred = 1.0 - M.mu_std(g[high] / out["a0"])
    gap = f[high] - pred
    light = gap <= 0
    print(
        f"low n {int(low.sum())}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
        f"  high n {int(high.sum())}  gap<=0 {int(light.sum())}"
        f"  gap>0 {int((~light).sum())}",
        flush=True,
    )
    report("gap<=0", g[high][light], share[high][light], gap[light])
    report("gap>0", g[high][~light], share[high][~light], gap[~light])
    print("gap_sign_split CHECK_OK", flush=True)
    print("NOT claimed: the sign of the gap is a new mu", flush=True)


if __name__ == "__main__":
    main()

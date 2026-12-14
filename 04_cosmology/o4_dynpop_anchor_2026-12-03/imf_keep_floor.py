#!/usr/bin/env python3
"""0.15 dex on all matched late types, with the keep floor lowered.

The registered floor is f > -0.5. This calls the same joint likelihood with
a lower floor and the same upper edge, 0.95. The radius window stays off.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R


def fit_floor(v, floor):
    keep = (
        np.isfinite(v["f"])
        & np.isfinite(v["lng"])
        & (v["f"] > floor)
        & (v["f"] < R.F_KEEP[1])
    )
    vv = {k: np.asarray(x)[keep] for k, x in v.items()}
    L = M.JointA0Likelihood(vv, "fdm")
    s = L.fit(R.GRID)
    if s["sig_best"] >= 0.35 - 1e-12:
        s = L.fit(R.GRID, sig_grid=R.SIG_EXT)
    ci = [None if x is None else math.exp(x) for x in s["ci95"]]
    return s, ci, int(keep.sum()), int((~keep).sum())


def main() -> None:
    g, share = imf_zero.sample()
    shifted = share * 10.0**0.15
    f = 1.0 - shifted
    s_f = np.maximum(R.F_FLOOR, np.abs(shifted) * R.LN10 * R.SIG_LOGR_SPS)
    v = R.view(g, f, s_f)
    finite = f[np.isfinite(f)]
    print(
        f"matched n {len(g)}  f_min {finite.min():.3f}  f_max {finite.max():.3f}",
        flush=True,
    )
    floors = (-0.5, -1.0, float(finite.min()) - 1.0)
    for floor in floors:
        s, ci, n_fit, dropped = fit_floor(v, floor)
        ratio = math.exp(s["lna0_hat"]) / R.A0_REF
        lo, hi = [None if x is None else x / R.A0_REF for x in ci]
        covers = lo is not None and hi is not None and lo <= 1.0 <= hi
        print(
            f"floor {floor:.3f}: joint {ratio:.3f}"
            f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
            f"  covers_1 {covers}  n_fit {n_fit}  dropped {dropped}"
            f"  at_edge {s['at_edge']}",
            flush=True,
        )
    print("imf_keep_floor CHECK_OK", flush=True)
    print("NOT claimed: a lower keep floor is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

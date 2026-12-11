#!/usr/bin/env python3
"""Unshifted Salpeter fit with the keep floor open.

No mass shift. The registered floor is f > -0.5. The open floor sits below
the lowest dark fraction in the 500 matched late types. The upper edge stays
0.95.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import imf_keep_floor as K
import imf_zero
import run_dynpop_anchor as R


def main() -> None:
    g, share = imf_zero.sample()
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    v = R.view(g, f, s_f)
    finite = f[np.isfinite(f)]
    print(
        f"matched n {len(g)}  f_min {finite.min():.3f}  shift 0",
        flush=True,
    )
    for floor in (-0.5, float(finite.min()) - 1.0):
        s, ci, n_fit, dropped = K.fit_floor(v, floor)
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
    print("imf_open_floor CHECK_OK", flush=True)
    print("NOT claimed: an open floor is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

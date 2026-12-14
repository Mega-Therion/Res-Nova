#!/usr/bin/env python3
"""The high-half dark-fraction gap divided by each galaxy's own error.

The prediction uses the low half's joint a0, as in predicted_f.py. The error
is the Salpeter share error propagated into f. The uncertainty on the median
ratio is the standard deviation of 4000 bootstrap medians.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R


def main() -> None:
    rng = np.random.default_rng(0)
    g, share = imf_zero.sample()
    f = 1.0 - share
    med = np.median(g)
    low = (g <= med) & (f > 0)
    high = (g > med) & (f > 0)
    s_low = np.maximum(R.F_FLOOR, np.abs(share[low]) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g[low], f[low], s_low))
    pred = 1.0 - M.mu_std(g[high] / out["a0"])
    s_f = np.maximum(R.F_FLOOR, np.abs(share[high]) * R.LN10 * R.SIG_LOGR_SPS)
    ratio = (f[high] - pred) / s_f
    n = len(ratio)
    draws = np.empty(4000)
    for i in range(len(draws)):
        draws[i] = np.median(ratio[rng.integers(0, n, n)])
    med_r = float(np.median(ratio))
    se = float(draws.std())
    print(
        f"high n {n}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
        f"  median_s_f {np.median(s_f):.3f}",
        flush=True,
    )
    print(
        f"ratio quartiles {np.quantile(ratio, [0.25, 0.5, 0.75]).round(3).tolist()}"
        f"  median {med_r:.3f}  bootstrap_se {se:.3f}"
        f"  median_over_se {med_r / se:.2f}",
        flush=True,
    )
    print("gap_over_error CHECK_OK", flush=True)
    print("NOT claimed: the gap is a new mu", flush=True)


if __name__ == "__main__":
    main()

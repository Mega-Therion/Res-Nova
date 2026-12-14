#!/usr/bin/env python3
"""The high-half gap over its error, with the light galaxies kept.

The prediction is the low half's joint a0, same fit as gap_over_error.py.
The high half is every galaxy above the median acceleration, including
dark fraction at or below zero. The f > 0 line is the previous measurement.
The uncertainty on each median is the standard deviation of 4000 bootstrap
medians.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R


def boot_median(ratio: np.ndarray) -> tuple[float, float]:
    rng = np.random.default_rng(0)
    n = len(ratio)
    draws = np.empty(4000)
    for i in range(len(draws)):
        draws[i] = np.median(ratio[rng.integers(0, n, n)])
    return float(np.median(ratio)), float(draws.std())


def report(name: str, ratio: np.ndarray, gap: np.ndarray, s_f: np.ndarray) -> None:
    med_r, se = boot_median(ratio)
    print(
        f"{name}: n {len(ratio)}  median_s_f {np.median(s_f):.3f}"
        f"  gap quartiles {np.quantile(gap, [0.25, 0.5, 0.75]).round(3).tolist()}"
        f"  ratio quartiles {np.quantile(ratio, [0.25, 0.5, 0.75]).round(3).tolist()}"
        f"  median {med_r:.3f}  bootstrap_se {se:.3f}"
        f"  median_over_se {med_r / se:.2f}",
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
    s_f = np.maximum(R.F_FLOOR, np.abs(share[high]) * R.LN10 * R.SIG_LOGR_SPS)
    gap = f[high] - pred
    ratio = gap / s_f
    light = f[high] <= 0
    print(
        f"low n {int(low.sum())}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
        f"  high n {int(high.sum())}  f>0 {int((~light).sum())}"
        f"  f<=0 {int(light.sum())}",
        flush=True,
    )
    report("all", ratio, gap, s_f)
    report("f<=0", ratio[light], gap[light], s_f[light])
    report("f>0", ratio[~light], gap[~light], s_f[~light])
    print("gap_high_all CHECK_OK", flush=True)
    print("NOT claimed: keeping the light galaxies is a new mu", flush=True)


if __name__ == "__main__":
    main()

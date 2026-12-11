#!/usr/bin/env python3
"""Median Salpeter dark fraction and one-point a0 on each acceleration half.

The split is the median g of the RC100-matched late types, the same cut as
median_g_split.py. No mass shift and no refit.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R


def line(name, g, share):
    f = 1.0 - share
    a0 = M.a0_from_fdm(g, f) / R.A0_REF
    ok = np.isfinite(a0)
    print(
        f"{name}: n {len(g)}  med_g {np.median(g):.3e}"
        f"  med_f {np.median(f):.3f}"
        f"  f_quartiles {np.quantile(f, [0.25, 0.5, 0.75]).round(3).tolist()}"
        f"  one_point_n {int(ok.sum())}"
        f"  med_a0/A0 {np.median(a0[ok]):.3f}",
        flush=True,
    )


def main() -> None:
    g, share = imf_zero.sample()
    med = float(np.median(g))
    low = g <= med
    print(f"matched n {len(g)}  median_g {med:.3e}", flush=True)
    line("low half", g[low], share[low])
    line("high half", g[~low], share[~low])
    print("median_f_split CHECK_OK", flush=True)
    print("NOT claimed: the dark fraction explains the rise", flush=True)


if __name__ == "__main__":
    main()

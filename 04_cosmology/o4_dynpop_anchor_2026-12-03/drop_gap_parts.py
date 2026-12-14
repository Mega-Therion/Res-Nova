#!/usr/bin/env python3
"""Registered forward fits with each half of the positive-gap set removed.

The 90 are the high-half galaxies whose Salpeter dark fraction sits above
the prediction from the low half's joint a0, the same cut as drop_gap.py.
The 38 are those with f above the 75th percentile of f inside the registered
keep gate. The 52 are the rest of the 90. Each comparison removes only one
of those two subsets from the matched late types.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R


def report(name: str, g: np.ndarray, share: np.ndarray) -> None:
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"{name}: n_in {len(g)}  joint {out['a0'] / R.A0_REF:.3f}"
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
    fitted = R.fit(R.view(g[low], f[low], s_low))
    pred = 1.0 - M.mu_std(g[high] / fitted["a0"])
    gap = f[high] - pred
    dark_idx = np.where(high)[0][gap > 0]
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    view = R.view(g, f, s_f)
    in_gate = (
        np.isfinite(view["f"])
        & np.isfinite(view["lng"])
        & (view["f"] > R.F_KEEP[0])
        & (view["f"] < R.F_KEEP[1])
    )
    q4_edge = float(np.quantile(view["f"][in_gate], 0.75))
    above_idx = dark_idx[f[dark_idx] > q4_edge]
    rest_idx = dark_idx[f[dark_idx] <= q4_edge]
    print(
        f"low n {int(low.sum())}  a0/A0_REF {fitted['a0'] / R.A0_REF:.3f}"
        f"  positive_gap {len(dark_idx)}  q4_edge {q4_edge:.3f}"
        f"  above {len(above_idx)}  rest {len(rest_idx)}"
        f"  median_f_above {float(np.median(f[above_idx])):.3f}"
        f"  median_f_rest {float(np.median(f[rest_idx])):.3f}",
        flush=True,
    )
    report("full", g, share)
    keep_above = np.ones(len(g), dtype=bool)
    keep_above[above_idx] = False
    report("without the 38", g[keep_above], share[keep_above])
    keep_rest = np.ones(len(g), dtype=bool)
    keep_rest[rest_idx] = False
    report("without the 52", g[keep_rest], share[keep_rest])
    print("drop_gap_parts CHECK_OK", flush=True)
    print("NOT claimed: splitting the positive gap is a new mu", flush=True)


if __name__ == "__main__":
    main()

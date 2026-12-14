#!/usr/bin/env python3
"""Registered forward fit after every galaxy above the quartile edge is removed.

The edge is the 75th percentile of f inside the registered keep gate, the
same edge as drop_gap_parts.py. The comparison removes every galaxy with
f above that edge, not only the positive-gap members. The full-sample fit
is the registered joint likelihood with those galaxies left in.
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
    view = R.view(g, f, np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS))
    in_gate = (
        np.isfinite(view["f"])
        & np.isfinite(view["lng"])
        & (view["f"] > R.F_KEEP[0])
        & (view["f"] < R.F_KEEP[1])
    )
    q4_edge = float(np.quantile(view["f"][in_gate], 0.75))
    above = f > q4_edge
    gap_above = np.zeros(len(g), dtype=bool)
    gap_above[dark_idx[f[dark_idx] > q4_edge]] = True
    print(
        f"low n {int(low.sum())}  a0/A0_REF {fitted['a0'] / R.A0_REF:.3f}"
        f"  q4_edge {q4_edge:.3f}  above {int(above.sum())}"
        f"  above_in_gate {int((above & in_gate).sum())}"
        f"  of_which_positive_gap {int(gap_above.sum())}"
        f"  median_f_above {float(np.median(f[above])):.3f}",
        flush=True,
    )
    report("full", g, share)
    report("without the quartile", g[~above], share[~above])
    print("drop_quartile CHECK_OK", flush=True)
    print("NOT claimed: removing the quartile is a new mu", flush=True)


if __name__ == "__main__":
    main()

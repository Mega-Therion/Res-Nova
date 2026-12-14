#!/usr/bin/env python3
"""Forward Salpeter fit on each half of the matched sample, split at median g.

The sample is the RC100-matched late types. No mass shift. The registered
keep gate is unchanged.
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
        f"{name}: n_in {len(g)}  med_g {np.median(g):.3e}"
        f"  joint {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {out['n_fit']}"
        f"  dropped {out['n_dropped_f']}  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    g, share = imf_zero.sample()
    med = float(np.median(g))
    print(f"matched n {len(g)}  median_g {med:.3e}", flush=True)
    low = g <= med
    report("low half", g[low], share[low])
    report("high half", g[~low], share[~low])
    print("median_g_split CHECK_OK", flush=True)
    print("NOT claimed: a0 rises inside the window", flush=True)


if __name__ == "__main__":
    main()

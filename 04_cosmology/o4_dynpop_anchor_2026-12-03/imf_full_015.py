#!/usr/bin/env python3
"""0.15 dex on the full matched late-type sample, radius window off.

The sample is the RC100-matched late types used by the forward Salpeter fit.
The shift multiplies the Salpeter share by 10^0.15. The keep gate is unchanged.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import imf_step_window as S
import imf_zero
import run_dynpop_anchor as R


def main() -> None:
    g, share = imf_zero.sample()
    print(f"matched n {len(g)}", flush=True)
    for dex in (0.00, 0.15):
        shifted = share * 10.0**dex
        out, lo, hi, covers = S.joint(g, shifted)
        below = int(np.sum((1.0 - shifted) <= R.F_KEEP[0]))
        above = int(np.sum((1.0 - shifted) >= R.F_KEEP[1]))
        print(
            f"plus {dex:.2f} dex: joint {out['a0'] / R.A0_REF:.3f}"
            f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
            f"  covers_1 {covers}  n_fit {out['n_fit']}"
            f"  dropped {out['n_dropped_f']}"
            f"  f_at_or_below_gate {below}  f_at_or_above_gate {above}"
            f"  at_edge {out['at_edge']}",
            flush=True,
        )
    print("imf_full_015 CHECK_OK", flush=True)
    print("NOT claimed: 0.15 dex is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

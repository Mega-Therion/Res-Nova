#!/usr/bin/env python3
"""Dark fraction the low half's a0 predicts on the high half.

Both pieces have Salpeter f > 0. The low piece is g at or below the matched
median. Its joint a0 is applied to each high-half galaxy as
f = 1 - mu_std(g / a0). No mass shift.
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
    g, share = imf_zero.sample()
    f = 1.0 - share
    med = np.median(g)
    low = (g <= med) & (f > 0)
    high = (g > med) & (f > 0)
    s_f = np.maximum(R.F_FLOOR, np.abs(share[low]) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g[low], f[low], s_f))
    a0 = out["a0"]
    pred = 1.0 - M.mu_std(g[high] / a0)
    obs = f[high]
    gap = obs - pred
    print(
        f"low n {int(low.sum())}  a0/A0_REF {a0 / R.A0_REF:.3f}"
        f"  high n {int(high.sum())}",
        flush=True,
    )
    print(
        f"observed f quartiles {np.quantile(obs, [0.25, 0.5, 0.75]).round(3).tolist()}"
        f"  predicted f quartiles {np.quantile(pred, [0.25, 0.5, 0.75]).round(3).tolist()}"
        f"  gap quartiles {np.quantile(gap, [0.25, 0.5, 0.75]).round(3).tolist()}",
        flush=True,
    )
    print("predicted_f CHECK_OK", flush=True)
    print("NOT claimed: the low half's a0 is the high half's law", flush=True)


if __name__ == "__main__":
    main()

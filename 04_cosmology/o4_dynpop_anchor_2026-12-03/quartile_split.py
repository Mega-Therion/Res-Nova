#!/usr/bin/env python3
"""Which dark-fraction quartile carries the forward a0.

Fits the registered joint likelihood inside each quartile of f, and splits
the full-sample log-likelihood difference between the fitted a0 and A0_REF
across those same quartiles.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from scipy import special

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R


def per_galaxy(L, lna0, sig, m, s):
    A = L.logA(lna0, np.asarray([sig], float))[0]
    lp = -0.5 * ((L.u - m) / s) ** 2
    lp = lp - special.logsumexp(lp)
    return special.logsumexp(A + lp[None, :], axis=1)


def main() -> None:
    g, share = imf_zero.sample()
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    v = R.view(g, f, s_f)
    keep = (
        np.isfinite(v["f"])
        & np.isfinite(v["lng"])
        & (v["f"] > R.F_KEEP[0])
        & (v["f"] < R.F_KEEP[1])
    )
    vv = {k: np.asarray(x)[keep] for k, x in v.items()}
    fk = vv["f"]
    edges = np.quantile(fk, [0.0, 0.25, 0.5, 0.75, 1.0])
    bin_id = np.digitize(fk, edges[1:-1], right=False)

    print(
        f"n_kept {len(fk)}  f_edges " + " ".join(f"{x:.3f}" for x in edges),
        flush=True,
    )
    for i in range(4):
        msk = bin_id == i
        sub = {k: np.asarray(x)[msk] for k, x in vv.items()}
        out = R.fit(sub)
        lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
        print(
            f"Q{i + 1}  n {int(msk.sum())}  f_med {np.median(fk[msk]):.3f}"
            f"  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
            f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
            f"  at_edge {out['at_edge']}",
            flush=True,
        )

    L = M.JointA0Likelihood(vv, "fdm")
    full = L.fit(R.GRID)
    best = per_galaxy(L, full["lna0_hat"], full["sig_best"], full["m"], full["s"])
    sparc = per_galaxy(L, math.log(R.A0_REF), full["sig_best"], full["m"], full["s"])
    delta = best - sparc
    print(
        f"full a0/A0_REF {math.exp(full['lna0_hat']) / R.A0_REF:.3f}"
        f"  sum_dlnL {delta.sum():.1f}",
        flush=True,
    )
    for i in range(4):
        msk = bin_id == i
        print(
            f"Q{i + 1}  sum_dlnL {delta[msk].sum():.1f}"
            f"  median_dlnL {np.median(delta[msk]):.3f}"
            f"  n_prefer_fit {int(np.sum(delta[msk] > 0))}",
            flush=True,
        )
    print("quartile_split CHECK_OK", flush=True)
    print("NOT claimed: one quartile is a new mu", flush=True)


if __name__ == "__main__":
    main()

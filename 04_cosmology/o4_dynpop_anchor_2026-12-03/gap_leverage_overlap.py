#!/usr/bin/env python3
"""Count how the 38 positive-gap galaxies sit in the likelihood ranking.

The 38 are defined as in drop_gap_parts.py: high-half galaxies with a
positive gap against the low-half joint a0, and f above the 75th percentile
inside the registered keep gate. The ranking is the one in leverage_twenty.py:
log-likelihood at the joint peak minus log-likelihood at A0_REF, on the
galaxies inside that gate. This script does not drop anyone.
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
    keep = (
        np.isfinite(view["f"])
        & np.isfinite(view["lng"])
        & (view["f"] > R.F_KEEP[0])
        & (view["f"] < R.F_KEEP[1])
    )
    q4_edge = float(np.quantile(view["f"][keep], 0.75))
    above_idx = dark_idx[f[dark_idx] > q4_edge]
    kept_idx = np.flatnonzero(keep)
    place = {int(i): n for n, i in enumerate(kept_idx)}
    missing = [int(i) for i in above_idx if int(i) not in place]
    local = np.array([place[int(i)] for i in above_idx if int(i) in place], dtype=int)

    vv = {k: np.asarray(x)[keep] for k, x in view.items()}
    L = M.JointA0Likelihood(vv, "fdm")
    full = L.fit(R.GRID)
    pull = per_galaxy(L, full["lna0_hat"], full["sig_best"], full["m"], full["s"])
    pull = pull - per_galaxy(
        L, math.log(R.A0_REF), full["sig_best"], full["m"], full["s"]
    )
    order = np.argsort(pull)[::-1]
    rank = np.empty(len(pull), dtype=int)
    rank[order] = np.arange(1, len(pull) + 1)
    top20 = set(order[:20].tolist())
    top50 = set(order[:50].tolist())
    in20 = int(sum(int(i) in top20 for i in local))
    in50 = int(sum(int(i) in top50 for i in local))
    ranks = rank[local]
    print(
        f"low n {int(low.sum())}  a0/A0_REF {fitted['a0'] / R.A0_REF:.3f}"
        f"  positive_gap {len(dark_idx)}  q4_edge {q4_edge:.3f}"
        f"  above {len(above_idx)}  above_outside_gate {len(missing)}",
        flush=True,
    )
    print(
        f"kept {len(pull)}  sum_pull {pull.sum():.1f}"
        f"  top20 {pull[order[:20]].sum():.1f}  top50 {pull[order[:50]].sum():.1f}",
        flush=True,
    )
    print(
        f"of the {len(local)}: in_top20 {in20}  in_top50 {in50}"
        f"  outside_top50 {len(local) - in50}"
        f"  rank_min {int(ranks.min())}  rank_median {float(np.median(ranks)):.1f}"
        f"  rank_max {int(ranks.max())}",
        flush=True,
    )
    print("gap_leverage_overlap CHECK_OK", flush=True)
    print("NOT claimed: the overlap is a new mu", flush=True)


if __name__ == "__main__":
    main()

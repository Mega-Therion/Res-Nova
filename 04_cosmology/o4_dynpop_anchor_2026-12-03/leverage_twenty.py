#!/usr/bin/env python3
"""Drop the galaxies that most prefer the fitted a0 over the SPARC value.

The score is each galaxy's log-likelihood at the joint peak minus its
log-likelihood at A0_REF, using the population from the full fit. The
registered keep gate is unchanged. No mass shift.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from scipy import special

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_keep_floor as K
import imf_zero
import run_dynpop_anchor as R


def per_galaxy(L, lna0, sig, m, s):
    A = L.logA(lna0, np.asarray([sig], float))[0]
    lp = -0.5 * ((L.u - m) / s) ** 2
    lp = lp - special.logsumexp(lp)
    return special.logsumexp(A + lp[None, :], axis=1)


def report(name, v):
    s, ci, n_fit, dropped = K.fit_floor(v, R.F_KEEP[0])
    ratio = math.exp(s["lna0_hat"]) / R.A0_REF
    lo, hi = [None if x is None else x / R.A0_REF for x in ci]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"{name}: joint {ratio:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {n_fit}  dropped {dropped}"
        f"  at_edge {s['at_edge']}",
        flush=True,
    )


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
    L = M.JointA0Likelihood(vv, "fdm")
    full = L.fit(R.GRID)
    pull = per_galaxy(L, full["lna0_hat"], full["sig_best"], full["m"], full["s"])
    pull = pull - per_galaxy(
        L, math.log(R.A0_REF), full["sig_best"], full["m"], full["s"]
    )
    order = np.argsort(pull)[::-1]
    ratio = math.exp(full["lna0_hat"]) / R.A0_REF
    lo, hi = [None if x is None else math.exp(x) / R.A0_REF for x in full["ci95"]]
    covers = lo is not None and hi is not None and lo <= 1.0 <= hi
    print(
        f"kept {len(pull)}  sum_pull {pull.sum():.1f}"
        f"  top20 {pull[order[:20]].sum():.1f}  top50 {pull[order[:50]].sum():.1f}",
        flush=True,
    )
    print(
        f"all kept: joint {ratio:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  covers_1 {covers}  n_fit {len(pull)}",
        flush=True,
    )
    for n_drop in (20, 50):
        drop_local = order[:n_drop]
        mask = keep.copy()
        kept_idx = np.flatnonzero(keep)
        mask[kept_idx[drop_local]] = False
        sub = {k: np.asarray(x)[mask] for k, x in v.items()}
        report(f"drop {n_drop}", sub)
    print("leverage_twenty CHECK_OK", flush=True)
    print("NOT claimed: the dropped galaxies are a new mu", flush=True)


if __name__ == "__main__":
    main()

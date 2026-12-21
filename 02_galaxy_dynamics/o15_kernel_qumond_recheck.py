#!/usr/bin/env python3
"""O15 stage-2.5: QUMOND+nuisance recheck of the running-kernel winners.

Registered under O15 (kernel scan -> O15_RUNNING_KERNEL.md): the algebraic
gate preferred mild early-return attenuation, but every algebraic win was
bought with the BTFR pole (either the exponent or the coefficient = an a0
rescaling). The frozen-a0/errV-only channel cannot distinguish "the data wants
weaker early returns" from "the data wants a slightly different effective a0
in the deep-MOND end." The QUMOND+nuisance channel marginalizes
(Yd,Yb,fd,inc) per galaxy — the ruling-grade test of whether the
return-attenuation signal survives real nuisance freedom.

Members added to the frozen Tier-1 pipeline at eta=0 (same gate defs as
SPARC_TIER1_QUMOND_2D.json / O15_WEDGE_QUMOND.json):

  kernel_F1_gm0.1    nu = 1 + Li_{0.1}(e^{-sqrt(y)})  [harmonic running
                     K_j=e^{-sqrt(y)-0.1/j}; algebraic best 178,573;
                     pole exponent broken -> pole-preserving flag OFF]
  kernel_F2_cm0.25   nu = sum_n e^{-n s} prod_{j<=n}(1-0.25*rho^j), rho=1/3
                     [transient running; pole coeff 0.879 -> a0_eff rescale]
  kernel_F4_w0.9b2   nu = 0.9/(1-e^{-s}) + 0.1/(1-e^{-2s})
                     [two-loop probe; pole coeff 0.95]

All evaluated as x(y) = y*nu(y) via dense log-log tables (nu built on
y in [1e-8,1e10]).

Usage: python3 o15_kernel_qumond_recheck.py [--workers 8] [--out PATH]
Writes O15_KERNEL_QUMOND.json.
"""
import argparse
import json
import math
from pathlib import Path

import numpy as np
from scipy.interpolate import interp1d
from scipy.special import zeta as hurwitz_zeta

import sparc_tier1_qumond_2d as q

YG = np.logspace(-8, 10, 120000)


def _nu_polylog(y, gamma):
    """nu = 1 + Li_{-gamma}(e^{-sqrt(y)}) = 1 + sum_{n>=1} e^{-n s} n^{gamma}."""
    s = np.sqrt(np.asarray(y, dtype=float))
    out = np.ones_like(s)
    hi = s > 0.02
    if np.any(hi):
        sh = s[hi]
        acc = np.zeros_like(sh)
        n = 1
        while True:
            t = np.exp(-n * sh) * n**gamma
            acc += t
            if t.max() < 1e-12 * max(acc.max(), 1e-300) or n > 30000:
                break
            n += 1
        out[hi] += acc
    if np.any(~hi):
        sl = s[~hi]
        # Li_{-g}(e^{-s}) = G(1+g) s^{-(1+g)} + sum_k zeta(-g-k) (-s)^k/k!
        li = (math.gamma(1.0 + gamma) * sl ** (-(1.0 + gamma))
              + hurwitz_zeta(-gamma, 1.0)
              - hurwitz_zeta(-gamma - 1.0, 1.0) * sl)
        out[~hi] += li
    return out


def _nu_transient(y, c, rho, nmax=600):
    """nu = sum_n e^{-n s} P_n, P_n = prod_{j<=n}(1 + c rho^j).
    Exact split: nu = sum_{n<=nmax} e^{-ns}(P_n-P_inf) + P_inf/(1-e^{-s})."""
    s = np.sqrt(np.asarray(y, dtype=float))
    j = np.arange(1, nmax + 1)
    p_cum = np.cumprod(1.0 + c * rho**j)
    P_inf = float(p_cum[-1] * (1.0 + c * rho**(nmax + 1))
                  * (1.0 + c * rho**(nmax + 2)))
    corr = (1.0 - P_inf) + (np.exp(-np.outer(j, s))
                            * (p_cum - P_inf)[:, None]).sum(axis=0)
    return corr + P_inf / (1.0 - np.exp(-s))


def _nu_twoloop(y, w, beta):
    s = np.sqrt(np.asarray(y, dtype=float))
    return w / (1.0 - np.exp(-s)) + (1.0 - w) / (1.0 - np.exp(-beta * s))


def _x_of_y_from_nu(nu_arr):
    x_tab = YG * nu_arr
    keep = np.diff(np.concatenate(([-1e-300], x_tab))) > 0
    f = interp1d(np.log10(YG[keep]), np.log10(x_tab[keep]), kind="linear",
                 fill_value="extrapolate", assume_sorted=True)
    return lambda y: 10.0 ** f(np.log10(np.clip(np.asarray(y, dtype=float),
                                              1e-300, None)))


KERNEL_MODELS = {
    "kernel_F1_gm0.1": ("harmonic running K=e^{-s-0.1/j}; pole-exponent broken",
                        _x_of_y_from_nu(_nu_polylog(YG, -0.1))),
    "kernel_F2_cm0.25_r0.333": ("transient running c=-0.25 rho=1/3; pole coeff 0.879",
                              _x_of_y_from_nu(_nu_transient(YG, -0.25, 1.0 / 3.0))),
    "kernel_F4_w0.9_b2": ("two-loop w=0.9 beta=2; pole coeff 0.95",
                         _x_of_y_from_nu(_nu_twoloop(YG, 0.9, 2.0))),
}

_orig_build = q.build_models


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--n-quad", type=int, default=q.N_QUAD)
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    models = _orig_build()
    for name, (_, fn) in KERNEL_MODELS.items():
        models[name] = fn
    q.build_models = lambda: models

    res = q.run_benchmark(workers=args.workers, n_quad=args.n_quad)
    res["kernel_recheck"] = {
        "purpose": "O15 stage-2.5: does the algebraic return-attenuation "
                   "signal survive the QUMOND+nuisance solve?",
        "added_models": {k: v[0] for k, v in KERNEL_MODELS.items()},
        "scan_source": "O15_RUNNING_KERNEL.json",
        "eta": 0.0,
    }
    out_path = Path(args.out or str(
        Path(__file__).with_name("O15_KERNEL_QUMOND.json")))
    out_path.write_text(json.dumps(res, indent=2, allow_nan=False) + "\n",
                        encoding="utf-8")
    print(f"Wrote {out_path}")
    for key in ("canon_tier1_374_all_171", "li2018_545_all_171",
                "li2018_545_clean_Q12_inc30"):
        blk = res[key]
        print(f"  {key}:")
        for pk, pw in blk["pairwise_vs_mu_std"].items():
            ci = pw["bootstrap_95ci_total_chi2"]
            print(f"    {pk}: dChi2={pw['delta_total_chi2']:+.1f} "
                  f"wins={pw['rival_wins_galaxies']}/{blk['n_galaxies']} "
                  f"95%CI=[{ci[0]:+.1f},{ci[2]:+.1f}]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

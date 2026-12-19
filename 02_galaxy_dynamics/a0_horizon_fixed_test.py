#!/usr/bin/env python3
"""Backwards test for the a0 gap: what does SPARC say if a0 is FIXED at cH0/2pi?

RY's hypothesis (2026-12-19): the ~11% gap between the measured mu_std a0
(1.1607e-10) and the theoretical cH0/2pi (1.0421e-10 at H0=67.4) lives in the
measurement pipeline -- distance scale, inclination deprojection, M/L priors --
not in the physics. "Reverse the gap and plug in our numbers, work backwards."

This script does exactly that, reusing a0_measure.py's own machinery:

1. chi2(a0) curve over a grid -> best-fit a0, chi2_min, chi2 at A0_HORIZON,
   and Delta-chi2. If Delta-chi2 is small, the data cannot distinguish the two
   values and the gap is interpretation, not signal.

2. At a0 = A0_HORIZON, the per-galaxy nuisance fit returns fd (distance scale
   factor) and di (inclination offset). If the pipeline-absorption hypothesis
   is right, fd should be pulled systematically AWAY from 1.0 (all distances
   shifted the same way), and the pull should exceed the published distance
   error bars. At the best-fit a0 the same statistics are computed for
   comparison.

Honest limits: no external metadata CSV is present in this checkout, so the
10% distance / 5 deg inclination fallback priors apply to all galaxies
(has_meta=false), same as a0_measure.py's documented fallback.

Usage:
    python3 a0_horizon_fixed_test.py [--grid 48] [--boot-galaxies]
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import minimize

sys.path.insert(0, str(Path(__file__).resolve().parent))
from a0_measure import A0_HORIZON, A0_MOND, BASE, chi2, load, profile
from sparc_paths import resolve_sparc_dir, resolve_sparc_meta

A0_MEASURED = 1.1607e-10  # live mu_std row, T1 all-175 (A0_DISTANCE_CORRECTED_2026-11-19)


def fit_theta(g, a0, cfg):
    """profile() but returns the fitted nuisance vector too."""
    x0 = [cfg["yd_mean"]]
    b = [(0.01, 5.0)]
    if g["has_bulge"]:
        x0.append(cfg["yb_mean"])
        b.append((0.01, 5.0))
    x0.append(1.0)
    b.append((0.3, 3.0))
    if cfg["fit_inc"]:
        x0.append(0.0)
        b.append((-25.0, 25.0))
    res = minimize(lambda t: chi2(g, a0, t, cfg), x0, bounds=b, method="L-BFGS-B")
    return float(res.fun), res.x


def theta_stats(g, theta):
    """Pull fd and di out of a fitted theta vector (handles bulge offset)."""
    i = 1
    if g["has_bulge"]:
        i += 1
    fd = theta[i]
    i += 1
    di = theta[i] if BASE["fit_inc"] else 0.0
    return fd, di


def summarize(tag, rows):
    fd = np.array([r[0] for r in rows])
    di = np.array([r[1] for r in rows])
    sig_d = np.array([r[2] for r in rows])
    sig_i = np.array([r[3] for r in rows])
    pull_d = np.abs(fd - 1.0) / sig_d
    pull_i = np.abs(di) / sig_i
    out = {
        "tag": tag,
        "n": len(rows),
        "fd_median": float(np.median(fd)),
        "fd_mean": float(np.mean(fd)),
        "fd_std": float(np.std(fd)),
        "frac_fd_gt1sigma": float(np.mean(pull_d > 1.0)),
        "frac_fd_gt2sigma": float(np.mean(pull_d > 2.0)),
        "di_median_deg": float(np.median(di)),
        "di_mean_deg": float(np.mean(di)),
        "frac_di_gt1sigma": float(np.mean(pull_i > 1.0)),
        "frac_di_gt2sigma": float(np.mean(pull_i > 2.0)),
    }
    print(json.dumps(out, indent=1))
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--data-dir", default=None)
    ap.add_argument("--meta", default=None)
    ap.add_argument("--grid", type=int, default=48)
    args = ap.parse_args()

    sparc_dir = resolve_sparc_dir(args.data_dir)
    meta_csv = resolve_sparc_meta(args.meta)
    gals = load(sparc_dir, meta_csv)
    npts = sum(len(g["r"]) for g in gals)
    print(f"{len(gals)} galaxies, {npts} points")
    print(f"A0_HORIZON (cH0/2pi, H0=67.4) = {A0_HORIZON:.6e}")
    print(f"A0_MEASURED (mu_std T1)      = {A0_MEASURED:.6e}")
    print(f"ratio measured/horizon      = {A0_MEASURED / A0_HORIZON:.4f}")

    grid = np.logspace(np.log10(4e-11), np.log10(3e-10), args.grid)
    print(f"chi2(a0) grid: {args.grid} points ...")
    m = np.empty((len(gals), len(grid)))
    for i, g in enumerate(gals):
        for j, a0 in enumerate(grid):
            m[i, j] = profile(g, a0, BASE)
        if (i + 1) % 25 == 0:
            print(f"  {i + 1}/{len(gals)}")
    tot = m.sum(axis=0)
    k = int(np.argmin(tot))
    chi2_min = float(tot[k])
    a0_best = float(grid[k])

    def chi2_at(a0):
        j = int(np.argmin(np.abs(grid - a0)))
        return float(tot[j]), float(grid[j])

    c_hor, a_hor_grid = chi2_at(A0_HORIZON)
    c_meas, a_meas_grid = chi2_at(A0_MEASURED)

    print("\n=== chi2(a0) summary ===")
    print(f"best-fit a0        = {a0_best:.6e}  chi2_min = {chi2_min:.1f}")
    print(f"at cH0/2pi         = {a_hor_grid:.6e}  chi2 = {c_hor:.1f}  "
          f"Delta-chi2 = {c_hor - chi2_min:.1f}")
    print(f"at measured 1.1607e-10 = {a_meas_grid:.6e}  chi2 = {c_meas:.1f}  "
          f"Delta-chi2 = {c_meas - chi2_min:.1f}")

    # Nuisance pulls at the two candidate a0 values.
    for tag, a0 in (("horizon_cH0_2pi", A0_HORIZON), ("best_fit", a0_best)):
        print(f"\n=== nuisance fits at a0={a0:.6e} ({tag}) ===")
        rows = []
        for n, g in enumerate(gals):
            fun, theta = fit_theta(g, a0, BASE)
            fd, di = theta_stats(g, theta)
            rows.append((fd, di, g["d_frac_sigma"], g["e_inc"]))
            if (n + 1) % 50 == 0:
                print(f"  {n + 1}/{len(gals)}")
        summarize(tag, rows)


if __name__ == "__main__":
    main()

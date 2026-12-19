#!/usr/bin/env python3
"""Rerun the RC100 density (stickiness) regression on local SPARC.

RC100 (TEMPERATURE_BAND_TEST.md, 2026-12-01) regresses
    ln[g_obs / (g_bar * nu_std(g_bar/a0))]
on ln g_bar, ln E(z), and one environment variable. SPARC is at z ~ 0,
so ln E(z) is absent. The environment variable is ln of the stellar
surface density Sigma = Upsilon_disk * SBdisk + Upsilon_bulge * SBbul.

nu_std is the algebraic inverse of mu_std: g = g_bar * nu(g_bar/a0).
Upsilons and a0 match the live SPARC law: 0.5, 0.7, 1.1607e-10.

Three estimators are printed. Only the one-point-per-galaxy rows are
the same shape as RC100 (N = 100). The pointwise ordinary least squares
standard error treats radii inside one galaxy as independent. The galaxy
bootstrap does not.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from scipy.stats import spearmanr

A0 = 1.1607e-10
YD, YB = 0.5, 0.7
KPC_TO_M = 3.086e19
KM_TO_M = 1000.0
SEED = 20261219
N_BOOT = 1000
HERE = Path(__file__).resolve().parent
DATA = HERE / "sparc_data"


def nu_std(y: np.ndarray) -> np.ndarray:
    y = np.maximum(y, 1e-30)
    return np.sqrt(0.5 * (1.0 + np.sqrt(1.0 + 4.0 / y**2)))


def load() -> list[dict]:
    galaxies = []
    for path in sorted(DATA.glob("*_rotmod.dat")):
        rows = []
        for line in path.read_text(errors="replace").splitlines():
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            cols = line.split()
            if len(cols) < 8:
                continue
            try:
                rows.append([float(v) for v in cols[:8]])
            except ValueError:
                continue
        if len(rows) < 5:
            continue
        arr = np.asarray(rows, dtype=float)
        r, vobs, verr, vgas, vdisk, vbul, sbdisk, sbbul = arr.T
        r_m = r * KPC_TO_M
        g_obs = (vobs * KM_TO_M) ** 2 / r_m
        vb2 = vgas * np.abs(vgas) + YD * vdisk**2 + YB * vbul**2
        g_bar = vb2 * KM_TO_M**2 / r_m
        sigma = YD * sbdisk + YB * sbbul
        mask = (
            (r > 0) & (verr > 0) & (vobs > 0) & (g_bar > 0) & (g_obs > 0) & (sigma > 0)
        )
        if int(mask.sum()) < 5:
            continue
        galaxies.append(
            {
                "name": path.name.removesuffix("_rotmod.dat"),
                "r": r[mask],
                "g_obs": g_obs[mask],
                "g_bar": g_bar[mask],
                "sigma": sigma[mask],
            }
        )
    return galaxies


def design(g_bar: np.ndarray, sigma: np.ndarray, g_obs: np.ndarray):
    ynu = g_bar / A0
    resid = np.log(g_obs) - np.log(g_bar * nu_std(ynu))
    x_g = np.log(g_bar)
    x_s = np.log(sigma)
    return resid, x_g, x_s


def ols(resid: np.ndarray, x_g: np.ndarray, x_s: np.ndarray) -> dict:
    n = resid.size
    X = np.column_stack([np.ones(n), x_g, x_s])
    beta, _, _, _ = np.linalg.lstsq(X, resid, rcond=None)
    fitted = X @ beta
    dof = n - 3
    sigma2 = float(np.sum((resid - fitted) ** 2) / dof)
    cov = sigma2 * np.linalg.inv(X.T @ X)
    se = math.sqrt(cov[2, 2])
    # Partial Spearman: rank correlation after removing ln g_bar.
    G = np.column_stack([np.ones(n), x_g])
    bg, _, _, _ = np.linalg.lstsq(G, resid, rcond=None)
    bs, _, _, _ = np.linalg.lstsq(G, x_s, rcond=None)
    rho, p = spearmanr(resid - G @ bg, x_s - G @ bs)
    return {
        "n": int(n),
        "coef_ln_sigma": float(beta[2]),
        "se_ols": se,
        "sigma_ols": float(beta[2] / se),
        "coef_ln_gbar": float(beta[1]),
        "partial_spearman": float(rho),
        "partial_spearman_p": float(p),
    }


def stack(galaxies: list[dict], picker) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    parts = []
    for g in galaxies:
        idx = picker(g)
        parts.append(design(g["g_bar"][idx], g["sigma"][idx], g["g_obs"][idx]))
    return tuple(np.concatenate(p) for p in zip(*parts))


def median_radius(g: dict) -> np.ndarray:
    target = float(np.median(g["r"]))
    return np.array([int(np.argmin(np.abs(g["r"] - target)))])


def peak_sigma(g: dict) -> np.ndarray:
    return np.array([int(np.argmax(g["sigma"]))])


def all_points(g: dict) -> np.ndarray:
    return np.arange(g["r"].size)


def bootstrap(galaxies: list[dict]) -> dict:
    rng = np.random.default_rng(SEED)
    coefs = np.empty(N_BOOT)
    n_gal = len(galaxies)
    for i in range(N_BOOT):
        draw = [galaxies[j] for j in rng.integers(0, n_gal, n_gal)]
        resid, x_g, x_s = stack(draw, all_points)
        X = np.column_stack([np.ones(resid.size), x_g, x_s])
        beta, _, _, _ = np.linalg.lstsq(X, resid, rcond=None)
        coefs[i] = beta[2]
    lo, hi = np.quantile(coefs, [0.025, 0.975])
    se = float(coefs.std(ddof=1))
    point = ols(*stack(galaxies, all_points))
    return {
        **point,
        "n_galaxies": n_gal,
        "se_galaxy_bootstrap": se,
        "sigma_galaxy_bootstrap": float(point["coef_ln_sigma"] / se),
        "ci95_galaxy_bootstrap": [float(lo), float(hi)],
        "bootstrap_draws": N_BOOT,
        "bootstrap_seed": SEED,
    }


def main() -> None:
    galaxies = load()
    if not 160 <= len(galaxies) <= 175:
        raise SystemExit(f"unexpected galaxy count: {len(galaxies)}")
    # Kinematic SPARC cut is 171. These two have no positive stellar SB on five radii.
    dropped_names = ["UGC00891", "UGC05999"]
    present = {g["name"] for g in galaxies}
    if any(name in present for name in dropped_names):
        raise SystemExit(
            f"expected gas-only dropouts still in the sample: {dropped_names}"
        )
    # nu_std inverts mu_std: y = x^2/sqrt(1+x^2) implies x = y*nu(y).
    x = np.array([0.3, 1.0, 3.0])
    y = x * x / np.sqrt(1.0 + x * x)
    if not np.allclose(y * nu_std(y), x, rtol=1e-12):
        raise SystemExit("nu_std is not the inverse of mu_std")
    out = {
        "a0_m_s2": A0,
        "upsilon_disk": YD,
        "upsilon_bulge": YB,
        "n_kinematic_galaxies": 171,
        "excluded_no_positive_stellar_sb": ["UGC00891", "UGC05999"],
        "controls": ["ln g_bar"],
        "dropped": "ln E(z); SPARC is the local sample",
        "rc100_reference": {
            "coef_ln_sigma": -0.146,
            "se": 0.046,
            "sigma": -3.2,
            "sample": "RC100 N=100, z=0.6-2.5",
        },
        "one_point_median_radius": ols(*stack(galaxies, median_radius)),
        "one_point_peak_sigma": ols(*stack(galaxies, peak_sigma)),
        "resolved_points_galaxy_bootstrap": bootstrap(galaxies),
    }
    text = json.dumps(out, indent=2)
    dest = HERE / "sparc_density_stickiness_2026-12-19.json"
    dest.write_text(text + "\n")
    print(text)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Tier-1 (nuisance-marginalized) 2D axisymmetric QUMOND shape comparison on SPARC.

Inviolable Separation Rule:
  Tier-0 (zero-nuisance: disk_shape.py / SPARC_MU_SHAPE_SWEEP.json) and Tier-1
  (per-galaxy astrophysical nuisance parameters) are strictly separate tracks and
  must never be merged into a single table or parameter budget.

Physical Ontology (RULINGS.md R14):
  - r [kpc]: galactocentric midplane radius at nominal catalogue distance D_0.
  - V_obs, sigma_V [km/s]: observed deprojected H I / H-alpha circular speed and 1-sigma error.
  - V_gas, V_disk, V_bul [km/s]: Newtonian circular-speed contributions of gas, 3.6-um stellar
    disk (at Upsilon_* = 1 Msun/Lsun), and bulge (at Upsilon_* = 1 Msun/Lsun).
  - g_N(R, z) [a_0 units]: axisymmetric Newtonian gravitational field reconstructed from 72
    thickened Plummer rings (disk thickness h = 0.15) + 72 spherical Plummer shells (bulge).
  - g_QUMOND(r, 0) [a_0 units]: midplane radial acceleration solving the 2D axisymmetric
    QUMOND PDE nabla^2 Phi = nabla . [nu(|nabla Phi_N|/a_0) nabla Phi_N] via Legendre-multipole
    projection (even ell <= n = 48).
  - a_0 = 1.1607e-10 m/s^2: canonical measured SPARC acceleration scale (CANON.md a0_si).

Evaluates two strictly labeled Tier-1 nuisance protocols across 171 SPARC galaxies:
  1. canon_tier1_374: exact PARAMETER_LEDGER.json / d9_sparc_profile.py 374-parameter priors
     (Upsilon_d ~ N(0.50, 0.125), Upsilon_b ~ N(0.70, 0.175), f_d = D/D_0 ~ N(1.00, 0.10)).
  2. li2018_545: published catalogue uncertainties from SPARC_Lelli2016c.mrt
     (log10 Upsilon_d ~ N(log10 0.50, 0.10 dex), log10 Upsilon_b ~ N(log10 0.70, 0.10 dex),
     D ~ N(D_0, e_D), Inc ~ N(Inc_0, e_Inc)).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import statistics
from multiprocessing import Pool
from pathlib import Path
from typing import Any

import numpy as np
from scipy.linalg import solve_banded
from scipy.optimize import minimize, minimize_scalar, nnls

import d9_sparc_profile as d9
import disk_shape as ds
import sparc_mu_shape_sweep as base
from sparc_paths import resolve_sparc_dir

A0_CANON = 1.1607e-10  # CANON.md a0_si
THICKNESS_H = 0.15
N_QUAD = 48
SIGMA_LOG10_ML = 0.10


def mu_rar_x_of_y(y: np.ndarray) -> np.ndarray:
    """McGaugh, Lelli & Schombert (2016) RAR relation x(y) = y / (1 - exp(-sqrt(y)))."""
    yc = np.clip(np.asarray(y, dtype=float), 1.0e-30, None)
    denom = -np.expm1(-np.sqrt(yc))
    return yc / np.maximum(denom, 1.0e-30)


def build_models() -> dict[str, Any]:
    return {
        "mu_std": base.build_inverse(mu_fn=base.RIVALS["mu_std"]),
        "mu_simple": base.build_inverse(mu_fn=base.RIVALS["mu_simple"]),
        "mu_rar": mu_rar_x_of_y,
        "mu_exp": base.build_inverse(mu_fn=base.RIVALS["mu_exp"]),
        "1,1.75": base.build_inverse(pk=(1.0, 1.75)),
    }


def parse_sparc_mrt(mrt_path: Path) -> dict[str, dict[str, Any]]:
    lines = mrt_path.read_text(encoding="utf-8", errors="replace").splitlines()
    sep = [idx for idx, ln in enumerate(lines) if ln.strip().startswith("---")]
    if not sep:
        raise ValueError(f"Missing separator in {mrt_path}")
    meta: dict[str, dict[str, Any]] = {}
    for ln in lines[sep[-1] + 1 :]:
        parts = ln.split()
        if len(parts) < 18:
            continue
        meta[parts[0]] = {
            "T": int(parts[1]),
            "D_Mpc": float(parts[2]),
            "e_D_Mpc": max(float(parts[3]), 1.0e-3),
            "f_D": int(parts[4]),
            "Inc_deg": float(parts[5]),
            "e_Inc_deg": max(float(parts[6]), 0.5),
            "Q": int(parts[17]),
        }
    return meta


class PrecomputedQUMOND2D:
    """Precomputes the 72-ring Plummer matrices once per galaxy; exact parity with disk_shape.py."""

    def __init__(self, r: np.ndarray, eval_mask: np.ndarray, has_bulge: bool, thickness: float, n: int, pad: int = 5):
        self.r = r
        self.eval_mask = eval_mask
        self.r_m = r[eval_mask]
        self.has_bulge = has_bulge
        self.n = n

        mu, sin, L, radial, polar, plane = ds.angular(n)
        self.mu = mu
        self.sin = sin
        self.L = L
        self.radial = radial
        self.polar = polar
        self.plane = plane
        self.t = np.arange(np.log(self.r_m.min()) - pad, np.log(self.r_m.max()) + pad, 1.0 / n)
        self.s = np.exp(self.t)[:, None]
        R_grid = (self.s * sin).ravel()
        Z_grid = (self.s * mu).ravel()
        self.grid_shape = (len(self.t), len(mu))

        self.bands = []
        for eigen in L[:, 0]:
            band = np.empty((3, len(self.t) - 2))
            band[0] = n * n + n / 2.0
            band[1] = -2.0 * n * n - eigen
            band[2] = n * n - n / 2.0
            self.bands.append(band)

        a_d = np.geomspace(r.min() / 3.0, r.max() * 1.15, 72)
        b_d = thickness * a_d
        self.basis_mid_d = np.column_stack([ds.rings(r, 0.0, [u], [v], [1.0])[0] for u, v in zip(a_d, b_d)])
        self.basis_eval_d = self.basis_mid_d[eval_mask]
        kr_d = np.empty((R_grid.size, 72))
        kz_d = np.empty((R_grid.size, 72))
        for j, (u, v) in enumerate(zip(a_d, b_d)):
            gr, gz = ds.rings(R_grid, Z_grid, [u], [v], [1.0])
            kr_d[:, j] = gr
            kz_d[:, j] = gz
        self.kr_d = kr_d
        self.kz_d = kz_d

        if has_bulge:
            b_b = np.geomspace(r.min() / 3.0, r.max() * 1.15, 72)
            a_b = np.zeros_like(b_b)
            self.basis_mid_b = np.column_stack([ds.rings(r, 0.0, [u], [v], [1.0])[0] for u, v in zip(a_b, b_b)])
            self.basis_eval_b = self.basis_mid_b[eval_mask]
            kr_b = np.empty((R_grid.size, 72))
            kz_b = np.empty((R_grid.size, 72))
            for j, (u, v) in enumerate(zip(a_b, b_b)):
                gr, gz = ds.rings(R_grid, Z_grid, [u], [v], [1.0])
                kr_b[:, j] = gr
                kz_b[:, j] = gz
            self.kr_b = kr_b
            self.kz_b = kz_b

    def _weights(self, target: np.ndarray, basis_mid: np.ndarray) -> np.ndarray:
        if not np.any(target):
            return np.zeros(basis_mid.shape[1])
        scale = np.maximum(np.abs(target), 0.05 * np.max(np.abs(target)))
        penalty = 0.01 / np.max(np.abs(target) * (self.r**2))
        A = np.vstack((basis_mid / scale[:, None], penalty * np.eye(basis_mid.shape[1])))
        b = np.r_[target / scale, np.zeros(basis_mid.shape[1])]
        return nnls(A, b, maxiter=2000)[0]

    def newtonian_field(self, disk_target: np.ndarray, bulge_target: np.ndarray):
        m_d = self._weights(disk_target, self.basis_mid_d)
        g_mid = self.basis_eval_d @ m_d
        R_f = (self.kr_d @ m_d).reshape(self.grid_shape)
        Z_f = (self.kz_d @ m_d).reshape(self.grid_shape)
        if self.has_bulge and np.any(bulge_target):
            m_b = self._weights(bulge_target, self.basis_mid_b)
            g_mid = g_mid + (self.basis_eval_b @ m_b)
            R_f = R_f + (self.kr_b @ m_b).reshape(self.grid_shape)
            Z_f = Z_f + (self.kz_b @ m_b).reshape(self.grid_shape)
        return g_mid, R_f, Z_f

    def qumond_g(self, g_mid: np.ndarray, R_f: np.ndarray, Z_f: np.ndarray, inverse_fn) -> np.ndarray:
        y = np.hypot(R_f, Z_f)
        ar = self.s * (R_f * self.sin + Z_f * self.mu)
        at = self.s * (R_f * self.mu - Z_f * self.sin)
        amp = inverse_fn(y) / np.maximum(y, 1.0e-30) - 1.0
        A = ((amp * ar) @ self.radial).T
        B = ((amp * at) @ self.polar).T
        rhs = self.L * (A - np.gradient(B, 1.0 / self.n, axis=1))
        w = np.zeros_like(rhs)
        for idx, band in enumerate(self.bands):
            w[idx, 1:-1] = solve_banded((1, 1), band, rhs[idx, 1:-1])
        curl = np.interp(np.log(self.r_m), self.t, self.plane @ w) / self.r_m
        alg = np.sign(g_mid) * inverse_fn(np.abs(g_mid))
        return alg + curl


def optimize_fd_canon(s_oo: float, s_om: float, s_mm: float) -> tuple[float, float, float]:
    """Minimize sum((V_obs - sqrt(fd)*V_0)^2/err^2) + ((fd - 1)/0.10)^2 over fd in [0.5, 2.0]."""

    def obj(fd: float) -> float:
        alpha = math.sqrt(fd)
        return (s_oo - 2.0 * alpha * s_om + fd * s_mm) + ((fd - 1.0) / d9.FD_STD) ** 2

    res = minimize_scalar(obj, bounds=(0.5, 2.0), method="bounded")
    fd_best = float(res.x)
    alpha = math.sqrt(fd_best)
    chi2_data = max(0.0, s_oo - 2.0 * alpha * s_om + fd_best * s_mm)
    chi2_fd = ((fd_best - 1.0) / d9.FD_STD) ** 2
    return chi2_data, chi2_fd, fd_best


def optimize_di_li2018(
    s_oo: float,
    s_om: float,
    s_mm: float,
    d0: float,
    e_d: float,
    inc0_deg: float,
    e_inc_deg: float,
) -> tuple[float, float, float, float]:
    """Minimize kinematic residual + Gaussian (D, Inc) priors over bounded 3-sigma intervals."""
    sin_i0 = math.sin(math.radians(inc0_deg))
    d_lo, d_hi = max(0.1 * d0, d0 - 3.0 * e_d), d0 + 3.0 * e_d
    i_lo, i_hi = max(10.0, inc0_deg - 3.0 * e_inc_deg), min(89.5, inc0_deg + 3.0 * e_inc_deg)

    def obj(x: np.ndarray) -> float:
        dv, iv = float(x[0]), float(x[1])
        alpha = math.sqrt(dv / d0) * (math.sin(math.radians(iv)) / sin_i0)
        return (s_oo - 2.0 * alpha * s_om + (alpha * alpha) * s_mm) + ((dv - d0) / e_d) ** 2 + ((iv - inc0_deg) / e_inc_deg) ** 2

    res = minimize(
        obj,
        x0=np.array([d0, np.clip(inc0_deg, i_lo, i_hi)]),
        method="L-BFGS-B",
        bounds=[(d_lo, d_hi), (i_lo, i_hi)],
        options={"ftol": 1e-12, "gtol": 1e-9},
    )
    db, ib = float(res.x[0]), float(res.x[1])
    ab = math.sqrt(db / d0) * (math.sin(math.radians(ib)) / sin_i0)
    c_kin = max(0.0, s_oo - 2.0 * ab * s_om + (ab * ab) * s_mm)
    c_di = ((db - d0) / e_d) ** 2 + ((ib - inc0_deg) / e_inc_deg) ** 2
    return c_kin, c_di, db, ib


def fit_galaxy_worker(args: tuple[Path, dict[str, dict], float, int]) -> tuple[str, dict] | None:
    path, meta_map, thickness, n_quad = args
    r, v, err, gas, stars, bul = np.loadtxt(path).T[:6]
    if len(r) < 5:
        return None
    mask = (r > 0) & (v > 0) & (err > 0)
    n_pts = int(mask.sum())
    if n_pts < 5:
        return None
    name = path.stem.split("_rotmod")[0]
    m_info = meta_map[name]
    has_bulge = bool(np.any(np.abs(bul[mask]) > 0))

    # Use d9/parameter_ledger unit constants for canon_tier1_374 parity, and disk_shape constants for 2D QUMOND
    unit_2d = base.KMS**2 / (base.KPC * r * A0_CANON)
    gas_t = unit_2d * (gas * np.abs(gas))
    star_t = unit_2d * (stars * np.abs(stars))
    bul_t = unit_2d * (bul * np.abs(bul))

    solver = PrecomputedQUMOND2D(r, mask, has_bulge=has_bulge, thickness=thickness, n=n_quad)
    models = build_models()

    r_m = r[mask]
    v_m = v[mask]
    err_m = err[mask]
    s_oo = float(np.sum((v_m / err_m) ** 2))

    field_cache: dict[tuple[float, float], tuple[np.ndarray, np.ndarray, np.ndarray]] = {}

    def get_2d_field(yd: float, yb: float):
        key = (round(yd, 6), round(yb, 6))
        if key not in field_cache:
            field_cache[key] = solver.newtonian_field(gas_t + yd * star_t, yb * bul_t)
        return field_cache[key]

    # --- Track 1A: Canonical PARAMETER_LEDGER 374-parameter Tier-1 protocol on 2D QUMOND ---
    n_free_374 = 3 if has_bulge else 2
    dof_374 = max(n_pts - n_free_374, 1)
    canon_374_results = {}

    for m_name, inv_fn in models.items():
        def eval_374(yd: float, yb: float):
            g_mid, R_f, Z_f = get_2d_field(yd, yb if has_bulge else 0.0)
            g_q = solver.qumond_g(g_mid, R_f, Z_f, inv_fn)
            v_q0 = np.sqrt(np.maximum(g_q, 0.0) * r_m * base.KPC * A0_CANON) / base.KMS
            s_om = float(np.sum(v_m * v_q0 / (err_m**2)))
            s_mm = float(np.sum((v_q0 / err_m) ** 2))
            c_data, c_fd, fd_b = optimize_fd_canon(s_oo, s_om, s_mm)
            c_ml = ((yd - d9.YD_MEAN) / d9.YD_STD) ** 2
            if has_bulge:
                c_ml += ((yb - d9.YB_MEAN) / d9.YB_STD) ** 2
            return c_data + c_fd + c_ml, c_data, fd_b

        if not has_bulge:
            gx = np.linspace(0.05, 1.50, 11)
            gvals = [eval_374(float(x), 0.0)[0] for x in gx]
            bi = int(np.argmin(gvals))
            lo = gx[max(0, bi - 1)]
            hi = gx[min(len(gx) - 1, bi + 1)]
            opt = minimize_scalar(lambda x: eval_374(float(x), 0.0)[0], bounds=(max(0.01, lo), min(5.0, hi)), method="bounded")
            yd_b, yb_b = float(opt.x), 0.0
        else:
            gx = np.linspace(0.10, 1.30, 5)
            gy = np.linspace(0.20, 1.60, 5)
            b_start = (d9.YD_MEAN, d9.YB_MEAN)
            b_val = float("inf")
            for x in gx:
                for y in gy:
                    val = eval_374(float(x), float(y))[0]
                    if val < b_val:
                        b_val = val
                        b_start = (float(x), float(y))
            opt = minimize(
                lambda z: eval_374(float(np.clip(z[0], 0.01, 5.0)), float(np.clip(z[1], 0.01, 5.0)))[0],
                x0=np.array(b_start),
                method="Nelder-Mead",
                options={"xatol": 1e-4, "fatol": 1e-4, "maxiter": 80},
            )
            yd_b = float(np.clip(opt.x[0], 0.01, 5.0))
            yb_b = float(np.clip(opt.x[1], 0.01, 5.0))

        tot, c_dat, fd_b = eval_374(yd_b, yb_b)
        canon_374_results[m_name] = {
            "chi2_with_priors": tot,
            "chi2_data": c_dat,
            "dof": dof_374,
            "reduced_chi2": tot / dof_374,
            "yd": yd_b,
            "yb": yb_b if has_bulge else None,
            "fd": fd_b,
        }

    # --- Track 1B: Li, Lelli, McGaugh & Schombert (2018) 545-parameter (D, Inc, log M/L) protocol ---
    d0, e_d = m_info["D_Mpc"], m_info["e_D_Mpc"]
    inc0, e_inc = m_info["Inc_deg"], m_info["e_Inc_deg"]
    lyd0, lyb0 = math.log10(0.50), math.log10(0.70)
    lyd_bnds = (math.log10(0.10), math.log10(2.00))
    lyb_bnds = (math.log10(0.10), math.log10(3.00))
    li2018_results = {}

    for m_name, inv_fn in models.items():
        def eval_545(lyd: float, lyb: float):
            yd = 10.0**lyd
            yb = (10.0**lyb) if has_bulge else 0.0
            g_mid, R_f, Z_f = get_2d_field(yd, yb)
            g_q = solver.qumond_g(g_mid, R_f, Z_f, inv_fn)
            v_q0 = np.sqrt(np.maximum(g_q, 0.0) * r_m * base.KPC * A0_CANON) / base.KMS
            s_om = float(np.sum(v_m * v_q0 / (err_m**2)))
            s_mm = float(np.sum((v_q0 / err_m) ** 2))
            c_kin, c_di, db, ib = optimize_di_li2018(s_oo, s_om, s_mm, d0, e_d, inc0, e_inc)
            c_ml = ((lyd - lyd0) / SIGMA_LOG10_ML) ** 2
            if has_bulge:
                c_ml += ((lyb - lyb0) / SIGMA_LOG10_ML) ** 2
            return c_kin + c_di + c_ml, c_kin, db, ib

        if not has_bulge:
            gx = np.linspace(lyd_bnds[0], lyd_bnds[1], 9)
            gvals = [eval_545(float(x), lyb0)[0] for x in gx]
            bi = int(np.argmin(gvals))
            lo = gx[max(0, bi - 1)]
            hi = gx[min(len(gx) - 1, bi + 1)]
            opt = minimize_scalar(lambda x: eval_545(float(x), lyb0)[0], bounds=(lo, hi), method="bounded")
            lyd_b, lyb_b = float(opt.x), lyb0
        else:
            gx = np.linspace(lyd_bnds[0], lyd_bnds[1], 5)
            gy = np.linspace(lyb_bnds[0], lyb_bnds[1], 5)
            b_start = (lyd0, lyb0)
            b_val = float("inf")
            for x in gx:
                for y in gy:
                    val = eval_545(float(x), float(y))[0]
                    if val < b_val:
                        b_val = val
                        b_start = (float(x), float(y))
            opt = minimize(
                lambda z: eval_545(float(np.clip(z[0], *lyd_bnds)), float(np.clip(z[1], *lyb_bnds)))[0],
                x0=np.array(b_start),
                method="Nelder-Mead",
                options={"xatol": 1e-4, "fatol": 1e-4, "maxiter": 80},
            )
            lyd_b = float(np.clip(opt.x[0], *lyd_bnds))
            lyb_b = float(np.clip(opt.x[1], *lyb_bnds))

        tot, c_kin, db, ib = eval_545(lyd_b, lyb_b)
        li2018_results[m_name] = {
            "chi2_total": tot,
            "chi2_kin": c_kin,
            "chi2_red_per_point": tot / n_pts,
            "yd": 10.0**lyd_b,
            "yb": (10.0**lyb_b) if has_bulge else None,
            "D_Mpc": db,
            "Inc_deg": ib,
        }

    return name, {
        "points": n_pts,
        "has_bulge": has_bulge,
        "Q": m_info["Q"],
        "Inc0_deg": inc0,
        "clean_Q12_inc30": bool(m_info["Q"] in (1, 2) and inc0 >= 30.0),
        "canon_tier1_374": canon_374_results,
        "li2018_545": li2018_results,
    }


def summarize_track(galaxies: dict[str, dict], track_key: str, chi2_field: str, red_field: str, pred) -> dict:
    sub = {k: v for k, v in galaxies.items() if pred(v)}
    names = sorted(sub.keys())
    n_gal = len(names)
    n_pts = sum(sub[g]["points"] for g in names)
    n_params = (
        sum((3 if sub[g]["has_bulge"] else 2) for g in names)
        if track_key == "canon_tier1_374"
        else sum((4 if sub[g]["has_bulge"] else 3) for g in names)
    )
    model_names = list(build_models().keys())
    models_out = {}
    for m in model_names:
        reds = [sub[g][track_key][m][red_field] for g in names]
        tots = [sub[g][track_key][m][chi2_field] for g in names]
        yds = [sub[g][track_key][m]["yd"] for g in names]
        models_out[m] = {
            "total_chi2": float(sum(tots)),
            "median_reduced_chi2": float(statistics.median(reds)),
            "mean_reduced_chi2": float(statistics.mean(reds)),
            "aggregate_chi2_per_point": float(sum(tots) / n_pts),
            "galaxies_under_red_1": int(sum(x < 1.0 for x in reds)),
            "galaxies_under_red_2": int(sum(x < 2.0 for x in reds)),
            "median_Upsilon_disk": float(statistics.median(yds)),
        }

    rng = np.random.default_rng(20261220)
    pairwise = {}
    for rival in model_names:
        if rival == "mu_std":
            continue
        deltas = np.array([
            sub[g][track_key][rival][chi2_field] - sub[g][track_key]["mu_std"][chi2_field]
            for g in names
        ])
        red_deltas = np.array([
            sub[g][track_key][rival][red_field] - sub[g][track_key]["mu_std"][red_field]
            for g in names
        ])
        boot = rng.choice(deltas, size=(20000, len(deltas)), replace=True).sum(axis=1)
        pairwise[f"{rival}_minus_mu_std"] = {
            "delta_total_chi2": float(deltas.sum()),
            "median_galaxy_delta_chi2": float(np.median(deltas)),
            "median_galaxy_delta_reduced_chi2": float(np.median(red_deltas)),
            "rival_wins_galaxies": int(np.sum(deltas < 0)),
            "mu_std_wins_galaxies": int(np.sum(deltas > 0)),
            "bootstrap_95ci_total_chi2": np.percentile(boot, [2.5, 50.0, 97.5]).tolist(),
            "delta_without_top3_rival_leverage": float(np.sort(deltas)[3:].sum()),
        }

    return {
        "n_galaxies": n_gal,
        "n_points": n_pts,
        "n_nuisance_parameters": n_params,
        "models": models_out,
        "pairwise_vs_mu_std": pairwise,
    }


def run_benchmark(workers: int = 4, n_quad: int = N_QUAD, cli_dir: str | None = None) -> dict:
    sparc_dir = resolve_sparc_dir(cli_dir).resolve()
    repo_root = Path(__file__).resolve().parent.parent
    manifest_check = d9.verify_data_manifest(sparc_dir, repo_root)

    mrt_path = (sparc_dir / "SPARC_Lelli2016c.mrt").resolve()
    if mrt_path.parent != sparc_dir or not mrt_path.is_file():
        raise FileNotFoundError(f"Expected SPARC_Lelli2016c.mrt in {sparc_dir}")
    meta_map = parse_sparc_mrt(mrt_path)

    files = [
        p.resolve()
        for p in sorted(sparc_dir.glob("*_rotmod.dat"))
        if p.resolve().parent == sparc_dir
    ]
    tasks = [(p, meta_map, THICKNESS_H, n_quad) for p in files]
    if workers > 1:
        with Pool(workers) as pool:
            items = [it for it in pool.map(fit_galaxy_worker, tasks, chunksize=2) if it is not None]
    else:
        items = [it for it in map(fit_galaxy_worker, tasks) if it is not None]

    galaxies = dict(items)
    # Also run 1D spherical PARAMETER_LEDGER parity check as an embedded control
    gals_1d = d9.load_galaxies(sparc_dir)
    ctrl_1d_horizon = d9.nuisance_metrics(gals_1d, d9.A0_HORIZON, 0.0, 0)
    ctrl_1d_canon = d9.nuisance_metrics(gals_1d, A0_CANON, 0.0, 0)

    return {
        "benchmark": "SPARC_TIER1_2D_AXISYMMETRIC_QUMOND",
        "separation_notice": (
            "Strictly Tier-1 (nuisance-marginalized) track. Never merge or conflate with "
            "Tier-0 zero-parameter statistics (Strict-135 vs Nuisance-175 Separation Protocol)."
        ),
        "a0_canon_m_s2": A0_CANON,
        "thickness_h": THICKNESS_H,
        "quadrature_n": n_quad,
        "manifest_verification": manifest_check,
        "spherical_1d_tier1_controls": {
            "mu_std_horizon_a0_median_red_chi2": ctrl_1d_horizon["median_reduced_chi2"],
            "mu_std_canon_a0_median_red_chi2": ctrl_1d_canon["median_reduced_chi2"],
            "mu_std_canon_a0_total_chi2_with_priors": ctrl_1d_canon["total_chi2_including_priors"],
        },
        "canon_tier1_374_all_171": summarize_track(
            galaxies, "canon_tier1_374", "chi2_with_priors", "reduced_chi2", lambda _: True
        ),
        "li2018_545_all_171": summarize_track(
            galaxies, "li2018_545", "chi2_total", "chi2_red_per_point", lambda _: True
        ),
        "li2018_545_clean_Q12_inc30": summarize_track(
            galaxies, "li2018_545", "chi2_total", "chi2_red_per_point", lambda v: v["clean_Q12_inc30"]
        ),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--data-dir", default=None)
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--n-quad", type=int, default=N_QUAD)
    ap.add_argument(
        "--out",
        default=str(Path(__file__).with_name("SPARC_TIER1_QUMOND_2D.json")),
    )
    args = ap.parse_args()
    res = run_benchmark(workers=args.workers, n_quad=args.n_quad, cli_dir=args.data_dir)
    out_path = Path(args.out)
    out_path.write_text(json.dumps(res, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    print(f"Wrote {out_path}")
    print("1D Spherical Tier-1 controls:", res["spherical_1d_tier1_controls"])
    for key in ("canon_tier1_374_all_171", "li2018_545_all_171", "li2018_545_clean_Q12_inc30"):
        blk = res[key]
        print(f"\n=== {key} (N_gal={blk['n_galaxies']}, N_pts={blk['n_points']}, N_nuis={blk['n_nuisance_parameters']}) ===")
        for m, ms in blk["models"].items():
            print(
                f"  {m:10s}: med_red={ms['median_reduced_chi2']:.3f}, "
                f"tot_chi2={ms['total_chi2']:8.1f}, "
                f"<1: {ms['galaxies_under_red_1']:3d}, <2: {ms['galaxies_under_red_2']:3d}, "
                f"med_Yd={ms['median_Upsilon_disk']:.3f}"
            )
        for pk, pw in blk["pairwise_vs_mu_std"].items():
            ci = pw["bootstrap_95ci_total_chi2"]
            print(
                f"  {pk:22s}: dChi2={pw['delta_total_chi2']:+8.1f}, "
                f"med_dRed={pw['median_galaxy_delta_reduced_chi2']:+.4f}, "
                f"wins={pw['rival_wins_galaxies']}/{blk['n_galaxies']} (mu_std wins {pw['mu_std_wins_galaxies']}), "
                f"95%CI=[{ci[0]:+.1f}, {ci[2]:+.1f}], no_top3={pw['delta_without_top3_rival_leverage']:+.1f}"
            )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

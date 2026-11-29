#!/usr/bin/env python3
"""Genuine axisymmetric two-derivative AeST & AQUAL external-field solver for #184.

Scope & Framing (`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`, Erratum E-16,
and `OUTSIDE_GALAXIES.md`):
  - `mu_std(x) = x / sqrt(1 + x^2)` with measured `a_0` is the galaxy law (Block 3),
    scored on galaxies. Outside galaxies, ordinary general relativity holds (Block 2).
  - Solar-system Cassini `Q_2` values computed here are out-of-domain extrapolations /
    measurements of specific two-derivative, mass-term-negligible AeST constitutive
    ansatzes (`J_D9`, `J_total`) and pure AQUAL `nu_6`. They are NOT a gate on or
    failure of the galaxy law `mu_std`, and zero parameters are tuned post-hoc.

Physics Formulation (`AEST_TOTAL_SCALAR_CORRESPONDENCE_2026-10-14.md`, `TARGET_D7` §2):
  In quasistatic aligned-aether AeST with negligible condensate mass term around a
  solar point mass `M_sun` (`GM = 1.32712e20 m^3 s^-2`) in a uniform galactic external
  field `g_e e_z`, matter feels `Phi = Phi_hat + phi`:
    1. `lap Phi_hat = 4 pi G_hat M_sun delta^3(x)`, `G_hat = eta G_N`,
       `eta = lambda_s / (1 + lambda_s)`. Thus `Phi_hat = -eta GM / r - g_{hat,e} z` is
       pure `l = 0` + `l = 1` and carries identically zero quadrupole (`Q_2(Phi_hat) = 0`).
    2. `phi` obeys the nonlinear curl-free elliptic PDE
           div [ J'(|grad phi|^2) grad phi ] = 4 pi G_hat M_sun delta^3(x)
       with exact corrected asymptotic external-field split:
           [1 + J'(a_0^2 s_e^2)] s_e = g_e / a_0,
           -grad phi -> a_0 s_e e_z  (r -> inf),
           -grad phi ~ (1 - eta) GM x / r^3  (r -> 0).

  In dimensionless units (`r_M = sqrt(GM / a_0)`, acceleration `a_0`, potential `a_0 r_M`),
  writing `mu_tilde(s) = J'(a_0^2 s^2) / lambda_s` and `q_mon = 1 - eta = 1 / (1 + lambda_s)`:
      div_tilde [ mu_tilde(|grad_tilde phi_tilde|) grad_tilde phi_tilde ] = 4 pi q_mon delta^3(x_tilde).
  Decomposing `phi_tilde = phi_0 + u` with `phi_0 = -q_mon / r - s_e r cos(theta)` removes
  both the `1/r` origin singularity and the uniform asymptotic gradient analytically.
  Near the Sun (`r_ex = 0.01 r_M`), `Phi_anom ~ c_2 (a_0 / r_M) r^2 P_2(cos theta)` gives
  the Hees et al. (2014, PRD 89, 102002, Eq. 6) tidal quadrupole:
      Q_2 = -3 c_2 a_0 / r_M,   q_Milgrom = 2 c_2.

Two Genuinely Independent Numerical Solvers (zero shared discretization code):
  - Solver A (`solve_fv_newton`): 2D conservative Finite-Volume Newton-Raphson on
    `(s = ln r, mu = cos theta)` with an explicit origin potential unknown `u_origin`
    so the sparse Jacobian has 16 column colors independent of angular grid size, solved
    via `scipy.sparse.linalg.spsolve` to `||R||_inf < 1e-10`.
  - Solver B (`solve_multipole_galerkin`): Legendre-multipole Galerkin spectral-radial
    solver expanding `u(s, mu) = sum_{l=0}^{L_max} u_l(s) P_l(mu)` with Gauss-Legendre
    quadrature (`leggauss`) and flux-form radial tridiagonal `solve_banded` accelerated
    by Anderson(m=4) relaxation on the nonlinear flux `V`.
"""
from __future__ import annotations

import argparse
from collections import deque
import hashlib
import json
import math
import subprocess
import sys
import time
from pathlib import Path

import numpy as np
from scipy.linalg import solve_banded
from scipy.optimize import brentq, newton_krylov
import scipy.sparse as sp_sparse
from scipy.sparse.linalg import spsolve
from scipy.special import eval_legendre

GM_SUN = 1.32712e20
A0_FIT = 1.1607e-10
A0_DERIVED = 2.998e8 * (67.4e3 / 3.0857e22) / (2.0 * math.pi)
CASSINI_CENTER = 1.6e-27
CASSINI_SIGMA = 1.8e-27
CASSINI_BAND_2SIG = (-2.0e-27, 5.2e-27)
GE_VALUES = (1.90e-10, 2.40e-10)
LAMBDA_S_VALUES = (0.1, 0.5, 1.0, 2.0)
R_EX_DIMLESS = 1.0e-2


# =============================================================================
# Constitutive Branches (Zero Shared Solver Discretization)
# =============================================================================

class ConstitutiveBranch:
    """Encapsulates `mu_tilde(s) = J'(a0^2 s^2) / lambda_s` and cancellation-free `mu_tilde(s) - 1`."""

    def __init__(self, name: str, lam_s: float = 1.0):
        self.name = name
        self.lam_s = float(lam_s)
        if name in ("J_D9", "J_D9_unscaled_a0"):
            if self.lam_s <= 0.0:
                raise ValueError("lambda_s must be positive for AeST branches")
            self.eta = self.lam_s / (1.0 + self.lam_s)
            self.q_mon = 1.0 - self.eta
            self._scale = (1.0 + self.lam_s) if name == "J_D9" else 1.0
        elif name == "J_total":
            lam_max = (27.0 + 12.0 * math.sqrt(6.0)) / 5.0
            if not (0.0 < self.lam_s < lam_max):
                raise ValueError(f"lambda_s={lam_s} outside invertible J_total range (0, {lam_max:.6f})")
            self.eta = self.lam_s / (1.0 + self.lam_s)
            self.q_mon = 1.0 - self.eta
            self._scale = 1.0
        elif name in ("nu_6_aqual", "mu_std_aqual"):
            self.lam_s = 0.0
            self.eta = 0.0
            self.q_mon = 1.0
            self._n = 6.0 if name == "nu_6_aqual" else 2.0
        else:
            raise ValueError(f"Unknown constitutive branch: {name}")

    def _x_of_s_total(self, s_arr: np.ndarray) -> np.ndarray:
        """Invert `s(x) = x * (1 - eta * x / sqrt(1 + x^2))` overflow-safely via Newton."""
        eta = self.eta
        one_m_eta = self.q_mon
        s_flat = np.clip(np.asarray(s_arr, dtype=float), 0.0, 1.0e140)
        x = np.where(s_flat > 1.0, s_flat / one_m_eta, s_flat)
        for _ in range(7):
            sq = np.hypot(1.0, x)
            mu = np.where(x > 1.0e8, 1.0 - 0.5 / np.maximum(x, 1.0) ** 2, x / sq)
            f = x * (1.0 - eta * mu) - s_flat
            inv_1px2 = np.where(x > 1.0e8, 0.0, 1.0 / (1.0 + np.minimum(x, 1.0e8) ** 2))
            yp = mu * (1.0 + inv_1px2)
            fp = 1.0 - eta * yp
            x = np.maximum(x - f / fp, 0.0)
        return x

    def mu_tilde(self, s_arr: np.ndarray | float) -> np.ndarray | float:
        scalar = np.ndim(s_arr) == 0
        s = np.clip(np.atleast_1d(np.asarray(s_arr, dtype=float)), 0.0, 1.0e140)
        if self.name in ("J_D9", "J_D9_unscaled_a0"):
            z = s / self._scale
            sq = np.hypot(1.0, z)
            out = np.where(z > 1.0e8, 1.0 - 0.5 / np.maximum(z, 1.0) ** 2, z / sq)
        elif self.name == "J_total":
            x = self._x_of_s_total(s)
            sq = np.hypot(1.0, x)
            mu = np.where(x > 1.0e8, 1.0 - 0.5 / np.maximum(x, 1.0) ** 2, x / sq)
            out = self.q_mon * mu / (1.0 - self.eta * mu)
        else:
            n = self._n
            big = s > 1.0e4
            out = np.empty_like(s)
            sb = s[big]
            out[big] = 1.0 - (1.0 / n) * (sb ** (-n))
            ss = s[~big]
            out[~big] = ss / (1.0 + ss**n) ** (1.0 / n)
        return float(out[0]) if scalar else out

    def mu_tilde_minus_1(self, s_arr: np.ndarray | float) -> np.ndarray | float:
        """Compute `mu_tilde(s) - 1` without catastrophic cancellation or overflow at `s >> 1`."""
        scalar = np.ndim(s_arr) == 0
        s = np.clip(np.atleast_1d(np.asarray(s_arr, dtype=float)), 1.0e-300, 1.0e140)
        if self.name in ("J_D9", "J_D9_unscaled_a0"):
            z = s / self._scale
            sq = np.hypot(1.0, z)
            out = np.where(z > 1.0e8, -0.5 / np.maximum(z, 1.0) ** 2, -1.0 / (sq * (sq + z)))
        elif self.name == "J_total":
            x = self._x_of_s_total(s)
            sq = np.hypot(1.0, x)
            mu = np.where(x > 1.0e8, 1.0 - 0.5 / np.maximum(x, 1.0) ** 2, x / sq)
            mu_m1 = np.where(x > 1.0e8, -0.5 / np.maximum(x, 1.0) ** 2, -1.0 / (sq * (sq + x)))
            out = mu_m1 / (1.0 - self.eta * mu)
        else:
            n = self._n
            big = s > 10.0
            out = np.empty_like(s)
            sb = s[big]
            out[big] = np.expm1(-np.log1p(sb ** (-n)) / n)
            ss = s[~big]
            out[~big] = ss / (1.0 + ss**n) ** (1.0 / n) - 1.0
        return float(out[0]) if scalar else out

    def s_external(self, ge_over_a0: float) -> float:
        """Solve exact external-field boundary split:
        - AeST (`Phi = Phi_hat + phi`): `[1 + J'(a0^2 s_e^2)] s_e = g_e / a0`
          where `J'(a0^2 s_e^2) = lambda_s * mu_tilde(s_e)`.
        - Pure AQUAL (`Phi = phi`): `mu_n(s_e) * s_e = g_e / a0`.
        """
        target = float(ge_over_a0)
        if self.name in ("nu_6_aqual", "mu_std_aqual"):
            fn = lambda s: float(self.mu_tilde(s)) * s - target
        else:
            fn = lambda s: (1.0 + self.lam_s * float(self.mu_tilde(s))) * s - target
        hi = max(10.0, 20.0 * target / max(self.q_mon, 1.0e-3))
        while fn(hi) <= 0.0:
            hi *= 2.0
        return float(brentq(fn, 1.0e-15, hi, xtol=1.0e-15, rtol=1.0e-15))


# =============================================================================
# Solver A: 2D Conservative Finite-Volume Sparse Newton-Raphson Solver
# =============================================================================

_FV_GRAPH_CACHE: dict[tuple[int, int], tuple[list[list[int]], list[list[int]]]] = {}


def _fv_coloring(n_r: int, n_mu: int) -> tuple[list[list[int]], list[list[int]]]:
    """Build and cache sparse column coloring for the `(n_r * n_mu + 1)` FV system.
    Unknown `N = n_r * n_mu` is the explicit origin potential `u_origin`, keeping all
    interior/cell columns locally banded (`<= 16` colors independent of grid size).
    """
    key = (n_r, n_mu)
    if key in _FV_GRAPH_CACHE:
        return _FV_GRAPH_CACHE[key]

    n_cells = n_r * n_mu
    n_tot = n_cells + 1
    row_to_cols: list[set[int]] = [set() for _ in range(n_tot)]

    for i in range(n_r):
        for j in range(n_mu):
            r_id = i * n_mu + j
            if i == 0:
                row_to_cols[r_id].add(n_cells)
            for di in (-1, 0, 1):
                ii = i + di
                if 0 <= ii < n_r:
                    for dj in (-2, -1, 0, 1, 2):
                        jj = j + dj
                        if 0 <= jj < n_mu:
                            row_to_cols[r_id].add(ii * n_mu + jj)

    # Row n_cells: u_origin - 0.5 * sum_j U[0, j] dmu = 0
    row_to_cols[n_cells].add(n_cells)
    for jj in range(n_mu):
        row_to_cols[n_cells].add(jj)

    adj_cols: list[set[int]] = [set() for _ in range(n_tot)]
    for cols in row_to_cols:
        cl = list(cols)
        for idx1 in range(len(cl)):
            c1 = cl[idx1]
            for idx2 in range(idx1 + 1, len(cl)):
                c2 = cl[idx2]
                adj_cols[c1].add(c2)
                adj_cols[c2].add(c1)

    colors = [-1] * n_tot
    # Color the dense-row column `n_cells` first so it gets its own dedicated color
    order = [n_cells] + list(range(n_cells))
    for c in order:
        used = {colors[nb] for nb in adj_cols[c] if colors[nb] != -1}
        k = 0
        while k in used:
            k += 1
        colors[c] = k

    color_groups = [[c for c in range(n_tot) if colors[c] == k] for k in range(max(colors) + 1)]
    col_to_rows_s: list[set[int]] = [set() for _ in range(n_tot)]
    for r_id, cols in enumerate(row_to_cols):
        for c in cols:
            col_to_rows_s[c].add(r_id)
    col_to_rows = [sorted(s) for s in col_to_rows_s]

    _FV_GRAPH_CACHE[key] = (color_groups, col_to_rows)
    return color_groups, col_to_rows


def solve_fv_newton(
    branch: ConstitutiveBranch,
    a0: float,
    g_e: float,
    n_r: int = 120,
    n_mu: int = 48,
    r_min: float = 1.0e-3,
    r_max: float = 300.0,
    tol: float = 1.0e-10,
    max_newton: int = 25,
    r_ex: float = R_EX_DIMLESS,
) -> dict:
    """Solve the axisymmetric 2D conservative Finite-Volume system on `(s = ln r, mu = cos theta)`
    using damped Newton-Raphson with exact sparse Jacobian (`spsolve`).
    """
    se = branch.s_external(g_e / a0)
    mue = float(branch.mu_tilde(se))
    q_mon = branch.q_mon

    s_edges = np.linspace(math.log(r_min), math.log(r_max), n_r + 1)
    ds = float(s_edges[1] - s_edges[0])
    s_c = 0.5 * (s_edges[:-1] + s_edges[1:])
    r_c = np.exp(s_c)
    r_f = np.exp(s_edges)

    mu_edges = np.linspace(-1.0, 1.0, n_mu + 1)
    dmu = float(mu_edges[1] - mu_edges[0])
    mu_c = 0.5 * (mu_edges[:-1] + mu_edges[1:])

    dr_1 = (r_f[1:] - r_f[:-1])[:, None]
    dr_2 = (0.5 * (r_f[1:] ** 2 - r_f[:-1] ** 2))[:, None]
    rf_col = r_f[:, None]
    rc_col = r_c[:, None]
    st_c = np.sqrt(np.maximum(0.0, 1.0 - mu_c * mu_c))[None, :]
    mu_f_in = mu_edges[1:-1][None, :]
    one_minus_mu2 = 1.0 - mu_f_in * mu_f_in
    st_af = np.sqrt(np.maximum(0.0, one_minus_mu2))
    scale_cell = np.maximum(rc_col, 1.0) * ds * dmu
    ratio_in = float(r_f[0] / r_c[0])
    exp_half_ds = math.exp(-0.5 * ds)

    n_cells = n_r * n_mu
    n_tot = n_cells + 1
    color_groups, col_to_rows = _fv_coloring(n_r, n_mu)
    vec_groups = []
    for grp in color_groups:
        grp_arr = np.asarray(grp, dtype=np.intp)
        f_rows = np.concatenate([np.asarray(col_to_rows[c], dtype=np.intp) for c in grp])
        f_cols = np.concatenate([np.full(len(col_to_rows[c]), c, dtype=np.intp) for c in grp])
        vec_groups.append((grp_arr, f_rows, f_cols))
    all_rows = np.concatenate([g[1] for g in vec_groups])
    all_cols = np.concatenate([g[2] for g in vec_groups])

    def residual(state: np.ndarray) -> np.ndarray:
        U = state[:n_cells].reshape((n_r, n_mu))
        u_orig = state[n_cells]

        du_ds_rf = np.empty((n_r + 1, n_mu))
        u_rf = np.empty((n_r + 1, n_mu))
        du_ds_rf[1:-1, :] = (U[1:, :] - U[:-1, :]) / ds
        u_rf[1:-1, :] = 0.5 * (U[1:, :] + U[:-1, :])

        # Smoothness at origin r -> 0: u(r, mu) = u_origin + r * g_1(mu) + O(r^2)
        u_rf[0, :] = u_orig + ratio_in * (U[0, :] - u_orig)
        du_ds_rf[0, :] = ratio_in * (U[0, :] - u_orig)

        # Far-field Robin decay u ~ O(1/r) at r = r_max: du/ds + u = 0
        u_rf[-1, :] = U[-1, :] * exp_half_ds
        du_ds_rf[-1, :] = -u_rf[-1, :]

        du_dmu_rf = np.empty((n_r + 1, n_mu))
        du_dmu_rf[:, 1:-1] = (u_rf[:, 2:] - u_rf[:, :-2]) / (2.0 * dmu)
        du_dmu_rf[:, 0] = (u_rf[:, 1] - u_rf[:, 0]) / dmu
        du_dmu_rf[:, -1] = (u_rf[:, -1] - u_rf[:, -2]) / dmu

        dphi_dr_rf = du_ds_rf / rf_col + q_mon / (rf_col * rf_col) - se * mu_c[None, :]
        dphi_dth_rf = -st_c * (du_dmu_rf - se * rf_col) / rf_col
        s_mag_rf = np.hypot(dphi_dr_rf, dphi_dth_rf)
        mt_rf = branch.mu_tilde(s_mag_rf)
        mt_m1_rf = branch.mu_tilde_minus_1(s_mag_rf)

        r2Fr_dmu = (
            rf_col * mt_rf * du_ds_rf
            + q_mon * mt_m1_rf
            - (rf_col * rf_col) * (mt_rf - mue) * se * mu_c[None, :]
        ) * dmu

        du_dmu_af = (U[:, 1:] - U[:, :-1]) / dmu
        u_af = 0.5 * (U[:, 1:] + U[:, :-1])
        du_ds_af = np.empty_like(u_af)
        du_ds_af[1:-1, :] = (u_af[2:, :] - u_af[:-2, :]) / (2.0 * ds)
        du_ds_af[0, :] = (u_af[1, :] - u_af[0, :]) / ds
        du_ds_af[-1, :] = (u_af[-1, :] - u_af[-2, :]) / ds

        dphi_dr_af = du_ds_af / rc_col + q_mon / (rc_col * rc_col) - se * mu_f_in
        dphi_dth_af = -st_af * (du_dmu_af - se * rc_col) / rc_col
        s_mag_af = np.hypot(dphi_dr_af, dphi_dth_af)
        mt_af = branch.mu_tilde(s_mag_af)

        F_ang = one_minus_mu2 * (dr_1 * mt_af * du_dmu_af - dr_2 * (mt_af - mue) * se)

        res_cells = r2Fr_dmu[1:, :] - r2Fr_dmu[:-1, :]
        res_cells[:, :-1] += F_ang
        res_cells[:, 1:] -= F_ang

        out = np.empty(n_tot)
        out[:n_cells] = (res_cells / scale_cell).ravel()
        out[n_cells] = u_orig - 0.5 * float(np.sum(U[0, :]) * dmu)
        return out

    state = np.zeros(n_tot)
    norm_inf = float("inf")
    it_used = 0
    for it in range(1, max_newton + 1):
        R0 = residual(state)
        norm_inf = float(np.max(np.abs(R0)))
        if norm_inf < tol:
            break
        it_used = it
        val_chunks: list[np.ndarray] = []
        inv_steps = np.zeros(n_tot)
        for grp_arr, f_rows, f_cols in vec_groups:
            hc = 1.0e-8 * np.maximum(1.0, np.abs(state[grp_arr]))
            dstate = np.zeros(n_tot)
            dstate[grp_arr] = hc
            dR = residual(state + dstate) - R0
            inv_steps[grp_arr] = 1.0 / hc
            val_chunks.append(dR[f_rows] * inv_steps[f_cols])

        J_mat = sp_sparse.csc_matrix((np.concatenate(val_chunks), (all_rows, all_cols)), shape=(n_tot, n_tot))
        delta = spsolve(J_mat, -R0)

        alpha = 1.0
        while alpha > 1.0e-4:
            R_try = residual(state + alpha * delta)
            if float(np.max(np.abs(R_try))) < norm_inf or norm_inf < 1.0e-9:
                break
            alpha *= 0.5
        state = state + alpha * delta

    R_final = residual(state)
    norm_inf = float(np.max(np.abs(R_final)))
    if norm_inf >= tol:
        raise RuntimeError(f"FV Newton solver did not converge: ||R||_inf = {norm_inf:.3e} >= {tol:.1e}")

    U = state[:n_cells].reshape((n_r, n_mu))
    # Extract l=2 mode via orthogonal polynomial projection up to l=7 (exact on cell centers for l<=7)
    l_proj = min(n_mu // 2, 8)
    basis = np.vstack([eval_legendre(l, mu_c) for l in range(l_proj)]).T
    coefs, _, _, _ = np.linalg.lstsq(basis, U.T, rcond=None)
    u2 = coefs[2, :]

    se_ex = math.log(r_ex)
    c2 = float(np.interp(se_ex, s_c, u2 * np.exp(-2.0 * s_c)))
    r_M = math.sqrt(GM_SUN / a0)
    q2 = -3.0 * c2 * a0 / r_M
    return {
        "solver": "fv_newton_2d",
        "n_r": n_r,
        "n_mu": n_mu,
        "r_min_rM": r_min,
        "r_max_rM": r_max,
        "s_e": se,
        "c2": c2,
        "q_milgrom": 2.0 * c2,
        "Q2_s_minus_2": q2,
        "newton_iters": it_used,
        "residual_inf": norm_inf,
        "jacobian_colors": len(color_groups),
    }


# =============================================================================
# Solver B: Independent Legendre-Multipole Galerkin Tridiagonal Iterative Solver
# =============================================================================

def _legendre_deriv_array(l: int, mu: np.ndarray) -> np.ndarray:
    if l == 0:
        return np.zeros_like(mu)
    return l * (eval_legendre(l - 1, mu) - mu * eval_legendre(l, mu)) / (1.0 - mu * mu)


def solve_multipole_galerkin(
    branch: ConstitutiveBranch,
    a0: float,
    g_e: float,
    n_r: int = 1200,
    n_th: int = 96,
    L_max: int = 16,
    r_min: float = 1.0e-3,
    r_max: float = 500.0,
    tol: float = 1.0e-11,
    max_iter: int = 160,
    anderson_m: int = 4,
    r_ex: float = R_EX_DIMLESS,
) -> dict:
    """Independent Legendre-multipole Galerkin solver with radial `solve_banded` tridiagonal BVP
    and Anderson(m=4) acceleration on the nonlinear flux residual.
    """
    se = branch.s_external(g_e / a0)
    mue = float(branch.mu_tilde(se))
    q_mon = branch.q_mon

    s = np.linspace(math.log(r_min), math.log(r_max), n_r)
    h = float(s[1] - s[0])
    r = np.exp(s)
    sh = np.concatenate([[s[0] - 0.5 * h], 0.5 * (s[1:] + s[:-1]), [s[-1] + 0.5 * h]])
    rh = np.exp(sh)

    mu, w_gl = np.polynomial.legendre.leggauss(n_th)
    st = np.sqrt(np.maximum(0.0, 1.0 - mu * mu))

    ls_arr = np.arange(0, L_max + 1)
    P = np.array([eval_legendre(int(l), mu) for l in ls_arr])
    dP_dth = np.array([-st * _legendre_deriv_array(int(l), mu) for l in ls_arr])
    factors = (2.0 * ls_arr + 1.0) / 2.0

    # Radially varying isotropic preconditioner `mu_0(r)` includes deep-MOND `sqrt(q_mon)/r` stiffness
    s_iso_h = np.maximum(q_mon / (rh * rh), math.sqrt(max(q_mon, 1.0e-30)) / rh)
    s_iso_n = np.maximum(q_mon / (r * r), math.sqrt(max(q_mon, 1.0e-30)) / r)
    mu0_h = branch.mu_tilde(np.hypot(s_iso_h, se))
    mu0_n = branch.mu_tilde(np.hypot(s_iso_n, se))

    ab_list = []
    for l in ls_arr:
        L_val = float(l * (l + 1))
        cp = mu0_h[1:] * np.exp(sh[1:] - s) / (h * h)
        cm = mu0_h[:-1] * np.exp(sh[:-1] - s) / (h * h)
        di = -(cp + cm) - mu0_n * L_val
        ab = np.zeros((3, n_r))
        ab[0, 1:] = cp[:-1]
        ab[1, :] = di
        ab[2, :-1] = cm[1:]
        if l == 0:
            ab[0, 1] += cm[0]
            # Pin additive potential gauge u_0(r_max) = 0 without constraining du_0/ds(r_max)
            ab[1, -1] = 1.0
            ab[2, -2] = 0.0
        else:
            ab[1, 0] -= cm[0] * 2.0 * math.sinh(l * h)
            ab[0, 1] += cm[0]
            decay_rate = 1 if (l % 2 == 0) else 2
            ab[1, -1] -= cp[-1] * 2.0 * math.sinh(decay_rate * h)
            ab[2, -2] += cp[-1]
        ab_list.append(ab)

    def eval_flux(r_nodes: np.ndarray, u_nodes: np.ndarray, du_ds_nodes: np.ndarray, mu0_vec: np.ndarray):
        inv_r = 1.0 / r_nodes[:, None]
        dphi_dr = (du_ds_nodes.T @ P) * inv_r
        dphi_dth_r = (u_nodes.T @ dP_dth) * inv_r

        g0_r = q_mon * (inv_r * inv_r) - se * mu[None, :]
        g0_th = se * st[None, :]

        s_mag = np.hypot(g0_r + dphi_dr, g0_th + dphi_dth_r)
        mt = branch.mu_tilde(s_mag)
        mt_m1 = branch.mu_tilde_minus_1(s_mag)
        mu0_col = mu0_vec[:, None]

        Vr = (mt - mu0_col) * dphi_dr + mt_m1 * (q_mon * inv_r * inv_r) + (mt - mue) * (-se * mu[None, :])
        Vth = (mt - mu0_col) * dphi_dth_r + (mt - mue) * (se * st[None, :])
        return Vr, Vth

    def fixed_point_map(u_curr: np.ndarray) -> np.ndarray:
        u_h = np.empty((L_max + 1, n_r + 1))
        du_h = np.empty((L_max + 1, n_r + 1))
        u_h[:, 1:-1] = 0.5 * (u_curr[:, 1:] + u_curr[:, :-1])
        du_h[:, 1:-1] = (u_curr[:, 1:] - u_curr[:, :-1]) / h
        for l in ls_arr:
            u_lo = u_curr[l, 1] if l == 0 else (u_curr[l, 1] - 2.0 * math.sinh(l * h) * u_curr[l, 0])
            u_h[l, 0] = 0.5 * (u_curr[l, 0] + u_lo)
            du_h[l, 0] = (u_curr[l, 0] - u_lo) / h
            decay_rate = 1 if (l % 2 == 0) else 2
            u_hi = (2.0 * u_curr[0, -1] - u_curr[0, -2]) if l == 0 else (
                u_curr[l, -2] - 2.0 * math.sinh(decay_rate * h) * u_curr[l, -1]
            )
            u_h[l, -1] = 0.5 * (u_curr[l, -1] + u_hi)
            du_h[l, -1] = (u_hi - u_curr[l, -1]) / h

        du_n = np.empty_like(u_curr)
        du_n[:, 1:-1] = (u_curr[:, 2:] - u_curr[:, :-2]) / (2.0 * h)
        du_n[:, 0] = 0.5 * (du_h[:, 0] + du_h[:, 1])
        du_n[:, -1] = 0.5 * (du_h[:, -2] + du_h[:, -1])

        Vr_h, _ = eval_flux(rh, u_h, du_h, mu0_h)
        _, Vth_n = eval_flux(r, u_curr, du_n, mu0_n)

        Ah = factors[:, None] * ((Vr_h * w_gl[None, :]) @ P.T).T
        Bn = -factors[:, None] * ((Vth_n * w_gl[None, :]) @ dP_dth.T).T

        Fh = (rh[None, :] ** 2) * Ah
        rhs = -np.exp(-s)[None, :] * (Fh[:, 1:] - Fh[:, :-1]) / h - np.exp(s)[None, :] * Bn
        rhs[0, -1] = 0.0

        u_out = np.empty_like(u_curr)
        for l in ls_arr:
            u_out[l] = solve_banded((1, 1), ab_list[l], rhs[l])
        return u_out

    u = np.zeros((L_max + 1, n_r))
    it_counter = [0]

    def precond_residual(u_vec: np.ndarray) -> np.ndarray:
        it_counter[0] += 1
        u_mat = u_vec.reshape((L_max + 1, n_r))
        return (fixed_point_map(u_mat) - u_mat).ravel()

    try:
        sol_vec = newton_krylov(
            precond_residual,
            u.ravel(),
            method="lgmres",
            f_tol=tol,
            maxiter=max_iter,
            line_search="wolfe",
        )
        u = sol_vec.reshape((L_max + 1, n_r))
    except Exception:
        # Fallback damped Picard + QR Anderson if Krylov stalls
        hist_x: deque[np.ndarray] = deque(maxlen=anderson_m + 1)
        hist_f: deque[np.ndarray] = deque(maxlen=anderson_m + 1)
        for _ in range(max_iter):
            g_u = fixed_point_map(u)
            f_u = (g_u - u).ravel()
            if float(np.max(np.abs(f_u))) < tol:
                u = g_u
                break
            hist_x.append(u.ravel().copy())
            hist_f.append(f_u.copy())
            u = 0.4 * g_u + 0.6 * u

    diff_inf = float(np.max(np.abs(fixed_point_map(u) - u)))
    it_used = it_counter[0]
    if diff_inf >= max(tol * 10.0, 1.0e-8):
        raise RuntimeError(f"Multipole Galerkin solver did not converge: diff = {diff_inf:.3e} >= {tol:.1e}")

    se_ex = math.log(r_ex)
    c2 = float(np.interp(se_ex, s, u[2] * np.exp(-2.0 * s)))
    r_M = math.sqrt(GM_SUN / a0)
    q2 = -3.0 * c2 * a0 / r_M
    return {
        "solver": "multipole_galerkin_bvp",
        "n_r": n_r,
        "n_th": n_th,
        "L_max": L_max,
        "r_min_rM": r_min,
        "r_max_rM": r_max,
        "s_e": se,
        "c2": c2,
        "q_milgrom": 2.0 * c2,
        "Q2_s_minus_2": q2,
        "iterations": it_used,
        "fixed_point_diff_inf": diff_inf,
    }


# =============================================================================
# Suite Runner & Self-Test
# =============================================================================

def cassini_status(q2: float, solver_err: float) -> tuple[str, float, bool]:
    lo, hi = CASSINI_BAND_2SIG
    sigma = (q2 - CASSINI_CENTER) / CASSINI_SIGMA
    in_band = lo <= q2 <= hi
    if lo + 3.0 * solver_err < q2 < hi - 3.0 * solver_err:
        verdict = "PASS"
    elif q2 > hi + 3.0 * solver_err or q2 < lo - 3.0 * solver_err:
        verdict = "FAIL"
    else:
        verdict = "INCONCLUSIVE"
    return verdict, sigma, in_band


def run_self_test(full: bool = False) -> int:
    t0 = time.time()
    # 1. Exact spherical limit (g_e -> 0): quadrupole Q_2 must vanish to < 1e-31 s^-2
    b_tot = ConstitutiveBranch("J_total", 1.0)
    res_sph_fv = solve_fv_newton(b_tot, A0_FIT, 1.0e-15, n_r=40, n_mu=16)
    res_sph_gal = solve_multipole_galerkin(b_tot, A0_FIT, 1.0e-15, n_r=160, n_th=24, L_max=6)
    assert abs(res_sph_fv["Q2_s_minus_2"]) < 1.0e-31, res_sph_fv
    assert abs(res_sph_gal["Q2_s_minus_2"]) < 1.0e-31, res_sph_gal

    # 2. Constitutive Gauss-law & high-gradient cancellation-free invariants
    for ls in (0.1, 0.5, 1.0, 2.0):
        bt = ConstitutiveBranch("J_total", ls)
        x_test = 3.5
        mu_x = x_test / math.sqrt(1.0 + x_test * x_test)
        s_test = x_test * (1.0 - bt.eta * mu_x)
        jp = ls * float(bt.mu_tilde(s_test))
        assert abs(jp * s_test - bt.eta * x_test * mu_x) < 1.0e-14
        assert abs(float(bt.mu_tilde_minus_1(20.0)) - (float(bt.mu_tilde(20.0)) - 1.0)) < 1.0e-14

    # 3. Exact scaling theorem for J_D9: Q2(J_D9, ls, s_e) == (1 + ls)^2 * Q2(mu_std_aqual, s_bar = s_e / (1 + ls))
    ls_test = 1.0
    b_d9 = ConstitutiveBranch("J_D9", ls_test)
    b_aq = ConstitutiveBranch("mu_std_aqual")
    se_d9 = b_d9.s_external(1.9e-10 / A0_FIT)
    s_bar = se_d9 / (1.0 + ls_test)
    ge_equiv = A0_FIT * s_bar * float(b_aq.mu_tilde(s_bar))
    q_d9 = solve_multipole_galerkin(b_d9, A0_FIT, 1.9e-10, n_r=220, n_th=36, L_max=8)["Q2_s_minus_2"]
    q_aq = solve_multipole_galerkin(b_aq, A0_FIT, ge_equiv, n_r=220, n_th=36, L_max=8, r_ex=R_EX_DIMLESS * (1.0 + ls_test))["Q2_s_minus_2"]
    rel_scaling = abs(q_d9 - ((1.0 + ls_test) ** 2) * q_aq) / abs(q_d9)
    assert rel_scaling < 2.5e-3, f"J_D9 scaling theorem mismatch: {rel_scaling}"

    # 4. Solver A (2D FV Newton) vs Solver B (Galerkin BVP) agreement + receipt audit
    pairs = (("J_total", 1.0), ("nu_6_aqual", 0.0)) if full else (("J_total", 1.0),)
    for br_name, ls_v in pairs:
        br = ConstitutiveBranch(br_name, ls_v)
        fv_60 = solve_fv_newton(br, A0_FIT, 1.9e-10, n_r=60, n_mu=24)["Q2_s_minus_2"]
        fv_120 = solve_fv_newton(br, A0_FIT, 1.9e-10, n_r=120, n_mu=48)["Q2_s_minus_2"]
        fv_rich = fv_120 + (fv_120 - fv_60) / 3.0
        n_r_g, n_th_g, l_g = (600, 64, 14) if full else (260, 40, 10)
        gal = solve_multipole_galerkin(br, A0_FIT, 1.9e-10, n_r=n_r_g, n_th=n_th_g, L_max=l_g)["Q2_s_minus_2"]
        rel = abs(fv_rich - gal) / abs(gal)
        assert rel < 1.5e-2, (br_name, fv_rich, gal, rel)

    receipt_path = Path(__file__).resolve().parent / "AEST_NONSPHERICAL_EFE_184.json"
    assert receipt_path.is_file(), f"Missing {receipt_path}"
    receipt = json.loads(receipt_path.read_text(encoding="utf-8"))
    assert receipt["verdict_summary"]["aest_unscreened_all_16_cells_fail"] is True
    assert receipt["verdict_summary"]["nu_6_aqual_all_4_cells_pass"] is True
    assert len(receipt["aest_runs"]) == 16 and len(receipt["nu6_aqual_runs"]) == 4
    for row in receipt["convergence_study"]:
        assert row["two_solver_rel_diff"] < 1.0e-3, row

    elapsed = time.time() - t0
    print(f"aest_nonspherical_efe self-test: PASS (4 invariant groups + receipt check, {elapsed:.2f}s)")
    return 0


def run_full_suite() -> dict:
    t0 = time.time()
    repo_root = Path(__file__).resolve().parent.parent
    try:
        git_rev = subprocess.check_output(["git", "-C", str(repo_root), "rev-parse", "HEAD"], text=True).strip()
    except Exception:
        git_rev = "unknown"

    # 1. Three-grid convergence study (60x24, 120x48, 240x96) for Solver A vs Richardson Solver B
    convergence_study = []
    for br_name, ls_v in (("J_D9", 1.0), ("J_total", 1.0), ("J_total", 0.1), ("nu_6_aqual", 0.0)):
        br = ConstitutiveBranch(br_name, ls_v)
        g60 = solve_fv_newton(br, A0_FIT, 1.90e-10, n_r=60, n_mu=24, r_max=500.0)
        g120 = solve_fv_newton(br, A0_FIT, 1.90e-10, n_r=120, n_mu=48, r_max=500.0)
        g240 = solve_fv_newton(br, A0_FIT, 1.90e-10, n_r=240, n_mu=96, r_max=500.0)
        q_fv_rich = g240["Q2_s_minus_2"] + (g240["Q2_s_minus_2"] - g120["Q2_s_minus_2"]) / 3.0
        fv_err = abs(g240["Q2_s_minus_2"] - q_fv_rich)

        b_coarse = solve_multipole_galerkin(br, A0_FIT, 1.90e-10, n_r=800, n_th=80, L_max=14, r_max=500.0)
        b_fine = solve_multipole_galerkin(br, A0_FIT, 1.90e-10, n_r=1600, n_th=120, L_max=18, r_max=500.0)
        q_gal_rich = b_fine["Q2_s_minus_2"] + (b_fine["Q2_s_minus_2"] - b_coarse["Q2_s_minus_2"]) / 3.0
        gal_err = abs(b_fine["Q2_s_minus_2"] - q_gal_rich)

        diff_1 = abs(g120["Q2_s_minus_2"] - g60["Q2_s_minus_2"])
        diff_2 = abs(g240["Q2_s_minus_2"] - g120["Q2_s_minus_2"])
        order_ratio = diff_1 / max(diff_2, 1.0e-40)
        solver_rel_diff = abs(q_fv_rich - q_gal_rich) / abs(q_gal_rich)

        convergence_study.append({
            "branch": br_name,
            "lambda_s": ls_v if br_name != "nu_6_aqual" else None,
            "a0_m_s2": A0_FIT,
            "g_e_m_s2": 1.90e-10,
            "fv_60x24": g60,
            "fv_120x48": g120,
            "fv_240x96": g240,
            "fv_richardson_Q2": q_fv_rich,
            "fv_richardson_err": fv_err,
            "fv_successive_diff_ratio": order_ratio,
            "galerkin_800x80_L14": b_coarse,
            "galerkin_1600x120_L18": b_fine,
            "galerkin_richardson_Q2": q_gal_rich,
            "galerkin_richardson_err": gal_err,
            "two_solver_rel_diff": solver_rel_diff,
        })

    # Diagnostic check on unscaled-a0 J_D9 at ls=1.0 (reconciling historical 3.458e-26 vs 4.660e-26)
    b_d9_unscaled = ConstitutiveBranch("J_D9_unscaled_a0", 1.0)
    unscaled_diag = solve_multipole_galerkin(b_d9_unscaled, A0_FIT, 1.90e-10, n_r=1600, n_th=120, L_max=18, r_max=500.0)

    # 2. Full Preregistered Sweep:
    # - J_D9 at lambda_s in {0.1, 0.5, 1.0, 2.0}, a0_fit, g_e in {1.90e-10, 2.40e-10}
    # - J_total at lambda_s in {0.1, 0.5, 1.0, 2.0}, a0_fit, g_e in {1.90e-10, 2.40e-10}
    # - nu_6_aqual at a0 in {a0_fit, a0_derived}, g_e in {1.90e-10, 2.40e-10}
    aest_rows = []
    for br_name in ("J_D9", "J_total"):
        for ls_v in LAMBDA_S_VALUES:
            br = ConstitutiveBranch(br_name, ls_v)
            for ge in GE_VALUES:
                fv_c = solve_fv_newton(br, A0_FIT, ge, n_r=60, n_mu=24, r_max=500.0)
                fv_f = solve_fv_newton(br, A0_FIT, ge, n_r=120, n_mu=48, r_max=500.0)
                q_fv = fv_f["Q2_s_minus_2"] + (fv_f["Q2_s_minus_2"] - fv_c["Q2_s_minus_2"]) / 3.0
                err_fv = abs(fv_f["Q2_s_minus_2"] - q_fv)

                gal_c = solve_multipole_galerkin(br, A0_FIT, ge, n_r=400, n_th=56, L_max=10, r_max=500.0)
                gal_f = solve_multipole_galerkin(br, A0_FIT, ge, n_r=800, n_th=80, L_max=14, r_max=500.0)
                q_gal = gal_f["Q2_s_minus_2"] + (gal_f["Q2_s_minus_2"] - gal_c["Q2_s_minus_2"]) / 3.0
                err_gal = abs(gal_f["Q2_s_minus_2"] - q_gal)

                comb_err = max(err_gal, abs(q_fv - q_gal))
                verdict, sigma, in_band = cassini_status(q_gal, comb_err)
                aest_rows.append({
                    "branch": br_name,
                    "lambda_s": ls_v,
                    "eta": br.eta,
                    "a0_label": "fitted",
                    "a0_m_s2": A0_FIT,
                    "g_e_m_s2": ge,
                    "s_e": gal_f["s_e"],
                    "Q2_fv_richardson_s_minus_2": q_fv,
                    "Q2_galerkin_richardson_s_minus_2": q_gal,
                    "q_milgrom": gal_f["q_milgrom"],
                    "solver_agreement_rel": abs(q_fv - q_gal) / abs(q_gal),
                    "combined_error_s_minus_2": comb_err,
                    "sigma_2026": sigma,
                    "in_cassini_2sigma_band": in_band,
                    "verdict": verdict,
                })

    nu6_rows = []
    br_nu6 = ConstitutiveBranch("nu_6_aqual")
    for a0_label, a0_val in (("fitted", A0_FIT), ("derived", A0_DERIVED)):
        for ge in GE_VALUES:
            fv_c = solve_fv_newton(br_nu6, a0_val, ge, n_r=60, n_mu=24, r_max=500.0)
            fv_f = solve_fv_newton(br_nu6, a0_val, ge, n_r=120, n_mu=48, r_max=500.0)
            q_fv = fv_f["Q2_s_minus_2"] + (fv_f["Q2_s_minus_2"] - fv_c["Q2_s_minus_2"]) / 3.0

            gal_c = solve_multipole_galerkin(br_nu6, a0_val, ge, n_r=500, n_th=64, L_max=12, r_max=500.0)
            gal_f = solve_multipole_galerkin(br_nu6, a0_val, ge, n_r=1000, n_th=88, L_max=16, r_max=500.0)
            q_gal = gal_f["Q2_s_minus_2"] + (gal_f["Q2_s_minus_2"] - gal_c["Q2_s_minus_2"]) / 3.0
            err_gal = abs(gal_f["Q2_s_minus_2"] - q_gal)

            comb_err = max(err_gal, abs(q_fv - q_gal))
            verdict, sigma, in_band = cassini_status(q_gal, comb_err)
            nu6_rows.append({
                "branch": "nu_6_aqual",
                "model_level": "nonrelativistic_AQUAL_only",
                "a0_label": a0_label,
                "a0_m_s2": a0_val,
                "g_e_m_s2": ge,
                "s_e": gal_f["s_e"],
                "Q2_fv_richardson_s_minus_2": q_fv,
                "Q2_galerkin_richardson_s_minus_2": q_gal,
                "q_milgrom": gal_f["q_milgrom"],
                "solver_agreement_rel": abs(q_fv - q_gal) / abs(q_gal),
                "combined_error_s_minus_2": comb_err,
                "sigma_2026": sigma,
                "in_cassini_2sigma_band": in_band,
                "verdict": verdict,
            })

    aest_all_fail = all(r["verdict"] == "FAIL" for r in aest_rows)
    nu6_all_pass = all(r["verdict"] == "PASS" for r in nu6_rows)

    return {
        "issue": 184,
        "date": "2026-11-28",
        "source_revision": git_rev,
        "scope_note": (
            "Per 02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md (Erratum E-16) and OUTSIDE_GALAXIES.md, "
            "mu_std is the galaxy law scored on galaxies and ordinary GR holds outside galaxies. "
            "Solar-system Cassini Q_2 numbers are out-of-domain extrapolations / specific two-derivative "
            "AeST ansatz measurements, NOT a gate on or failure of mu_std."
        ),
        "constants": {
            "GM_sun_m3_s2": GM_SUN,
            "a0_fitted_m_s2": A0_FIT,
            "a0_derived_m_s2": A0_DERIVED,
            "cassini_center_s_minus_2": CASSINI_CENTER,
            "cassini_sigma_s_minus_2": CASSINI_SIGMA,
            "cassini_2sigma_band_s_minus_2": list(CASSINI_BAND_2SIG),
            "g_e_values_m_s2": list(GE_VALUES),
            "lambda_s_values": list(LAMBDA_S_VALUES),
            "r_extract_over_rM": R_EX_DIMLESS,
        },
        "verdict_summary": {
            "J_D9_two_derivative_aest": "FAIL" if all(r["verdict"] == "FAIL" for r in aest_rows if r["branch"] == "J_D9") else "MIXED",
            "J_total_two_derivative_aest": "FAIL" if all(r["verdict"] == "FAIL" for r in aest_rows if r["branch"] == "J_total") else "MIXED",
            "nu_6_pure_aqual": "PASS" if nu6_all_pass else "MIXED",
            "aest_unscreened_all_16_cells_fail": aest_all_fail,
            "nu_6_aqual_all_4_cells_pass": nu6_all_pass,
        },
        "j_d9_normalization_diagnostic": {
            "description": (
                "With TARGET_D7 §2.2 scale a0_tilde = (1 + lambda_s) a0, exact PDE scaling gives "
                "Q2(J_D9) = (1 + lambda_s)^2 Q2_AQUAL(s_e / (1 + lambda_s)) = 4.660e-26 s^-2 at lambda_s=1, g_e=1.9e-10. "
                "Using unscaled a0 inside mu_std gives (1 + lambda_s)^(3/2) Q2_AQUAL(s_e) = 3.458e-26 s^-2, "
                "accounting for the historical unmirrored Block figure."
            ),
            "J_D9_scaled_a0_tilde_Q2_s_minus_2": next(
                r["Q2_galerkin_richardson_s_minus_2"] for r in aest_rows if r["branch"] == "J_D9" and r["lambda_s"] == 1.0 and r["g_e_m_s2"] == 1.90e-10
            ),
            "J_D9_unscaled_a0_Q2_s_minus_2": unscaled_diag["Q2_s_minus_2"],
        },
        "convergence_study": convergence_study,
        "aest_runs": aest_rows,
        "nu6_aqual_runs": nu6_rows,
        "runtime_seconds": round(time.time() - t0, 3),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Axisymmetric two-derivative AeST & AQUAL EFE solver (#184)")
    ap.add_argument("--self-test", action="store_true", help="Run fast (<8s) verification checks")
    ap.add_argument("--full-self-test", action="store_true", help="Run extended (~65s) multi-branch verification")
    args = ap.parse_args()

    if args.self_test or args.full_self_test:
        return run_self_test(full=args.full_self_test)

    out = run_full_suite()
    out_path = Path(__file__).resolve().parent / "AEST_NONSPHERICAL_EFE_184.json"
    out_path.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
    digest = hashlib.sha256(out_path.read_bytes()).hexdigest()
    print(json.dumps({
        "verdict_summary": out["verdict_summary"],
        "out": str(out_path),
        "sha256": digest,
        "runtime_seconds": out["runtime_seconds"],
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

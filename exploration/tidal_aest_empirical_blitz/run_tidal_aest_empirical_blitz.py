#!/usr/bin/env python3
"""Pre-registered Tidal-AeST Empirical Blitz (2026-11-24).

Test 1: X-COP 12-cluster measured-ICM audit (Ghirardini+19 M3_per_cluster_exact_vikhlinin)
        at BOTH R500 and R200 under:
          - R1_pure_tidal_qumond (two-field QUMOND + x_H=154 screen, NO AeST dust)
          - R2_tidal_aest_measured_static (AeST dust + iterated x_H=154 screen on M3 ICM)
          - R3_tidal_aest_measured_capped (cosmic supply cap + iterated x_H=154 screen on M3 ICM)
          - Diagnostic scan x_H_low in {100, 154, 250, 400}

Test 2: Exact LCDM linear-growth spherical top-hat collapse ODE + Sheth-Tormen halo mass
        function boost across M in [1e8, 1e14] Msun and z in [0, 14] (JWST high-z test).
"""
from __future__ import annotations

import datetime as dt
import importlib.util
import json
import math
import os
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
from scipy.integrate import quad, solve_ivp
from scipy.optimize import brentq

HERE = Path(__file__).resolve().parent
RES_NOVA = HERE.parents[1]

# Load cluster_mond_test.py & gate2_xcop_measured_icm.py helpers read-only
_cwd = os.getcwd()
os.chdir(RES_NOVA / "02_galaxy_dynamics" / "clusters")
_spec_cm = importlib.util.spec_from_file_location("cm", "cluster_mond_test.py")
cm = importlib.util.module_from_spec(_spec_cm)
_spec_cm.loader.exec_module(cm)
os.chdir(_cwd)

_spec_g2 = importlib.util.spec_from_file_location(
    "g2", str(RES_NOVA / "exploration" / "d10_xcop" / "gate2_xcop_measured_icm.py")
)
g2 = importlib.util.module_from_spec(_spec_g2)
_spec_g2.loader.exec_module(g2)

MPC = cm.MPC_M
G_SI = cm.G_SI
MSUN = cm.MSUN
MU0 = 1.0 / (0.9895 * MPC)
COSMIC_RATIO = 5.36
H0_SI = 67.4e3 / MPC
OM = 0.315
OB = 0.0493
OL = 1.0 - OM
SIGMA8 = 0.811
NS = 0.965
A0_SI = 1.1607e-10
XHLOW_CANON = 154.0

law = lambda u: cm.g_mond(max(u, 0.0))
Hz = lambda z: H0_SI * math.sqrt(OM * (1.0 + z) ** 3 + OL)
nu_std = lambda y: math.sqrt(0.5 * (1.0 + math.sqrt(1.0 + 4.0 / max(y, 1e-30) ** 2)))


# =============================================================================
# TEST 1: X-COP 12-CLUSTER MEASURED-ICM AUDIT (Ghirardini+19 M3 Vikhlinin)
# =============================================================================
def vikhlinin_shape(x: float, ln_rc: float, ln_rs: float, alpha: float, beta: float, eps: float) -> float:
    rc = math.exp(ln_rc)
    rs = math.exp(ln_rs)
    gamma = 3.0
    t1 = (x / rc) ** (-alpha / 2.0)
    t2 = (1.0 + (x / rc) ** 2) ** (-1.5 * beta + alpha / 4.0)
    t3 = (1.0 + (x / rs) ** gamma) ** (-eps / (2.0 * gamma))
    return t1 * t2 * t3


def build_m3_cluster_profile(row: List[str]) -> Dict[str, Any]:
    nm, z_s, R5_s, R2_s, MH5_s, MH2_s, f5_s, f2_s, Mt5_s, Mt2_s = row
    z = float(z_s)
    R5 = float(R5_s) * MPC
    R2 = float(R2_s) * MPC
    Mg5 = float(f5_s) * float(MH5_s) * 1e14 * MSUN
    Mg2 = float(f2_s) * float(MH2_s) * 1e14 * MSUN
    Mt5 = float(Mt5_s) * 1e14 * MSUN
    Mt2 = float(Mt2_s) * 1e14 * MSUN
    rv = R2 * (200.0 / 177.8) ** (1.0 / 3.0)
    x2 = R2 / R5
    ctype = "CC" if nm in g2.CC_CLUSTERS else "NCC"
    _, ln_rc, ln_rs, alpha, beta, _ = g2.VIKH_PARAMS[ctype]

    def mass_int(xmax: float, eps: float) -> float:
        val, _ = quad(
            lambda x: x * x * vikhlinin_shape(x, ln_rc, ln_rs, alpha, beta, eps),
            1e-5,
            xmax,
            limit=200,
        )
        return val

    target_ratio = Mg2 / Mg5
    eps_fit = brentq(lambda e: mass_int(x2, e) / mass_int(1.0, e) - target_ratio, -2.0, 15.0)
    I5 = mass_int(1.0, eps_fit)
    norm_A = 1.09 * Mg5 / (4.0 * math.pi * R5 ** 3 * I5)

    def rho_b(r: float) -> float:
        x = max(r / R5, 1e-5)
        return norm_A * vikhlinin_shape(x, ln_rc, ln_rs, alpha, beta, eps_fit)

    rg = np.linspace(0.0, rv, 4001)
    rho_arr = np.array([rho_b(float(r)) for r in rg])
    rho_arr[0] = rho_arr[1]
    integrand = 4.0 * math.pi * rg ** 2 * rho_arr
    Mb_g = np.concatenate([[0.0], np.cumsum(0.5 * (integrand[1:] + integrand[:-1]) * np.diff(rg))])

    return {
        "name": nm,
        "type": ctype,
        "direct_R200": nm != "A3266",
        "z": z,
        "R500": R5,
        "R200": R2,
        "rv": rv,
        "Mt500": Mt5,
        "Mt200": Mt2,
        "Mg500": Mg5,
        "Mg200": Mg2,
        "eps_fit": eps_fit,
        "rg": rg,
        "rho_arr": rho_arr,
        "Mb_g": Mb_g,
        "rho_fn": rho_b,
        "Mb_fn": lambda r: float(np.interp(r, rg, Mb_g)),
    }


def eval_pure_tidal_qumond(cl: Dict[str, Any], xh_low: float) -> Dict[str, float]:
    """Pure two-field QUMOND + tidal screen S(x_H) on Newtonian potential (NO AeST dust)."""
    rr = np.linspace(1e-3 * cl["R500"], cl["rv"], 1200)
    Mb_r = np.interp(rr, cl["rg"], cl["Mb_g"])
    gN = G_SI * Mb_r / (rr ** 2)
    gN_p = np.gradient(gN, rr)
    xh = np.sqrt(gN_p ** 2 + 2.0 * (gN / rr) ** 2) / (Hz(cl["z"]) ** 2)
    S = 1.0 / (1.0 + (xh_low / np.maximum(xh, 1e-30)) ** 2)
    nu_arr = np.array([nu_std(float(g / A0_SI)) for g in gN])
    g_tot = gN * (1.0 + S * (nu_arr - 1.0))
    Md5 = float(np.interp(cl["R500"], rr, g_tot)) * cl["R500"] ** 2 / G_SI
    Md2 = float(np.interp(cl["R200"], rr, g_tot)) * cl["R200"] ** 2 / G_SI
    return {
        "R500": cl["Mt500"] / Md5,
        "R200": cl["Mt200"] / Md2,
        "xH_at_R500": float(np.interp(cl["R500"], rr, xh)),
        "xH_at_R200": float(np.interp(cl["R200"], rr, xh)),
        "S_at_R500": float(np.interp(cl["R500"], rr, S)),
        "S_at_R200": float(np.interp(cl["R200"], rr, S)),
    }


def eval_tidal_aest_with_dust(cl: Dict[str, Any], xh_low: float) -> Dict[str, float]:
    """Iterated tidal-AeST x_H screen WITH AeST quadratic dust on measured M3 ICM profile."""
    R5, R2, rv = cl["R500"], cl["R200"], cl["rv"]
    z = cl["z"]
    rho_fn = cl["rho_fn"]
    Mb_fn = cl["Mb_fn"]
    STAB = [np.array([0.0, 1e30]), np.array([1.0, 1.0])]

    def solve_one(mu: float) -> Tuple[float, float, float, np.ndarray, np.ndarray]:
        rmin = 1e-4 * R5
        Sx = lambda r: float(np.interp(r, STAB[0], STAB[1]))
        glaw = lambda u, r: u + Sx(r) * (law(u) - u)
        rhs = lambda r, y: [G_SI * 4.0 * math.pi * r * r * rho_fn(r) - mu * mu * r * r * y[1], glaw(y[0] / (r * r), r)]

        def shoot(P0: float, full: bool = False):
            s = solve_ivp(rhs, (rmin, rv), [G_SI * Mb_fn(rmin), P0], method="DOP853", rtol=1e-7, atol=[1e21, 1.0], dense_output=full)
            return s if full else float(s.y[1, -1])

        g0 = -law(G_SI * Mb_fn(R5) / (R5 * R5)) * rv * 3.0
        grid = np.linspace(-6.0 * abs(g0), 2.0 * abs(g0), 33)
        F = [shoot(float(p)) for p in grid]
        idx = next(i for i in range(len(grid) - 1) if F[i] * F[i + 1] <= 0)
        p_root = brentq(shoot, float(grid[idx]), float(grid[idx + 1]), xtol=1e-5 * abs(g0))
        s = shoot(p_root, True)
        Md = lambda r: glaw(float(s.sol(r)[0]) / (r * r), r) * (r * r) / G_SI
        rr = np.linspace(1e-3 * R5, rv, 600)
        gt = np.array([glaw(float(s.sol(float(x))[0]) / (float(x) ** 2), float(x)) for x in rr])
        dust_ratio = ((float(s.sol(rv)[0]) - G_SI * Mb_fn(rv)) / G_SI) / (COSMIC_RATIO * Mb_fn(rv))
        return cl["Mt500"] / Md(R5), cl["Mt200"] / Md(R2), dust_ratio, rr, gt

    def iterate(mu: float):
        STAB[0], STAB[1] = np.array([0.0, 1e30]), np.array([1.0, 1.0])
        last = None
        Snew = np.ones(600)
        rr = np.linspace(1e-3 * R5, rv, 600)
        xh = np.ones(600)
        for _ in range(5):
            a5, a2, dr, rr, gt = solve_one(mu)
            gp = np.gradient(gt, rr)
            xh = np.sqrt(gp ** 2 + 2.0 * (gt / rr) ** 2) / (Hz(z) ** 2)
            Snew = 1.0 / (1.0 + (xh_low / np.maximum(xh, 1e-30)) ** 2)
            STAB[0], STAB[1] = rr, Snew
            last = a5
        a5, a2, dr, rr, gt = solve_one(mu)
        return a5, a2, dr, abs(a5 - last), float(np.interp(R2, rr, Snew)), float(np.interp(R2, rr, xh))

    S5, S2, dust, conv, S_R2, xH_R2 = iterate(MU0)
    if dust > 1.0:
        sc = brentq(lambda s: iterate(MU0 * s)[2] - 1.0, 0.05, 1.0, xtol=2e-3)
        C5, C2, _, _, S_R2_cap, _ = iterate(MU0 * sc)
    else:
        sc, C5, C2, S_R2_cap = 1.0, S5, S2, S_R2

    return {
        "R500_static": S5,
        "R200_static": S2,
        "R500_capped": C5,
        "R200_capped": C2,
        "dust_ratio": dust,
        "mu_scale_cap": sc,
        "conv_diff": conv,
        "S_at_R200": S_R2,
        "S_at_R200_capped": S_R2_cap,
        "xH_full_at_R200": xH_R2,
    }


def summarize_xcop(rows: List[Dict[str, Any]], key5: str, key2: str) -> Dict[str, Any]:
    def stats(subset: List[Dict[str, Any]], k: str, need: int):
        vals = [r[k] for r in subset]
        med = float(np.median(vals))
        nin = int(sum(0.7 <= v <= 1.4 for v in vals))
        ok = (0.80 <= med <= 1.25) and (nin >= need)
        return {"median": round(med, 4), "n_in_0.7_1.4": nin, "total": len(subset), "pass": ok}

    s5_all = stats(rows, key5, 9)
    s2_all = stats(rows, key2, 9)
    d11 = [r for r in rows if r["direct_R200"]]
    s5_d11 = stats(d11, key5, 8)
    s2_d11 = stats(d11, key2, 8)
    return {
        "all12_R500": s5_all,
        "all12_R200": s2_all,
        "direct11_R500": s5_d11,
        "direct11_R200": s2_d11,
        "verdict_all12": "CLOSES" if (s5_all["pass"] and s2_all["pass"]) else "FAILS",
        "verdict_direct11": "CLOSES" if (s5_d11["pass"] and s2_d11["pass"]) else "FAILS",
    }


# =============================================================================
# TEST 2: EXACT LCDM SPHERICAL COLLAPSE ODE + JWST SHETH-TORMEN HMF BOOST
# =============================================================================
def E_lcdm(a: float) -> float:
    return math.sqrt(OM / (a ** 3) + OL)


def linear_growth_D(a: float) -> float:
    """Exact LCDM linear growth factor D(a) normalized so D(a) -> a as a -> 0."""
    val, _ = quad(lambda ap: 1.0 / ((ap * E_lcdm(ap)) ** 3), 0.0, a, limit=200)
    return 2.5 * OM * E_lcdm(a) * val


def collapse_exact(delta_i: float, a_i: float, xh_low: float | None, M_phys: float) -> float | None:
    """Exact LCDM spherical top-hat collapse with tidal-AeST virial-screened phantom boost."""
    H_ai = H0_SI * E_lcdm(a_i)
    rho_m_i = 3.0 * H0_SI ** 2 * OM / (8.0 * math.pi * G_SI * a_i ** 3)
    rho_i = rho_m_i * (1.0 + delta_i)
    R_i = (3.0 * M_phys / (4.0 * math.pi * rho_i)) ** (1.0 / 3.0)
    # Growing mode velocity perturbation: v_i = H(a_i) * R_i * (1 - f(a_i)*delta_i/3); at a_i=1e-4, f=1
    v_i = H_ai * R_i * (1.0 - delta_i / 3.0)
    t_i = 2.0 / (3.0 * H_ai)
    lam_third = H0_SI ** 2 * OL  # Lambda / 3
    state = {"Rmax": 0.0}

    def rhs(t: float, y: np.ndarray):
        R, v, a = y
        if R <= 0 or a <= 0:
            return [0.0, 0.0, 0.0]
        Ha = H0_SI * E_lcdm(a)
        gN = G_SI * M_phys / (R * R)
        rho = 3.0 * M_phys / (4.0 * math.pi * R ** 3)
        xh = math.sqrt(3.0) * (4.0 * math.pi / 3.0) * G_SI * rho / (Ha * Ha)
        if xh_low is None:
            b = 0.0
        else:
            b = (nu_std(gN / A0_SI) - 1.0) / (1.0 + (xh_low / max(xh, 1e-30)) ** 2)
        if R > state["Rmax"]:
            state["Rmax"] = R
        return [v, -gN * (1.0 + b) + lam_third * R, a * Ha]

    def ev_collapse(t: float, y: np.ndarray) -> float:
        return y[0] - 0.02 * max(state["Rmax"], y[0]) if state["Rmax"] > 0 else 1.0

    ev_collapse.terminal = True
    ev_collapse.direction = -1

    s = solve_ivp(
        rhs,
        (t_i, t_i + 80.0 / H0_SI),
        [R_i, v_i, a_i],
        events=ev_collapse,
        rtol=1e-9,
        atol=1e-8,
        max_step=0.5e15,
    )
    if len(s.t_events[0]) == 0:
        return None
    return float(s.y_events[0][0][2])


def solve_delta_c_exact(z_target: float, xh_low: float | None, M_msun: float) -> float:
    a_target = 1.0 / (1.0 + z_target)
    a_i = min(1e-4, a_target * 1e-3)
    # Initial bracket for pure growing-mode overdensity delta_i at a_i
    lo = 0.5 * (a_i / a_target)
    hi = 5.0 * (a_i / a_target)
    while collapse_exact(hi, a_i, xh_low, M_msun * MSUN) is None or collapse_exact(hi, a_i, xh_low, M_msun * MSUN) > a_target:
        hi *= 2.0
    for _ in range(44):
        mid = math.sqrt(lo * hi)
        ac = collapse_exact(mid, a_i, xh_low, M_msun * MSUN)
        if ac is None or ac > a_target:
            lo = mid
        else:
            hi = mid
    # Exact LCDM linear extrapolation from a_i (growing mode pure) to a_target:
    # Note: initial v_i = H*R*(1 - delta_i/3) is pure growing mode => delta_lin(a_target) = delta_i * D(a_target)/D(a_i)
    return hi * (linear_growth_D(a_target) / linear_growth_D(a_i))


# Eisenstein-Hu (1998) no-wiggle transfer function & Sheth-Tormen HMF
def eh98_transfer(k_hMpc: np.ndarray) -> np.ndarray:
    h = 0.674
    omh2 = OM * h * h
    obh2 = OB * h * h
    fb = OB / OM
    theta27 = 2.7255 / 2.7
    s = 44.5 * math.log(9.83 / omh2) / math.sqrt(1.0 + 10.0 * obh2 ** 0.75)
    alpha_gam = 1.0 - 0.328 * math.log(431.0 * omh2) * fb + 0.38 * math.log(22.3 * omh2) * fb ** 2
    k_Mpc = k_hMpc * h
    gam_eff = OM * h * (alpha_gam + (1.0 - alpha_gam) / (1.0 + (0.43 * k_Mpc * s) ** 4))
    q = k_hMpc * (theta27 ** 2) / gam_eff
    L0 = np.log(2.0 * math.e + 1.8 * q)
    C0 = 14.2 + 731.0 / (1.0 + 62.5 * q)
    return L0 / (L0 + C0 * q * q)


def build_sigma_M_interpolator():
    k = np.logspace(-5, 4, 4000)
    T = eh98_transfer(k)
    Pk_raw = (k ** NS) * (T ** 2)

    def raw_var(R_hMpc: float) -> float:
        x = k * R_hMpc
        W = np.where(x < 1e-4, 1.0 - x * x / 10.0, 3.0 * (np.sin(x) - x * np.cos(x)) / (x ** 3))
        integrand = (k ** 2) * Pk_raw * (W ** 2) / (2.0 * math.pi ** 2)
        return float(np.trapezoid(integrand, k))

    norm = (SIGMA8 ** 2) / raw_var(8.0)
    h = 0.674
    # Mean comoving matter density in Msun / (Mpc/h)^3
    rho_crit_h = 2.77536627e11 * h  # Msun / (Mpc/h)^3 * h^2 -> wait: rho_c = 2.775e11 h^2 Msun/Mpc^3
    # In (Mpc/h)^3 units: M [Msun] = (4/3)*pi*(R_hMpc / h)^3 * (OM * 2.77536627e11 * h^2) = (4/3)*pi*R_hMpc^3 * OM * 2.77536627e11 / h
    rho_m_in_hMpc = OM * 2.77536627e11 / h  # Msun per (Mpc/h)^3

    def sigma0(M_msun: float) -> float:
        R_hMpc = (3.0 * M_msun / (4.0 * math.pi * rho_m_in_hMpc)) ** (1.0 / 3.0)
        return math.sqrt(norm * raw_var(R_hMpc))

    return sigma0


def st_multiplicity(dc: float, sig: float) -> float:
    """Sheth-Tormen (1999) f(sigma) multiplicity function."""
    A_st, a_st, p_st = 0.3222, 0.707, 0.3
    nu = dc / sig
    nu_p = math.sqrt(a_st) * nu
    return A_st * math.sqrt(2.0 / math.pi) * (1.0 + nu_p ** (-2.0 * p_st)) * nu_p * math.exp(-0.5 * nu_p * nu_p)


def main() -> int:
    print("=== TEST 1: X-COP 12-Cluster Measured-ICM Audit (Ghirardini+19 M3 Vikhlinin) ===", flush=True)
    rows_in = [
        l.strip().split("\t")
        for l in (RES_NOVA / "exploration" / "d10_xcop" / "xcop_data.tsv").read_text().splitlines()
        if l.strip() and not l.startswith("#")
    ]
    clusters = [build_m3_cluster_profile(r) for r in rows_in]

    r1_rows: List[Dict[str, Any]] = []
    r23_rows: List[Dict[str, Any]] = []
    for cl in clusters:
        q = eval_pure_tidal_qumond(cl, XHLOW_CANON)
        d = eval_tidal_aest_with_dust(cl, XHLOW_CANON)
        r1_rows.append({"name": cl["name"], "type": cl["type"], "direct_R200": cl["direct_R200"], "eps_fit": round(cl["eps_fit"], 3), **q})
        r23_rows.append({"name": cl["name"], "type": cl["type"], "direct_R200": cl["direct_R200"], "eps_fit": round(cl["eps_fit"], 3), **d})
        print(
            f"  {cl['name']:<8} ({cl['type']:<3}) PureQUMOND={q['R500']:.3f}/{q['R200']:.3f} "
            f"(xH200={q['xH_at_R200']:.0f}, S200={q['S_at_R200']:.2f}) | "
            f"TidalAeST+Dust capped={d['R500_capped']:.3f}/{d['R200_capped']:.3f} (S200={d['S_at_R200_capped']:.2f})",
            flush=True,
        )

    sum_r1 = summarize_xcop(r1_rows, "R500", "R200")
    sum_r2 = summarize_xcop(r23_rows, "R500_static", "R200_static")
    sum_r3 = summarize_xcop(r23_rows, "R500_capped", "R200_capped")

    # Diagnostic xH_low scan (clearly marked diagnostic, not primary gate)
    diag_scan = {}
    for xhl in (100.0, 154.0, 250.0, 400.0):
        scan_rows = []
        for cl in clusters:
            d = eval_tidal_aest_with_dust(cl, xhl)
            scan_rows.append({"name": cl["name"], "direct_R200": cl["direct_R200"], **d})
        diag_scan[f"xH_low={int(xhl)}"] = {
            "static": summarize_xcop(scan_rows, "R500_static", "R200_static"),
            "capped": summarize_xcop(scan_rows, "R500_capped", "R200_capped"),
            "median_S_at_R200": round(float(np.median([r["S_at_R200_capped"] for r in scan_rows])), 4),
        }
        print(
            f"  [DIAG xH_low={int(xhl)}] capped med R500={diag_scan[f'xH_low={int(xhl)}']['capped']['all12_R500']['median']} "
            f"({diag_scan[f'xH_low={int(xhl)}']['capped']['all12_R500']['n_in_0.7_1.4']}/12) | "
            f"R200={diag_scan[f'xH_low={int(xhl)}']['capped']['all12_R200']['median']} "
            f"({diag_scan[f'xH_low={int(xhl)}']['capped']['all12_R200']['n_in_0.7_1.4']}/12) "
            f"verdict={diag_scan[f'xH_low={int(xhl)}']['capped']['verdict_all12']}",
            flush=True,
        )

    print("\n=== TEST 2: Exact LCDM Spherical Collapse ODE & JWST High-z Sheth-Tormen HMF ===", flush=True)
    sigma0_fn = build_sigma_M_interpolator()
    D0 = linear_growth_D(1.0)
    masses = [1e8, 1e9, 1e10, 1e11, 1e12, 1e14]
    redshifts = [0.0, 2.0, 6.0, 8.0, 10.0, 12.0, 14.0]
    jwst_grid: List[Dict[str, Any]] = []
    for z in redshifts:
        Dz_ratio = linear_growth_D(1.0 / (1.0 + z)) / D0
        dc_lcdm = solve_delta_c_exact(z, None, 1e11)
        for M in masses:
            dc_scr = solve_delta_c_exact(z, XHLOW_CANON, M)
            rel_dc = dc_scr / dc_lcdm - 1.0
            sig_Mz = sigma0_fn(M) * Dz_ratio
            f_lcdm = st_multiplicity(dc_lcdm, sig_Mz)
            f_scr = st_multiplicity(dc_scr, sig_Mz)
            boost_st = f_scr / f_lcdm if f_lcdm > 1e-300 else float("inf")
            row = {
                "z": z,
                "M_msun": M,
                "sigma_Mz": round(sig_Mz, 5),
                "delta_c_LCDM": round(dc_lcdm, 5),
                "delta_c_tidal_AeST": round(dc_scr, 5),
                "rel_delta_c_pct": round(100.0 * rel_dc, 3),
                "ST_HMF_boost": round(boost_st, 4) if math.isfinite(boost_st) else None,
            }
            jwst_grid.append(row)
        r10 = next(r for r in jwst_grid if r["z"] == z and r["M_msun"] == 1e10)
        r11 = next(r for r in jwst_grid if r["z"] == z and r["M_msun"] == 1e11)
        r08 = next(r for r in jwst_grid if r["z"] == z and r["M_msun"] == 1e8)
        print(
            f"  z={z:4.1f} | dc_LCDM={dc_lcdm:.4f} | "
            f"1e8: d_dc={r08['rel_delta_c_pct']:+.2f}% B_ST={r08['ST_HMF_boost']} | "
            f"1e10: d_dc={r10['rel_delta_c_pct']:+.2f}% B_ST={r10['ST_HMF_boost']} | "
            f"1e11: d_dc={r11['rel_delta_c_pct']:+.2f}% B_ST={r11['ST_HMF_boost']}",
            flush=True,
        )

    out = {
        "generated_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "test1_xcop_measured_icm": {
            "R1_pure_tidal_qumond": {"summary": sum_r1, "rows": r1_rows},
            "R2_tidal_aest_measured_static": {"summary": sum_r2},
            "R3_tidal_aest_measured_capped": {"summary": sum_r3, "rows": r23_rows},
            "diagnostic_xH_low_scan": diag_scan,
        },
        "test2_exact_lcdm_collapse_jwst": {
            "D_z0": D0,
            "calibration_check": {
                "dc_LCDM_z0": next(r["delta_c_LCDM"] for r in jwst_grid if r["z"] == 0.0 and r["M_msun"] == 1e11),
                "dc_LCDM_z10": next(r["delta_c_LCDM"] for r in jwst_grid if r["z"] == 10.0 and r["M_msun"] == 1e11),
            },
            "grid": jwst_grid,
        },
    }
    (HERE / "TIDAL_AEST_EMPIRICAL_BLITZ.json").write_text(json.dumps(out, indent=2), encoding="utf-8")

    # Write concise human-readable Markdown receipt
    md = [
        "# Tidal-AeST Pre-Registered Empirical Blitz Results (`2026-11-24`)",
        "",
        f"- **Generated (UTC):** `{out['generated_utc']}`",
        "- **Pre-registration:** [PREREG.md](PREREG.md)",
        "- **Machine Receipt:** [TIDAL_AEST_EMPIRICAL_BLITZ.json](TIDAL_AEST_EMPIRICAL_BLITZ.json)",
        "",
        "## Test 1 — X-COP 12-Cluster Measured-ICM (`M3_per_cluster_exact_vikhlinin`) at $R_{500}$ & $R_{200}$",
        "| Model ($x_{H,\\mathrm{low}}=154$) | All-12 $R_{500}$ (in `[0.7,1.4]`) | All-12 $R_{200}$ (in `[0.7,1.4]`) | Direct-11 $R_{200}$ | Verdict |",
        "| :--- | ---: | ---: | ---: | :--- |",
        f"| `R1_pure_tidal_qumond` (no dust) | `{sum_r1['all12_R500']['median']}` (`{sum_r1['all12_R500']['n_in_0.7_1.4']}/12`) | `{sum_r1['all12_R200']['median']}` (`{sum_r1['all12_R200']['n_in_0.7_1.4']}/12`) | `{sum_r1['direct11_R200']['median']}` (`{sum_r1['direct11_R200']['n_in_0.7_1.4']}/11`) | **`{sum_r1['verdict_all12']}`** |",
        f"| `R2_tidal_aest_measured_static` | `{sum_r2['all12_R500']['median']}` (`{sum_r2['all12_R500']['n_in_0.7_1.4']}/12`) | `{sum_r2['all12_R200']['median']}` (`{sum_r2['all12_R200']['n_in_0.7_1.4']}/12`) | `{sum_r2['direct11_R200']['median']}` (`{sum_r2['direct11_R200']['n_in_0.7_1.4']}/11`) | **`{sum_r2['verdict_all12']}`** |",
        f"| `R3_tidal_aest_measured_capped` | `{sum_r3['all12_R500']['median']}` (`{sum_r3['all12_R500']['n_in_0.7_1.4']}/12`) | `{sum_r3['all12_R200']['median']}` (`{sum_r3['all12_R200']['n_in_0.7_1.4']}/12`) | `{sum_r3['direct11_R200']['median']}` (`{sum_r3['direct11_R200']['n_in_0.7_1.4']}/11`) | **`{sum_r3['verdict_all12']}`** |",
        "",
        "### Diagnostic $x_{H,\\mathrm{low}}$ Scan (Capped Measured-ICM, within SPARC-safe `[10, 492]`)",
        "| $x_{H,\\mathrm{low}}$ | All-12 $R_{500}$ | All-12 $R_{200}$ | Median $S(R_{200})$ | Verdict |",
        "| ---: | ---: | ---: | ---: | :--- |",
    ]
    for k, v in diag_scan.items():
        c = v["capped"]
        md.append(
            f"| `{k}` | `{c['all12_R500']['median']}` (`{c['all12_R500']['n_in_0.7_1.4']}/12`) | "
            f"`{c['all12_R200']['median']}` (`{c['all12_R200']['n_in_0.7_1.4']}/12`) | "
            f"`{v['median_S_at_R200']}` | **`{c['verdict_all12']}`** |"
        )

    md += [
        "",
        "## Test 2 — Exact $\\Lambda$CDM Spherical Collapse & JWST High-$z$ Halo Mass Function",
        f"- **Exact $\\Lambda$CDM calibration:** $\\delta_c^{{\\Lambda\\mathrm{{CDM}}}}(z=0) = {out['test2_exact_lcdm_collapse_jwst']['calibration_check']['dc_LCDM_z0']:.4f}$, $\\delta_c^{{\\Lambda\\mathrm{{CDM}}}}(z=10) = {out['test2_exact_lcdm_collapse_jwst']['calibration_check']['dc_LCDM_z10']:.4f}$ (replacing `closeout.py`'s `1.28` matter-era extrapolation).",
        "",
        "| $z$ | $M_h\\ [M_\\odot]$ | $\\sigma(M,z)$ | $\\delta_c^{\\Lambda\\mathrm{CDM}}$ | $\\delta_c^{\\mathrm{tidal\\text{-}AeST}}$ | $\\Delta\\delta_c$ | Sheth–Tormen Boost $\\mathcal{B}_{\\mathrm{ST}}$ |",
        "| ---: | ---: | ---: | ---: | ---: | ---: | ---: |",
    ]
    for r in jwst_grid:
        if r["M_msun"] in (1e8, 1e10, 1e11, 1e14):
            md.append(
                f"| `{r['z']:.0f}` | `{r['M_msun']:.0e}` | `{r['sigma_Mz']:.4f}` | `{r['delta_c_LCDM']:.4f}` | "
                f"`{r['delta_c_tidal_AeST']:.4f}` | `{r['rel_delta_c_pct']:+.2f}%` | **`{r['ST_HMF_boost']}`** |"
            )

    (HERE / "TIDAL_AEST_EMPIRICAL_BLITZ.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print("DONE -> TIDAL_AEST_EMPIRICAL_BLITZ.json & .md", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

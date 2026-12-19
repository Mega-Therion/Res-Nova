#!/usr/bin/env python3
"""K(Q) Cosh perturbation-sector check at the joint (w0, r) window.

TARGET_D5 section 2.3 gives the exact Cosh background and the adiabatic
sound speed along it:

    Z(a)   = arcsinh(A/a^3),          A = 2 w0 / r
    B(a)   = 1 + r Z - r tanh(Z/2)          (rho_phi ∝ a^-3 B(a)/B(1))
    w(a)   = -(1/3) d ln B / d ln a          (exact, from B)
    c_ad^2 = r tanh Z / (1 + r Z)            (TARGET_D5 eq. box, section 2.3)

c_ad^2 DOES depend on w0 through A: raising w0 (i.e. mu^-1) enlarges A,
enlarges Z at fixed a, and enlarges the (1 + rZ) denominator -- so the
mu^-1 ~ 1 Mpc floor can be *better* on c_ad than SZ's own point at the
same r. This script evaluates w(a), c_ad^2(a), the rho a^3 drift
(10^-4 -> 1), the crossover a*, and the soft k_J ~ 1/(sqrt(r) * 110 Mpc)
estimate on the SAME (w0, r) grid as kq_aest_background_fit.py, then
intersects with that run's Delta-chi2 surface: the question is whether
the background-preferred region also survives the perturbation bounds
(w(1e-4) <~ 0.02 Kopp/Ilic; c_ad small enough that Pi ~ c_ad^2 delta
stays CDM-like; drift reported as effect not bound per D5 2.5.2).

Honesty boundary: c_ad is a background thermodynamic derivative, NOT a
propagation speed (D5 section 1.3 warning stands). The true c_s^2 is
the SZ formula [(2-K_B) + F_Y]/K_QQ with branch questions unresolved
(D5 3.5 correction). k_J here uses c_s ~ sqrt(r) as an order-of-magnitude
orientation only. The mu^2 Phi^2 mass-term interface at k ~ 0.1-1 Mpc^-1
(D5 3.4) is NOT computed -- it stays [O].
"""
import json
import math
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
FIT_JSON = HERE / "KQ_AEST_BACKGROUND_FIT.json"
OUT_JSON = HERE / "KQ_AEST_PERTURBATION_CHECK.json"

A_EVAL = 1e-4          # recombination-era scale factor (Kopp/Ilic epoch)
W_BOUND = 0.02         # w(a=1e-4) bound, Kopp et al. 2018 / Ilic et al. 2021


def Z_of(a, w0, r):
    A = 2.0 * w0 / r
    return np.arcsinh(A / a**3)


def B_of(a, w0, r):
    Z = Z_of(a, w0, r)
    return 1.0 + r * Z - r * np.tanh(0.5 * Z)


def w_of(a, w0, r):
    """Exact w = -(1/3) dlnB/dlna for rho ∝ a^-3 B(a)."""
    s = (2.0 * w0 / r) / a**3
    Z = np.arcsinh(s)
    # dZ/dlna = -3 s / sqrt(1+s^2); dB/dZ = r (1 - (1/2) sech^2(Z/2))
    dB_dZ = r * (1.0 - 0.5 / np.cosh(0.5 * Z) ** 2)
    dZ_dlna = -3.0 * s / np.sqrt(1.0 + s * s)
    B = 1.0 + r * Z - r * np.tanh(0.5 * Z)
    return -(1.0 / 3.0) * (dB_dZ * dZ_dlna) / B


def c_ad2(a, w0, r):
    Z = Z_of(a, w0, r)
    return r * np.tanh(Z) / (1.0 + r * Z)


def drift_pct(w0, r):
    """rho a^3 drift, TARGET_D5 convention: (B(1e-4)/B(1) - 1)*100.
    Positive = the phi-dust density parameter was higher at
    recombination than today (an Omega_ch^2(CMB) vs late offset).
    Reproduces D5's +5.34% for the SZ point and +1.7% for r=1e-3."""
    return 100.0 * (B_of(A_EVAL, w0, r) / B_of(1.0, w0, r) - 1.0)


def a_star(w0, r):
    return (2.0 * w0 / r) ** (1.0 / 3.0)


def main():
    fit = json.loads(FIT_JSON.read_text())
    grid = fit["part_a"]["grid"]
    rows = []
    for g in grid:
        w0, r = g["w0"], g["r"]
        if w0 <= 0:
            continue
        w_e = float(w_of(A_EVAL, w0, r))
        ca_e = float(c_ad2(A_EVAL, w0, r))
        ca_2 = float(c_ad2(1e-2, w0, r))
        w_2 = float(w_of(1e-2, w0, r))
        rows.append({
            "w0": w0, "r": r,
            "mu_inv_Mpc": g["mu_inv_Mpc"],
            "chi2": g["chi2"], "dchi2": g["dchi2"],
            "a_star": float(a_star(w0, r)),
            "w_1e-4": w_e, "w_1e-2": w_2,
            "c_ad2_1e-4": ca_e, "c_ad2_1e-2": ca_2,
            "drift_pct_1e-4_to_1": float(drift_pct(w0, r)),
            "w_bound_pass": bool(w_e <= W_BOUND),
            "kJ_Mpc-1_est": float(1.0 / (math.sqrt(r) * 110.0)),
        })

    # SZ's own published point for reference
    sz = {"name": "SZ_fig1", "w0": 1.42e-12, "r": 1e-2,
          "mu_inv_Mpc": 0.006705120018887407,
          "w_1e-4": float(w_of(A_EVAL, 1.42e-12, 1e-2)),
          "c_ad2_1e-4": float(c_ad2(A_EVAL, 1.42e-12, 1e-2)),
          "drift_pct_1e-4_to_1": float(drift_pct(1.42e-12, 1e-2))}

    # profiled points from the background fit: perturbation quantities
    # computed directly at each (w0, r) -- no grid matching needed
    prof = []
    for p in fit.get("part_a_profile", {}).get("points", []):
        rec = dict(p)
        w0, r = p["w0"], p["r"]
        rec.update({
            "w_1e-4": float(w_of(A_EVAL, w0, r)),
            "c_ad2_1e-4": float(c_ad2(A_EVAL, w0, r)),
            "c_ad2_1e-2": float(c_ad2(1e-2, w0, r)),
            "drift_pct": float(drift_pct(w0, r)),
            "a_star": float(a_star(w0, r)),
            "w_bound_pass": bool(w_of(A_EVAL, w0, r) <= W_BOUND),
            "kJ_Mpc-1_est": float(1.0 / (math.sqrt(r) * 110.0)),
        })
        prof.append(rec)

    # joint window summary over profiled points that pass the w bound
    prof_pass = [p for p in prof if p.get("w_bound_pass")]
    floor_pass = [p for p in prof_pass
                  if p.get("mu_inv_Mpc") and p["mu_inv_Mpc"] >= 0.5]
    out = {
        "inputs": {"w_bound": W_BOUND, "a_eval": A_EVAL,
                   "note": "c_ad is thermodynamic, not propagation; kJ is sqrt(r) orientation only"},
        "SZ_fig1_reference": sz,
        "grid": rows,
        "profiled_points": prof,
        "summary": {
            "n_grid": len(rows),
            "n_profiled": len(prof),
            "n_profiled_w_pass": len(prof_pass),
            "n_profiled_floor_mu_inv_ge_0p5Mpc_and_w_pass": len(floor_pass),
            "best_floor_profiled": min(floor_pass, key=lambda x: x["chi2"])
                if floor_pass else None,
        },
    }
    OUT_JSON.write_text(json.dumps(out, indent=1, default=float))

    # console digest
    print(f"{'w0':>9} {'r':>7} {'mu^-1':>7} {'dchi2':>7} {'w(1e-4)':>9} "
          f"{'c_ad2(1e-4)':>11} {'drift%':>7} {'pass':>5}")
    for x in rows:
        if x["dchi2"] < 2.0 or (x["mu_inv_Mpc"] or 0) >= 0.5:
            print(f"{x['w0']:9.2e} {x['r']:7.1e} {x['mu_inv_Mpc'] or 0:7.3f} "
                  f"{x['dchi2']:+7.2f} {x['w_1e-4']:9.2e} {x['c_ad2_1e-4']:11.2e} "
                  f"{x['drift_pct_1e-4_to_1']:7.2f} {str(x['w_bound_pass']):>5}")
    print(f"\nSZ point: w(1e-4)={sz['w_1e-4']:.3e} "
          f"c_ad2={sz['c_ad2_1e-4']:.3e} drift={sz['drift_pct_1e-4_to_1']:.2f}%")
    print(f"profiled: {len(prof)} pts, {len(prof_pass)} pass w-bound, "
          f"{len(floor_pass)} floor+pass")
    print(f"{'name':>18} {'mu^-1':>7} {'dchi2':>7} {'w(1e-4)':>9} "
          f"{'c_ad2':>9} {'drift%':>6} {'pass':>5}")
    for p in prof:
        print(f"{p['name']:>18} {p.get('mu_inv_Mpc') or 0:7.3f} "
              f"{p['dchi2_vs_lcdm']:+7.2f} {p.get('w_1e-4', float('nan')):9.2e} "
              f"{p.get('c_ad2_1e-4', float('nan')):9.2e} "
              f"{p.get('drift_pct', float('nan')):6.2f} "
              f"{str(p.get('w_bound_pass')):>5}")
    if floor_pass:
        b = out["summary"]["best_floor_profiled"]
        print(f"best floor profiled: {b['name']} dchi2={b['dchi2_vs_lcdm']:+.2f} "
              f"c_ad2={b['c_ad2_1e-4']:.2e} drift={b['drift_pct']:.2f}%")
    print("wrote", OUT_JSON)


if __name__ == "__main__":
    main()

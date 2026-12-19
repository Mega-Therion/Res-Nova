#!/usr/bin/env python3
"""Explicit K(Q) candidate inside the triple-checked window.

K(Q) = -2 Lambda + 2 K2 Z0^2 [cosh((Q-Q0)/Z0) - 1]      (SZ Cosh, D5 s2)

Window from KQ_AEST_BACKGROUND_FIT + KQ_AEST_PERTURBATION_CHECK:
  w0 ~ 1e-8..1e-7, r ~ 1e-3..3e-3, mu^-1 ~ 0.5..1.8 Mpc.

Parameter map (D5 s1.3, s2.2):
  mu   = sqrt(2 K2/(2-K_B)) Q0          ->  K2 = mu^2 (2-K_B)/(2 Q0^2)
  w0   = 3 H0^2 Om / (2 mu^2 (2-K_B))   -> fixes w0 given mu
  r    = Z0/Q0                          ->  Z0 = r Q0
  K_QQ(Q0) = 2 K2                        (curvature at minimum = mu sector)
  Lambda: fixed by Omega_Lambda = ln2 through the background matching
          already done (E(z) held ol = ln2 fixed); not re-derived here.

Computes, at each window vertex:
  - (K2, Q0, Z0) in corpus units (Q in Mpc^-1)
  - K_Q, K_QQ, K_QQQ today (Z(1) ~ 2w0/r ~ 1e-5, deep quadratic)
  - same at a = 1e-4 (Z ~ 17, deep cosh/ghost-condensate regime)
  - anharmonicity ratio (Q-Q0)^2/(12 Z0^2): the quartic/quadratic
    correction to the j_signs minimal completion -- shows the Q-sector
    is violently anharmonic at any deltaQ >> Z0 ~ 2e-4 Mpc^-1
  - effective k2 for the j_signs minimal completion language:
    k2_eff = K_QQ(Q0) = 2 K2 (the quadratic coefficient the toy used)

Honesty: units follow the corpus convention (G=c=1, lengths in Mpc,
8pi G~ absorbed into the matter coupling as in D5). Lambda's numeric
value in Mpc^-2 is NOT computed -- it is fixed by the ln2 background,
which the likelihood already enforced.
"""
import json
import math
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
OUT = HERE / "KQ_CANDIDATE_SPEC.json"

KB = 0.5
Q0 = 0.1                      # Mpc^-1 (SZ Fig1 / corpus working point)
H0 = 0.68021 / 2997.92458     # Mpc^-1
OM = 0.30676
C = 299792.458                # km/s, for reference only

# window vertices: (label, w0, r) -- the profiled floor points
VERTICES = [
    ("floor_r1e-3", 3.162e-8, 1e-3),
    ("floor_r3e-3", 3.162e-8, 3e-3),
    ("w1e-8_r3e-3", 1.0e-8, 3e-3),
    ("w1e-7_r3e-3", 1.0e-7, 3e-3),
    ("SZ_fig1_ref", 1.42e-12, 1e-2),
]


def mu_of_w0(w0):
    """w0 = 3 H0^2 Om / (2 mu^2 (2-KB))  =>  mu [Mpc^-1].
    CORRECTED 2026-12-19: factor 2 restored (D5 s1.3 box)."""
    return math.sqrt(3 * H0**2 * OM / (2 * w0 * (2 - KB)))


def K2_of_mu(mu):
    return mu**2 * (2 - KB) / (2 * Q0**2)


def w0_of_mu(mu):
    return 3 * H0**2 * OM / (2 * mu**2 * (2 - KB))


def Z_of_a(a, w0, r):
    return float(np.arcsinh((2.0 * w0 / r) / a**3))


def K_derivs(Z, K2, Z0):
    """K = -2L + 2 K2 Z0^2 (cosh Z - 1), Z = (Q-Q0)/Z0.
    d/dQ = (1/Z0) d/dZ.
    K_Q   = 2 K2 Z0 sinh Z
    K_QQ  = 2 K2 cosh Z
    K_QQQ = (2 K2 / Z0) sinh Z
    (K itself differs by the -2L + const offset; derivatives are exact.)"""
    s, c = math.sinh(Z), math.cosh(Z)
    return {
        "K_Q": 2 * K2 * Z0 * s,
        "K_QQ": 2 * K2 * c,
        "K_QQQ": 2 * K2 * s / Z0,
    }


def main():
    rows = []
    for name, w0, r in VERTICES:
        mu = mu_of_w0(w0)                    # Mpc^-1
        mu_inv = 1.0 / mu                    # Mpc
        K2 = K2_of_mu(mu)
        Z0 = r * Q0                          # Mpc^-1
        w0_check = w0_of_mu(mu)
        rec = {"name": name, "w0": w0, "r": r,
               "mu_inv_Mpc": mu_inv, "mu_Mpc-1": mu,
               "K2": K2, "Q0_Mpc-1": Q0, "Z0_Mpc-1": Z0,
               "w0_backcheck": w0_check,
               "Z_today": Z_of_a(1.0, w0, r),
               "Z_1e-4": Z_of_a(1e-4, w0, r),
               "k2_eff_jsigns": 2 * K2}
        for tag, a in (("today", 1.0), ("a1e-4", 1e-4), ("a1e-2", 1e-2)):
            Z = Z_of_a(a, w0, r)
            d = K_derivs(Z, K2, Z0)
            rec[f"Kderivs_{tag}"] = {**d, "Z": Z}
        # anharmonicity: quartic/quadratic ratio at deltaQ = Q0 (macroscopic)
        dQ = Q0
        rec["anharm_ratio_at_dQ=Q0"] = dQ**2 / (12 * Z0**2)
        # deltaQ at which quartic = quadratic (ratio = 1): dQ = sqrt(12) Z0
        rec["dQ_quartic_equals_quadratic_Mpc-1"] = math.sqrt(12) * Z0
        rows.append(rec)

    out = {
        "candidate": "K(Q) = -2 Lambda + 2 K2 Z0^2 [cosh((Q-Q0)/Z0) - 1]",
        "fixed": {"K_B": KB, "Q0_Mpc-1": Q0,
                  "Lambda": "fixed by Omega_Lambda = ln2 via background matching (not re-derived)"},
        "units": "Q in Mpc^-1, Z0 in Mpc^-1, K2 dimensionless, K in Mpc^-2 (corpus convention, 8pi G~ absorbed)",
        "vertices": rows,
    }
    OUT.write_text(json.dumps(out, indent=1, default=float))

    print(f"{'name':>14} {'mu^-1':>6} {'K2':>8} {'Z0':>9} {'Z(1)':>8} "
          f"{'K_QQ(1)':>9} {'K_QQ(1e-4)':>11} {'anh@Q0':>9}")
    for r_ in rows:
        print(f"{r_['name']:>14} {r_['mu_inv_Mpc']:6.3f} {r_['K2']:8.1f} "
              f"{r_['Z0_Mpc-1']:9.2e} {r_['Z_today']:8.2e} "
              f"{r_['Kderivs_today']['K_QQ']:9.1f} "
              f"{r_['Kderivs_a1e-4']['K_QQ']:11.3e} "
              f"{r_['anharm_ratio_at_dQ=Q0']:9.2e}")
    print("\nw0 backcheck max rel err:",
          max(abs(r_["w0_backcheck"]/r_["w0"]-1) for r_ in rows))
    print("wrote", OUT)


if __name__ == "__main__":
    main()

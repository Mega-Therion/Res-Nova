#!/usr/bin/env python3
"""Early matter-era (a < 0.03) FLRW perturbation analysis — finite-time
propagator / oscillation-averaged rung.

PR #517/#518 computed the LOCAL eigenvalue dispersion for a >= 0.03 and
flagged a < 0.03 as "stiff K_Q regime + WKB failure". Direct inspection
shows why the local fit breaks: at a <= 3e-3 the spectrum is dominated
by O(H)-O(10H) REAL eigenvalues (overdamped growth/decay, no propagating
pair at low k), and coefficients churn on e-fold timescales comparable
to mode periods — the frozen-(k,a) eigenvalues are not the realized
exponents.

Method (oscillation-averaged, non-adiabatic):
  For each window W_j = [a_j, a_{j+1}] integrate the state-transition
  matrix Phi_j(ln a), dPhi/d ln a = (A(k,a)/H(a)) Phi, Phi_j(a_j) = I4,
  with a stiff solver. The window propagator U_j = Phi_j(a_{j+1}) maps
  ANY state at a_j to a_{j+1}; its eigenvalues mu_i give the EXACT
  window-averaged exponents:
      growth  g_i = ln|mu_i| / Delta ln a          (per e-fold)
      phase   nu_i = arg(mu_i) / Delta ln a        (radians per e-fold)
  with omega_phys = nu * H(a_mid) when the mode is propagating.
  This is basis-independent: U_j is the realized dynamics whatever the
  local eigenvectors do. Comparison with the frozen local eigenvalues at
  window centre measures adiabaticity / mode mixing directly.

  Windows are integrated independently (Phi reset to I at each a_j) —
  avoids ill-conditioning from e^{+/-30} growth over the full range.

Stiffness is mild in ln a time: max|eig(A/H)| ~ 2-9 per e-fold over the
whole range, so Radau integrates the 16-component system trivially.

Runs: lambda_s in {0, 1}; vertices w1e-7_r3e-3 (candidate point),
SZ_fig1 and w1e-6_r3e-3 (span check); k in logspace(-3, 1, 13).

Outputs: KQ_FLRW_EARLY.json — per (vertex, lambda_s, k, window):
  exponents g_i, phases nu_i, local-eigenvalue comparison, dominant mode.
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from scipy.integrate import solve_ivp

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from kq_flrw_dispersion_lams1 import matrix_lams
from kq_flrw_dispersion import BG, Hh, KB, Q0, H0, OMM, OB, ORAD, OL, RHO0

OUT = HERE / "KQ_FLRW_EARLY.json"

LAMBDAS = [0.0, 1.0]
A_I = 3e-4          # ~ a_eq floor for the matter-era toy
A_F = 0.1
WINDOWS = [(3e-4, 1e-3), (1e-3, 3e-3), (3e-3, 1e-2), (1e-2, 3e-2), (3e-2, 0.1)]
KGRID = np.logspace(-3, 1.0, 13)
VERTICES = [
    ("w1e-7_r3e-3", 1.0e-7, 3e-3),
    ("SZ_fig1",     1.42e-12, 1e-2),
    ("w1e-6_r3e-3", 1.0e-6, 3e-3),
]


def rhs_ln_a(ln_a, phi_flat, k, bg, lams):
    """d Phi / d ln a = (A/H) Phi ; phi_flat is Phi (4x4) row-major."""
    a = math.exp(ln_a)
    N = matrix_lams(a, k, bg, lams) / Hh(a)
    Phi = phi_flat.reshape(4, 4)
    return (N @ Phi).ravel()


def window_exponents(U, dln_a):
    """Eigen-analysis of the finite-time propagator U (real 4x4)."""
    mu = np.linalg.eigvals(U.astype(complex))
    out = []
    for m in mu:
        g = math.log(abs(m)) / dln_a if abs(m) > 0 else -np.inf
        nu = math.atan2(m.imag, m.real) / dln_a   # rad per e-fold, wrapped
        out.append({"mu_abs": float(abs(m)), "growth_per_efold": float(g),
                    "phase_per_efold": float(nu)})
    out.sort(key=lambda d: -d["growth_per_efold"])
    return out


def local_eigs(a, k, bg, lams):
    """Frozen-coefficient exponents in per-e-fold units at epoch a."""
    M = matrix_lams(a, k, bg, lams) / Hh(a)
    s = np.linalg.eigvals(M)
    return [{"growth_per_efold": float(x.real),
             "freq_per_efold": float(x.imag)} for x in s]


def run_vertex(name, w0, r):
    bg = BG(w0, r)
    vrec = {"w0": w0, "r": r, "lambda_s": {}}
    print(f"\n=== {name} ===", flush=True)
    for lams in LAMBDAS:
        lrec = {"k": {}}
        for k in KGRID:
            krec = {"windows": {}}
            for (a0, a1) in WINDOWS:
                sol = solve_ivp(rhs_ln_a, [math.log(a0), math.log(a1)],
                                np.eye(4).ravel(), args=(k, bg, lams),
                                method="LSODA", rtol=1e-8, atol=1e-10)
                if not sol.success:
                    print(f"  lams={lams:g} k={k:.3f} [{a0},{a1}] FAILED",
                          flush=True)
                    continue
                U = sol.y[:, -1].reshape(4, 4)
                dln = math.log(a1 / a0)
                exps = window_exponents(U, dln)
                amid = math.sqrt(a0 * a1)
                loc = sorted(local_eigs(amid, k, bg, lams),
                             key=lambda d: -d["growth_per_efold"])
                krec["windows"][f"{a0:g}-{a1:g}"] = {
                    "a_mid": amid, "H_mid": Hh(amid), "dln_a": dln,
                    "exponents": exps,
                    "local_eigs_mid": loc,
                    "dominant": exps[0],
                }
            lrec["k"][f"{k:.4g}"] = krec
        vrec["lambda_s"][f"{lams:g}"] = lrec
    return vrec


def main():
    results = {"conventions": {
        "system": "same as kq_flrw_dispersion_lams1 (SZ Letter + F_Y term "
                  "in vector eq); dy/d ln a = (A/H) y",
        "method": "finite-time propagator U_j = Phi_j(a_{j+1}) with "
                  "Phi_j(a_j)=I4, integrated per-window by LSODA "
                  "(rtol 1e-8, atol 1e-10; verified identical to Radau "
                  "1e-9 on test cases); exponents g=ln|mu|/dln a, "
                  "phase=arg(mu)/dln a per e-fold — oscillation-averaged, "
                  "non-adiabatic",
        "range": f"a in [{A_I}, {A_F}] (a_eq~{ORAD/OMM:.1e} floor); "
                 f"windows {WINDOWS}",
        "kgrid": [float(k) for k in KGRID],
        "vertices": {}}}
    results["vertices"] = {}
    for name, w0, r in VERTICES:
        results["vertices"][name] = run_vertex(name, w0, r)
    OUT.write_text(json.dumps(results, indent=1, default=float))
    print("\nwrote", OUT)


if __name__ == "__main__":
    main()

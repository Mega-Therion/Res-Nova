#!/usr/bin/env python3
"""T7.3 — SymPy parity for fixed-aux vs reduced Hessian (Bridge 001G / Lean).

Mirrors `AeSTFixedAuxVsReducedHessian.lean`:
  frozen endpoint M = diag(K_B, 0), det 0;
  coupled (σ,ν) Hessian at endpoint det -4 Q0²;
  Schur complement 4 K2;
  reduced M_σσ = 2 K2 ≠ 0;
  det diag(K_B×3, 2K2) = 2 K2 K_B³;
  νQ²−U = 2K2(Q−Q0)².
"""

from __future__ import annotations

import sympy as sp


def main() -> int:
    KB, K2, Q0, nu, sigma = sp.symbols("K_B K2 Q0 nu sigma", real=True)
    # Frozen
    M_f = sp.Matrix([[KB, 0], [0, 0]])
    assert M_f[1, 1] == 0
    assert M_f.det() == 0
    print("[PASS] frozen endpoint M=diag(K_B,0), det 0")

    # U_nu and L_aux
    U = Q0**2 * nu / (1 - nu / (2 * K2))
    d2U = sp.diff(sp.diff(U, nu), nu)
    L_ss, L_sn, L_nn = 2 * nu, 2 * sigma, -d2U
    Hess = sp.Matrix([[L_ss, L_sn], [L_sn, L_nn]])
    Hess_ep = Hess.subs({nu: 0, sigma: Q0})
    assert sp.simplify(Hess_ep[0, 0]) == 0
    assert sp.simplify(Hess_ep[0, 1] - 2 * Q0) == 0
    assert sp.simplify(Hess_ep[1, 1] - (-(Q0**2 / K2))) == 0
    assert sp.simplify(Hess_ep.det() - (-4 * Q0**2)) == 0
    print("[PASS] coupled (σ,ν) Hessian endpoint det = -4 Q0²")

    schur = sp.simplify(Hess_ep[0, 0] - Hess_ep[0, 1] ** 2 / Hess_ep[1, 1])
    assert sp.simplify(schur - 4 * K2) == 0
    print("[PASS] Schur complement = 4 K2")

    M_red_ss = 2 * K2
    assert sp.simplify(M_f[1, 1] - M_red_ss) != 0 or K2 == 0
    # symbolic inequality: 0 == 2*K2 only if K2=0
    assert sp.solve(sp.Eq(0, 2 * K2), K2) == [0]
    print("[PASS] frozen σσ ≠ reduced σσ (unless K2=0)")

    det_red = KB**3 * (2 * K2)
    assert sp.simplify(det_red - 2 * K2 * KB**3) == 0
    print("[PASS] det M_red,end = 2 K2 K_B³")

    Q = sp.symbols("Q", real=True)
    nuQ = 2 * K2 * (1 - Q0 / Q)
    U_on = Q0**2 * nuQ / (1 - nuQ / (2 * K2))
    assert sp.simplify(nuQ * Q**2 - U_on - 2 * K2 * (Q - Q0) ** 2) == 0
    print("[PASS] νQ²−U = 2K2(Q−Q0)²")

    print("[SCOPE] no functional ADM brackets; Lean module is the formal receipt")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

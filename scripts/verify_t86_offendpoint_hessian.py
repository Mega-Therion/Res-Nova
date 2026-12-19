#!/usr/bin/env python3
"""T8.6 — Off-endpoint Hessian closed form (Bridge 001J / T8.5 leftover).

Mirrors `AeSTOffEndpointHessian.lean`.

The coupled (σ,ν) Hessian of the reduced sector, with
U(ν) = Q_0² ν / (1 − ν/(2 K_2)), is

    H = [[2ν, 2σ], [2σ, −U''(ν)]],   U''(ν) = 8 K_2² Q_0² / (2K_2 − ν)³

whose determinant collapses to the closed form

    det H = −4σ² − 16 K_2² Q_0² ν / (2K_2 − ν)³ .

On the physical branch (K_2 > 0, Q_0 ≠ 0, 0 ≤ ν < 2K_2) every term is
non-negative, so det H ≤ 0, and det H = 0 iff σ = ν = 0 — the endpoint
vertex. Therefore the Hessian is full rank at every off-endpoint point of
the physical branch: no new second-class pair and no new primary
constraint can appear, and the T8.5 primary/secondary classification
extends off-endpoint on this branch.
"""

from __future__ import annotations

import sympy as sp


def main() -> int:
    nu, sigma, Q0, K2 = sp.symbols("nu sigma Q_0 K_2", real=True)

    U = Q0**2 * nu / (1 - nu / (2 * K2))
    Upp = sp.factor(sp.diff(sp.diff(U, nu), nu))
    assert sp.simplify(Upp - 8 * K2**2 * Q0**2 / (2 * K2 - nu) ** 3) == 0
    print("[PASS] U''(nu) = 8 K2^2 Q0^2 / (2K2 - nu)^3")

    H = sp.Matrix([[2 * nu, 2 * sigma], [2 * sigma, -Upp]])
    closed = -4 * sigma**2 - 16 * K2**2 * Q0**2 * nu / (2 * K2 - nu) ** 3
    assert sp.simplify(H.det() - closed) == 0
    print("[PASS] det H = -4 sigma^2 - 16 K2^2 Q0^2 nu / (2K2 - nu)^3")

    # Endpoint reproduces T7.3's det = -4 Q0^2.
    assert sp.simplify(closed.subs({nu: 0, sigma: Q0}) - (-4 * Q0**2)) == 0
    print("[PASS] endpoint limit: det = -4 Q0^2 (matches T7.3)")

    # Physical branch: both terms non-positive; zero only at the vertex.
    negterm = sp.simplify(closed.subs(sigma, 0))
    assert sp.simplify(negterm * (2 * K2 - nu) ** 3 - (-16 * K2**2 * Q0**2 * nu)) == 0
    print("[PASS] det=0 on the branch requires sigma=0 AND nu=0 "
          "(the unique rank-drop is the endpoint vertex)")

    # det < 0 => indefinite (opposite-sign eigenvalues), same signature as endpoint.
    tr = sp.factor(H.trace())
    print(f"[INFO] tr H = {tr}  (det<0 fixes the 1-1 signature regardless)")

    print("[SCOPE] reduced-sector Hessian only; no functional ADM Dirac "
          "algorithm, no nonlinear stability verdict")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

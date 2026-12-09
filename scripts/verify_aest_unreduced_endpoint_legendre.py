#!/usr/bin/env python3
"""Verify the unreduced live AeST vector/scalar Legendre rank at the endpoint.

This checks the exact finite-dimensional velocity Hessian and auxiliary
potential derivatives. It does not claim full field-theoretic Dirac closure.
"""
from __future__ import annotations

import sympy as sp


def main() -> None:
    KB, mu, nu, A1, A2, A3 = sp.symbols(
        "K_B mu nu A1 A2 A3", nonzero=True, real=True
    )
    b = 2 - KB
    A_sq = A1**2 + A2**2 + A3**2

    # Full spatial-index Hessian from BSZ Eqs. (27)-(28).
    M = sp.Matrix([
        [KB, 0, 0, b * A1],
        [0, KB, 0, b * A2],
        [0, 0, KB, b * A3],
        [b * A1, b * A2, b * A3, nu - (b + mu - nu) * A_sq],
    ])
    Xi = (1 + A_sq) * nu - (2 * b / KB + mu) * A_sq
    assert sp.factor(M.det() - KB**3 * Xi) == 0

    # Exact live homogeneous endpoint: rank 3 and scalar momentum relation Pi=0.
    M_end = M.subs({A1: 0, A2: 0, A3: 0, mu: 0, nu: 0})
    assert M_end == sp.diag(KB, KB, KB, 0)
    assert sp.factor(M_end[:3, :3].det()) == KB**3

    # Nearby A_i != 0, mu=nu=0: the same map is regular.
    a = sp.symbols("a", nonzero=True, real=True)
    det_near = sp.factor(M.det().subs({A1: a, A2: 0, A3: 0, mu: 0, nu: 0}))
    assert sp.factor(det_near + 2 * b * KB**2 * a**2) == 0

    # Auxiliary equations at the endpoint.
    at, mu_max, K2, Q0, mu_s, nu_s = sp.symbols(
        "a_tilde mu_max K2 Q0 mu_s nu_s", nonzero=True, real=True
    )
    U_mu = at**2 * (mu_s - mu_max * sp.atanh(mu_s / mu_max))
    U_nu = Q0**2 * nu_s / (1 - nu_s / (2 * K2))
    assert sp.diff(U_mu, mu_s).subs(mu_s, 0) == 0
    assert sp.simplify(sp.diff(U_nu, nu_s).subs(nu_s, 0) - Q0**2) == 0

    # Minkowski regulator consistency: U_nu(bar_nu)=Q0^2 bar_nu only at bar_nu=0.
    bar_nu = sp.symbols("bar_nu", real=True)
    mismatch = sp.factor(
        (Q0**2 * bar_nu / (1 - bar_nu / (2 * K2))) - Q0**2 * bar_nu
    )
    assert sp.factor(mismatch - Q0**2 * bar_nu**2 / (2 * K2 - bar_nu)) == 0

    print("[PASS] full 4x4 velocity-Hessian determinant = K_B^3 Xi")
    print("[PASS] exact live endpoint Hessian has rank 3 and null sigma direction")
    print("[PASS] nearby A_i != 0 stratum is regular when b K_B A^2 != 0")
    print("[PASS] endpoint auxiliary derivatives impose Y=0 and Q^2=Q0^2")
    print("[PASS] finite bar_nu violates the live Minkowski Ubar condition")
    print("[SCOPE] no full functional Dirac closure or DOF count claimed")


if __name__ == "__main__":
    main()

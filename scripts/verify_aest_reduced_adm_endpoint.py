#!/usr/bin/env python3
"""Verify the local reduced ADM Legendre map and Hamiltonian identities.

This checks algebraic identities and the endpoint rank. The hypersurface
deformation algebra is inherited from spacetime diffeomorphism invariance
and is not proved by this finite-dimensional SymPy checker.
"""
from __future__ import annotations

import sympy as sp


def main() -> None:
    KB, K2, b, mu, Jpp, A2, chi2, X = sp.symbols(
        "K_B K2 b mu Jpp A2 chi2 X", nonzero=True, real=True
    )
    Pi, PiA, c, sig, Q0, Q, DphiA = sp.symbols(
        "Pi PiA c sigma Q0 Q DphiA", nonzero=True, real=True
    )

    # The scalar implicit-inverse residual after eliminating E_i.
    residual = (
        Pi / c - b * A2 * PiA / (KB * c)
        - 2 * K2 * sp.sqrt(chi2) * (Q - Q0)
        + (b + mu + b**2 / KB) * X
    )
    # d(residual)/d sigma with Q_sigma=chi and X_sigma=A^2;
    # mu_sigma=2 b J'' X.
    dres = sp.diff(residual, Q) * sp.sqrt(chi2) + sp.diff(residual, X) * A2
    dres += 2 * b * Jpp * X * X
    expected = (
        -2 * K2 * chi2
        + (b + mu) * A2
        + 2 * b * Jpp * X**2
        + b**2 * A2 / KB
    )
    assert sp.simplify(dres - expected) == 0

    # The positive Legendre denominator is Delta_red=-d(residual)/d sigma.
    Delta = 2 * K2 * chi2 - (b + mu) * A2 - 2 * b * Jpp * X**2 - b**2 * A2 / KB
    assert sp.simplify(Delta.subs({A2: 0, chi2: 1, mu: 0, X: 0}) - 2 * K2) == 0

    # At the endpoint the reduced scalar momentum is 2 K2 (sigma-Q0).
    Pi_endpoint = 2 * K2 * (sig - Q0)
    assert Pi_endpoint.subs(sig, Q0) == 0
    assert sp.diff(Pi_endpoint, sig) == 2 * K2

    # Endpoint vector/scalar Hessian and determinant.
    M = sp.diag(KB, KB, KB, 2 * K2)
    assert M.det() == 2 * K2 * KB**3

    # Verify the fixed-metric quadratic Hamiltonian Legendre transform.
    C, b0 = sp.symbols("C b", nonzero=True)
    da1, da2, da3, dv = sp.symbols("da1 da2 da3 dv")
    g1, g2, g3, a1, a2, a3, q0 = sp.symbols("g1 g2 g3 a1 a2 a3 q0")
    p1, p2, p3, pv = sp.symbols("p1 p2 p3 pv")
    dvec = sp.Matrix([g1, g2, g3])
    avec = sp.Matrix([a1, a2, a3])
    davec = sp.Matrix([da1, da2, da3])
    pavec = sp.Matrix([p1, p2, p3])
    Xvec = q0 * avec + dvec
    L = (
        KB * (davec.dot(davec)) + 2 * b0 * davec.dot(Xvec)
        + 2 * K2 * dv**2 - b0 * Xvec.dot(Xvec)
    )
    pA_expr = 2 * C * (KB * davec + b0 * Xvec)
    pv_expr = 4 * C * K2 * dv
    H_legendre = sp.expand(
        pavec.dot(davec) + pv * dv - C * L
    )
    dH_da = [sp.diff(H_legendre, v) for v in (da1, da2, da3)]
    dH_dv = sp.diff(H_legendre, dv)
    subs = {
        p1: pA_expr[0], p2: pA_expr[1], p3: pA_expr[2],
        pv: pv_expr,
    }
    assert all(sp.simplify(x.subs(subs)) == 0 for x in dH_da)
    assert sp.simplify(dH_dv.subs(subs)) == 0

    # Reduced Hamiltonian kinetic squares reproduce the Legendre transform.
    H_squares = (
        (pavec - 2 * C * b0 * Xvec).dot(pavec - 2 * C * b0 * Xvec)
        / (4 * C * KB)
        + pv**2 / (8 * C * K2)
        + C * b0 * Xvec.dot(Xvec)
    )
    # Magnetic term is omitted from this fixed-metric kinetic/potential check.
    H_sub = sp.simplify(H_legendre.subs(subs))
    assert sp.simplify(H_sub - H_squares.subs(subs)) == 0

    print("[PASS] reduced implicit scalar inverse has endpoint denominator 2 K2")
    print("[PASS] endpoint reduced vector/scalar Hessian has rank four")
    print("[PASS] Pi_phi=0 is a background value, not a primary constraint")
    print("[PASS] fixed-metric quadratic Hamiltonian passes Legendre transform")
    print("[SCOPE] full functional Poisson algebra relies on diffeomorphism invariance, not this checker")


if __name__ == "__main__":
    main()

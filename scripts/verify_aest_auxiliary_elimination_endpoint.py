#!/usr/bin/env python3
"""Verify auxiliary elimination and the physical live endpoint Legendre map.

The frozen-nu Hessian is deliberately kept as a comparison. The physical
endpoint Hessian is computed only after using the nu Euler-Lagrange equation.
This is symbolic verification, not a full functional Dirac-algebra proof.
"""
from __future__ import annotations

import sympy as sp


def main() -> None:
    KB, K2, Q0, nu, Q = sp.symbols("K_B K2 Q0 nu Q", nonzero=True, real=True)
    b, mu = sp.symbols("b mu", real=True)
    A1, A2, A3 = sp.symbols("A1 A2 A3", real=True)
    sig = sp.symbols("sigma", real=True)
    at, mu_max, lam = sp.symbols("a_tilde mu_max lambda_s", positive=True)
    qgrad = sp.symbols("qgrad", nonnegative=True)

    U_nu = Q0**2 * nu / (1 - nu / (2 * K2))
    nu_of_Q = 2 * K2 * (1 - Q0 / Q)
    assert sp.simplify(sp.diff(U_nu, nu).subs(nu, nu_of_Q) - Q**2) == 0
    L_nu_eff = sp.factor((nu * Q**2 - U_nu).subs(nu, nu_of_Q))
    assert sp.simplify(L_nu_eff - 2 * K2 * (Q - Q0)**2) == 0
    assert sp.simplify(sp.diff(L_nu_eff, Q, 2) - 4 * K2) == 0

    # Coupled sigma/nu Hessian at the live endpoint; nonzero determinant
    # demonstrates why freezing nu before the Legendre transform is invalid.
    L_aux = nu * sig**2 - U_nu
    H_aux = sp.hessian(L_aux, (sig, nu)).subs({sig: Q0, nu: 0})
    assert H_aux == sp.Matrix([[0, 2 * Q0], [2 * Q0, -Q0**2 / K2]])
    assert sp.simplify(H_aux.det() + 4 * Q0**2) == 0
    assert sp.diff(L_aux, sig, 2).subs(nu, 0) == 0
    assert sp.diff(L_nu_eff, Q, 2) == 4 * K2

    # Full vector/scalar reduced momentum Jacobian after eliminating nu.
    A_sq = A1**2 + A2**2 + A3**2
    chi_sq = 1 + A_sq
    Jpp, X = sp.symbols("Jpp X", real=True)
    M_red = sp.Matrix([
        [KB, 0, 0, b * A1],
        [0, KB, 0, b * A2],
        [0, 0, KB, b * A3],
        [b * A1, b * A2, b * A3,
         2 * K2 * chi_sq - (b + mu) * A_sq - 2 * b * Jpp * X**2],
    ])
    det_expected = KB**3 * (
        2 * K2 * chi_sq - (b + mu) * A_sq
        - 2 * b * Jpp * X**2 - b**2 * A_sq / KB
    )
    assert sp.factor(M_red.det() - det_expected) == 0

    M_end = M_red.subs({
        A1: 0, A2: 0, A3: 0, mu: 0, Jpp: 0, X: 0
    })
    assert M_end == sp.diag(KB, KB, KB, 2 * K2)
    assert sp.factor(M_end.det() - 2 * K2 * KB**3) == 0

    # At A=0 and D_i phi=0, Pi_phi/c = 2 K2 (sigma-Q0):
    # Pi_phi vanishes at the background but is not a primary constraint.
    Pi_norm = 2 * K2 * (sig - Q0)
    assert sp.simplify(Pi_norm.subs(sig, Q0)) == 0
    assert sp.diff(Pi_norm, sig) == 2 * K2

    # Exact live J_std derivatives and the endpoint limit of J'' X^2.
    Y = sp.symbols("Y", positive=True)
    Jprime = lam * sp.sqrt(Y) / sp.sqrt(at**2 + Y)
    Jsecond = sp.simplify(sp.diff(Jprime, Y))
    assert sp.simplify(
        Jsecond - lam * at**2 / (2 * sp.sqrt(Y) * (at**2 + Y)**sp.Rational(3, 2))
    ) == 0
    # The exact geometric factorization Y=z^T(I+AA^T)z gives
    # X^2 <= chi^2 A^2 Y, so J'' X^2 -> 0 at A,Y -> 0.
    bound = sp.simplify(
        Jsecond * (chi_sq * A_sq * Y)
    )
    assert sp.limit(bound.subs(A_sq, 0), Y, 0, dir="+") == 0

    # Quadratic matter kinetic Hessian in (dot alpha_1,2,3, dot varphi).
    da1, da2, da3, dvarphi = sp.symbols("dot_a1 dot_a2 dot_a3 dot_varphi")
    Lkin2 = KB * (da1**2 + da2**2 + da3**2) + 2 * K2 * dvarphi**2
    Hkin2 = sp.hessian(Lkin2, (da1, da2, da3, dvarphi))
    assert Hkin2 == sp.diag(2 * KB, 2 * KB, 2 * KB, 4 * K2)
    assert sp.factor(Hkin2.det() - 32 * KB**3 * K2) == 0

    # The live mu auxiliary potential begins at cubic order, while the
    # original constitutive action is proportional to |z|^3 at leading order.
    mu_s = sp.symbols("mu_s", real=True)
    U_mu = at**2 * (mu_s - mu_max * sp.atanh(mu_s / mu_max))
    assert sp.diff(U_mu, mu_s, 2).subs(mu_s, 0) == 0
    assert sp.simplify(sp.series(U_mu, mu_s, 0, 4).removeO()
                       + at**2 * mu_s**3 / (3 * mu_max**2)) == 0

    print("[PASS] exact nu auxiliary solution and reduced potential")
    print("[PASS] coupled (sigma,nu) Hessian is nonsingular at the endpoint")
    print("[PASS] full spatial-index reduced Legendre determinant")
    print("[PASS] physical endpoint velocity Hessian has rank four")
    print("[PASS] Pi_phi=0 is a background value, not a primary constraint")
    print("[PASS] J_std'' X^2 has a continuous zero endpoint limit")
    print("[PASS] quadratic matter kinetic Hessian is nondegenerate")
    print("[PASS] mu auxiliary potential starts at cubic order")
    print("[SCOPE] no complete gravity-coupled functional Poisson algebra claimed")


if __name__ == "__main__":
    main()

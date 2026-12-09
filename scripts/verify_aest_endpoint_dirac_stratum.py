#!/usr/bin/env python3
"""Verify the regulated live AeST endpoint auxiliary-block algebra.

This checks exact symbolic identities only. It does not evaluate the full
functional Poisson brackets or the Hamiltonian time derivatives of w1,w2.
"""
from __future__ import annotations

import sympy as sp


def main() -> None:
    mu, mu_max, at, K2, Q0, nu = sp.symbols(
        "mu mu_max a_tilde K2 Q0 nu", nonzero=True, real=True
    )
    d = 1 - nu / (2 * K2)

    U_mu = at**2 * (mu - mu_max * sp.atanh(mu / mu_max))
    U_nu = Q0**2 * nu / d
    U_mumu = sp.factor(sp.diff(U_mu, mu, 2))
    U_nunu = sp.factor(sp.diff(U_nu, nu, 2))

    assert sp.simplify(
        U_mumu + 2 * at**2 * mu_max**2 * mu / (mu_max**2 - mu**2)**2
    ) == 0
    assert sp.simplify(U_nunu - Q0**2 / (K2 * d**3)) == 0

    # BSZ Eq. (70): C^{AB} = Hess(U) + 2/Xi * v_A v_B.
    v_mu, v_nu, Xi = sp.symbols("v_mu v_nu Xi", nonzero=True, real=True)
    C = sp.Matrix([
        [U_mumu + 2 * v_mu**2 / Xi, 2 * v_mu * v_nu / Xi],
        [2 * v_mu * v_nu / Xi, U_nunu + 2 * v_nu**2 / Xi],
    ])

    # Live endpoint: mu=0 and S_mu=0 => Y_can=w1^2+w2^2=0 => w1=w2=0.
    # Since v_mu=A*w1, v_mu=0 on this endpoint shell.
    C_endpoint = sp.simplify(C.subs({mu: 0, v_mu: 0}))
    assert C_endpoint[0, 0] == 0
    assert C_endpoint[0, 1] == 0
    assert C_endpoint[1, 0] == 0

    # Homogeneous A_i=0 regulated background: Xi=bar_nu, v_nu=-Q.
    C_nunu_A0 = sp.factor(
        C_endpoint[1, 1].subs({Xi: nu, v_nu: -Q0 / d})
    )
    expected = 2 * Q0**2 / (nu * d**3)
    assert sp.simplify(C_nunu_A0 - expected) == 0

    # The first differential of the cone constraint vanishes at its vertex.
    w1, w2, mu_t = sp.symbols("w1 w2 mu_t", real=True)
    S_mu = w1**2 + w2**2 - at**2 * mu_t**2 / (mu_max**2 - mu_t**2)
    grad_at_vertex = [
        sp.diff(S_mu, z).subs({w1: 0, w2: 0, mu_t: 0})
        for z in (w1, w2, mu_t)
    ]
    assert grad_at_vertex == [0, 0, 0]

    # Taylor expansion of a C^2 trajectory through the cone vertex.
    t = sp.symbols("t", real=True)
    dw1, dw2, dmu, ddw1, ddw2, ddmu = sp.symbols(
        "dotw1 dotw2 dotmu ddotw1 ddotw2 ddotmu", real=True
    )
    w1t = dw1 * t + ddw1 * t**2 / 2
    w2t = dw2 * t + ddw2 * t**2 / 2
    mut = dmu * t + ddmu * t**2 / 2
    S_t = w1t**2 + w2t**2 - at**2 * mut**2 / (mu_max**2 - mut**2)
    t2_coefficient = sp.expand(S_t.series(t, 0, 3).removeO()).coeff(t, 2)
    second_derivative = sp.simplify(2 * t2_coefficient)
    required = 2 * (dw1**2 + dw2**2 - (at / mu_max)**2 * dmu**2)
    assert sp.simplify(second_derivative - required) == 0

    print("[PASS] exact U_mumu and U_nunu derivatives")
    print("[PASS] regulated C_AB endpoint mu-row and mu-column vanish")
    print("[PASS] homogeneous regulated C_nunu = 2 Q0^2/[nu(1-nu/(2K2))^3]")
    print("[PASS] first differential of S_mu vanishes at the cone vertex")
    print("[PASS] second-order tangent-cone compatibility relation")
    print("[SCOPE] no full functional Poisson bracket or w1/w2 Hamilton evolution claimed")


if __name__ == "__main__":
    main()

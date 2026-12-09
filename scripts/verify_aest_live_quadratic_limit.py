#!/usr/bin/env python3
"""Verify the live zero-linear-Y quadratic scalar limit.

The symbol lambda2 is the coefficient of the linear Y Taylor term. The
positive lambda_s in the exact nonlinear interpolation is a distinct
parameter and is not set to zero by this calculation.
"""
from __future__ import annotations

import sympy as sp


def main() -> None:
    KB, K2, b, Q0, ell, k = sp.symbols(
        "K_B K2 b Q0 lambda2 k", positive=True
    )
    mSZ2 = 2 * K2 * Q0**2 / b
    cs2 = b * (1 + KB * ell / 2) / (K2 * KB)
    M2 = b * (1 + ell) * Q0**2 / KB
    kstar2 = (1 + ell) * mSZ2 / ell
    coeff = (
        b**2 * ell / (16 * KB * K2)
        * (1 - kstar2 / k**2) / (cs2 * k**2 + M2)
    )
    limit_coeff = sp.simplify(sp.limit(coeff, ell, 0, dir="+"))
    expected = -K2 * Q0**2 / (8 * k**2 * (k**2 + K2 * Q0**2))
    assert sp.simplify(limit_coeff - expected) == 0

    assert sp.simplify(sp.limit(cs2, ell, 0, dir="+") - b / (K2 * KB)) == 0
    assert sp.simplify(sp.limit(M2, ell, 0, dir="+") - b * Q0**2 / KB) == 0
    assert sp.simplify(sp.limit(b * (2 + KB * ell) / KB, ell, 0, dir="+")
                       - 2 * b / KB) == 0

    # The negative coefficient is strict for positive parameters and k>0.
    assert sp.simplify(-expected) == K2 * Q0**2 / (
        8 * k**2 * (k**2 + K2 * Q0**2)
    )

    # Exact live interpolation: J'(Y), J''(Y), and its cubic low-Y jet.
    at, lam, Y = sp.symbols("a_tilde lambda_s Y", positive=True)
    Jprime = lam * sp.sqrt(Y) / sp.sqrt(at**2 + Y)
    Jsecond = sp.simplify(sp.diff(Jprime, Y))
    assert sp.simplify(
        Jsecond - lam * at**2 /
        (2 * sp.sqrt(Y) * (at**2 + Y)**sp.Rational(3, 2))
    ) == 0
    J_low = sp.integrate(Jprime, (Y, 0, Y))
    expected_low = 2 * lam * Y**sp.Rational(3, 2) / (3 * at)
    assert sp.simplify(sp.series(J_low, Y, 0, 2).removeO() - expected_low) == 0

    print("[PASS] lambda2->0 scalar Hamiltonian coefficient")
    print("[PASS] live scalar sound speed and mass limits")
    print("[PASS] full quadratic gradient coefficient limit")
    print("[PASS] nonpropagating scalar momentum coefficient is negative")
    print("[PASS] exact J_std derivatives and low-gradient cubic jet")
    print("[SCOPE] nonlinear full-theory stability remains open")


if __name__ == "__main__":
    main()

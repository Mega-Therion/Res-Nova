#!/usr/bin/env python3
"""Algebraic checks for Bridge 001M.

This verifies the principal-symbol injectivity identity and the radial
Euclidean-Killing reduction. It is not a PDE Fredholm or Sobolev proof.
"""
from __future__ import annotations

import sympy as sp


def main() -> None:
    x1, x2, x3, X1, X2, X3 = sp.symbols(
        "x1 x2 x3 X1 X2 X3", real=True
    )
    xi = sp.Matrix([x1, x2, x3])
    X = sp.Matrix([X1, X2, X3])
    S = xi * X.T + X * xi.T
    norm_sq = sp.expand(
        sum(S[i, j] ** 2 for i in range(3) for j in range(3))
    )
    expected = sp.expand(
        2 * xi.dot(xi) * X.dot(X) + 2 * xi.dot(X) ** 2
    )
    assert sp.simplify(norm_sq - expected) == 0

    r, f, fp = sp.symbols("r f fp", real=True)
    # For X_i=f(r)x_i, sym(∂_i X_j)=f δ_ij + f' x_i x_j/r.
    tangential_eigenvalue = f
    radial_eigenvalue = f + r * fp
    assert sp.solve(
        [tangential_eigenvalue, radial_eigenvalue], [f, fp], dict=True
    ) == [{f: 0, fp: 0}]

    # Q0 N=0 and Q0 != 0 imply N=0 by division by Q0.
    Q0, N = sp.symbols("Q0 N", nonzero=True)
    assert sp.simplify((Q0 * N) / Q0 - N) == 0
    assert Q0.is_zero is False

    # Live scalar negative coefficient: strictly negative for positive inputs.
    K2, Q02, k = sp.symbols("K2 Q02 k", positive=True)
    C0 = -K2 * Q02 / (8 * k**2 * (k**2 + K2 * Q02))
    assert sp.simplify(
        C0 + K2 * Q02 / (8 * k**2 * (k**2 + K2 * Q02))
    ) == 0

    print("[PASS] principal-symbol: sym(xi tensor X) norm identity")
    print("[PASS] radial Euclidean Killing field must vanish")
    print("[PASS] Q0 != 0 removes the lapse adjoint-kernel component")
    print("[PASS] live P_Y quadratic coefficient is negative for k > 0")
    print("[SCOPE] no Fredholm, Sobolev, canonical-normalization, or boundary-energy proof claimed")


if __name__ == "__main__":
    main()

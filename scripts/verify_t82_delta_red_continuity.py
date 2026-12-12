#!/usr/bin/env python3
"""T8.2 — Off-endpoint Δ_red continuity with exact live J_std (Bridge 001G/H)."""

from __future__ import annotations

import sympy as sp


def main() -> int:
    KB, K2, b, mu, chi2, A2, Jpp, X2 = sp.symbols(
        "K_B K2 b mu chi2 A2 Jpp X2", real=True
    )
    Delta = 2 * K2 * chi2 - (b + mu) * A2 - 2 * b * Jpp * X2 - (b**2 / KB) * A2
    assert sp.simplify(Delta.subs({chi2: 1, A2: 0, mu: 0, Jpp: 0, X2: 0}) - 2 * K2) == 0

    # det M_red = KB^3 * Delta (4×4 structure from 001G checker)
    A1, A2v, A3 = sp.symbols("A1 A2 A3", real=True)
    A_sq = A1**2 + A2v**2 + A3**2
    chi_sq = 1 + A_sq
    X = sp.symbols("X", real=True)
    M_red = sp.Matrix(
        [
            [KB, 0, 0, b * A1],
            [0, KB, 0, b * A2v],
            [0, 0, KB, b * A3],
            [
                b * A1,
                b * A2v,
                b * A3,
                2 * K2 * chi_sq - (b + mu) * A_sq - 2 * b * Jpp * X**2,
            ],
        ]
    )
    det_expected = KB**3 * (
        2 * K2 * chi_sq - (b + mu) * A_sq - 2 * b * Jpp * X**2 - b**2 * A_sq / KB
    )
    assert sp.factor(M_red.det() - det_expected) == 0
    M_end = M_red.subs({A1: 0, A2v: 0, A3: 0, mu: 0, Jpp: 0, X: 0})
    assert M_end == sp.diag(KB, KB, KB, 2 * K2)
    assert sp.factor(M_end.det() - 2 * K2 * KB**3) == 0

    # Live J'' and bound product → 0 as A→0 then Y→0
    at, lam, Y = sp.symbols("a_tilde lambda_s Y", positive=True)
    Jprime = lam * sp.sqrt(Y) / sp.sqrt(at**2 + Y)
    Jsecond = sp.simplify(sp.diff(Jprime, Y))
    assert (
        sp.simplify(
            Jsecond - lam * at**2 / (2 * sp.sqrt(Y) * (at**2 + Y) ** sp.Rational(3, 2))
        )
        == 0
    )
    bound = sp.simplify(Jsecond * (chi_sq * A_sq * Y))
    assert sp.simplify(bound.subs(A_sq, 0)) == 0
    assert sp.limit(bound.subs(A_sq, 0), Y, 0, dir="+") == 0

    print("[PASS] Δ_red(endpoint) = 2 K₂")
    print("[PASS] det M_red = K_B³ Δ_red; endpoint det = 2 K₂ K_B³")
    print("[PASS] live J_std'' formula")
    print("[PASS] J''·(χ² A² Y) = 0 at A²=0; continuous zero limit in Y")
    print("[SCOPE] functional Dirac brackets → T8.4; nonlinear ADM transfer → T8.3")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

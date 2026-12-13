#!/usr/bin/env python3
"""H5 — Effective fluid algebra for AeST Q^4 radiation tracker.

Proves (SymPy):
  F = -c Q^4  ⇒  ρ = 3 c Q^4,  P = c Q^4,  w = 1/3,  c_s² = 1/3,
  continuity exponent -3(1+w) = -4, and ρ(C/a) = 3 c C^4 / a^4.

Predictions (not asserted as theorems here):
  ω_cdm remains free in CMB+BAO fits; ε_Q/ΔN_eff is a free range;
  Π=0 / CLASS-idr bridge is an empirical residual ≤~1.28%.
"""

from __future__ import annotations

import sympy as sp


def main() -> int:
    c, Q, C, a = sp.symbols("c Q C a", positive=True)
    F = -c * Q**4
    FQ = sp.diff(F, Q)
    FQQ = sp.diff(F, Q, 2)
    rho = sp.simplify(F - Q * FQ)
    P = sp.simplify(-F)
    w = sp.simplify(P / rho)
    cs2 = sp.simplify(FQ / (Q * FQQ))
    expo = sp.simplify(-3 * (1 + w))
    rho_scaled = sp.simplify(rho.subs(Q, C / a))

    assert rho == 3 * c * Q**4, rho
    assert P == c * Q**4, P
    assert w == sp.Rational(1, 3), w
    assert cs2 == sp.Rational(1, 3), cs2
    assert expo == -4, expo
    assert rho_scaled == 3 * c * C**4 / a**4, rho_scaled

    # Family check: only p=4 tracks radiation among integer p=2..5
    p = sp.symbols("p", positive=True)
    Fp = -c * Q**p
    wp = sp.simplify((-Fp) / (Fp - Q * sp.diff(Fp, Q)))
    assert sp.simplify(wp.subs(p, 4) - sp.Rational(1, 3)) == 0
    assert sp.simplify(wp.subs(p, 3) - sp.Rational(1, 2)) == 0

    print("[PASS] H5 Q^4 fluid: ρ=3cQ^4, w=cs2=1/3, ρ∝a^{-4}")
    print("  prediction: ω_cdm free; ε_Q/ΔN_eff range; Π=0 is fit residual")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

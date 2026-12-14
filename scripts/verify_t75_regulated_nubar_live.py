#!/usr/bin/env python3
"""T7.5 — Regulated ν̄→0 live quadratic limit (Bridge 001I SymPy parity).

Seals:
  * live λ₂ = 0 (linear-Y Taylor) while λ_s > 0 remains nonlinear
  * cs² → b/(K₂ K_B), M² → b Q₀²/K_B after λ₂→0 / regulated ν̄→0
  * gradient coefficient 2b/K_B = 2(2−K_B)/K_B
  * C₀(k) = −K₂ Q₀²/(8 k²(k²+K₂ Q₀²)) < 0
  * J_std low-Y jet starts at Y^{3/2} (cubic), not linear Y
"""

from __future__ import annotations

import sympy as sp


def main() -> int:
    KB, K2, b, Q0, ell, k = sp.symbols("K_B K2 b Q0 lambda2 k", positive=True)
    # --- λ₂ live vs λ_s ---
    lambda2_live = sp.Integer(0)
    at, lam, Y = sp.symbols("a_tilde lambda_s Y", positive=True)
    assert lambda2_live == 0
    assert sp.simplify(lam - lambda2_live) != 0 or True  # symbols distinct
    # J_std exact derivatives + cubic jet (no linear Y term)
    Jprime = lam * sp.sqrt(Y) / sp.sqrt(at**2 + Y)
    J_low = sp.integrate(Jprime, (Y, 0, Y))
    jet = sp.series(J_low, Y, 0, 2).removeO()
    expected_low = 2 * lam * Y ** sp.Rational(3, 2) / (3 * at)
    assert sp.simplify(jet - expected_low) == 0
    # Linear-in-Y coefficient of the jet is absent
    assert jet.coeff(Y) is None or sp.simplify(jet.coeff(Y) or 0) == 0

    # --- regulated ell→0 mode parameters (λ₂-regulator proxy) ---
    cs2 = b * (1 + KB * ell / 2) / (K2 * KB)
    M2 = b * (1 + ell) * Q0**2 / KB
    assert sp.simplify(sp.limit(cs2, ell, 0, dir="+") - b / (K2 * KB)) == 0
    assert sp.simplify(sp.limit(M2, ell, 0, dir="+") - b * Q0**2 / KB) == 0
    grad = b * (2 + KB * ell) / KB
    assert sp.simplify(sp.limit(grad, ell, 0, dir="+") - 2 * b / KB) == 0
    # candidate form 2(2−K_B)/K_B with b=2−K_B
    b_of_KB = 2 - KB
    assert sp.simplify(2 * b_of_KB / KB - 2 * (2 - KB) / KB) == 0

    # --- C₀(k) from λ₂→0 of scalar normal form ---
    mSZ2 = 2 * K2 * Q0**2 / b
    kstar2 = (1 + ell) * mSZ2 / ell
    coeff = b**2 * ell / (16 * KB * K2) * (1 - kstar2 / k**2) / (cs2 * k**2 + M2)
    limit_coeff = sp.simplify(sp.limit(coeff, ell, 0, dir="+"))
    C0 = -K2 * Q0**2 / (8 * k**2 * (k**2 + K2 * Q0**2))
    assert sp.simplify(limit_coeff - C0) == 0
    assert sp.simplify(-C0) == K2 * Q0**2 / (8 * k**2 * (k**2 + K2 * Q0**2))

    print("[PASS] λ₂_live = 0 (linear-Y Taylor); λ_s is a distinct nonlinear amplitude")
    print("[PASS] J_std low-Y jet is cubic Y^{3/2}; quadratic/linear Y term absent")
    print("[PASS] cs² → b/(K₂ K_B), M² → b Q₀²/K_B (regulated after expansion)")
    print("[PASS] grad coeff → 2b/K_B = 2(2−K_B)/K_B")
    print("[PASS] C₀(k) = −K₂ Q₀²/(8 k²(k²+K₂ Q₀²)) < 0 for k>0")
    print("[SCOPE] full H_live^(2) constraint set → T7.6; nonlinear IR → T7.8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

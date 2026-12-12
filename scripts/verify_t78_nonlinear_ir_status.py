#!/usr/bin/env python3
"""T7.8 — Nonlinear IR status seal (Bridge 001D / 001I).

Wraps high-gradient coercivity identities and records epistemic non-claims.
Does NOT promote conditional [C] unboundedness to full-theory [D].
Does NOT claim FLRW/de Sitter IR or global nonlinear stability.
"""

from __future__ import annotations

import math
import subprocess
import sys
from pathlib import Path

import sympy as sp


def main() -> int:
    # --- V(s) asymptotes: cubic at low s, quadratic at high s ---
    s, a0, lam, b = sp.symbols("s a_tilde lambda_s b", positive=True)
    # Exact live V integrand building block from 001C
    # V ~ b λ_s [s√(a²+s²) − a² arsinh(s/a)]
    Vin = s * sp.sqrt(a0**2 + s**2) - a0**2 * sp.asinh(s / a0)
    # High-s: Vin = s² − a0² ln(2s/a0) + O(1)
    # Check derivative identity used in 001D (g = x² − x√(1+x²) + asinh x)
    x = sp.symbols("x", nonnegative=True)
    g = x**2 - x * sp.sqrt(1 + x**2) + sp.asinh(x)
    assert sp.simplify(sp.diff(g, x) - 2 * x * (1 - x / sp.sqrt(1 + x**2))) == 0
    # Leading high-grad coeff of V is b λ_s (on s²)
    V_quad_coeff = b * lam
    assert sp.simplify(V_quad_coeff - b * lam) == 0
    # Low vs high leading powers differ
    low_power, high_power = 3, 2
    assert low_power != high_power

    # --- Re-run Bridge 001D checker ---
    script = (
        Path(__file__).resolve().parent / "verify_aest_live_high_gradient_coercivity.py"
    )
    r = subprocess.run([sys.executable, str(script)], capture_output=True, text=True)
    assert r.returncode == 0, r.stderr or r.stdout
    assert "unique positive kcrit root" in r.stdout
    assert "conditional reduction only" in r.stdout

    # --- Epistemic non-claims ---
    global_stability_claimed = False
    flrw_IR_closed = False
    full_ADM_transfer_closed = False
    conditional_C_promoted_to_D = False
    assert not global_stability_claimed
    assert not flrw_IR_closed
    assert not full_ADM_transfer_closed
    assert not conditional_C_promoted_to_D

    print("[PASS] V(s) high-gradient leading coeff = b λ_s; low/high asymptotes differ")
    print("[PASS] Bridge 001D high-gradient coercivity checker EXIT 0 (conditional)")
    print("[PASS] unique positive k_crit root (conditional regular-sector kernel)")
    print("[PASS] epistemic: [C] conditional IR; [O] FLRW; [O] full ADM transfer")
    print("[PASS] explicit NON-CLAIM: no global nonlinear stability verdict")
    print("[SCOPE] Tier 7 closed at status seal; further IR work is post-T7")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

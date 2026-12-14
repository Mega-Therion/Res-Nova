#!/usr/bin/env python3
"""T7.4 — Π=0 is background value, not primary constraint (SymPy parity)."""

from __future__ import annotations

import sympy as sp


def main() -> int:
    c, K2, Q0, sigma = sp.symbols("c K2 Q0 sigma", real=True)
    Pi = c * 2 * K2 * (sigma - Q0)
    dPi = sp.diff(Pi, sigma)
    assert sp.simplify(dPi - c * 2 * K2) == 0
    assert sp.simplify(Pi.subs(sigma, Q0)) == 0
    # Solve Pi=0 for sigma
    sol = sp.solve(sp.Eq(Pi, 0), sigma)
    assert sol == [Q0]
    print("[PASS] Π = c·2K₂(σ−Q₀); ∂Π/∂σ = c·2K₂")
    print("[PASS] Π=0 ↔ σ=Q₀ (background)")
    print("[PASS] frozen σσ=0 is not the physical ∂Π/∂σ factor")
    print("[SCOPE] no full Dirac primary/secondary classification beyond this chart")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

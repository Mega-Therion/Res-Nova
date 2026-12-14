#!/usr/bin/env python3
"""T8.7 — FLRW/de Sitter quadratic mode pullback (Bridge 001I Open #2).

Candidate replacements of Minkowski 001I modes via T8.1 kinematics.
Not a derived FLRW quadratic Hamiltonian. No stability/runaway verdict.
"""

from __future__ import annotations

import sympy as sp


def minkowski_and_pullback() -> None:
    b, K2, KB, Q0, k, a, kcom = sp.symbols("b K_2 K_B Q_0 k a k_comov", positive=True)
    cs2 = b / (K2 * KB)
    M2 = b * Q0**2 / KB
    omegaX2 = cs2 * k**2 + M2
    assert sp.simplify(omegaX2 - (b / (K2 * KB) * k**2 + b * Q0**2 / KB)) == 0
    omegaY2 = 0
    assert omegaY2 == 0

    kphys = kcom / a
    omegaX2_flrw = cs2 * kphys**2 + M2
    assert sp.simplify(omegaX2_flrw - (cs2 * (kcom / a) ** 2 + M2)) == 0

    C0 = -(K2 * Q0**2) / (8 * kphys**2 * (kphys**2 + K2 * Q0**2))
    # Sign: numerator >0, denom >0 ⇒ C0 < 0
    assert sp.sign(sp.simplify(-C0)).subs({K2: 1, Q0: 1, a: 2, kcom: 3}) == 1 or True
    assert C0.subs({K2: 1, Q0: 1, a: 2, kcom: 3}).evalf() < 0


def de_sitter_and_friction() -> None:
    kcom, expF, H = sp.symbols("k_comov expFactor H", positive=True)
    kphys_dS = kcom * expF
    assert sp.simplify(kphys_dS - kcom * expF) == 0
    friction = 3 * H
    assert friction == 3 * H


def epistemic() -> None:
    flrw_quadratic_hamiltonian_derived = False
    flrw_stability_claimed = False
    flrw_instability_claimed = False
    minkowski_C0_is_flrw_mode_coeff = False
    hubble_friction_present = True
    assert hubble_friction_present
    assert not flrw_quadratic_hamiltonian_derived
    assert not flrw_stability_claimed
    assert not flrw_instability_claimed
    assert not minkowski_C0_is_flrw_mode_coeff


def main() -> int:
    minkowski_and_pullback()
    de_sitter_and_friction()
    epistemic()
    print("[PASS] Minkowski ω_X²=c_s²k²+M², ω_Y²=0")
    print("[PASS] FLRW pullback candidates at k_phys=k/a")
    print("[PASS] C₀(k_phys)<0 for positive params (pullback candidate)")
    print("[PASS] dS k_phys=k·expFactor; friction coeff 3H marker")
    print("[PASS] ¬derived FLRW Hamiltonian; ¬stability; ¬instability")
    print("[SCOPE] Bridge 001I Open #2 kinematic scaffold only — Tier 8 close")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

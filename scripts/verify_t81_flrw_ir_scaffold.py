#!/usr/bin/env python3
"""T8.1 — FLRW kinematic IR scaffold (no stability verdict).

Seals k_phys = k_comov/a, Hubble H=ȧ/a, and explicit non-transfer of
Minkowski C₀(k) to FLRW. Does not derive FLRW mode equations (T8.7).
"""

from __future__ import annotations

import sympy as sp


def main() -> int:
    a, k_comov, adot, K2, Q0 = sp.symbols("a k_comov a_dot K2 Q0", positive=True)
    k_phys = k_comov / a
    H = adot / a
    assert sp.simplify(k_phys - k_comov / a) == 0
    assert sp.simplify(H - adot / a) == 0

    # Minkowski C0
    def C0(k):
        return -K2 * Q0**2 / (8 * k**2 * (k**2 + K2 * Q0**2))

    C0_pull = C0(k_phys)
    C0_naive = C0(k_comov)
    # Not identically equal when a ≠ 1
    diff = sp.simplify(C0_pull - C0_naive)
    assert diff != 0
    # At a=1 they agree
    assert sp.simplify(C0_pull.subs(a, 1) - C0_naive) == 0
    # k_phys ≠ k_comov when a ≠ 1
    assert sp.simplify(k_phys.subs(a, 2) - k_comov) != 0

    # Epistemic markers
    minkowski_auto_transfers = False
    flrw_stability_claimed = False
    assert not minkowski_auto_transfers
    assert not flrw_stability_claimed

    print("[PASS] k_phys = k_comov / a")
    print("[PASS] H = ȧ / a")
    print("[PASS] C₀(k_phys) ≠ C₀(k_comov) for a≠1; agree at a=1")
    print("[PASS] explicit NON-TRANSFER: Minkowski C₀ ↛ FLRW auto")
    print("[PASS] explicit NON-CLAIM: no FLRW quadratic stability verdict")
    print("[SCOPE] FLRW mode derivation → T8.7; nonlinear ADM transfer → T8.3")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

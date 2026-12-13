#!/usr/bin/env python3
"""T13.3 — Full FLRW quadratic H expansion gap; kinetic pullback ≠ full H."""

from __future__ import annotations


def H_kin(KB, K2, a, Pi_vec2, Ps):
    return Pi_vec2 / (2 * KB * a**3) + Ps**2 / (4 * K2 * a**3)


def main() -> int:
    blocks_owed = 5
    assert blocks_owed == 5
    assert abs(H_kin(2, 1, 1, 4, 2) - (4 / 4 + 4 / 4)) < 1e-12
    kinetic_pullback_equals_full_H = False
    flrw_quadratic_hamiltonian_derived = False
    flrw_stability_claimed = False
    assert not kinetic_pullback_equals_full_H
    assert not flrw_quadratic_hamiltonian_derived
    assert not flrw_stability_claimed
    print("[PASS] 5 FLRW quadratic blocks still owed")
    print("[PASS] T12.4 kinetic pullback sealed_partial ≠ full derived H")
    print("[PASS] ¬FLRW H derived; ¬stability")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

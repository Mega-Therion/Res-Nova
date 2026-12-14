#!/usr/bin/env python3
"""T11.4 — FLRW scalar kinetic pullback candidate."""

from __future__ import annotations


def H_kin(K2: float, a: float, Pi: float) -> float:
    return Pi**2 / (4 * K2 * a**3)


def main() -> int:
    assert abs(H_kin(2.0, 1.0, 4.0) - 2.0) < 1e-12
    assert abs(H_kin(1.0, 2.0, 4.0) - 16.0 / (4 * 1 * 8)) < 1e-12
    # Minkowski limit
    K2, Pi = 3.0, 6.0
    assert abs(H_kin(K2, 1.0, Pi) - Pi**2 / (4 * K2)) < 1e-12

    flrw_quadratic_hamiltonian_derived = False
    flrw_stability_claimed = False
    assert not flrw_quadratic_hamiltonian_derived
    assert not flrw_stability_claimed

    print("[PASS] H_kin = Π²/(4 K₂ a³)")
    print("[PASS] Minkowski a=1 recovers Π²/(4 K₂)")
    print("[PASS] ¬full FLRW H derived; ¬stability; Tier 11 ledger sealable")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

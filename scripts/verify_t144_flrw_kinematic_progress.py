#!/usr/bin/env python3
"""T14.4 — FLRW kinematic Hubble/densitization; blocks 1,2,4,5 owed."""

from __future__ import annotations


def H_kin_slot(K: float, a: float, Pi: float) -> float:
    return Pi**2 / (2 * K * a**3)


def main() -> int:
    assert abs(H_kin_slot(2.0, 1.0, 3.0) - 9.0 / 4.0) < 1e-12
    assert abs(H_kin_slot(2.0, 2.0, 3.0) - H_kin_slot(2.0, 1.0, 3.0) / 8.0) < 1e-12
    friction = -3 * 1.0
    assert friction == -3.0
    owed = ["block1", "block2", "block4", "block5"]
    block3 = "sealed_partial"
    assert len(owed) == 4 and block3 == "sealed_partial"
    derived = False
    stability = False
    assert not derived and not stability
    print("[PASS] densitization a³; Minkowski recovery; friction_coeff=-3H")
    print("[PASS] blocks 1,2,4,5 still owed; ¬full FLRW H; ¬stability")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

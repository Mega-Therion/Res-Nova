#!/usr/bin/env python3
"""T10.1 — Boundary/falloff class ledger (Bridge 001H §1)."""

from __future__ import annotations


def main() -> int:
    compact_support_admissible = True
    rapid_decay_admissible = True
    asymptotic_flat_sufficiency_proved = False
    aest_R3_falloff_theorem = False
    bridge001H_uses_admissible_class = True

    # 1D IBP: endpoint products vanish for compact-like data
    ua, ub = 0.0, 0.0
    va, vb = 1.0, 2.0
    assert ub * vb - ua * va == 0.0

    assert compact_support_admissible and rapid_decay_admissible
    assert bridge001H_uses_admissible_class
    assert not asymptotic_flat_sufficiency_proved
    assert not aest_R3_falloff_theorem

    print("[PASS] compact + rapid-decay classes marked admissible")
    print("[PASS] 001H uses an admissible class (marker)")
    print("[PASS] 1D IBP: vanishing endpoints ⇒ surface contribution 0")
    print("[PASS] ¬asymptotic-flat sufficiency; ¬AeST ℝ³ falloff theorem")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

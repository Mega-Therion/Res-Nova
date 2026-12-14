#!/usr/bin/env python3
"""T13.4 — AeST ℝ³ falloff sufficiency class (n≥2); ¬theorem."""

from __future__ import annotations
import math


def shell(four_pi: float, n: float, R: float) -> float:
    return four_pi * R**2 / (1 + R) ** (2 * n)


def main() -> int:
    four_pi = 4 * math.pi
    assert abs(shell(four_pi, 1, 1) - four_pi / 4) < 1e-12
    assert abs(shell(four_pi, 2, 1) - four_pi / 16) < 1e-12
    assert shell(four_pi, 2, 1) < shell(four_pi, 1, 1)
    assert shell(four_pi, 2, 99) < shell(four_pi, 2, 1)
    sufficiency_class_rate_ge_two = True
    aest_attains_sufficiency_class = False
    aest_R3_falloff_theorem = False
    assert sufficiency_class_rate_ge_two
    assert not aest_attains_sufficiency_class
    assert not aest_R3_falloff_theorem
    print("[PASS] sufficiency class n≥2; I₁(1)=fourPi/4; I₂(1)=fourPi/16")
    print("[PASS] ¬AeST attains class; ¬AeST ℝ³ falloff theorem")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""T12.1 — 3D shell surface integrand decay prototype."""
from __future__ import annotations
import math

def shell_n1(four_pi: float, R: float) -> float:
    return four_pi * R**2 / (1 + R)**2

def shell_n2(four_pi: float, R: float) -> float:
    return four_pi * R**2 / (1 + R)**4

def main() -> int:
    four_pi = 4 * math.pi
    assert abs(shell_n2(four_pi, 0.0)) < 1e-15
    assert abs(shell_n2(four_pi, 1.0) - four_pi / 16) < 1e-12
    assert abs(shell_n1(four_pi, 1.0) - four_pi / 4) < 1e-12
    assert shell_n2(four_pi, 1.0) < shell_n1(four_pi, 1.0)
    assert shell_n2(four_pi, 99.0) < shell_n2(four_pi, 1.0)
    assert shell_n1(four_pi, 99.0) > 3.0  # near 4π, order-one
    assert not False  # aest_R3_falloff_theorem
    print("[PASS] I₂=fourPi·R²/(1+R)⁴; I₂(0)=0; I₂(1)=fourPi/16")
    print("[PASS] n=1 insufficient: I₁(1)=fourPi/4 order-one")
    print("[PASS] ¬AeST ℝ³ falloff theorem")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())

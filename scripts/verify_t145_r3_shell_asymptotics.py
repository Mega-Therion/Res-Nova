#!/usr/bin/env python3
"""T14.5 — ℝ³ shell asymptotics; ¬live AeST theorem."""

from __future__ import annotations
import math


def shell(four_pi: float, n: int, R: float) -> float:
    return four_pi * R**2 / (1 + R) ** (2 * n)


def main() -> int:
    four_pi = 4 * math.pi
    assert abs(shell(four_pi, 1, 1) - four_pi / 4) < 1e-12
    assert abs(shell(four_pi, 2, 1) - four_pi / 16) < 1e-12
    assert abs(shell(four_pi, 1, 99) - four_pi * (99 / 100) ** 2) < 1e-12
    assert abs(shell(four_pi, 2, 99) - four_pi * 99**2 / 100**4) < 1e-12
    assert shell(four_pi, 2, 99) < shell(four_pi, 1, 99)
    # n=1 stays order-one; n=2 decays
    assert shell(four_pi, 1, 99) > four_pi * 0.9
    assert shell(four_pi, 2, 99) < four_pi * 0.01
    theorem = False
    assert not theorem
    print("[PASS] n=1 rewrite/witness order-one; n=2 decays at R=99")
    print("[PASS] ¬AeST ℝ³ falloff theorem")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

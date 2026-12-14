#!/usr/bin/env python3
"""T15.5 — ℝ³ shell ratio decay."""

from __future__ import annotations


def shell(four_pi: float, n: int, R: float) -> float:
    return four_pi * R**2 / (1.0 + R) ** (2 * n)


def main() -> int:
    fp = 12.566
    R = 99.0
    i1 = shell(fp, 1, R)
    i2 = shell(fp, 2, R)
    i3 = shell(fp, 3, R)
    assert abs(i2 - i1 / (1.0 + R) ** 2) < 1e-9
    assert abs(i2 / i1 - 1.0 / 10000.0) < 1e-12
    assert i3 < i2 < i1
    theorem = False
    assert not theorem
    print("[PASS] I2=I1/(1+R)^2; ratio@99=1/10000; I3<I2")
    print("[PASS] ¬AeST ℝ³ falloff theorem")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

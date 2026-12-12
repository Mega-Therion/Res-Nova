#!/usr/bin/env python3
"""T11.1 — Weighted 1D poly-decay falloff prototype."""

from __future__ import annotations


def product_majorant(Cu: float, Cv: float, R: float, n: int) -> float:
    return (Cu / (1 + R) ** n) * (Cv / (1 + R) ** n)


def main() -> int:
    assert abs(product_majorant(1, 1, 9, 1) - 0.01) < 1e-15
    assert abs(product_majorant(1, 1, 99, 1) - 1e-4) < 1e-15
    assert product_majorant(1, 1, 99, 1) < product_majorant(1, 1, 9, 1)

    # unit n=1 identity
    R = 3.5
    assert abs(product_majorant(1, 1, R, 1) - 1 / (1 + R) ** 2) < 1e-12

    aest_R3_falloff_theorem = False
    asymptotic_flat_sufficiency_proved = False
    assert not aest_R3_falloff_theorem
    assert not asymptotic_flat_sufficiency_proved

    print("[PASS] unit n=1 product majorant = 1/(1+R)²")
    print("[PASS] witnesses R=9→1/100, R=99→1/10000")
    print("[PASS] larger R ⇒ smaller product majorant")
    print("[PASS] ¬AeST ℝ³ falloff; ¬asymptotic-flat sufficiency")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

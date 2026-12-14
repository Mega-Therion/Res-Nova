#!/usr/bin/env python3
"""Trace anomaly and conical Casimir factor against the circle latitude.

The flat anomaly is 0. A shared anomaly coefficient cancels, leaving
(a/H)^4. The cone factor 2π/β - β/(2π) is zero only at β = 2π.

NOT claimed: a heat-kernel evaluation, a derivation of tanh ψ = 1/(2π),
or a measured galactic scale.
"""

import math


def anomaly(coefficient: float, scale: float) -> float:
    return coefficient * scale**4


def casimir(opening: float) -> float:
    return 2 * math.pi / opening - opening / (2 * math.pi)


def main() -> None:
    latitude = 1 / (2 * math.pi)
    assert abs(0.0 - latitude) > 1e-6
    a, H, coefficient = 0.2, 1.7, 3.5
    ratio = anomaly(coefficient, a) / anomaly(coefficient, H)
    assert abs(ratio - (a / H) ** 4) < 1e-12
    circle = 1 / math.sqrt(4 * math.pi**2 - 1)
    assert abs(circle**4 - latitude) > 1e-4
    assert abs(casimir(2 * math.pi)) < 1e-12
    assert abs(casimir(1.0)) > 1
    assert abs(2 * math.pi - latitude) > 1
    print("anomaly_and_cone CHECK_OK")


if __name__ == "__main__":
    main()

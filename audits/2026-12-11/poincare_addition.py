#!/usr/bin/env python3
"""Numeric witness for collinear rapidity addition.

Rapidity addition reproduces tanh of the sum. The Galilean sum agrees on a
canceling pair and disagrees on two positive kicks. The circle latitude
composed with itself is neither itself nor its Galilean double. The
hyperbolic pair at that rapidity is not on the unit circle.

NOT claimed: a derivation of the latitude, a galactic identification, or a
spacetime component of the chirality stress-energy.
"""

import math

LAT = 1.0 / (2.0 * math.pi)
PSI = math.atanh(LAT)


def mu_std(x: float) -> float:
    return x / math.sqrt(1.0 + x * x)


def main() -> None:
    for x, y in ((0.3, 0.4), (0.2, -0.2), (0.0, 0.5), (PSI, PSI)):
        formula = (math.tanh(x) + math.tanh(y)) / (1.0 + math.tanh(x) * math.tanh(y))
        assert abs(math.tanh(x + y) - formula) < 1e-12
        assert abs(mu_std(math.sinh(x + y)) - math.tanh(x + y)) < 1e-12
    assert abs(math.tanh(0.2 + -0.2)) < 1e-15
    assert abs(math.tanh(0.2) + math.tanh(-0.2)) < 1e-15
    galilean = math.tanh(0.3) + math.tanh(0.4)
    assert abs(math.tanh(0.7) - galilean) > 1e-3
    composed = math.tanh(2.0 * PSI)
    assert abs(composed - (2.0 * LAT) / (1.0 + LAT * LAT)) < 1e-12
    assert abs(composed - LAT) > 1e-3
    assert abs(composed - 2.0 * LAT) > 1e-3
    assert abs(math.sin(PSI) ** 2 + math.cos(PSI) ** 2 - 1.0) < 1e-12
    assert abs(math.sinh(PSI) ** 2 + math.cosh(PSI) ** 2 - 1.0) > 1e-3
    print(f"latitude {LAT:.16f}")
    print(f"composed_circle {composed:.16f}")
    print(f"galilean_double {2.0 * LAT:.16f}")
    print("poincare_addition CHECK_OK")


if __name__ == "__main__":
    main()

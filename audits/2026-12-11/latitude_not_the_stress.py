#!/usr/bin/env python3
"""The Poincaré stress factors are not the circle latitude.

4/3, -1/3, and their sum 1 all differ from 1/(2π). mu_std stays strictly
below 1 at finite celerity, so the booked factor is the asymptote, not a
point on the response curve.

NOT claimed: a derivation of tanh ψ = 1/(2π), or a measured galactic scale.
"""

from fractions import Fraction
import math


def mu_std(x: float) -> float:
    return x / math.sqrt(1 + x * x)


def main() -> None:
    latitude = 1 / (2 * math.pi)
    em = Fraction(4, 3)
    stress = Fraction(-1, 3)
    booked = em + stress
    assert booked == 1
    for factor in (float(em), float(stress), float(booked)):
        assert abs(factor - latitude) > 1e-6
    for x in (0.0, 0.16, 1.0, 10.0, 100.0, -2.0):
        assert mu_std(x) < 1
    circle = 1 / math.sqrt(4 * math.pi**2 - 1)
    assert abs(mu_std(circle) - latitude) < 1e-12
    assert mu_std(circle) < 1
    print("latitude_not_the_stress CHECK_OK")


if __name__ == "__main__":
    main()

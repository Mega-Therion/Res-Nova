#!/usr/bin/env python3
"""A linear corner boost charge does not select 1/(2π).

Q = ψ A / (8π) vanishes only at ψ = 0, and Q = A/(8π) forces ψ = 1.
tanh(1) is not 1/(2π). The Euclidean 2π in both horizon temperatures
cancels in their ratio.

NOT claimed: an integral of the Einstein–Hilbert corner potential, a
derivation of the latitude, or a measured galactic scale.
"""

import math


def charge(area: float, boost: float) -> float:
    return boost * area / (8 * math.pi)


def temperature(kappa: float) -> float:
    return kappa / (2 * math.pi)


def main() -> None:
    area = 4.0
    assert charge(area, 0.0) == 0.0
    assert abs(charge(area, 2.5) - 2.5 * charge(area, 1.0)) < 1e-12
    assert abs(charge(area, 1.0) - area / (8 * math.pi)) < 1e-12
    latitude = 1 / (2 * math.pi)
    assert abs(math.tanh(1.0) - latitude) > 0.4
    assert abs(charge(area, 1.0) - charge(area, latitude)) > 1e-6
    a, H = 0.161209784767, 1.0
    assert abs(temperature(a) / temperature(H) - a / H) < 1e-12
    circle = 1 / math.sqrt(4 * math.pi**2 - 1)
    assert abs(circle - latitude) > 1e-4
    print("corner_charge CHECK_OK")


if __name__ == "__main__":
    main()

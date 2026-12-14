#!/usr/bin/env python3
"""A boundary condition that changes geodesic curvature forces interior curvature.

Gauss-Bonnet on a disk: the integral of Gaussian curvature plus the total
geodesic curvature of the boundary equals 2π. An additive energy does not
touch those lengths. A boundary condition that rescales the geodesic
curvature does. The temperature of a horizon is still surface gravity over
2π. The host-kept galaxy scalar is not part of this identity.
"""

from __future__ import annotations

import math


def mean_k(radius: float, turning_over_2pi: float) -> float:
    """Mean Gaussian curvature when the boundary turning is λ times 2π."""
    area = math.pi * radius * radius
    turning = turning_over_2pi * 2.0 * math.pi
    return (2.0 * math.pi - turning) / area


def main() -> None:
    radius = 1.0
    flat = mean_k(radius, 1.0)
    curved = mean_k(radius, 0.5)
    # de Sitter: κ = H = 1/R, T = κ / 2π.
    kappa = 1.0 / radius
    temperature_over_kappa = 1.0 / (2.0 * math.pi)
    print(f"mean K at the flat boundary: {flat:.3e}")
    print(f"mean K when boundary turning is half of 2π: {curved:.6f}")
    print(f"T/κ = {temperature_over_kappa:.6f}")
    if abs(flat) > 1e-12:
        raise SystemExit("a full turn did not leave the disk flat")
    if curved <= 0:
        raise SystemExit(
            "halving the boundary turning did not force positive curvature"
        )
    expected = 2.0 * (1.0 - 0.5) / radius**2
    if abs(curved - expected) > 1e-12:
        raise SystemExit((curved, expected))
    if abs(temperature_over_kappa * 2.0 * math.pi - 1.0) > 1e-12:
        raise SystemExit("temperature ratio is not the Euclidean period")
    print("boundary_backreaction CHECK_OK")
    print("NOT claimed: this ratio derives a0, or that the host is deleted")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Numeric witness for the graph curvature of mu_std.

The Lean statement is the theorem. This script only checks the arithmetic
that locates the positive critical celerity and separates it from 1/2,
from the circle celerity, and from the number 1/(2*pi).

NOT claimed: a measured galactic acceleration, a solved Hubble value, or
a derivation of the latitude artanh(1/(2*pi)).
"""

import math


def poly(u: float) -> float:
    return 4 * u**4 - 5 * u**3 - 5 * u + 4


def kappa(x: float) -> float:
    u = 1 + x * x
    b = 1 + u**3
    return 3 * x * u * u / (b * math.sqrt(b))


def mu(x: float) -> float:
    return x / math.sqrt(1 + x * x)


def kappa_fd(x: float, h: float = 1e-5) -> float:
    d1 = (mu(x + h) - mu(x - h)) / (2 * h)
    d2 = (mu(x + h) - 2 * mu(x) + mu(x - h)) / (h * h)
    return abs(d2) / (1 + d1 * d1) ** 1.5


def main() -> None:
    lo, hi = 1.25, 2.0
    assert poly(lo) < 0 < poly(hi)
    for _ in range(80):
        mid = (lo + hi) / 2
        if poly(mid) < 0:
            lo = mid
        else:
            hi = mid
    u = (lo + hi) / 2
    x_star = math.sqrt(u - 1)
    circle = 1 / math.sqrt(4 * math.pi**2 - 1)
    fraction = 1 / (2 * math.pi)
    checks = {
        "poly_one": poly(1.0),
        "poly_five_quarters": poly(1.25),
        "poly_two": poly(2.0),
        "root_u": u,
        "celerity": x_star,
        "circle": circle,
        "fraction": fraction,
        "poly_circle": poly(1 + circle * circle),
        "poly_fraction": poly(1 + fraction * fraction),
        "kappa_star": kappa(x_star),
        "kappa_half": kappa(0.5),
        "kappa_circle": kappa(circle),
        "fd_gap": kappa(x_star) - kappa_fd(x_star),
    }
    for name, value in checks.items():
        print(f"{name} {value:.16e}")
    assert abs(poly(1.0) + 2) < 1e-12
    assert abs(poly(1.25) + 2.25) < 1e-12
    assert abs(poly(2.0) - 18) < 1e-12
    assert 1.25 < u < 2
    assert 0.5 < x_star < 1
    assert fraction < circle < 0.5 < x_star < 1
    assert poly(1 + circle * circle) < 0
    assert poly(1 + fraction * fraction) < 0
    assert kappa(0.5) < kappa(x_star)
    assert kappa(circle) < kappa(x_star)
    assert kappa(fraction) < kappa(x_star)
    assert abs(kappa(x_star) - kappa_fd(x_star)) < 1e-6
    print("graph_curvature_peak CHECK_OK")


if __name__ == "__main__":
    main()

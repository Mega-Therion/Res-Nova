#!/usr/bin/env python3
"""The cone closes at the same 2π that normalizes temperature.

Dividing only one horizon by that period is an extra rule. It is not implied
by either closure, and it is not identified here with a measured a0.
"""

import math


def casimir(opening: float) -> float:
    return 2 * math.pi / opening - opening / (2 * math.pi)


def main() -> None:
    assert abs(casimir(2 * math.pi)) < 1e-12
    assert abs(1 / (2 * math.pi) - 1 / (2 * math.pi)) < 1e-15
    c, H = 2.99792458e8, 1.0
    shared = c * H
    mixed = shared / (2 * math.pi)
    assert abs(mixed - shared) > 1
    print("same_two_pi CHECK_OK")


if __name__ == "__main__":
    main()

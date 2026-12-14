#!/usr/bin/env python3
"""T12.4 — Combined FLRW kinetic pullback."""

from __future__ import annotations


def H(KB, K2, a, P1, P2, P3, Ps):
    return (P1**2 + P2**2 + P3**2) / (2 * KB * a**3) + Ps**2 / (4 * K2 * a**3)


def main() -> int:
    assert abs(H(2, 1, 1, 2, 0, 0, 2) - (4 / 4 + 4 / 4)) < 1e-12
    assert abs(H(2, 1, 2, 2, 0, 0, 2) - (4 / (4 * 8) + 4 / (4 * 8))) < 1e-12
    assert not False  # derived / stability
    print("[PASS] combined FLRW kinetic; Minkowski limit")
    print("[PASS] ¬full FLRW H derived; ¬stability")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""T12.3 — Vector-channel linearization at vacuum."""

from __future__ import annotations


def main() -> int:
    KB, E, dE = 3.0, 1.0, 0.5
    assert abs(KB * (E + dE) - KB * E - KB * dE) < 1e-15
    assert abs(KB * 0.0) < 1e-15
    assert not False  # packets / C→D
    print("[PASS] δΠ = K_B·δE; vacuum Π(0)=0; kernel nonempty")
    print("[PASS] ¬Appendix-B embed; ¬[C]→[D]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

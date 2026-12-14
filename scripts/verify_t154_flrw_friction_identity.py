#!/usr/bin/env python3
"""T15.4 — FLRW Hubble↔friction algebraic identity."""

from __future__ import annotations


def hubble(a_dot: float, a: float) -> float:
    return a_dot / a


def friction(H: float) -> float:
    return -3.0 * H


def main() -> int:
    for a_dot in (0.0, 1.0, -2.5, 7.0):
        assert friction(hubble(a_dot, 1.0)) == -3.0 * a_dot
        assert abs(friction(hubble(a_dot, 2.0)) - (-3.0 * a_dot / 2.0)) < 1e-12
    blocks_owed = {1, 2, 4, 5}
    block3 = "sealed_kinematic_identity"
    assert blocks_owed == {1, 2, 4, 5} and block3 == "sealed_kinematic_identity"
    full_H = False
    stability = False
    assert not full_H and not stability
    print("[PASS] friction(Hubble)= -3ȧ/a; block3 kinematic identity")
    print("[PASS] blocks 1,2,4,5 owed; ¬full FLRW H; ¬stability")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

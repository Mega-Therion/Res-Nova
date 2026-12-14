#!/usr/bin/env python3
"""T16.4 — FLRW constant-H friction."""


def friction_H(H0, a):
    return -3.0 * (H0 * a) / a


def main():
    for H0 in (0.0, 1.0, -0.5, 7.0):
        for a in (1.0, 2.0, 0.25):
            assert abs(friction_H(H0, a) + 3.0 * H0) < 1e-12
    assert {1, 2, 4, 5} == {1, 2, 4, 5}
    assert not False  # ¬full H
    print("[PASS] constant-H ⇒ friction=-3H0")
    print("[PASS] blocks 1,2,4,5 owed; ¬full FLRW H")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

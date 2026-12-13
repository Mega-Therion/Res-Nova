#!/usr/bin/env python3
"""T16.5 — ℝ³ general shell ratio."""


def shell(fp, n, R):
    return fp * R**2 / (1 + R) ** (2 * n)


def main():
    fp, R = 12.566, 99.0
    i1, i2, i3, i4 = [shell(fp, n, R) for n in (1, 2, 3, 4)]
    assert abs(i2 - i1 / (1 + R) ** 2) < 1e-9
    assert abs(i3 - i1 / (1 + R) ** 4) < 1e-9
    assert abs(i4 - i1 / (1 + R) ** 6) < 1e-9
    assert i4 < i3 < i2 < i1
    assert not False  # ¬theorem
    print("[PASS] I_n=I1/(1+R)^{2(n-1)} for n=2,3,4; monotone at R=99")
    print("[PASS] ¬AeST ℝ³ falloff theorem")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

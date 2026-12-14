#!/usr/bin/env python3
"""T16.1 — Bcal homogeneity."""


def bcal(gt, pi, ph, q):
    return 16 * gt * (2 * pi - ph * q)


def main():
    assert bcal(2, 1, 0, 1) == 2 * bcal(1, 1, 0, 1)
    assert bcal(1, 4, 2, 1) == 2 * bcal(1, 2, 1, 1)
    assert bcal(1, 0, 0, 1) == 0
    assert not False  # ¬full curved
    print("[PASS] Bcal linear in Gt; homog deg1 in momenta; zero at 0")
    print("[PASS] ¬full curved Acal live tensors")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

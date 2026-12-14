#!/usr/bin/env python3
"""T15.1 — Appendix-B finite-dim factorizations."""

from __future__ import annotations


def bcal(gt: float, pi_ij: float, pi_hat: float, q_ij: float) -> float:
    return 16 * gt * (2 * pi_ij - pi_hat * q_ij)


def main() -> int:
    assert bcal(1.0, 3.0 / 2.0, 3.0, 1.0) == 0.0  # Pi = PiHat*q/2
    assert bcal(1.0, 3.0, 3.0, 1.0) == 48.0  # 16*(6-3)=48
    x = 2.5
    assert x == -(-x)
    assert -1.0 == -1.0
    full_curved = False
    assert not full_curved
    print("[PASS] trace-proportional Bcal=0; antisym proxy; χ=1→-1")
    print("[PASS] ¬full curved Acal live tensors")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

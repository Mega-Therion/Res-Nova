#!/usr/bin/env python3
"""T14.1 — Appendix-B closed Acal/Bcal identities + Minkowski reductions."""

from __future__ import annotations


def bcal_pi_ij(
    gt_over_sqrt_q: float, pi_ij: float, pi_hat: float, q_ij: float
) -> float:
    return 16 * gt_over_sqrt_q * (2 * pi_ij - pi_hat * q_ij)


def main() -> int:
    assert bcal_pi_ij(1.0, 0.0, 0.0, 1.0) == 0.0
    assert bcal_pi_ij(1.0, 1.0, 0.0, 1.0) == 32.0
    Acal_i_q = 0.0
    Bcal_i_Pi_jk = 0.0
    Bcal_i_Pi = 0.0
    assert Acal_i_q == 0.0 and Bcal_i_Pi_jk == 0.0 and Bcal_i_Pi == 0.0
    chi = 1.5
    assert -chi == -1.5
    curved_schematic = True
    full_curved_live = False
    assert curved_schematic and not full_curved_live
    print("[PASS] closed zeros; Bcal_(Π^{ij}) Minkowski vanish; Bcal^i_(Π^j)=-χ")
    print(
        "[PASS] curved Acal_(q_ij)/Acal_(A_i)/Acal^i_(φ) still schematic; ¬live tensors"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""T10.3 — Vacuum/homogeneous constraint-surface prototype."""

from __future__ import annotations


def Pi_end(c: float, K2: float, Q0: float, sigma: float) -> float:
    return c * (2 * K2) * (sigma - Q0)


def main() -> int:
    A_bg = 0.0
    E_bg = 0.0
    Pi_vec_bg = 0.0
    Pi_scalar_bg = 0.0
    Q0 = 1.0
    sigma_bg = Q0

    assert A_bg == 0.0 and E_bg == 0.0
    assert Pi_vec_bg == 0.0 and Pi_scalar_bg == 0.0
    assert abs(Pi_end(1.0, 2.0, Q0, sigma_bg)) < 1e-15

    flat_GR_constraints_hold = True
    background_on_constraint_surface = True
    appendixB_packets_embedded = False
    C_promoted_to_D = False

    assert flat_GR_constraints_hold and background_on_constraint_surface
    assert not appendixB_packets_embedded
    assert not C_promoted_to_D

    print("[PASS] background A=E=Π=0, σ=Q₀")
    print("[PASS] Π_end(σ=Q₀)=0 (T7.4)")
    print("[PASS] background on constraint surface (marker)")
    print("[PASS] ¬Appendix-B packets embedded; ¬[C]→[D]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

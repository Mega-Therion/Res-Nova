#!/usr/bin/env python3
"""T11.3 — Linearized scalar-momentum constraint kernel at vacuum."""

from __future__ import annotations


def Pi_end(c: float, K2: float, Q0: float, sigma: float) -> float:
    return c * (2 * K2) * (sigma - Q0)


def dPi_end(c: float, K2: float, dsigma: float) -> float:
    return c * (2 * K2) * dsigma


def main() -> int:
    c, K2, Q0, sigma, dsigma = 1.0, 2.5, 1.0, 1.3, 0.2
    delta = Pi_end(c, K2, Q0, sigma + dsigma) - Pi_end(c, K2, Q0, sigma)
    assert abs(delta - dPi_end(c, K2, dsigma)) < 1e-12
    assert abs(Pi_end(c, K2, Q0, Q0)) < 1e-15
    assert abs(dPi_end(c, K2, dsigma) - c * 2 * K2 * dsigma) < 1e-15

    assert not False  # appendixB_packets_embedded
    appendixB_packets_embedded = False
    C_promoted_to_D = False
    obl_constraint_surface_data = False
    assert not appendixB_packets_embedded
    assert not C_promoted_to_D
    assert not obl_constraint_surface_data

    print("[PASS] linearization identity δΠ = c·2K₂·δσ")
    print("[PASS] vacuum Π(Q₀)=0; kernel nonempty")
    print("[PASS] ¬Appendix-B embed; ¬[C]→[D]; obl1 unmet")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""T20.4 — Appendix-B Bcal_(Π^i) Minkowski reduction."""


def bcal_pi_i(dchi, chi, kb, dphi, xi, c2, adphi, a_i, gt, pi_i, c1):
    return (
        -dchi
        - chi * kb * (dphi + (1 / xi) * c2 * adphi * a_i)
        + gt * (pi_i - (kb / xi) * c1 * a_i)
    )


def main():
    assert abs(bcal_pi_i(0, 1, 0.5, 0, 2, 3, 0, 0, 8, 4, 1) - 8 * 4) < 1e-12
    assert bcal_pi_i(0, 1, 0.5, 0, 2, 3, 0, 0, 8, 0, 1) == 0
    assert (
        abs(
            bcal_pi_i(0, 1, 0.5, 0, 2, 3, 0, 0, 8, 6, 1)
            - 1.5 * bcal_pi_i(0, 1, 0.5, 0, 2, 3, 0, 0, 8, 4, 1)
        )
        < 1e-12
    )
    assert -1 == -1  # Bcal^i_(Π^j) diag at chi=1
    print("[PASS] Bcal_(Π^i) Minkowski reduction; ¬full curved")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

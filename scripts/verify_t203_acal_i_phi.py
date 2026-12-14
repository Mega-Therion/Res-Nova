#!/usr/bin/env python3
"""T20.3 — Appendix-B Acal^i_(φ) Minkowski vanish + pure kinetic."""


def acal_i_phi(
    kb, chi, pi_i, xi, c1, c2, a_i, pref, eps_ab, adphi_coeff, adphi, grad_coeff, diphi
):
    return (
        kb * chi * pi_i
        - (chi / xi) * c1 * c2 * a_i
        - pref * (eps_ab + adphi_coeff * adphi * a_i + grad_coeff * diphi)
    )


def main():
    assert acal_i_phi(0.5, 1, 0, 2, 3, 4, 0, 1, 0, 5, 0, 6, 0) == 0
    assert (
        abs(acal_i_phi(0.5, 1, 8, 2, 3, 4, 0, 1, 0, 5, 0, 6, 0) - 0.5 * 1 * 8) < 1e-12
    )
    assert (
        abs(
            acal_i_phi(0.5, 1, 4, 2, 3, 4, 0, 1, 0, 5, 0, 6, 0)
            - 0.5 * acal_i_phi(0.5, 1, 8, 2, 3, 4, 0, 1, 0, 5, 0, 6, 0)
        )
        < 1e-12
    )
    print("[PASS] Acal^i_(φ) Minkowski vanish + kinetic; ¬full curved")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

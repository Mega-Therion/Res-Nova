#!/usr/bin/env python3
"""T20.1 — Appendix-B Bcal_(Π) closed-form identities (SymPy mirror)."""


def bcal_pi(xi, gt, c1, chi, c2, adphi):
    return (1 / xi) * (gt * c1 + chi * c2 * adphi)


def c1(pi, kb_factor, a_dot_pi):
    return pi - kb_factor * a_dot_pi


def main():
    assert bcal_pi(2, 3, 0, 1, 5, 0) == 0
    assert abs(bcal_pi(2, 3, 4, 1, 5, 0) - 2 * bcal_pi(2, 3, 2, 1, 5, 0)) < 1e-12
    assert c1(7, 0.5, 0) == 7
    # Minkowski: A=0, chi=1, Xi=nu, C1=PiBar
    nu, gt, pibar = 4.0, 8.0, 3.0
    assert abs(bcal_pi(nu, gt, pibar, 1, 0, 0) - gt * pibar / nu) < 1e-12
    print("[PASS] Bcal_(Π) closed form + Minkowski; ¬full curved")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

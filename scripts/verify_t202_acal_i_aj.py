#!/usr/bin/env python3
"""T20.2 — Appendix-B Acal^i_(A_j) antisymmetry from formula."""


def acal_i_aj(pref, eps_b, kb2, ai, djphi, aj, diphi):
    return pref * (eps_b + kb2 * (ai * djphi - aj * diphi))


def acal_j_ai(pref, eps_b, kb2, ai, djphi, aj, diphi):
    return pref * (-eps_b + kb2 * (aj * diphi - ai * djphi))


def main():
    args = (2.0, 3.0, 0.5, 1.0, 4.0, -1.0, 2.0)
    assert abs(acal_i_aj(*args) + acal_j_ai(*args)) < 1e-12
    assert acal_i_aj(2, 0, 0.5, 0, 4, 0, 2) == 0
    assert acal_i_aj(2, 0, 0.5, 1, 0, -1, 0) == 0
    assert acal_i_aj(2, 3, 0, 1, 4, -1, 2) == 2 * 3
    print("[PASS] Acal^i_(A_j) antisym from formula; ¬full curved")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

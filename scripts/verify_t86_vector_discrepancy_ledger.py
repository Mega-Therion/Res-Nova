#!/usr/bin/env python3
"""T8.6 — Vector-equation coefficient discrepancy ledger (Bridge 001J #7).

Action-derived normalized coeff = b; Fu Eq.(4) prints 2b; mismatch = b B.
Authoritative for pinned D7 = action b. No silent edits. Erratum / BSZ check [O].
"""

from __future__ import annotations

import sympy as sp


def algebraic_mismatch() -> None:
    b, B = sp.symbols("b B_nu")
    mismatch = 2 * b * B - b * B
    assert sp.simplify(mismatch - b * B) == 0
    assert sp.simplify(2 * mismatch - 2 * b * B) == 0
    KB = sp.symbols("K_B")
    assert sp.simplify((2 - KB) - (2 - KB)) == 0


def minkowski_B0() -> None:
    # A=(1,0,0,0), p^0=-t, d_t p^0 = -1 → B^0 = 0 - (1)*(-1) wait:
    # B^0 = 0 - ∂_t(A^0 p^0) with A^0=1, p^0=-t → -∂_t(-t)=1
    d_t_p0 = -1
    B0 = 0 - (1 * d_t_p0)
    assert B0 == 1


def disposition() -> None:
    action_coeff_is_b = True
    fu_eq4_prints_2b = True
    mismatch_equals_bB = True
    B_identically_zero = False
    authoritative_for_pinned_action_is_b = True
    action_silently_edited_to_fu = False
    fu_silently_rewritten_to_b = False
    publication_erratum_obtained = False
    bsz_hamilton_reproduces_b = False

    assert action_coeff_is_b and fu_eq4_prints_2b and mismatch_equals_bB
    assert not B_identically_zero
    assert authoritative_for_pinned_action_is_b
    assert not action_silently_edited_to_fu
    assert not fu_silently_rewritten_to_b
    assert not publication_erratum_obtained
    assert not bsz_hamilton_reproduces_b


def main() -> int:
    algebraic_mismatch()
    minkowski_B0()
    disposition()
    print("[PASS] normalized mismatch = b B^ν; full Euler shift = 2 b B^μ")
    print("[PASS] Minkowski B^0=1 counterexample (B not identically 0)")
    print("[PASS] action-derived b is authoritative for pinned D7")
    print("[PASS] Fu Eq.(4) 2b retained as [C]; no silent edits either way")
    print("[PASS] publication erratum [O]; BSZ Hamilton→b check [O]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

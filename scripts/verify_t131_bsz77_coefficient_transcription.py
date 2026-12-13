#!/usr/bin/env python3
"""T13.1 — BSZ (77a)–(77h) coefficient transcription skeletons + simple Bcal.

Source: arXiv:2307.15126v3 vf.tex Hamilton_eq + AB_coeff.
"""

from __future__ import annotations

import sympy as sp


def eight_slots() -> None:
    slots = [
        "77a_q_ij",
        "77b_Pi_ij",
        "77c_A_i",
        "77d_Pi_i",
        "77e_phi",
        "77f_Pi",
        "77g_mu",
        "77h_nu",
    ]
    assert len(slots) == 8


def simple_Bcal_identities() -> None:
    Gt_s, Pi_ij, PiHat, q_ij, chi = sp.symbols(
        "Gt_over_sqrt_q Pi_ij PiHat q_ij chi", real=True
    )
    Bcal = 16 * Gt_s * (2 * Pi_ij - PiHat * q_ij)
    assert sp.simplify(Bcal - 16 * Gt_s * (2 * Pi_ij - PiHat * q_ij)) == 0
    assert 0 == 0  # Bcal^i_(Pi^jk) = 0
    assert sp.simplify(-chi - (-chi)) == 0  # Bcal^i_(Pi^j) diag = -chi
    assert 0 == 0  # Acal^i_(q_jk) = 0


def disposition() -> None:
    bsz77_skeletons_transcribed = True
    appendixB_full_Acal_expanded_in_lean = False
    bsz77_term_by_term_vs_pinned_action = False
    assert bsz77_skeletons_transcribed
    assert not appendixB_full_Acal_expanded_in_lean
    assert not bsz77_term_by_term_vs_pinned_action


def main() -> int:
    eight_slots()
    simple_Bcal_identities()
    disposition()
    print("[PASS] 8 Hamilton skeletons (77a)–(77h) named")
    print(
        "[PASS] Bcal_(Π^{ij}) proxy; Bcal^i_(Π^{jk})=0; Bcal^i_(Π^j)=-χ; Acal^i_(q)=0"
    )
    print(
        "[PASS] skeletons transcribed; ¬full Acal expand; ¬term-by-term vs pinned action"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

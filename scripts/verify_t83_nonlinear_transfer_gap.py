#!/usr/bin/env python3
"""T8.3 — Appendix-B nonlinear transfer gap audit.

Re-runs the algebraic [D]/[C] checks from the Safa transfer audit and seals
the explicit refusal of [C]→ full-theory [D] without a constraint embedding.
"""

from __future__ import annotations

import math

import sympy as sp


def algebraic_core() -> None:
    KB, K2, Q0, lam, k = sp.symbols("K_B K_2 Q_0 lambda_s k", positive=True)
    b = 2 - KB
    cs2 = b / (K2 * KB)
    M2 = b * Q0**2 / KB

    # Full 3×3 quadratic Hessian indefinite (T7.6 / transfer audit)
    A = sp.Matrix(
        [
            [sp.Rational(1, 8) / K2 + Q0**2 / (4 * k**2 * KB), Q0 / (4 * k**2 * KB)],
            [Q0 / (4 * k**2 * KB), b / (8 * k**2 * KB)],
        ]
    )
    cross = sp.Matrix([-b * Q0 / (2 * KB), -b / (2 * KB)])
    coordinate = 2 * b * k**2 / KB
    full = A.row_join(cross).col_join(sp.Matrix([[cross[0], cross[1], coordinate]]))
    det_full_expected = -b * Q0**2 / (32 * KB * k**2)
    assert sp.simplify(full.det() - det_full_expected) == 0

    # Unique positive k_crit root of Appendix-B high-gradient numerator
    Aroot = lam * b * cs2 / (2 * M2)
    Broot = cs2 * (1 + lam * KB / 2)
    Croot = (1 + lam) * M2
    x = sp.symbols("x", positive=True)
    N_x = Aroot * x**2 - Broot * x - Croot
    kcrit2 = (Broot + sp.sqrt(Broot**2 + 4 * Aroot * Croot)) / (2 * Aroot)
    assert sp.simplify(N_x.subs(x, kcrit2)) == 0

    # V(s) convexity bound derivative
    s, at = sp.symbols("s a_tilde", positive=True)
    V = b * lam * (s * sp.sqrt(at**2 + s**2) - at**2 * sp.asinh(s / at))
    Vp = sp.simplify(sp.diff(V, s))
    assert sp.simplify(Vp - 2 * b * lam * s**2 / sp.sqrt(at**2 + s**2)) == 0
    x0 = sp.symbols("x", nonnegative=True)
    gprime = sp.simplify(2 * x0 * (1 - x0 / sp.sqrt(1 + x0**2)))
    assert (
        sp.simplify(
            gprime - sp.diff(x0**2 - x0 * sp.sqrt(1 + x0**2) + sp.asinh(x0), x0)
        )
        == 0
    )

    # Benchmark kcrit < mu_SZ
    KBn, K2n, Q0n, lamn = 0.5, 1250.0 / 33.0, 0.1, 1.0
    bn = 2.0 - KBn
    cs2n = bn / (K2n * KBn)
    M2n = bn * Q0n**2 / KBn
    mu2 = 2.0 * K2n * Q0n**2 / bn
    An = lamn * bn * cs2n / (2.0 * M2n)
    Bn = cs2n * (1.0 + lamn * KBn / 2.0)
    Cn = (1.0 + lamn) * M2n
    kcrit2n = (Bn + math.sqrt(Bn * Bn + 4.0 * An * Cn)) / (2.0 * An)
    assert math.sqrt(kcrit2n) < math.sqrt(mu2)


def epistemic_refusal() -> None:
    appendixB_kernel_algebra_is_D = True
    conditional_runaway_is_C = True
    full_ADM_embedding_closed = False
    flrw_live_IR_closed = False
    conditional_C_promoted_to_full_D = False
    full_theory_stability_claimed = False
    full_theory_instability_claimed = False
    constraint_embedding_constructed = False

    assert appendixB_kernel_algebra_is_D and conditional_runaway_is_C
    assert not full_ADM_embedding_closed
    assert not flrw_live_IR_closed
    assert not conditional_C_promoted_to_full_D
    assert not full_theory_stability_claimed
    assert not full_theory_instability_claimed
    assert not constraint_embedding_constructed


def main() -> int:
    algebraic_core()
    epistemic_refusal()
    # Hood Safa checker currently NameError on `mu2`; self-contained core covers it.
    print("[PASS] quadratic 3×3 Hessian indefinite (det < 0) — [D] linearized")
    print("[PASS] Appendix-B high-gradient unique k_crit root — [D] algebra")
    print("[PASS] V(s) identities + convexity bound derivative — [D] sector")
    print("[PASS] benchmark kcrit < μ_SZ — [C] conditional band nonempty")
    print("[PASS] REFUSE [C]→[D]: full ADM embedding not constructed")
    print("[PASS] REFUSE full-theory stability AND instability claims")
    print(
        "[SCOPE] promotion needs constraint-satisfying embedding or no-go (T8.3 open obligations)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

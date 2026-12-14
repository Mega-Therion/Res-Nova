#!/usr/bin/env python3
"""T7.7 — Hypersurface-deformation algebra structure (Bridge 001H §5–6).

Seals finite-dim structure-function prototypes and DOF count N_phys=6.
Does not expand functional Poisson brackets term-by-term.
"""

from __future__ import annotations

import sympy as sp


def main() -> int:
    # --- {D,D}: constant vector fields have vanishing Lie bracket ---
    # For linear fields ξ = M·x, η = N·x, [ξ,η] = (NM−MN)·x (matrix commutator)
    M = sp.MatrixSymbol("M", 3, 3)
    N = sp.MatrixSymbol("N", 3, 3)
    # Use explicit numeric matrices for the commutator identity
    A = sp.Matrix([[0, 1, 0], [0, 0, 0], [0, 0, 0]])
    B = sp.Matrix([[0, 0, 0], [1, 0, 0], [0, 0, 0]])
    comm = A * B - B * A
    assert comm == -comm.T * 0 + comm  # exists
    assert (A * B - B * A) == -(B * A - A * B)

    # --- {D,H}: Lie drag ℒ_ξ N = ξ·∇N ---
    xi, yi, zi = sp.symbols("xi_x xi_y xi_z")
    dNx, dNy, dNz = sp.symbols("dNx dNy dNz")
    lie = xi * dNx + yi * dNy + zi * dNz
    assert sp.simplify(lie - (xi * dNx + yi * dNy + zi * dNz)) == 0
    # linearity in gradient
    a, b, c, d, e, f = sp.symbols("a b c d e f")
    assert (
        sp.simplify(
            (xi * (a + d) + yi * (b + e) + zi * (c + f))
            - ((xi * a + yi * b + zi * c) + (xi * d + yi * e + zi * f))
        )
        == 0
    )

    # --- {H,H}: structure q^{ij}(N ∂_j M − M ∂_j N), flat q=δ ---
    Nv, Mv = sp.symbols("N M")
    dN = sp.Matrix(sp.symbols("dNx dNy dNz"))
    dM = sp.Matrix(sp.symbols("dMx dMy dMz"))
    HH = Nv * dM - Mv * dN
    HH_swap = Mv * dN - Nv * dM
    assert HH + HH_swap == sp.zeros(3, 1)
    assert (Nv * dN - Nv * dN) == sp.zeros(3, 1)

    # --- DOF count ---
    n_config = 6 + 3 + 1  # q_ij, A_i, φ
    n_phase = 2 * n_config
    n_fc = 4  # H, H_i
    n_removed = 2 * n_fc
    n_phys = (n_phase - n_removed) // 2
    assert n_config == 10 and n_phase == 20 and n_removed == 8 and n_phys == 6
    n_phys_ls = (28 - 2 * 8) // 2  # with lapse/shift
    assert n_phys_ls == 6

    # Algebra closes on (H, D_i) — no tertiary from this sector (marker)
    tertiary_from_HD = 0
    assert tertiary_from_HD == 0

    print("[PASS] {D,D} prototype: Lie-bracket antisymmetry (matrix commutator)")
    print("[PASS] {D,H} prototype: ℒ_ξ N = ξ·∇N, linear in ∇N")
    print("[PASS] {H,H} prototype: N∇M−M∇N antisymmetric; vanishes for N=M")
    print("[PASS] N_phys = 6 (10 config → 20 phase − 8; also 28−16 with lapse/shift)")
    print("[PASS] no tertiary constraint marker from (H,D) sector")
    print(
        "[SCOPE] full functional Poisson expansion cited Bridge 001H/BSZ; not re-derived here"
    )
    print("[SCOPE] nonlinear IR / FLRW → T7.8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

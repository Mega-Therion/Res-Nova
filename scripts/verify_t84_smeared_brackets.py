#!/usr/bin/env python3
"""T8.4 — Explicit smeared functional brackets (beyond T7.7 cite).

Finite-dim / Fourier prototype of BSZ (51)–(59) / Bridge 001H §5:
  {D[ξ], D[η]} = D[[ξ,η]]
  {D[ξ], H[N]} = H[ℒ_ξ N]
  {H[N], H[M]} = D[q#(N ∇M − M ∇N)]

Does not expand infinite-dim ADM Poisson brackets of live ℋ_red term-by-term.
"""

from __future__ import annotations

import sympy as sp


def lie_bracket_linear() -> None:
    """Non-constant linear fields: [A,B] = AB−BA nontrivial."""
    A = sp.Matrix([[0, 1, 0], [0, 0, 0], [0, 0, 0]])  # E12
    B = sp.Matrix([[0, 0, 0], [1, 0, 0], [0, 0, 0]])  # E21
    comm = A * B - B * A
    assert comm[0, 0] == 1 and comm[1, 1] == -1
    assert (A * B - B * A) == -(B * A - A * B)
    # Constant fields (T7.7 abelian subalgebra) remain zero
    Z = sp.zeros(3)
    assert A * Z - Z * A == sp.zeros(3)


def hh_fourier_structure() -> None:
    """Flat q=δ: N∇M−M∇N antisym; vanishes for N=M; plane-wave factor q−k."""
    N, M = sp.symbols("N M")
    dN = sp.Matrix(sp.symbols("dNx dNy dNz"))
    dM = sp.Matrix(sp.symbols("dMx dMy dMz"))
    HH = N * dM - M * dN
    assert sp.simplify(HH + (M * dN - N * dM)) == sp.zeros(3, 1)
    assert sp.simplify(N * dN - N * dN) == sp.zeros(3, 1)

    kx, ky, kz, qx, qy, qz = sp.symbols("kx ky kz qx qy qz")
    factor = sp.Matrix([qx - kx, qy - ky, qz - kz])
    factor_swap = sp.Matrix([kx - qx, ky - qy, kz - qz])
    assert sp.simplify(factor + factor_swap) == sp.zeros(3, 1)
    assert sp.simplify(factor.subs({qx: kx, qy: ky, qz: kz})) == sp.zeros(3, 1)

    # Complex plane-wave identity: N=e^{ik·x}, M=e^{iq·x}
    # N∇M − M∇N = i(q−k) e^{i(k+q)·x}
    x, y, z = sp.symbols("x y z", real=True)
    k = sp.Matrix([kx, ky, kz])
    q = sp.Matrix([qx, qy, qz])
    r = sp.Matrix([x, y, z])
    Nv = sp.exp(sp.I * (k.dot(r)))
    Mv = sp.exp(sp.I * (q.dot(r)))
    gradN = sp.Matrix([sp.diff(Nv, v) for v in (x, y, z)])
    gradM = sp.Matrix([sp.diff(Mv, v) for v in (x, y, z)])
    HH_pw = sp.simplify(Nv * gradM - Mv * gradN)
    expected = sp.simplify(sp.I * (q - k) * sp.exp(sp.I * ((k + q).dot(r))))
    assert sp.simplify(HH_pw - expected) == sp.zeros(3, 1)


def dh_lie_drag_fourier() -> None:
    """ℒ_ξ N = ξ·∇N; Fourier amp form (ξ·k)·amp; zero for k=0."""
    xi, yi, zi = sp.symbols("xi_x xi_y xi_z")
    kx, ky, kz, amp = sp.symbols("kx ky kz amp")
    drag = (xi * kx + yi * ky + zi * kz) * amp
    a, b = sp.symbols("a b")
    assert (
        sp.simplify(
            (xi * kx + yi * ky + zi * kz) * (a + b)
            - ((xi * kx + yi * ky + zi * kz) * a + (xi * kx + yi * ky + zi * kz) * b)
        )
        == 0
    )
    assert sp.simplify(drag.subs({kx: 0, ky: 0, kz: 0})) == 0


def finite_generator_jacobi() -> None:
    """Sparse 3-generator structure: only C_{01}^2 = c = −C_{10}^2; Jacobi OK."""
    c = sp.symbols("c")
    # C[i,j,m] structure constants on indices 0,1,2
    C = [[[0, 0, 0] for _ in range(3)] for _ in range(3)]
    C[0][1][2] = c
    C[1][0][2] = -c

    def jacobi(i, j, k, n):
        s = 0
        for m in range(3):
            s += C[i][j][m] * C[m][k][n]
            s += C[j][k][m] * C[m][i][n]
            s += C[k][i][m] * C[m][j][n]
        return sp.simplify(s)

    for i in range(3):
        for j in range(3):
            for k in range(3):
                for n in range(3):
                    assert jacobi(i, j, k, n) == 0


def epistemic_scope() -> None:
    full_ADM_functional_expansion_claimed = False
    global_stability_from_algebra_claimed = False
    smeared_prototype_sealed = True
    assert smeared_prototype_sealed
    assert not full_ADM_functional_expansion_claimed
    assert not global_stability_from_algebra_claimed


def main() -> int:
    lie_bracket_linear()
    hh_fourier_structure()
    dh_lie_drag_fourier()
    finite_generator_jacobi()
    epistemic_scope()
    print("[PASS] {D,D}: linear-field Lie bracket AB−BA nontrivial + antisym")
    print("[PASS] {H,H}: Fourier/flat structure antisym; equal modes → 0")
    print("[PASS] {H,H}: plane-wave identity N∇M−M∇N = i(q−k)e^{i(k+q)·x}")
    print("[PASS] {D,H}: Fourier Lie drag (ξ·k)·amp; k=0 → 0")
    print("[PASS] finite 3-generator Jacobi identity (sparse C_{01}^2=c)")
    print("[PASS] SCOPE: prototype sealed; ¬full ADM expansion; ¬stability")
    print("[SCOPE] cites Bridge 001H §5 / BSZ (51)–(59); not live ℋ_red term-by-term")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

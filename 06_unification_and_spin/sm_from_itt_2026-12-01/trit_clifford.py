"""PREREG_TRIT_MU.md, test 3: does a qutrit Clifford (normalizer) symmetry force the 7669 Higgs locus?

**Candidates.** g = (g1, g2, g3) with each g_i in the qutrit Clifford group of P^2_i. Together they induce one
automorphism A of Gamma = <gamma1, gamma2> = Z3 x Z3, the same on every factor, which is what makes g normalize Gamma.
A must:
- preserve the commutator form, so A is in SL(2,3);
- preserve the Wilson-line character w = (0,1) (character exponents on gamma1, gamma2).

That leaves gamma1 -> gamma1, gamma2 -> gamma1^c gamma2 with c in {1, 2} (c = 0 is the centralizer, already done in
test 2).

**Construction.** For each c, each factor's g_i is solved for from g_i C_i = lam C_i g_i and g_i S_i = mu C_i^c S_i g_i,
with lam and mu cube roots of unity: 9 Heisenberg offsets per factor, giving 2 x 9^3 candidates. rho(g) on the
polynomial triple is solved the same way.

**Conditions.**
- Twisted V-parity: g gamma g^-1 = A(gamma) as lifted operators on every O(k_a).
- Nonempty <Gamma, g>-covariant family.
- PASS: doublet-block determinant identically zero and triplet block nonzero on random members.

Usage: TRIT_DATA=<dir> python3 trit_clifford.py"""
import os, sys, itertools
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import trit_d3 as T
from trit_parse import cicy, models, split_top

W = T.W

def solve_intertwiner(X1, Y1, X2, Y2, lam, mu):
    """3x3 matrices g with g X1 = lam X2 g and g Y1 = mu Y2 g (nonzero solutions, up to scale)."""
    n = X1.shape[0]; rows = []
    for Xa, Xb, s in ((X1, X2, lam), (Y1, Y2, mu)):
        # g Xa - s Xb g = 0  ->  (Xa^T kron I - s I kron Xb) vec(g) = 0  (column-major vec)
        rows.append(np.kron(Xa.T, np.eye(n)) - s * np.kron(np.eye(n), Xb))
    A = np.vstack(rows); u, sv, vh = np.linalg.svd(A)
    null = vh[np.sum(sv > 1e-9):].conj().T
    return [null[:, k].reshape(n, n, order='F') for k in range(null.shape[1])]

def scalar(A):
    lam = A[0, 0]
    return lam if np.allclose(A, lam * np.eye(A.shape[0]), atol=1e-8) else None

def main():
    conf, syms = cicy(7669); rng = np.random.default_rng(13)
    for si in (2, 7):
        s = syms[si - 1]; G = [T.mat(M) for M in s['gens']]; R = [T.rho_of(r) for r in split_top(s['polyact'])]
        V = models(7669, 9)[0]; Ls = [tuple(V[i][a] for i in range(3)) for a in range(5)]
        Cb = [G[0][3*i:3*i+3, 3*i:3*i+3] for i in range(3)]; Sb = [G[1][3*i:3*i+3, 3*i:3*i+3] for i in range(3)]
        Ux, cx = None, None
        Gx = [T.cubic_action(g[0:3, 0:3]) for g in G]; Gz = [T.cubic_action(g[6:9, 6:9]) for g in G]
        Px, Pz = T.char_projectors(Gx), T.char_projectors(Gz)
        def block(Mx, cxx, czz, k):
            Ux_ = np.linalg.svd(Px[cxx])[0][:, :k]; Uz_ = np.linalg.svd(Pz[czz])[0][:, :k]
            return Ux_.conj().T @ Mx @ Uz_
        stats = {'candidates': 0, 'V-parity fails': 0, 'empty family': 0, 'valid': 0, 'PASS': 0}; rows = []
        for c in (1, 2):
            per_factor = []
            for i in range(3):
                sols = []
                for lam, mu in itertools.product([1, W, W ** 2], repeat=2):
                    target_S = np.linalg.matrix_power(Cb[i], c) @ Sb[i]
                    for gi in solve_intertwiner(Cb[i], Sb[i], Cb[i], target_S, lam, mu):
                        gi = gi / (gi[np.unravel_index(np.argmax(abs(gi)), gi.shape)])
                        sols.append(gi)
                per_factor.append(sols)
            # rho(g) options on the polynomial triple: intertwiners of (R0, R1) -> (R0, R0^c R1), times cube-root phases
            rho_opts = []
            for lam, mu in itertools.product([1, W, W ** 2], repeat=2):
                for Rg in solve_intertwiner(R[0], R[1], R[0], np.linalg.matrix_power(R[0], c) @ R[1], lam, mu):
                    Rg = Rg / Rg[np.unravel_index(np.argmax(abs(Rg)), Rg.shape)]
                    for ph in (1, W, W ** 2): rho_opts.append(ph * Rg)
            seen = set()
            for choice in itertools.product(*per_factor):
                stats['candidates'] += 1
                g = np.zeros((9, 9), dtype=complex)
                for i, gi in enumerate(choice): g[3*i:3*i+3, 3*i:3*i+3] = gi
                # twisted V-parity: per factor g gamma g^-1 = s_i A(gamma); on O(k): prod s_i^{k_i} = 1
                ok = True
                for gam, Agam in ((G[0], G[0]), (G[1], np.linalg.matrix_power(G[0], c) @ G[1])):
                    svals = []
                    for i in range(3):
                        lhs = g[3*i:3*i+3, 3*i:3*i+3] @ gam[3*i:3*i+3, 3*i:3*i+3] @ np.linalg.inv(g[3*i:3*i+3, 3*i:3*i+3])
                        sc = scalar(lhs @ np.linalg.inv(Agam[3*i:3*i+3, 3*i:3*i+3]))
                        if sc is None: ok = False; break
                        svals.append(sc)
                    if not ok: break
                    for k in Ls:
                        if abs(np.prod([svals[i] ** k[i] for i in range(3)]) - 1) > 1e-8: ok = False
                if not ok: stats['V-parity fails'] += 1; continue
                found = False
                for Rg in rho_opts:
                    basis = T.family_basis(G + [g], R + [Rg])
                    if not basis.shape[1]: continue
                    found = True; stats['valid'] += 1
                    dets, trip, ranks = [], [], []
                    for _ in range(4):
                        cc = (basis @ (rng.normal(size=basis.shape[1]) + 1j * rng.normal(size=basis.shape[1]))).reshape(3, 3, 3, 3)
                        Mx = T.D_matrix(cc); sc = np.linalg.norm(Mx) + 1e-300
                        dets.append(abs(np.linalg.det(block(Mx, (0, 0), (0, 0), 2))) / sc ** 2)
                        trip.append(abs(block(Mx, (0, 1), (0, 1), 1)[0, 0]) / sc)
                        ranks.append(np.linalg.matrix_rank(Mx / sc, 1e-8))
                    forced = max(dets) < 1e-10 and min(trip) > 1e-6
                    stats['PASS'] += forced
                    rows.append((c, basis.shape[1], 'PASS' if forced else 'no', f'{max(dets):.1e}', f'{min(trip):.1e}', sorted(set(ranks))))
                    break
                if not found: stats['empty family'] += 1
        print(f'sym {si}: {stats}')
        for r in rows[:20]: print('   c, family dim, verdict, max doublet det, min triplet, ranks:', r)

if __name__ == '__main__':
    main()

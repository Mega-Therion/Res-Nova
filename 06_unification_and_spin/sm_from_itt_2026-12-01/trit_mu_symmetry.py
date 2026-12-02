"""PREREG_TRIT_MU.md, test 2: does a factor-wise Heisenberg ("qutrit Pauli") symmetry force the 7669 Higgs locus?

The candidates are g = (h1, h2, h3), with h_i = C_i^a S_i^b the clock/shift of P^2_i taken from Gamma's own generator
blocks, chosen independently per factor and taken modulo Gamma. By Schur's lemma, on the 3-dimensional Heisenberg
representation carried by the polynomials, rho(g) must be a phase times rho(gamma) for some gamma in Gamma. All 27
options are tried.

A candidate is valid if:
- V-parity holds: the group commutators [g, gamma] act trivially on every L_a;
- the <Gamma, g>-covariant family is nonempty.

On a valid candidate, PASS means the doublet 2x2 block of the d3 Higgs mass matrix vanishes in rank, so rank <= 1, on
random members, while the triplet block for the Wilson line w = (0,1) stays nonzero.

Usage: TRIT_DATA=<dir> python3 trit_mu_symmetry.py"""
import os, sys, itertools
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import trit_d3 as T
from trit_parse import cicy, models, split_top

def blocks_of(M3list):
    return [M3list[0:3, 0:3], M3list[3:6, 3:6], M3list[6:9, 6:9]]

def scalar_phase(A):
    """If A is a scalar matrix lam*I, return lam, otherwise None."""
    lam = A[0, 0]
    return lam if np.allclose(A, lam * np.eye(A.shape[0])) else None

def main():
    conf, syms = cicy(7669); rng = np.random.default_rng(11)
    W = T.W
    for si in (2, 7):
        s = syms[si - 1]; G = [T.mat(M) for M in s['gens']]; R = [T.rho_of(r) for r in split_top(s['polyact'])]
        V = models(7669, 9)[0]; Ls = [tuple(V[i][a] for i in range(3)) for a in range(5)]
        Cb, Sb = blocks_of(G[0]), blocks_of(G[1])
        base = T.family_basis(G, R)
        Gx = [T.cubic_action(g[0:3, 0:3]) for g in G]; Gz = [T.cubic_action(g[6:9, 6:9]) for g in G]
        Px, Pz = T.char_projectors(Gx), T.char_projectors(Gz)
        def blockmat(Mx, cx, cz, k):
            Ux = np.linalg.svd(Px[cx])[0][:, :k]; Uz = np.linalg.svd(Pz[cz])[0][:, :k]
            return Ux.conj().T @ Mx @ Uz
        gam_rhos = {}
        for a, b in itertools.product(range(3), repeat=2):
            gam_rhos[(a, b)] = np.linalg.matrix_power(R[0], a) @ np.linalg.matrix_power(R[1], b)
        results = []
        for word in itertools.product(itertools.product(range(3), repeat=2), repeat=3):
            # modulo Gamma: fix the first factor's label to (0,0)
            if word[0] != (0, 0) or all(w == (0, 0) for w in word): continue
            gblocks = [np.linalg.matrix_power(Cb[i], word[i][0]) @ np.linalg.matrix_power(Sb[i], word[i][1]) for i in range(3)]
            g = np.zeros((9, 9), dtype=complex)
            for i, B in enumerate(gblocks): g[3 * i:3 * i + 3, 3 * i:3 * i + 3] = B
            # V-parity: commutator of g with each Gamma generator, per factor a scalar w^{e_i}; acts on O(k) by prod w^{e_i k_i}
            ok = True
            for Gg in G:
                ph = []
                for i in range(3):
                    gi, ci = g[3*i:3*i+3, 3*i:3*i+3], Gg[3*i:3*i+3, 3*i:3*i+3]
                    lam = scalar_phase(gi @ ci @ np.linalg.inv(gi) @ np.linalg.inv(ci)); ph.append(lam)
                for k in Ls:
                    if abs(np.prod([ph[i] ** k[i] for i in range(3)]) - 1) > 1e-9: ok = False
            if not ok: results.append((word, 'V-parity fails')); continue
            found = False
            for (ga, gb), c in itertools.product(gam_rhos, range(3)):
                rg = (W ** c) * gam_rhos[(ga, gb)]
                basis = T.family_basis(G + [g], R + [rg])
                if not basis.shape[1]: continue
                found = True
                dets, trip, ranks = [], [], []
                for _ in range(4):
                    cc = (basis @ (rng.normal(size=basis.shape[1]) + 1j * rng.normal(size=basis.shape[1]))).reshape(3, 3, 3, 3)
                    Mx = T.D_matrix(cc); scale = np.linalg.norm(Mx) + 1e-300
                    dets.append(abs(np.linalg.det(blockmat(Mx, (0, 0), (0, 0), 2))) / scale ** 2)
                    trip.append(abs(blockmat(Mx, (0, 1), (0, 1), 1)[0, 0]) / scale)
                    ranks.append(np.linalg.matrix_rank(Mx / scale, 1e-8))
                forced = max(dets) < 1e-10 and min(trip) > 1e-6
                results.append((word, f'rho=(gamma {ga},{gb}) x w^{c}', basis.shape[1], 'PASS' if forced else 'no',
                                f'doublet det max {max(dets):.1e}, triplet min {min(trip):.1e}, ranks {sorted(set(ranks))}'))
            if not found: results.append((word, 'empty covariant family'))
        n_pass = sum(1 for r in results if len(r) > 3 and r[3] == 'PASS')
        n_valid = len({r[0] for r in results if len(r) > 3})
        print(f'sym {si}: candidates {len({r[0] for r in results})}, V-parity fails {sum(1 for r in results if r[1] == "V-parity fails")}, '
              f'with nonempty family {n_valid}, PASS {n_pass}')
        for r in results:
            if len(r) > 3: print('   ', r)

if __name__ == '__main__':
    main()

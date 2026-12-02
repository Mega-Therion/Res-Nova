"""Smoothness of the Clifford-symmetric family, and the symmetry-breaking ("singlet") directions, on CICY 7669.

A. Smoothness (exact, over F_p). The qutrit Clifford symmetry g found in test 3, a phase-gate type element such as
   diag(1, w, 1) on each factor, is rebuilt over F_65521. Then the <Gamma, g>-covariant family is solved for, and a
   random member is certified smooth and Gamma-free with msolve.

B. Breaking directions (numerical, over C).
   - The Gamma-covariant family is 9-dimensional. g acts on it linearly. Its fixed subspace is the symmetric family;
     the other eigen-directions carry a Z3 charge (w or w^2). Those directions are the complex-structure moduli, 4D
     singlets, whose VEVs break g.
   - At a symmetric point v_s: the doublet determinant f vanishes and so does the triplet entry t.
   - Step along a g-charged direction u that is tangent to the Higgs hypersurface (df . u = 0), and correct back onto
     the hypersurface (f = 0).
   - Then check that the triplet is lifted (t != 0) while the doublet block stays at rank 1. That is the "forced, then
     broken" scenario made explicit: g-charged singlet VEVs give the triplets mass, and the Higgs stays light as long
     as the shift stays on f = 0. Moving off f = 0 then generates mu.

Usage: TRIT_DATA=<dir> MSOLVE=<msolve> LD_LIBRARY_PATH=... python3 trit_breaking.py"""
import os, sys, itertools
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import trit_d3 as T
import trit_clifford as C
import trit_locus_fp as F
import fp_certify as fpc
from trit_parse import cicy, models, split_top

W = T.W

def clifford_candidates(G, R, Ls, c):
    """Valid Clifford symmetries g (with rho_g) for shear parameter c, over C (as in trit_clifford)."""
    Cb = [G[0][3*i:3*i+3, 3*i:3*i+3] for i in range(3)]; Sb = [G[1][3*i:3*i+3, 3*i:3*i+3] for i in range(3)]
    per = [[gi / gi[np.unravel_index(np.argmax(abs(gi)), gi.shape)]
            for lam, mu in itertools.product([1, W, W ** 2], repeat=2)
            for gi in C.solve_intertwiner(Cb[i], Sb[i], Cb[i], np.linalg.matrix_power(Cb[i], c) @ Sb[i], lam, mu)] for i in range(3)]
    rho = [ph * Rg / Rg[np.unravel_index(np.argmax(abs(Rg)), Rg.shape)]
           for lam, mu in itertools.product([1, W, W ** 2], repeat=2)
           for Rg in C.solve_intertwiner(R[0], R[1], R[0], np.linalg.matrix_power(R[0], c) @ R[1], lam, mu) for ph in (1, W, W ** 2)]
    out = []
    for choice in itertools.product(*per):
        g = np.zeros((9, 9), dtype=complex)
        for i, gi in enumerate(choice): g[3*i:3*i+3, 3*i:3*i+3] = gi
        ok = True
        for gam, Ag in ((G[0], G[0]), (G[1], np.linalg.matrix_power(G[0], c) @ G[1])):
            sv = []
            for i in range(3):
                sc = C.scalar(g[3*i:3*i+3, 3*i:3*i+3] @ gam[3*i:3*i+3, 3*i:3*i+3] @ np.linalg.inv(g[3*i:3*i+3, 3*i:3*i+3]) @ np.linalg.inv(Ag[3*i:3*i+3, 3*i:3*i+3]))
                if sc is None: ok = False; break
                sv.append(sc)
            if not ok: break
            if any(abs(np.prod([sv[i] ** k[i] for i in range(3)]) - 1) > 1e-8 for k in Ls): ok = False
        if not ok: continue
        for Rg in rho:
            b = T.family_basis(G + [g], R + [Rg])
            if b.shape[1] >= 5:
                out.append((g, Rg, b))
                break
    return out

def to_fp(M):
    """Map a complex matrix whose nonzero entries are cube roots of unity into F_p."""
    out = np.zeros(M.shape, dtype=np.int64)
    for idx, x in np.ndenumerate(M):
        if abs(x) < 1e-9: continue
        k = round(np.angle(x) / (2 * np.pi / 3)) % 3
        assert abs(x - W ** k) < 1e-6, x
        out[idx] = pow(F.w3, k, F.P)
    return out

def main():
    conf, syms = cicy(7669); rng = np.random.default_rng(21)
    s = syms[1]; G = [T.mat(M) for M in s['gens']]; R = [T.rho_of(r) for r in split_top(s['polyact'])]
    V = models(7669, 9)[0]; Ls = [tuple(V[i][a] for i in range(3)) for a in range(5)]
    cands = clifford_candidates(G, R, Ls, 1)
    print(f'valid Clifford symmetries (c=1) with a family of dimension >= 5: {len(cands)}')
    g, Rg, bsym = cands[0]
    # ---------------- A. smoothness of the symmetric family, exact over F_p ----------------
    Gp = [F.mat(M) for M in s['gens']]; Rp = [F.rho_of(r) for r in split_top(s['polyact'])]
    gp, Rgp = to_fp(g), to_fp(Rg)
    basis = F.family_basis(Gp + [gp], Rp + [Rgp])
    print('A. symmetric family dimension over F_p:', basis.shape[1])
    for trial in range(2):
        cvec = (basis @ rng.integers(0, F.P, size=basis.shape[1]) % F.P).reshape(3, 3, 3, 3)
        polys = []
        for j in range(3):
            f = {}
            for a, b, gg in itertools.product(range(3), repeat=3):
                if cvec[j, a, b, gg]:
                    e = [0] * 9; e[a] += 1; e[3 + b] += 1; e[6 + gg] += 1; f[tuple(e)] = int(cvec[j, a, b, gg])
            polys.append(f)
        free = True
        for a, b in itertools.product(range(3), repeat=2):
            if (a, b) == (0, 0): continue
            gm = np.eye(9, dtype=np.int64)
            for _ in range(a): gm = F.mm(gm, Gp[0])
            for _ in range(b): gm = F.mm(gm, Gp[1])
            per = []
            for i in range(3):
                Bk = gm[3*i:3*i+3, 3*i:3*i+3]; sc = int(F.mm(F.mm(Bk, Bk), Bk)[0, 0])
                cands_l = [x for x in range(1, F.P) if pow(x, 3, F.P) == sc]
                lines = []
                for lam in cands_l:
                    N = F.nullspace_mod((Bk - lam * np.eye(3, dtype=np.int64)) % F.P)
                    for k in range(N.shape[1]): lines.append(N[:, k])
                per.append(lines)
            for pt in itertools.product(*per):
                sub = {}
                for i, vec in enumerate(pt):
                    for r in range(3): sub[3 * i + r] = int(vec[r])
                if all(not fpc.restrict(f, sub) for f in polys): free = False
        Gobj = type('G', (), {})(); Gobj.slices = [[0, 1, 2], [3, 4, 5], [6, 7, 8]]; Gobj.nvar = 9
        smooth, _, det = fpc.check_member(Gobj, polys, [])
        print(f'   member {trial}: smooth={smooth}, Gamma-free={free} {det if det else ""}')
    # ---------------- B. breaking directions, numerical ----------------
    B9 = T.family_basis(G, R)                      # Gamma family, 81 x 9
    Px = T.char_projectors([T.cubic_action(x[0:3, 0:3]) for x in G]); Pz = T.char_projectors([T.cubic_action(x[6:9, 6:9]) for x in G])
    Ux = {k: np.linalg.svd(v)[0][:, :int(round(np.trace(v).real))] for k, v in Px.items()}
    Uz = {k: np.linalg.svd(v)[0][:, :int(round(np.trace(v).real))] for k, v in Pz.items()}
    def M_of(v): return T.D_matrix((B9 @ v).reshape(3, 3, 3, 3))
    def f(v): return np.linalg.det(Ux[(0, 0)].conj().T @ M_of(v) @ Uz[(0, 0)])
    def t(v): return (Ux[(0, 1)].conj().T @ M_of(v) @ Uz[(0, 1)])[0, 0]
    # action of g on the Gamma family: p -> rho_g^-1 (p o g)
    def act(cvec):
        c4 = cvec.reshape(3, 3, 3, 3)
        lhs = np.stack([T.act_tensor(c4[j], g) for j in range(3)])
        return np.einsum('jk,kabg->jabg', np.linalg.inv(Rg), lhs).reshape(81)
    Ag = np.linalg.lstsq(B9, np.stack([act(B9[:, k]) for k in range(9)], 1), rcond=None)[0]
    ev = np.linalg.eigvals(Ag)
    charges = [round(np.angle(e) / (2 * np.pi / 3)) % 3 for e in ev]
    print('B. Z3 charges of the 9 complex-structure directions under g:', sorted(charges),
          f'(fixed: {charges.count(0)}, charged: {9 - charges.count(0)})')
    # symmetric point
    vs = np.linalg.lstsq(B9, bsym @ (rng.normal(size=bsym.shape[1]) + 1j * rng.normal(size=bsym.shape[1])), rcond=None)[0]
    scale = np.linalg.norm(M_of(vs))
    print(f'   at a symmetric point: |f| = {abs(f(vs)) / scale ** 2:.1e}, |t| = {abs(t(vs)) / scale:.1e}, rank {np.linalg.matrix_rank(M_of(vs) / scale, 1e-8)}')
    # charged directions: eigenvectors of Ag with eigenvalue != 1
    w_, vecs = np.linalg.eig(Ag); charged = [vecs[:, k] for k in range(9) if abs(w_[k] - 1) > 1e-6]
    h = 1e-6
    def grad(fun, v): return np.array([(fun(v + h * np.eye(9)[k]) - fun(v - h * np.eye(9)[k])) / (2 * h) for k in range(9)])
    gf = grad(f, vs)
    for eps in (1e-2, 3e-2):
        u = sum((rng.normal() + 1j * rng.normal()) * cv for cv in charged)
        u = u - (gf @ u) / (gf @ np.conj(gf)) * np.conj(gf) if np.linalg.norm(gf) > 1e-12 else u   # tangent to f = 0
        v = vs + eps * np.linalg.norm(vs) * u / np.linalg.norm(u)
        # correct onto f = 0 along the gradient direction (Newton in one complex variable)
        d = np.conj(gf) if np.linalg.norm(gf) > 1e-12 else charged[0]
        for _ in range(30):
            fv = f(v); dfd = (f(v + h * d) - f(v - h * d)) / (2 * h)
            if abs(dfd) < 1e-300: break
            v = v - fv / dfd * d
        Mv = M_of(v); sc = np.linalg.norm(Mv)
        dbl = Ux[(0, 0)].conj().T @ Mv @ Uz[(0, 0)]
        print(f'   broken point (eps={eps}): |f| = {abs(f(v)) / sc ** 2:.1e}, doublet rank {np.linalg.matrix_rank(dbl / sc, 1e-7)}, '
              f'|t| = {abs(t(v)) / sc:.2e} (triplet lifted: {abs(t(v)) / sc > 1e-6}), total rank {np.linalg.matrix_rank(Mv / sc, 1e-7)}')

if __name__ == '__main__':
    main()

"""PREREG_TRIT_MU.md, test 1: certify that the 7669 Higgs locus contains smooth, Gamma-free members.

Everything is exact, over F_p with p = 65521. This p is 1 mod 3, so omega lies in F_p.
1. Find the Gamma-covariant family of triples (p1, p2, p3) by Gaussian elimination mod p.
2. Build the d3 Higgs mass matrix M (the coefficients of D = det dp_j/dy_beta). Block-diagonalise it in joint
   eigenbases of Gamma on x-cubics and z-cubics: M~ = U^-1 M V^-T. The doublet block is x-character (0,0) by
   z-character (0,0); the triplet block for w = (0,1) is x-character (0,1) by z-character (0,1).
3. Along a random line v0 + t v1 in the family, det(doublet block) is a polynomial in t of degree <= 6. Find its roots
   in F_p.
4. At a root, check that the triplet block is nonzero and the total rank is 9. Then certify X smooth (fp_certify.py)
   and Gamma-free (no point of X lies on any Fix(gamma), gamma != 1).
A smooth, free member over F_p implies the same for the member over Q and for the generic member of the locus over C.

Usage: TRIT_DATA=<dir> MSOLVE=<path> LD_LIBRARY_PATH=... python3 trit_locus_fp.py"""
import os, sys, itertools
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from trit_parse import cicy, models, split_top
import fp_certify as fpc

P = fpc.P
w3 = next(pow(x, (P - 1) // 3, P) for x in range(2, P) if pow(x, (P - 1) // 3, P) != 1)
VAL = {'0': 0, '1': 1, '-1': P - 1, 'rt[3]': w3, 'rt[3]^2': w3 * w3 % P}

def mat(M): return np.array([[VAL[x.replace(' ', '')] for x in r] for r in M], dtype=np.int64)
def rho_of(s): return np.array([[VAL[x.strip()] for x in r.strip('{} ').split(',')] for r in s.strip('{}').split('}, {')], dtype=np.int64)
def mm(A, B): return (A @ B) % P

def inv_mod(A):
    n = A.shape[0]; M = np.concatenate([A % P, np.eye(n, dtype=np.int64)], 1)
    r = 0
    for c in range(n):
        piv = next(i for i in range(r, n) if M[i, c] % P)
        M[[r, piv]] = M[[piv, r]]; M[r] = M[r] * pow(int(M[r, c]), P - 2, P) % P
        for i in range(n):
            if i != r and M[i, c]: M[i] = (M[i] - M[i, c] * M[r]) % P
        r += 1
    return M[:, n:]

def nullspace_mod(A):
    A = A.copy() % P; rows, cols = A.shape; piv = []; r = 0
    for c in range(cols):
        pr = next((i for i in range(r, rows) if A[i, c]), None)
        if pr is None: continue
        A[[r, pr]] = A[[pr, r]]; A[r] = A[r] * pow(int(A[r, c]), P - 2, P) % P
        for i in range(rows):
            if i != r and A[i, c]: A[i] = (A[i] - A[i, c] * A[r]) % P
        piv.append(c); r += 1
        if r == rows: break
    free = [c for c in range(cols) if c not in piv]; basis = []
    for f in free:
        v = np.zeros(cols, dtype=np.int64); v[f] = 1
        for i, pc in enumerate(piv): v[pc] = (-A[i, f]) % P
        basis.append(v)
    return np.array(basis).T if basis else np.zeros((cols, 0), dtype=np.int64)

def rank_mod(A):
    A = A.copy() % P; rows, cols = A.shape; r = 0
    for c in range(cols):
        pr = next((i for i in range(r, rows) if A[i, c]), None)
        if pr is None: continue
        A[[r, pr]] = A[[pr, r]]; A[r] = A[r] * pow(int(A[r, c]), P - 2, P) % P
        for i in range(rows):
            if i != r and A[i, c]: A[i] = (A[i] - A[i, c] * A[r]) % P
        r += 1
        if r == rows: break
    return r

def act_tensor(c, M):
    Mx, My, Mz = M[0:3, 0:3], M[3:6, 3:6], M[6:9, 6:9]
    out = np.zeros((3, 3, 3), dtype=np.int64)
    for a, b, g in itertools.product(range(3), repeat=3):
        if c[a, b, g] == 0: continue
        for i, j, k in itertools.product(range(3), repeat=3):
            v = Mx[a, i] * My[b, j] % P * Mz[g, k] % P
            if v: out[i, j, k] = (out[i, j, k] + c[a, b, g] * v) % P
    return out

def family_basis(gens, rhos):
    blocks = []
    for M, R in zip(gens, rhos):
        A = np.zeros((81, 81), dtype=np.int64)
        for idx in range(81):
            c = np.zeros(81, dtype=np.int64); c[idx] = 1; c = c.reshape(3, 3, 3, 3)
            lhs = np.stack([act_tensor(c[j], M) for j in range(3)])
            rhs = np.einsum('jk,kabg->jabg', R, c) % P
            A[:, idx] = ((lhs - rhs) % P).reshape(81)
        blocks.append(A)
    return nullspace_mod(np.vstack(blocks))

MONOS = [m for m in itertools.product(range(4), repeat=3) if sum(m) == 3]

def D_matrix(c):
    B = np.einsum('jabg->jbag', c) % P
    Mx = np.zeros((10, 10), dtype=np.int64)
    for perm in itertools.permutations(range(3)):
        sgn = 1 if sum(1 for i in range(3) for j in range(i + 1, 3) if perm[i] > perm[j]) % 2 == 0 else P - 1
        for a1, a2, a3, g1, g2, g3 in itertools.product(range(3), repeat=6):
            v = B[0, perm[0], a1, g1] * B[1, perm[1], a2, g2] % P * B[2, perm[2], a3, g3] % P
            if v:
                mx = [0, 0, 0]; mz = [0, 0, 0]
                for a in (a1, a2, a3): mx[a] += 1
                for g in (g1, g2, g3): mz[g] += 1
                i, j = MONOS.index(tuple(mx)), MONOS.index(tuple(mz))
                Mx[i, j] = (Mx[i, j] + sgn * v) % P
    return Mx

def cubic_action(M3):
    A = np.zeros((10, 10), dtype=np.int64)
    for i, m in enumerate(MONOS):
        poly = {(0, 0, 0): 1}
        for a in range(3):
            for _ in range(m[a]):
                new = {}
                for e, v in poly.items():
                    for b in range(3):
                        if M3[a, b]:
                            e2 = list(e); e2[b] += 1; new[tuple(e2)] = (new.get(tuple(e2), 0) + v * M3[a, b]) % P
                poly = new
        for e, v in poly.items(): A[MONOS.index(e), i] = (A[MONOS.index(e), i] + v) % P
    return A

def joint_eigenbasis(A1, A2):
    """Columns: joint eigenvectors of two commuting order-3 actions; returns (U, list of characters (c1, c2))."""
    cols, chars = [], []
    for c1, c2 in itertools.product(range(3), repeat=2):
        lam1, lam2 = pow(w3, c1, P), pow(w3, c2, P)
        N = nullspace_mod(np.vstack([(A1 - lam1 * np.eye(10, dtype=np.int64)) % P, (A2 - lam2 * np.eye(10, dtype=np.int64)) % P]))
        for k in range(N.shape[1]): cols.append(N[:, k]); chars.append((c1, c2))
    return np.array(cols).T, chars

def main():
    conf, syms = cicy(7669); rng = np.random.default_rng(5)
    s = syms[1]; G = [mat(M) for M in s['gens']]; R = [rho_of(r) for r in split_top(s['polyact'])]
    basis = family_basis(G, R); print('family dimension over F_p:', basis.shape[1])
    U, cx = joint_eigenbasis(cubic_action(G[0][0:3, 0:3]), cubic_action(G[1][0:3, 0:3]))
    V, cz = joint_eigenbasis(cubic_action(G[0][6:9, 6:9]), cubic_action(G[1][6:9, 6:9]))
    assert U.shape[1] == 10 and V.shape[1] == 10, (U.shape, V.shape)
    Ui, ViT = inv_mod(U), inv_mod(V).T % P
    def blocks(c):
        Mt = mm(mm(Ui, D_matrix(c)), ViT)
        dx = [i for i, ch in enumerate(cx) if ch == (0, 0)]; dz = [j for j, ch in enumerate(cz) if ch == (0, 0)]
        tx = [i for i, ch in enumerate(cx) if ch == (0, 1)]; tz = [j for j, ch in enumerate(cz) if ch == (0, 2)]   # U^-1 M V^-T pairs x-char c with z-char -c
        return Mt, Mt[np.ix_(dx, dz)], Mt[np.ix_(tx, tz)]
    def det2(B): return (B[0, 0] * B[1, 1] - B[0, 1] * B[1, 0]) % P
    for attempt in range(40):
        v0 = rng.integers(0, P, size=basis.shape[1]); v1 = rng.integers(0, P, size=basis.shape[1])
        ts = list(range(1, 8)); vals = []
        for t in ts:
            c = (basis @ ((v0 + t * v1) % P) % P).reshape(3, 3, 3, 3); vals.append(det2(blocks(c)[1]))
        # interpolate the degree-6 polynomial and scan F_p for roots
        Vm = np.array([[pow(t, k, P) for k in range(7)] for t in ts], dtype=np.int64)
        coef = mm(inv_mod(Vm), np.array(vals, dtype=np.int64).reshape(-1, 1)).ravel()
        tt = np.arange(P, dtype=np.int64); acc = np.zeros(P, dtype=np.int64)
        for k in range(6, -1, -1): acc = (acc * tt + coef[k]) % P
        roots = np.nonzero(acc == 0)[0]
        if len(roots) == 0: continue
        t = int(roots[0]); c = (basis @ ((v0 + t * v1) % P) % P).reshape(3, 3, 3, 3)
        Mt, Bd, Bt = blocks(c)
        print(f'locus point found (attempt {attempt}): doublet det {det2(Bd)}, doublet rank {rank_mod(Bd)}, '
              f'triplet entry {int(Bt[0, 0])}, total rank {rank_mod(Mt)}')
        # polynomials as dicts over the 9 coordinates
        polys = []
        for j in range(3):
            f = {}
            for a, b, g in itertools.product(range(3), repeat=3):
                if c[j, a, b, g]:
                    e = [0] * 9; e[a] += 1; e[3 + b] += 1; e[6 + g] += 1; f[tuple(e)] = int(c[j, a, b, g])
            polys.append(f)
        # Gamma-freeness: fixed points of every gamma != 1 are products of eigenlines on each P^2
        free = True
        for a, b in itertools.product(range(3), repeat=2):
            if (a, b) == (0, 0): continue
            g = np.eye(9, dtype=np.int64)
            for _ in range(a): g = mm(g, G[0])
            for _ in range(b): g = mm(g, G[1])
            per = []
            for i in range(3):
                Bk = g[3 * i:3 * i + 3, 3 * i:3 * i + 3]; lines = []
                cube = mm(mm(Bk, Bk), Bk); sc = int(cube[0, 0])   # gamma^3 is a scalar on each factor
                cands = [x for x in range(1, P) if pow(x, 3, P) == sc] if sc != 1 else [1, w3, w3 * w3 % P]
                for lam in cands:
                    N = nullspace_mod((Bk - lam * np.eye(3, dtype=np.int64)) % P)
                    for k in range(N.shape[1]): lines.append(N[:, k])
                per.append(lines)
            for pt in itertools.product(*per):
                sub = {}
                for i, vec in enumerate(pt):
                    for r in range(3): sub[3 * i + r] = int(vec[r])
                if all(not fpc.restrict(f, sub) for f in polys): free = False
        Gobj = type('G', (), {})(); Gobj.slices = [[0, 1, 2], [3, 4, 5], [6, 7, 8]]; Gobj.nvar = 9
        smooth, _, det = fpc.check_member(Gobj, polys, [])
        print(f'X at this locus point: smooth={smooth}, Gamma-free={free} {det if det else ""}')
        return
    print('no F_p root found on 40 random lines')

if __name__ == '__main__':
    main()

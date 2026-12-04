#!/usr/bin/env python3
"""Bundle I quartic form Q: ranks of top (2) and mu (3) blocks.

Q(s,s') = <S45^v, m3(s, S45, s')> for s,s' in H^1(X, L[4]-L[3]) (the five
S54 states) and S45 the unique H^1(X, L[3]-L[4]) class. Computed in the
Koszul dga on the ambient product of projective spaces: terms are ambient
monomial classes (a,S); differential = multiplication by the equations p_j
(the only differential these bundles admit; dims cross-checked against the
singlet spectrum). Cup = wedge of Koszul indices (zero on overlap) times
monomial multiplication. m3 via cochain homotopies in the same complex.
Linear algebra over F_65521.

Blocks: per lift g in {g1,g2}, S54 states split by g-phase; mu block is the
phase pairing with S45 into mu (g1: '-', g2: '+'), top block the other.
"""
import os, sys, itertools, collections, json
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import z4r_screen as zs
import bundle1_singlets as bs

P = 65521
HERE = os.path.dirname(os.path.abspath(__file__))
SCRATCH = os.environ.get('ZN_SCRATCH', os.path.join(HERE, 'zn_scratch'))


def ksub(a, b): return tuple(x - y for x, y in zip(a, b))


def wedge_sign(S1, S2):
    if set(S1) & set(S2): return None
    inv = sum(1 for i in S1 for j in S2 if i > j)
    return -1 if inv % 2 else 1


class Complex:
    """H^*(X, O(kvec)) via the Koszul complex. Terms keyed (S, a); degree
    n = t - s. Optionally restricted to one g-sector (phase) -- d preserves
    sectors so a filtered complex is still a complex."""

    def __init__(self, G, kvec, keep=None):
        self.G, self.kvec = G, kvec
        self.by_deg = collections.defaultdict(list)
        self.pos = {}
        for s in range(G.K + 1):
            for S in itertools.combinations(range(G.K), s):
                t, B = bs.basis(G, kvec, S)
                if t is None: continue
                n = t - s
                for a in B:
                    if keep is not None and not keep(a, S): continue
                    self.by_deg[n].append((S, a))
        for n in self.by_deg:
            self.by_deg[n].sort(key=lambda x: (x[0], x[1]))
            for i, key in enumerate(self.by_deg[n]):
                self.pos[key] = (n, i)
        self.sizes = {n: len(v) for n, v in self.by_deg.items()}

    def boundary(self, ps, n):
        """D_n: C^n -> C^{n+1} dense mod P. Columns = C^n basis."""
        src = self.by_deg.get(n, [])
        tgt = self.by_deg.get(n + 1, [])
        tidx = {key: i for i, key in enumerate(tgt)}
        M = np.zeros((len(tgt), len(src)), dtype=np.int64)
        for c, (S, a) in enumerate(src):
            for posi, j in enumerate(S):
                Sp = tuple(x for x in S if x != j)
                sgn = -1 if posi % 2 else 1
                for mo, co in ps[j].items():
                    b = tuple(x + y for x, y in zip(a, mo))
                    ti = tidx.get((Sp, b))
                    if ti is None: continue
                    M[ti, c] = (M[ti, c] + sgn * co) % P
        return M


def rank_mod_np(M):
    M = np.array(M, dtype=np.int64, copy=True) % P
    rows, cols = M.shape
    r = 0
    for c in range(cols):
        p = next((i for i in range(r, rows) if M[i, c] % P), None)
        if p is None: continue
        M[[r, p]] = M[[p, r]]
        M[r] = M[r] * pow(int(M[r, c]), P - 2, P) % P
        nz = np.nonzero(M[:, c])[0]
        for i in nz:
            if i != r: M[i] = (M[i] - M[i, c] * M[r]) % P
        r += 1
        if r == rows: break
    return r


def nullspace_basis(A):
    A = np.array(A, dtype=np.int64, copy=True) % P
    m, n = A.shape
    M = A.copy(); r = 0; piv = []
    for c in range(n):
        p = next((i for i in range(r, m) if M[i, c] % P), None)
        if p is None: continue
        M[[r, p]] = M[[p, r]]
        M[r] = M[r] * pow(int(M[r, c]), P - 2, P) % P
        for i in range(m):
            if i != r and M[i, c] % P:
                M[i] = (M[i] - M[i, c] * M[r]) % P
        piv.append(c); r += 1
        if r == m: break
    free = [c for c in range(n) if c not in piv]
    out = []
    for f in free:
        x = np.zeros(n, dtype=np.int64); x[f] = 1
        for row, c in enumerate(piv):
            x[c] = (-M[row, f]) % P
        out.append(x)
    return out


def quotient_basis(C, ps, n):
    """Cocycle representatives of a basis of H^n = ker D_n / im D_{n-1}."""
    Dn = C.boundary(ps, n)
    Dm = C.boundary(ps, n - 1) if (n - 1) in C.sizes or True else None
    ker = nullspace_basis(Dn)
    if not ker: return []
    if Dm is not None and Dm.size:
        cur = Dm.copy()
        rc = rank_mod_np(cur)
        chosen = []
        for v in ker:
            M = np.concatenate([cur, v.reshape(-1, 1)], axis=1)
            rn = rank_mod_np(M)
            if rn > rc:
                chosen.append(v); cur = M; rc = rn
        return chosen
    return ker


def rref_solve(A, b):
    A = np.array(A, dtype=np.int64, copy=True) % P
    m, n = A.shape
    M = np.concatenate([A, np.asarray(b, dtype=np.int64).reshape(-1, 1) % P], axis=1)
    r = 0; piv = []
    for c in range(n):
        p = next((i for i in range(r, m) if M[i, c] % P), None)
        if p is None: continue
        M[[r, p]] = M[[p, r]]
        M[r] = M[r] * pow(int(M[r, c]), P - 2, P) % P
        for i in range(m):
            if i != r and M[i, c] % P:
                M[i] = (M[i] - M[i, c] * M[r]) % P
        piv.append(c); r += 1
        if r == m: break
    for i in range(r, m):
        if M[i, n] % P: return None
    x = np.zeros(n, dtype=np.int64)
    for row, c in enumerate(piv): x[c] = M[row, n] % P
    return x


def cup(C1, C2, C12, v1, v2, n1, n2):
    """Cup product of dense cochains -> dict idx->coeff over C12.by_deg[n1+n2]."""
    out = collections.Counter()
    l1, l2 = C1.by_deg.get(n1, []), C2.by_deg.get(n2, [])
    for i, x in enumerate(v1):
        if not x: continue
        S1, a1 = l1[i]
        for j, y in enumerate(v2):
            if not y: continue
            S2, a2 = l2[j]
            sg = wedge_sign(S1, S2)
            if sg is None: continue
            Su = tuple(sorted(set(S1) | set(S2)))
            au = tuple(p + q for p, q in zip(a1, a2))
            q = C12.pos.get((Su, au))
            if q is None or q[0] != n1 + n2: continue
            out[q[1]] = (out[q[1]] + sg * int(x) * int(y)) % P
    return out


def dense(d, n):
    v = np.zeros(n, dtype=np.int64)
    for i, x in d.items(): v[i] = x % P
    return v


def sector_of(G, u, tw, a, S):
    return (zs.add_char(G.gchar(a, S), tw), int(np.dot(u, G.form_of(a, S)) % zs.MOD))


def main():
    cicys, models = zs.load(os.path.join(SCRATCH, 'aglp_db', 'sms202.m'), need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    k45 = ksub(L[3], L[4]); k54 = ksub(L[4], L[3]); kO = (0,) * 5
    tw = zs.add_char(zs.eq_twist(rec, 3), zs.eq_twist(rec, 4))
    print('k45', k45, 'k54', k54, 'tw', tw)

    # full complexes (member-independent)
    C45, C54, CO = Complex(G, k45), Complex(G, k54), Complex(G, kO)
    print('sizes: C45', C45.sizes, '| C54', C54.sizes, '| CO', CO.sizes)

    G1 = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    G2 = np.array([2, 2, 0, 0, 0, 0, 2, 2, 2, 0, 2, 0, 0])
    # g-allowed S54 phases for mu / top per lift (from RESULTS_BUNDLE1_VACUUM L4)
    lifts = {
        'g1': {'u': G1, 's45_phase': 0, 'mu_phase': 2, 'top_phase': 0},
        'g2': {'u': G2, 's45_phase': 2, 'mu_phase': 0, 'top_phase': 2},
    }

    rng = np.random.default_rng(2026)
    out = {}
    for lname, cfg in lifts.items():
        u = cfg['u']
        for trial in range(2):
            ps = bs.polys(G, u, rng, gsym=True)
            # sector-filtered complexes for the states
            keep = lambda ph: (lambda a, S: sector_of(G, u, tw, a, S)[1] == ph
                               and sector_of(G, u, tw, a, S)[0] == (0,) * len(G.gam))
            C45s = Complex(G, k45, keep(cfg['s45_phase']))
            C54mu = Complex(G, k54, keep(cfg['mu_phase']))
            C54top = Complex(G, k54, keep(cfg['top_phase']))
            h45 = quotient_basis(C45s, ps, 1)
            h54mu = quotient_basis(C54mu, ps, 1)
            h54top = quotient_basis(C54top, ps, 1)
            print(f'{lname} t{trial}: dim H1 S45(sec{cfg["s45_phase"]})={len(h45)} '
                  f'mu(sec{cfg["mu_phase"]})={len(h54mu)} top(sec{cfg["top_phase"]})={len(h54top)}')
            # sanity: full H1 dims on unfiltered complexes
            if trial == 0:
                print('   full H1 dims:', len(quotient_basis(C45, ps, 1)),
                      len(quotient_basis(C54, ps, 1)))
            if len(h45) != 1 or len(h54mu) + len(h54top) != 5:
                print('   !! sector dims off'); continue
            h3 = quotient_basis(CO, ps, 3)
            if len(h3) != 1:
                print('   !! dim H3(O_X) =', len(h3)); continue
            h3v = h3[0]
            D1O = CO.boundary(ps, 1); D2O = CO.boundary(ps, 2)
            A_pair = np.concatenate([D2O, h3v.reshape(-1, 1)], axis=1)

            def Qblock(h54list):
                Q = np.zeros((len(h54list), len(h54list)), dtype=np.int64)
                for si, sv in enumerate(h54list):
                    for sj, tv in enumerate(h54list):
                        # p1 = sv . S45 in CO deg2 ; p2 = S45 . tv
                        p1 = cup(C54mu if h54list is h54mu else C54top, C45s, CO, sv, h45[0], 1, 1)
                        p2 = cup(C45s, C54mu if h54list is h54mu else C54top, CO, h45[0], tv, 1, 1)
                        p1v = dense(p1, CO.sizes.get(2, 0)); p2v = dense(p2, CO.sizes.get(2, 0))
                        U = rref_solve(D1O, p1v); V = rref_solve(D1O, p2v)
                        if U is None or V is None:
                            Q[si, sj] = -1; continue
                        Csrc = C54mu if h54list is h54mu else C54top
                        m3a = cup(Csrc, CO, C54, sv, U, 1, 1)
                        m3b = cup(CO, Csrc, C54, V, tv, 1, 1)
                        m3 = collections.Counter()
                        for d in (m3a, m3b):
                            for i, x in d.items(): m3[i] = (m3[i] + x) % P
                        q = cup(C54, C45s, CO, dense(m3, C54.sizes.get(2, 0)), h45[0], 2, 1)
                        qv = dense(q, CO.sizes.get(3, 0))
                        y = rref_solve(A_pair, qv)
                        Q[si, sj] = int(y[-1]) % P if y is not None else -2
                return Q

            Qmu = Qblock(h54mu); Qtop = Qblock(h54top)
            rmu, rtop = rank_mod_np(Qmu), rank_mod_np(Qtop)
            print(f'   Q_mu rank {rmu}/{Qmu.shape[0]}  Q_top rank {rtop}/{Qtop.shape[0]}')
            print('   Q_mu=\n', Qmu, '\n   Q_top=\n', Qtop)
            out[f'{lname}_t{trial}'] = {'Qmu': Qmu.tolist(), 'Qtop': Qtop.tolist(),
                                        'rank_mu': int(rmu), 'rank_top': int(rtop)}
    json.dump(out, open(os.path.join(HERE, 'BUNDLE1_QUARTIC_Q.json'), 'w'), indent=2)
    print('wrote BUNDLE1_QUARTIC_Q.json')


if __name__ == '__main__':
    main()

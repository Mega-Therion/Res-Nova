"""Bundle I (CICY 6890/1, AGLP model 14): g-parity of every bundle-modulus singlet S_ab = H^1(X, L_a (x) L_b^*), at
the g-symmetric complex structure.

- Rigid pairs (no Koszul differential can act): the states are read straight off the E1 page, sector by sector.
- Non-rigid pair (4,5): the database leaves the counts as 11 - rk and 15 - rk, where rk is the rank of one d1 map.
  Here d1 is built explicitly (multiplication by p_j on Laurent-monomial bases of the ambient top cohomology) and its
  rank is taken exactly over F_65521:
  - at a random g-symmetric, Gamma-covariant member;
  - for comparison, at a random Gamma-covariant member.
  The rank is taken per sector (Gamma character, g-phase).
- S_ba = H^2(L_a (x) L_b^*)^* by Serre duality, with phase w - r (w = -lambda_Omega exponent), as the screen does for
  H_u.

Usage: ZN_SCRATCH=<dir holding aglp_db/sms202.m> python3 bundle1_singlets.py"""
import os, sys, itertools, collections
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import z4r_screen as zs
from e1_rigidity import e1_page, rigid

P = 65521
G1 = [0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0]          # g = r3 r4 (the certified non-R element, mod 4)
G2 = [2, 2, 0, 0, 0, 0, 2, 2, 2, 0, 2, 0, 0]          # the second passing element on 6890/1

def rank_mod(M):
    M = M.copy() % P; r = 0; rows, cols = M.shape
    for c in range(cols):
        piv = next((i for i in range(r, rows) if M[i, c]), None)
        if piv is None: continue
        M[[r, piv]] = M[[piv, r]]
        M[r] = M[r] * pow(int(M[r, c]), P - 2, P) % P
        nz = np.nonzero(M[:, c])[0]
        for i in nz:
            if i != r: M[i] = (M[i] - M[i, c] * M[r]) % P
        r += 1
        if r == rows: break
    return r

def basis(G, kvec, S):
    """Laurent-monomial basis of H^*(A, O(kvec - sum_{j in S} q_j)): (degree t, list of exponent tuples)."""
    kk = [kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m)]
    per = []; t = 0
    for i, sl in enumerate(G.slices):
        res = zs.pn_monomials(G.dims[i], kk[i])
        if res is None: return None, []
        t += res[0]; per.append((sl, res[1]))
    out = []
    for combo in itertools.product(*[p[1] for p in per]):
        a = [0] * G.nvar
        for (sl, _), ex in zip(per, combo):
            for v, x in zip(sl, ex): a[v] = x
        out.append(tuple(a))
    return t, out

def sector(G, u, tw, a, S):
    return (zs.add_char(G.gchar(a, S), tw), int(np.dot(u, G.form_of(a, S)) % zs.MOD))

def polys(G, u, rng, gsym):
    """Random Gamma-covariant p_j (dict monomial -> coeff mod P); if gsym, only monomials of g-phase u[nE + j]."""
    out = []
    for j in range(G.K):
        f = {}
        for mo in G.monos[j]:
            ph = sum(u[G.col[v]] * mo[v] for v in G.evars) % zs.MOD
            if gsym and ph != u[G.nE + j] % zs.MOD: continue
            f[tuple(mo)] = int(rng.integers(1, P))
        out.append(f)
    return out

def sector_dims(G, u, tw, kvec):
    """{(s, t): Counter(sector -> dim)} over the Koszul E1 page."""
    pg = collections.defaultdict(collections.Counter)
    for s in range(G.K + 1):
        for S in itertools.combinations(range(G.K), s):
            t, B = basis(G, kvec, S)
            for a in B: pg[(s, t)][sector(G, u, tw, a, S)] += 1
    return pg

def d1_ranks(G, u, tw, kvec, s_src, t, ps, use_g=True):
    """Rank per sector of d1: E1^{-s_src, t} -> E1^{-(s_src - 1), t}, built from the polynomials ps. A generic member
    does not commute with g, so with use_g=False the sectors are Gamma characters only (g-phase reported as None)."""
    src = [(S, a) for S in itertools.combinations(range(G.K), s_src) for a in basis(G, kvec, S)[1] if basis(G, kvec, S)[0] == t]
    tgt = [(S, a) for S in itertools.combinations(range(G.K), s_src - 1) for a in basis(G, kvec, S)[1] if basis(G, kvec, S)[0] == t]
    tidx = {x: i for i, x in enumerate(tgt)}
    M = np.zeros((len(tgt), len(src)), dtype=np.int64)
    for c, (S, a) in enumerate(src):
        for pos, j in enumerate(S):
            Sp = tuple(x for x in S if x != j); sign = -1 if pos % 2 else 1
            for mo, co in ps[j].items():
                b = tuple(x + y for x, y in zip(a, mo))
                key = (Sp, b)
                if key in tidx: M[tidx[key], c] = (M[tidx[key], c] + sign * co) % P
    sec_of = (lambda a, S: sector(G, u, tw, a, S)) if use_g else (lambda a, S: (sector(G, u, tw, a, S)[0], None))
    ssec = [sec_of(a, S) for S, a in src]; tsec = [sec_of(a, S) for S, a in tgt]
    for r, c in zip(*np.nonzero(M)): assert ssec[c] == tsec[r], 'd1 mixes sectors'
    out = {}
    for sec in set(ssec) | set(tsec):
        rr = [i for i, x in enumerate(tsec) if x == sec]; cc = [i for i, x in enumerate(ssec) if x == sec]
        rk = rank_mod(M[np.ix_(rr, cc)]) if rr and cc else 0
        out[sec] = (len(cc), len(rr), rk)
    return out

def main():
    zs.set_mod(4)
    cicys, models = zs.load(os.environ['ZN_SCRATCH'] + '/aglp_db/sms202.m', need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    print('ambient dims', G.dims, ' K =', G.K, ' bundles', L)
    rng = np.random.default_rng(2026); tables = {}
    for name, u in (('g1 = r3 r4', G1), ('g2', G2)):
        u = np.array(u); om = int(np.dot(u, G.omega_form()) % 4); w = (-om) % 4
        print(f'\n=== {name}: lambda_Omega exponent {om} (mod 4) ===')
        table = {}
        for a in range(5):
            for b in range(5):
                if a >= b: continue
                k = tuple(x - y for x, y in zip(L[a], L[b])); tw = zs.add_char(zs.eq_twist(rec, a), zs.eq_twist(rec, b))
                pg = sector_dims(G, u, tw, k); flat = {st: sum(c.values()) for st, c in pg.items() if sum(c.values())}
                inv = lambda st: {ph: n for (gc, ph), n in pg.get(st, {}).items() if gc == (0,) and n}
                if rigid(flat):
                    h1 = collections.Counter(); h2 = collections.Counter()
                    for (s, t), c in pg.items():
                        for (gc, ph), n in c.items():
                            if gc != (0,) or not n: continue
                            if t - s == 1: h1[ph] += n
                            if t - s == 2: h2[(w - ph) % 4] += n
                    note = 'rigid'
                else:
                    links = [((s1, t1), (s2, t2)) for (s1, t1) in flat for (s2, t2) in flat if s1 - s2 >= 1 and t2 == t1 - (s1 - s2) + 1]
                    assert len(links) == 1 and links[0][0][0] - links[0][1][0] == 1, f'needs more than one d1: {links}'
                    (s1, t1), (s2, t2) = links[0]
                    res = {}
                    for lab, gsym in (('g-symmetric', True), ('generic', False)):
                        ps = polys(G, u, rng, gsym); rk = d1_ranks(G, u, tw, k, s1, t1, ps, use_g=gsym)
                        res[lab] = rk
                    h1 = collections.Counter(); h2 = collections.Counter()
                    for (s, t), c in pg.items():                         # entries not touched by the d1
                        if (s, t) in ((s1, t1), (s2, t2)): continue
                        for (gc, ph), n in c.items():
                            if gc == (0,) and n:
                                if t - s == 1: h1[ph] += n
                                if t - s == 2: h2[(w - ph) % 4] += n
                    for (gc, ph), (ns, nt, rk) in res['g-symmetric'].items():
                        if gc != (0,): continue
                        for deg, n in ((t1 - s1, ns - rk), (t2 - s2, nt - rk)):   # ker -> H^{t1-s1}, coker -> H^{t2-s2}
                            if deg == 1: h1[ph] += n
                            if deg == 2: h2[(w - ph) % 4] += n
                    gen = sum(rk for (gc, ph), (ns, nt, rk) in res['generic'].items() if gc == (0,))
                    sym = sum(rk for (gc, ph), (ns, nt, rk) in res['g-symmetric'].items() if gc == (0,))
                    dims = {sec: v[:2] for sec, v in res['g-symmetric'].items() if sec[0] == (0,)}
                    note = f'd1 E1{(s1, t1)} -> E1{(s2, t2)}; Gamma-inv (source, target) dims by g-phase {dims}; rank generic {gen}, g-symmetric {sym}'
                par = lambda c: {('+' if ph == 0 else '-' if ph == 2 else ph): n for ph, n in sorted(c.items()) if n}
                table[(a, b)] = (dict(h1), dict(h2))
                print(f'  S{a+1}{b+1}: {par(h1) or "-"}   S{b+1}{a+1}: {par(h2) or "-"}   [{note}]')
        tables[name] = (u, w, table)
    return G, rec, tables

# ---------------- charged fields, operators, vacuum branches ----------------
def charged(G, rec, u):
    """g-phases (mod 4) of Q_a, u_a (1-based a), H_u, H_d, as in zn_validation/charges.py."""
    C, H, info = zs.model_components(G, rec); w = (-int(np.dot(u, G.omega_form()))) % 4
    def st(cf, sign):
        c = collections.Counter()
        for f, m in cf.items(): c[int(np.dot(u, f) % 4)] += m
        return sorted(r for r, m in c.items() for _ in range(abs(m)) if (m < 0) == (sign < 0) and m)
    Q = {a + 1: st(cf, -1) for a, cf in C['Q'].items()}; U = {a + 1: st(cf, -1) for a, cf in C['U'].items()}
    Hd = st(C['D'][H], -1); Hu = [(w - r) % 4 for r in st(C['D'][H], +1)]
    return Q, U, Hu, Hd, (H[0] + 1, H[1] + 1)

def neutral_cycles(species):
    """Simple directed cycles of the singlet charge graph (edge a->b for each S_ab with states): the generators of the
    U(1)-neutral singlet monomials."""
    edges = {(a, b) for (a, b), n in species.items() if n}; out = set()
    def walk(path):
        for (x, y) in edges:
            if x != path[-1]: continue
            if y == path[0]: out.add(tuple(path))
            elif y not in path and y > path[0]: walk(path + [y])
    for a in range(1, 6): walk([a])
    return sorted(out, key=len)

def triple_intersections(G):
    m = G.m
    def mul(A, B):
        out = {}
        for a, x in A.items():
            for b, y in B.items():
                e = tuple(i + j for i, j in zip(a, b))
                if all(e[i] <= G.dims[i] for i in range(m)): out[e] = out.get(e, 0) + x * y
        return out
    Nc = {tuple([0] * m): 1}
    for qj in G.qs: Nc = mul(Nc, {tuple(1 if i == k else 0 for i in range(m)): qj[k] for k in range(m) if qj[k]})
    d = np.zeros((m, m, m))
    for r, s_, t in itertools.product(range(m), repeat=3):
        e = [0] * m
        for i in (r, s_, t): e[i] += 1
        d[r, s_, t] = mul(Nc, {tuple(e): 1}).get(tuple(G.dims), 0)
    return d

def wall_sides(G, L, c2):
    """Zero-slope point in the (favourable) Kaehler cone, the curve slope(L1)=slope(L2)=slope(L3)=0 through it, and the
    sign of slope(L4) on either side. d_rst is validated against the Koszul Euler characteristic via HRR."""
    from scipy.optimize import fsolve
    d = triple_intersections(G)
    for k in L + [tuple(x - y for x, y in zip(L[a], L[b])) for a in range(5) for b in range(5) if a != b]:
        hrr = np.einsum('rst,r,s,t->', d, k, k, k) / 6 + np.dot(c2, k) / 12
        assert abs(hrr - sum(zs.virtual_char(G, k).values())) < 1e-9, ('HRR mismatch', k)
    mu = lambda k, t: np.einsum('rst,r,s,t->', d, np.array(k, float), t, t)
    rng = np.random.default_rng(0); sols = []
    for _ in range(300):
        x, _, ier, _ = fsolve(lambda y: [mu(L[a], np.append(y, 1.0)) for a in range(4)], rng.uniform(0.05, 5, G.m - 1), full_output=True)
        t = np.append(x, 1.0)
        if ier == 1 and np.all(t > 1e-6) and max(abs(mu(L[a], t)) for a in range(5)) < 1e-9 and not any(np.allclose(t, s_, atol=1e-6) for s_ in sols): sols.append(t)
    out = []
    for t0 in sols:
        grad = lambda k: 2 * np.einsum('rst,r,t->s', d, np.array(k, float), t0)[:G.m - 1]
        J = np.array([grad(L[a]) for a in range(3)]); v = np.linalg.svd(J)[2][-1]
        sides = []
        for eps in (0.05, -0.05):
            x = fsolve(lambda y: [mu(L[a], np.append(y, 1.0)) for a in range(3)] + [(y - t0[:G.m - 1]) @ v - eps], t0[:G.m - 1] + eps * v)
            t = np.append(x, 1.0); sides.append((bool(np.all(t > 0)), [round(mu(L[a], t), 4) for a in range(5)]))
        out.append((t0, grad(L[3]) @ v, sides))
    return out

def report(G, rec, tables):
    L = zs.model_bundles(rec)
    print('\n=== operators and vacuum branches ===')
    for name, (u, w, table) in tables.items():
        Q, U, Hu, Hd, Hpair = charged(G, rec, u)
        sp = {}
        for (a, b), (h1, h2) in table.items():                       # drop phases with zero states
            sp[(a + 1, b + 1)] = {p: c for p, c in h1.items() if c}; sp[(b + 1, a + 1)] = {p: c for p, c in h2.items() if c}
        n = {k: sum(v.values()) for k, v in sp.items()}
        cyc = neutral_cycles(n)
        sgn = lambda ph: '+' if ph == 0 else '-'
        print(f'\n{name}: Q4 {[sgn(x) for x in Q[4]]} Q5 {[sgn(x) for x in Q[5]]} u4 {[sgn(x) for x in U[4]]} u5 {[sgn(x) for x in U[5]]} '
              f'H_u {[sgn(x) for x in Hu]} H_d {[sgn(x) for x in Hd]} (Higgs pair L{Hpair[0]}L{Hpair[1]})')
        print('  neutral-monomial generators (cycles of the singlet charge graph):', ['*'.join(f'S{c[i]}{c[(i+1)%len(c)]}' for i in range(len(c))) for c in cyc])
        hu = Hu[0]; hd = Hd[0]
        print(f'  mu = H_u H_d x M needs a g-odd neutral monomial M (H_u H_d phase {(hu + hd) % 4}):')
        for c in cyc:
            legs = [sp[(c[i], c[(i + 1) % len(c)])] for i in range(len(c))]
            odd = [combo for combo in itertools.product(*[sorted(l) for l in legs]) if (sum(combo) + hu + hd - w) % 4 == 0]
            print('    ', '*'.join(f'S{c[i]}{c[(i+1)%len(c)]}' for i in range(len(c))), 'g-allowed state choices (phases):', odd or 'none')
        print('  first-order dressed up-type couplings Q_a u_b H_u S (U(1) charge fixes S):')
        for a, b, S in ((4, 4, (5, 4)), (5, 5, (4, 5)), (4, 5, None), (5, 4, None)):
            ok = []
            for qa in Q[a]:
                for ub in U[b]:
                    if S is None:
                        if (qa + ub + hu - w) % 4 == 0: ok.append((sgn(qa), sgn(ub), 'renormalizable (zero by the type theorem); next dressing S45*S54'))
                        continue
                    for sph in sorted(sp[S]):
                        if (qa + ub + hu + sph - w) % 4 == 0: ok.append((sgn(qa), sgn(ub), f'S{S[0]}{S[1]}{sgn(sph)}'))
            print(f'     Q{a} u{b} H_u: {ok or "forbidden"}')
    c2 = (24, 24, 24, 24, 56)
    print('\n=== D-flatness: sides of the L4/L5 stability wall (c2 =', c2, '; d_rst validated by HRR on all 25 bundles) ===')
    for t0, slope, sides in wall_sides(G, L, c2):
        print(f'  zero-slope point t0 = {np.round(t0, 4).tolist()}; d slope(L4)/ds along the slope(L1..3)=0 curve = {slope:.3f}')
        for inside, mus in sides: print(f'     side: inside Kaehler cone {inside}, slopes L1..L5 = {[float(x) for x in mus]}')
    print('  S54 = Ext^1(L4, L5): the extension 0 -> L5 -> U -> L4 -> 0 is stable where slope(L5) < 0 < slope(L4).')
    print('  S45 = Ext^1(L5, L4): stable where slope(L4) < 0 < slope(L5). Zero-FI branch: |S45|^2 = sum |S54|^2 at t0.')

if __name__ == '__main__':
    report(*main())

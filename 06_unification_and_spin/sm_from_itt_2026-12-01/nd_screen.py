"""Non-diagonal geometric mu-symmetry screen (PREREG_ND.md): swap composites on CICY 6770 and the Pauli
centralizer on CICY 7487 (whose Gamma = Z2 x Z2 is the full Pauli pair on all five P^1 factors).

Engine: monomial-matrix Koszul-Bott characters. Every group element h here acts on the homogeneous coordinates by
a factor-preserving monomial matrix, (h x)_r = zeta8^{e_r} x_{pi(r)}, and on the defining polynomials by
eigenvalues zeta8^{k_j} (p_j o h = zeta8^{k_j} p_j). Then:
* tr(h | H^0(P^n, O(k))) = sum over monomials constant on the cycles of pi of zeta8^{e.m};
* tr(h | H^n(P^n, O(k))) = det(h)^-1 tr(h^-1 | H^0(P^n, O(-k-n-1)))  (Serre duality; both sides are characters of
  GL(n+1) that agree on the torus, where this is the Laurent-monomial Bott formula of z4r_screen.py);
* chi_h(X, L) = sum_S (-1)^|S| zeta8^{k_S(h)} prod_i chi_h(P^{n_i}, L(-q_S)).
Joint multiplicities over <g> x Gamma follow by Fourier transform. Certificates use fp_certify.py (msolve over F_p).

Usage: python3 nd_screen.py sms202.m OUT.json [--validate-only]"""
import sys, os, re, json, itertools, collections, cmath, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import z4r_screen as zs

Z8 = [cmath.exp(2j * cmath.pi * t / 8) for t in range(8)]

class Elem:
    """Monomial matrix (h x)_r = zeta8^{e_r} x_{pi[r]} plus polynomial eigenvalue exponents k (mod 8)."""
    __slots__ = ('pi', 'e', 'k')
    def __init__(self, pi, e, k):
        self.pi = tuple(pi); self.e = tuple(x % 8 for x in e); self.k = tuple(x % 8 for x in k)
    def __mul__(A, B):           # matrix product A*B, so that (p o A) o B = p o (A B)
        n = len(A.pi)
        return Elem([B.pi[A.pi[r]] for r in range(n)], [A.e[r] + B.e[A.pi[r]] for r in range(n)],
                    [a + b for a, b in zip(A.k, B.k)])
    def key(self): return (self.pi, self.e, self.k)
    def mat_key(self): return (self.pi, self.e)
    def power(self, a):
        out = Elem(range(len(self.pi)), [0] * len(self.pi), [0] * len(self.k))
        for _ in range(a): out = out * self
        return out
    def is_identity(self):
        return all(self.pi[r] == r for r in range(len(self.pi))) and not any(self.e) and not any(self.k)
    def act(self, m):
        """Pullback of the monomial x^m: returns (phase exponent mod 8, new exponent tuple)."""
        ph = sum(self.e[r] * m[r] for r in range(len(m))) % 8
        m2 = [0] * len(m)
        for r in range(len(m)): m2[self.pi[r]] += m[r]
        return ph, tuple(m2)

def order(g, cap=16):
    h = g
    for a in range(1, cap + 1):
        if h.is_identity(): return a
        h = h * g
    return None

class Amb:
    def __init__(self, cicy):
        self.dims = cicy['dims']; self.nvar = cicy['nvar']; conf = cicy['conf']
        self.K = len(conf[0]); self.m = len(conf)
        self.qs = [tuple(conf[i][j] for i in range(self.m)) for j in range(self.K)]
        self.slices = []; s = 0
        for d in self.dims: self.slices.append(list(range(s, s + d + 1))); s += d + 1
        self._tr = {}

    def cycles(self, h, i):
        sl = self.slices[i]; seen = set(); cyc = []
        for r in sl:
            if r in seen: continue
            c = []; x = r
            while x not in seen: seen.add(x); c.append(x); x = h.pi[x]
            assert set(c) <= set(sl), 'element permutes factors'
            cyc.append((len(c), sum(h.e[x] for x in c) % 8))
        return tuple(sorted(cyc))

    def tr_h0(self, cyc, k):
        key = ('h0', cyc, k)
        if key in self._tr: return self._tr[key]
        poly = {0: 1 + 0j}                     # degree -> weighted count
        for ln, E in cyc:
            new = collections.defaultdict(complex)
            for d, w in poly.items():
                t = 0
                while d + ln * t <= k:
                    new[d + ln * t] += w * Z8[(E * t) % 8]; t += 1
            poly = new
        v = poly.get(k, 0j); self._tr[key] = v
        return v

    def tr_factor(self, cyc, n, k):
        if k >= 0: return self.tr_h0(cyc, k)
        if k <= -n - 1:
            sgn = (-1) ** sum(ln - 1 for ln, _ in cyc)
            Etot = sum(E for _, E in cyc) % 8
            neg = tuple(sorted((ln, (-E) % 8) for ln, E in cyc))
            return (-1) ** n * sgn * Z8[(-Etot) % 8] * self.tr_h0(neg, -k - n - 1)
        return 0j

    def chi(self, h, kvec):
        cyc = [self.cycles(h, i) for i in range(self.m)]
        tot = 0j
        for r in range(self.K + 1):
            for S in itertools.combinations(range(self.K), r):
                kk = [kvec[i] - sum(self.qs[j][i] for j in S) for i in range(self.m)]
                val = (-1) ** r * Z8[sum(h.k[j] for j in S) % 8]
                for i in range(self.m):
                    if val == 0: break
                    val *= self.tr_factor(cyc[i], self.dims[i], kk[i])
                tot += val
        return tot

    def omega_exp(self, h):
        """lambda_Omega(h) = prod det(h_i) / prod kappa_j, as an exponent mod 8."""
        tot = 0
        for i in range(self.m):
            cyc = self.cycles(h, i)
            tot += 4 * (sum(ln - 1 for ln, _ in cyc) % 2) + sum(E for _, E in cyc)
        return (tot - sum(h.k)) % 8

def gamma_elems_from_db(A, sym):
    """Gamma generators as Elems (gens matrices are monomial with entries +-1), kappa from polyact."""
    gens = []
    for t, M in enumerate(sym['gens']):
        n = len(M); pi = [None] * n; e = [0] * n
        for r in range(n):
            cols = [c for c in range(n) if M[r][c] != 0]; assert len(cols) == 1
            pi[r] = cols[0]; e[r] = 0 if M[r][cols[0]] == 1 else 4
        P = sym['polyact'][t]
        assert all(P[a][b] == 0 for a in range(len(P)) for b in range(len(P)) if a != b)
        k = [0 if P[j][j] == 1 else 4 for j in range(len(P))]
        gens.append(Elem(pi, e, k))
    return gens

def gamma_word(gens, bits):
    h = Elem(range(len(gens[0].pi)), [0] * len(gens[0].pi), [0] * len(gens[0].k))
    for b, g in zip(bits, gens):
        if b: h = h * g
    return h

def multiplicities(A, g, gens, kvec, twist, cvec, Ng):
    """dict s -> virtual multiplicity of g-eigenvalue zeta8^s on the Gamma-isotypic component with physical
    character cvec (raw character + twist)."""
    r = len(gens); out = {}
    tr = {}
    for a in range(Ng):
        ga = g.power(a)
        for bits in itertools.product(range(2), repeat=r):
            h = ga * gamma_word(gens, bits)
            tr[(a, bits)] = A.chi(h, kvec) * (-1) ** sum(t * b for t, b in zip(twist, bits))
    assert 8 % Ng == 0, Ng
    for s in range(0, 8, 8 // Ng):           # eigenvalues of g lie in mu_Ng
        v = 0j
        for (a, bits), t in tr.items():
            v += Z8[(-s * a) % 8] * (-1) ** sum(c * b for c, b in zip(cvec, bits)) * t
        v /= Ng * 2 ** r
        if abs(v - round(v.real)) > 1e-6: raise ValueError(f'non-integral multiplicity {v} (s={s})')
        if round(v.real): out[s] = int(round(v.real))
    return out

# ---------------- families (joint eigenspaces) ----------------
def monomials(A, q):
    per = []
    for i, sl in enumerate(A.slices):
        n = len(sl); k = q[i]
        per.append([c for c in itertools.product(range(k + 1), repeat=n) if sum(c) == k])
    out = []
    for combo in itertools.product(*per):
        m = [0] * A.nvar
        for sl, c in zip(A.slices, combo):
            for v, x in zip(sl, c): m[v] = x
        out.append(tuple(m))
    return out

def closure(gens, cap=4096):
    I = Elem(range(len(gens[0].pi)), [0] * len(gens[0].pi), [0] * len(gens[0].k))
    seen = {I.key(): I}; frontier = [I]
    while frontier:
        nxt = []
        for h in frontier:
            for g in gens:
                x = h * g
                if x.key() not in seen:
                    seen[x.key()] = x; nxt.append(x)
                    if len(seen) > cap: raise RuntimeError('group too large')
        frontier = nxt
    return list(seen.values())

def family(A, group, j):
    """Basis of the joint eigenspace of the group on polynomials of multidegree q_j with eigenvalue zeta8^{k_j(h)}.
    Each basis element: dict monomial -> 8-vector of integer coefficients of zeta8^t."""
    mons = monomials(A, A.qs[j]); done = set(); basis = []
    for m in mons:
        if m in done: continue
        acc = collections.defaultdict(lambda: [0] * 8)
        for h in group:
            ph, m2 = h.act(m); done.add(m2)
            acc[m2][(ph - h.k[j]) % 8] += 1
        # reduce: zeta8^4 = -1
        red = {}
        for mm, v in acc.items():
            w = [v[t] - v[t + 4] for t in range(4)]
            if any(w): red[mm] = w
        if red: basis.append(red)
    return basis

def basis_to_fp(basis, P, w8):
    out = []
    for b in basis:
        out.append({mm: sum(c * pow(w8, t, P) for t, c in enumerate(v)) % P for mm, v in b.items()})
    return out

# ---------------- physics on one candidate ----------------
def inverse(h):
    n = len(h.pi); pi = [0] * n
    for r in range(n): pi[h.pi[r]] = r
    return Elem(pi, [-h.e[pi[s]] for s in range(n)], [-k for k in h.k])

def v_parity(A, g, gens, kvecs):
    """g must commute with every Gamma generator on every line bundle of V. The group commutator g gam g^-1 gam^-1
    is a scalar on each factor (Pauli-type), so it acts on sections of O(k) by zeta8^{sum_i c_i k_i}. Integrality of
    the Fourier multiplicities is NOT a sufficient test: for anticommuting operators tr(g gam) = 0 and the transform can
    still come out integral (caught on 6770, 2026-12-01). Returns the list of offending (generator, bundle) pairs."""
    bad = []
    for t, gam in enumerate(gens):
        c = g * gam * inverse(g) * inverse(gam)
        assert all(c.pi[x] == x for x in range(len(c.pi))), 'commutator not diagonal'
        per = []
        for sl in A.slices:
            es = {c.e[x] for x in sl}
            assert len(es) == 1, 'commutator not scalar on a factor'
            per.append(es.pop())
        for a_, k in enumerate(kvecs):
            if sum(e * kk for e, kk in zip(per, k)) % 8: bad.append((t, a_))
    return bad

def physics(A, g, gens, rec, Ng):
    L = zs.model_bundles(rec); r = len(gens)
    if v_parity(A, g, gens, L): raise ValueError('V-parity')
    chi3 = tuple(x % 2 for x in rec['WLine'][0]); chi2 = tuple(x % 2 for x in rec['WLine'][1])
    es = rec['EquivStr'] or [[0] * r] * 5
    tw = [tuple(x % 2 for x in es[a]) for a in range(5)]
    ds = zs.parse_downspec(rec.get('DownSpec_raw'))
    hp = re.findall(r'Subscript\["H", (\d), (\d)\]', rec['PhysHiggs'] or '')
    H = (int(hp[0][0]) - 1, int(hp[0][1]) - 1); h1_HD = 1 + ds.get(('5b', H), 0)
    add = lambda x, y: tuple((a + b) % 2 for a, b in zip(x, y))
    C = {'Q': {}, 'U': {}, 'Dc': {}, 'D': {}}
    for a in range(5):
        if rec['Coh'][a][1] or rec['Coh'][a][2]:
            C['Q'][a] = multiplicities(A, g, gens, L[a], tw[a], add(chi3, chi2), Ng)
            C['U'][a] = multiplicities(A, g, gens, L[a], tw[a], tuple([0] * r), Ng)
    for p, (a, b) in enumerate(zs.PAIRS):
        h = rec['Coh2'][p]
        if any(h[1:3]):
            k = tuple(x + y for x, y in zip(L[a], L[b])); t = add(tw[a], tw[b])
            C['Dc'][(a, b)] = multiplicities(A, g, gens, k, t, chi3, Ng)
            C['D'][(a, b)] = multiplicities(A, g, gens, k, t, chi2, Ng)
    om = A.omega_exp(g); w = (-om) % 8
    neg = lambda d: sum(-m for m in d.values() if m < 0); pos = lambda d: sum(m for m in d.values() if m > 0)
    jump = False
    for k_ in ('Q', 'U', 'Dc'):
        for (key, d) in C[k_].items():
            exp = -sum(d.values()) if d else 0
            if pos(d) > 0 or neg(d) != exp: jump = True
    for key, d in C['D'].items():
        if key == H: continue
        if pos(d) > 0 or neg(d) != -sum(d.values()): jump = True
    hd = C['D'][H]
    pb = neg(hd) == h1_HD and pos(hd) == 1          # as physics_labels in z4r_screen.py: a cancellation = mu allowed
    h2s = [s for s, m in hd.items() if m > 0]
    lin = lambda d, sign: sum(sign * m * s for s, m in d.items())
    sQ = sum(lin(d, -1) for d in C['Q'].values()); sU = sum(lin(d, -1) for d in C['U'].values())
    sDc = sum(lin(d, -1) for d in C['Dc'].values()); sDn = sum(lin(d, -1) for key, d in C['D'].items() if key != H)
    vHD = lin(hd, +1)
    pc = (w - sQ + sU + sDc - sDn + vHD) % 8 == 0
    pd = False
    if h2s:
        a, b = H
        for x, y in ((a, b), (b, a)):
            if x in C['Q'] and y in C['U']:
                for q, mq in C['Q'][x].items():
                    for t, mt in C['U'][y].items():
                        if mq < 0 and mt < 0 and (q + t - h2s[0]) % 8 == 0: pd = True
    return {'jump': jump, 'mu_forbidden': pb, 'anomaly_universal': pc, 'top_yukawa': pd, 'omega_exp': om,
            'components': {k_: {str(kk): v for kk, v in d.items()} for k_, d in C.items()}}

# ---------------- certificate over F_p (msolve), general monomial-matrix Gamma on P^1 factors ----------------
def fp_check(A, fams, gam_list, rng, fpc):
    """Smooth + Gamma-free check of one random member of the families `fams` (list of bases), over F_P.
    Gamma-freeness: each gamma != 1 acts nontrivially on every P^1 factor here, so Fix(gamma) is the finite set of
    products of eigenlines; X must avoid all of them. Smoothness: fp_certify's chart-by-chart Groebner test."""
    P = fpc.P
    w16 = next(pow(x, (P - 1) // 16, P) for x in range(2, P) if pow(pow(x, (P - 1) // 16, P), 8, P) != 1)
    w8 = w16 * w16 % P
    polys = []
    for basis in fams:
        fb = basis_to_fp(basis, P, w8)
        f = {}
        for b in fb:
            c = int(rng.integers(1, P))
            for mm, v in b.items(): f[mm] = (f.get(mm, 0) + c * v) % P
        polys.append({mm: v for mm, v in f.items() if v})
    for h in gam_list:
        per = []
        for sl in A.slices:
            assert len(sl) == 2, 'fp_check handles P^1 factors only'
            r0, r1 = sl
            a, b = pow(w8, h.e[r0], P), pow(w8, h.e[r1], P)
            if h.pi[r0] == r0:                      # diagonal: eigenlines are the coordinate points
                assert a != b
                per.append([{r0: 1, r1: 0}, {r0: 0, r1: 1}])
            else:                                   # (hx)_0 = a x_1, (hx)_1 = b x_0: eigenvectors (a, +-sqrt(ab))
                t = (h.e[r0] + h.e[r1]) % 8; lam = pow(w16, t, P)
                per.append([{r0: a, r1: lam}, {r0: a, r1: (-lam) % P}])
        for pt in itertools.product(*per):
            sub = {}
            for d in pt: sub.update(d)
            if all(not fpc.restrict(f, sub) for f in polys):
                return False, False, ('fixed point', h.key())
    G = type('G', (), {})(); G.slices = A.slices; G.nvar = A.nvar
    ok_s, _, det = fpc.check_member(G, polys, [])
    return ok_s, True, det

# ---------------- candidates ----------------
def pauli(name):
    return {'I': ((0, 1), (0, 0)), 'X': ((1, 0), (0, 0)), 'Y': ((1, 0), (6, 2)), 'Z': ((0, 1), (0, 4)),
            'S': ((0, 1), (0, 2))}[name]

def elem_from_factors(A, parts, k):
    pi = list(range(A.nvar)); e = [0] * A.nvar
    for sl, (pp, ee) in zip(A.slices, parts):
        for loc, r in enumerate(sl):
            pi[r] = sl[pp[loc]]; e[r] = ee[loc]
    return Elem(pi, e, k)

def candidates_6770(A):
    """X on a nonempty factor set F, diag(1, i^a) off F (a in Z4), kappa in mu_4. WLOG the antidiagonal entry is 1:
    conjugating by diag(1, sqrt c), which commutes with Gamma, maps [[0,1],[c,0]] to a multiple of X."""
    for F in itertools.chain.from_iterable(itertools.combinations(range(A.m), r) for r in range(1, A.m + 1)):
        off = [i for i in range(A.m) if i not in F]
        for avec in itertools.product(range(4), repeat=len(off)):
            parts = []
            for i in range(A.m):
                parts.append(pauli('X') if i in F else ((0, 1), (0, 2 * avec[off.index(i)])))
            for k in itertools.product((0, 2, 4, 6), repeat=A.K):
                yield {'F': list(F), 'a': list(avec), 'kappa': list(k)}, elem_from_factors(A, parts, k)

def candidates_7487(A):
    """Centralizer of the Pauli Gamma in each factor's PGL(2): g = tensor of I, X, Y, Z (kappa = +-1), and the
    normalizer coset S.{I,X,Y,Z} that swaps X and Y (kappa in mu_4); Gamma itself is excluded."""
    for word in itertools.product('IXYZ', repeat=A.m):
        if len(set(word)) == 1: continue           # I^5, X^5, Y^5, Z^5 lie in Gamma (projectively)
        for k in itertools.product((0, 4), repeat=A.K):
            yield {'word': ''.join(word), 'coset': 'centralizer', 'kappa': list(k)}, \
                  elem_from_factors(A, [pauli(c) for c in word], k)
    S = pauli('S')
    for word in itertools.product('IXYZ', repeat=A.m):
        parts = []
        for c in word:                              # S * P as a monomial matrix
            P_ = Elem((0, 1) if pauli(c)[0] == (0, 1) else (1, 0), pauli(c)[1], ())
            S_ = Elem((0, 1), S[1], ())
            SP = S_ * P_
            parts.append((SP.pi, SP.e))
        for k in itertools.product((0, 2, 4, 6), repeat=A.K):
            yield {'word': 'S*' + ''.join(word), 'coset': 'X<->Y normalizer', 'kappa': list(k)}, \
                  elem_from_factors(A, parts, k)

def run(dbpath, out, nsample=20, seed=0):
    import fp_certify as fpc
    if os.environ.get('MSOLVE'): fpc.MSOLVE = os.environ['MSOLVE']
    cicys, models = zs.load(dbpath, need=(6770, 7487))
    sel = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'AGLP_SELECTION.json')))['survivors_F1_F6']
    keys = {(tuple(int(x) for x in re.findall(r'\d+', r['num'])), int(r['model'])) for r in sel}
    surv = [m for m in models if ((m['cicy'], m['order'], m['sym']), m['model']) in keys and m['cicy'] in (6770, 7487)]
    rng = np.random.default_rng(seed); res = {'prereg': 'PREREG_ND.md', 'pairs': []}
    for cy, sy in sorted({(m['cicy'], m['sym']) for m in surv}):
        t0 = time.time(); A = Amb(cicys[cy]); sym = cicys[cy]['syms'][sy - 1]
        gens = gamma_elems_from_db(A, sym)
        gam_list = [gamma_word(gens, b) for b in itertools.product(range(2), repeat=len(gens)) if any(b)]
        here = [m for m in surv if (m['cicy'], m['sym']) == (cy, sy)]
        gen_fn = candidates_6770 if cy == 6770 else candidates_7487
        stats = collections.Counter(); valid = []; seen_fams = {}
        for meta, g in gen_fn(A):
            stats['enumerated'] += 1
            try: grp = closure([g] + gens)
            except RuntimeError: stats['group too large'] += 1; continue
            fams = [family(A, grp, j) for j in range(A.K)]
            if any(not f for f in fams): continue
            Ng = order(g)
            if Ng is None or 8 % Ng: stats['order not dividing 8'] += 1; continue
            stats['valid'] += 1
            om = A.omega_exp(g)
            entry = dict(meta, omega_exp=om, order=Ng, models={})
            if meta.get('coset', 'centralizer') != 'centralizer':
                # g normalizes but does not centralize Gamma: it permutes Gamma-isotypic components, so the joint
                # Fourier decomposition below does not apply. Recorded, not labelled (PREREG_ND.md).
                entry['models'] = 'normalizer element: valid family, physics needs separate treatment'
                stats['valid normalizer (unlabelled)'] += 1
                entry['_fams'] = fams; valid.append(entry); continue
            for rec in here:
                try:
                    ph = physics(A, g, gens, rec, Ng)
                except ValueError:
                    entry['models'][str(rec['model'])] = 'not a symmetry of V (g and Gamma anticommute on a line bundle)'
                    stats['V-parity fails'] += 1; continue
                lab = {k_: ph[k_] for k_ in ('jump', 'mu_forbidden', 'anomaly_universal', 'top_yukawa')}
                lab['phys_pass'] = (not ph['jump']) and ph['mu_forbidden'] and ph['anomaly_universal'] and ph['top_yukawa']
                entry['models'][str(rec['model'])] = lab
                stats['model-candidate pairs'] += 1
                stats['phys_pass'] += lab['phys_pass']
                if not ph['jump']:
                    stats['jump-free'] += 1; stats['jump-free anomaly ok'] += ph['anomaly_universal']
            entry['_fams'] = fams
            valid.append(entry)
        # certify every physics-passing candidate, plus a seeded sample of valid ones
        need = [i for i, e in enumerate(valid) if isinstance(e['models'], str) or
                any(isinstance(v, dict) and v['phys_pass'] for v in e['models'].values())]
        samp = list(rng.choice(len(valid), min(nsample, len(valid)), replace=False)) if valid else []
        for i in sorted(set(need) | set(int(x) for x in samp)):
            e = valid[i]; trials = []
            for t in range(2):
                s_, f_, det = fp_check(A, e['_fams'], gam_list, np.random.default_rng(1000 * i + t), fpc)
                trials.append({'smooth': s_, 'free': f_, 'detail': str(det) if det else None})
            e['certificate'] = trials; e['certified'] = any(x['smooth'] and x['free'] for x in trials)
            stats['certified'] += e['certified']; stats['checked'] += 1
        passes = []
        for e in valid:
            if isinstance(e['models'], str): continue
            for mn, v in e['models'].items():
                if isinstance(v, dict) and v['phys_pass'] and e.get('certified'):
                    passes.append({'model': int(mn), **{k: e[k] for k in e if k not in ('models', '_fams', 'certificate')}})
        for e in valid: e.pop('_fams', None)
        res['pairs'].append({'pair': [cy, sy], 'stats': dict(stats), 'n_need': len(need), 'passes': passes,
                             'valid': valid})
        print(f'{cy}/{sy}: {dict(stats)} need={len(need)} PASS={len(passes)} [{time.time()-t0:.0f}s]', flush=True)
        json.dump(res, open(out, 'w'), indent=1, default=str)
    return res

if __name__ == '__main__':
    run(sys.argv[1], sys.argv[2])

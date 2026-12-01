"""Geometric Z4^R screen of the AGLP survivors (pre-registered in PREREG_Z4R.md, commit d83bcbf3).

Usage:  python3 z4r_screen.py /path/to/sms202.m OUT.json [--only CICY] [--syms S] [--N n] [--exhaustive] [--nonR]
        Defaults reproduce the committed Z4^R run. --N 3 --exhaustive --nonR is the PREREG_ZN.md stage-1 run.
Database: AGLP heterotic line-bundle standard models, sms202.m, from
http://www-thphys.physics.ox.ac.uk/projects/CalabiYau/linebundlemodels (arXiv:1106.4804, 1202.1757). Not committed (56 MB).

Conventions (pullback). A diagonal g multiplies coordinate v by i^{e_v}. The first coordinate of each factor
has e = 0, which removes the per-factor scalars. A (Laurent) monomial x^a then carries phase i^{a.e}. A
defining polynomial with g*p_j = i^{k_j} p_j makes the Koszul term L(-q_j) carry the extra phase k_j. The
equivariant Euler characteristic is Sum_S (-1)^{|S|} [H^*(A, L(-q_S))] (x) kappa_S, using torus-equivariant
Bott on each P^n:
* H^0: monomials of degree k >= 0;
* H^n: Laurent monomials with every exponent <= -1 (total degree k <= -n-1).
Omega (residue formula): g*Omega = i^{w} Omega, w = Sum_v e_v - Sum_j k_j. Superpotential phase:
lambda_W = i^{-w}. A coupling of zero modes is allowed iff its total phase equals lambda_W. Every phase is a
LINEAR FORM in the unknowns u = (e_v for non-first coordinates, k_j) mod 4, so the whole screen is
congruence arithmetic over Z4. The same holds for any mu_N (module constant MOD; "i" becomes exp(2 pi i/N)).
"""
import sys, re, json, itertools, collections
import numpy as np
import time

# Order of the phase group mu_N. 4 = the pre-registered Z4^R screen; set_mod(3) etc. for PREREG_ZN.md.
MOD = 4

def set_mod(n):
    global MOD
    MOD = n

# ---------------- Mathematica parsing ----------------
def split_top(s):
    s = s.strip(); assert s[0] == '{' and s[-1] == '}', s[:60]
    s = s[1:-1]; out = []; depth = 0; start = 0
    for i, c in enumerate(s):
        if c == '{': depth += 1
        elif c == '}': depth -= 1
        elif c == ',' and depth == 0:
            out.append(s[start:i].strip()); start = i + 1
    tail = s[start:].strip()
    if tail: out.append(tail)
    return out

def matching(s, k):
    d = 0
    for m in range(k, len(s)):
        if s[m] == '{': d += 1
        elif s[m] == '}':
            d -= 1
            if d == 0: return m + 1
    raise ValueError

def numlist(s): return json.loads(' '.join(s.split()).replace('{', '[').replace('}', ']'))

def strip_rank_symbols(s):
    """Replace unresolved map ranks Subscript[rk, i][...] by 0. Only Euler characteristics may be read from the
    result: each rank enters h^q and h^(q+1) with opposite signs, so the alternating sum does not depend on it."""
    out = []; i = 0
    while True:
        k = s.find('Subscript[rk', i)
        if k < 0: out.append(s[i:]); break
        out.append(s[i:k]); d = 0; m = k + len('Subscript')
        while True:
            if s[m] == '[': d += 1
            elif s[m] == ']':
                d -= 1
                if d == 0: break
            m += 1
        m += 1
        if m < len(s) and s[m] == '[':
            d = 0
            while True:
                if s[m] == '[': d += 1
                elif s[m] == ']':
                    d -= 1
                    if d == 0: break
                m += 1
            m += 1
        out.append('0'); i = m
    return ''.join(out)

def numlist_euler(s):
    t = strip_rank_symbols(s)
    return eval(' '.join(t.split()).replace('{', '[').replace('}', ']'), {'__builtins__': {}}, {})

def grab(blk, key):
    mm = re.search(r'(?<![A-Za-z0-9])' + key + r' -> ', blk)
    if not mm: return None
    j = mm.end()
    while blk[j].isspace(): j += 1
    if blk[j] == '{': return blk[j:matching(blk, j)]
    return re.match(r'[^,}]+', blk[j:]).group(0).strip()

def parse_monomial(s, nvar):
    e = [0] * nvar
    for f in s.split('*'):
        m = re.fullmatch(r'x(\d+)(?:\^(\d+))?', f.strip()); assert m, (s, f)
        e[int(m.group(1)) - 1] += int(m.group(2) or 1)
    return tuple(e)

def load(path, need=(6732, 6770, 6777, 6890, 7487)):
    t = open(path).read()
    i = t.index('cicys='); j = t.index('linebundles='); k = t.index('linemodels=')
    cblk = t[i:j]; mblk = t[k:]
    cicys = {}
    starts = [m.start() for m in re.finditer(r'\{Num -> \d+, NumPs', cblk)]
    for a, b in zip(starts, starts[1:] + [len(cblk)]):
        e = cblk[a:b]
        num = int(re.search(r'Num -> (\d+)', e).group(1))
        if num not in need: continue
        conf = numlist(grab(e, 'Conf')); dims = [sum(r) - 1 for r in conf]; nvar = sum(d + 1 for d in dims)
        syms = []
        for sr in split_top(grab(e, 'Symmetries')):
            parts = split_top(sr)
            gens = numlist(split_top(parts[1])[0]); polyact = numlist(parts[3])
            monos = collections.defaultdict(list); nonmono = False
            for row in split_top(parts[4]):
                for jj, en in enumerate(split_top(row)):
                    if en == '0': continue
                    if re.fullmatch(r'x\d+(\^\d+)?(\*x\d+(\^\d+)?)*', en.strip()):
                        monos[jj].append(parse_monomial(en, nvar))
                    else:
                        nonmono = True   # non-monomial covariant basis (non-diagonal Gamma): not used by the screen
            syms.append({'gens': gens, 'polyact': polyact, 'monos': dict(monos), 'nonmono': nonmono})
        cicys[num] = {'conf': conf, 'dims': dims, 'nvar': nvar, 'syms': syms}
    models = []
    hits = list(re.finditer(r"\{Num -> \{(\d+),\s*(\d+),\s*(\d+)\},\s*LineSum", mblk))
    for h, nxt in zip(hits, hits[1:] + [None]):
        if int(h.group(1)) not in need: continue
        blk = mblk[h.start(): nxt.start() if nxt else len(mblk)]
        rec = {'cicy': int(h.group(1)), 'order': int(h.group(2)), 'sym': int(h.group(3)),
               'model': int(grab(blk, 'ModelNumber')), 'LineSum': numlist(grab(blk, 'LineSum')),
               'Coh': None, 'Coh2': None}
        for key in ('Coh', 'Coh2'):
            try: rec[key] = numlist(grab(blk, key))
            except ValueError: rec[key] = None
        for key in ('GCoh', 'GCoh2', 'WLine', 'EquivStr'):
            v = grab(blk, key)
            try: rec[key] = numlist(v) if v else None
            except ValueError:
                try: rec[key] = numlist_euler(v); rec.setdefault('rank_symbolic', []).append(key)
                except Exception: rec[key] = None
        rec['PhysHiggs'] = grab(blk, 'PhysHiggs'); rec['HPairs'] = grab(blk, 'HPairs')
        rec['DownSpec_raw'] = grab(blk, 'DownSpec')
        models.append(rec)
    return cicys, models

# ---------------- geometry ----------------
class Geom:
    def __init__(self, cicy, sym):
        self.dims = cicy['dims']; self.nvar = cicy['nvar']; conf = cicy['conf']
        self.K = len(conf[0]); self.m = len(conf)
        self.qs = [tuple(conf[i][j] for i in range(self.m)) for j in range(self.K)]
        self.slices = []; s = 0
        for d in self.dims: self.slices.append(list(range(s, s + d + 1))); s += d + 1
        # unknowns: e_v for non-first coordinate v of each factor, then k_j
        self.evars = [v for sl in self.slices for v in sl[1:]]
        self.nE = len(self.evars); self.nU = self.nE + self.K
        self.col = {v: c for c, v in enumerate(self.evars)}
        g = sym['gens']
        self.gam = []          # Z2 exponent per coordinate, per generator (diagonal +-1 only)
        for M in g:
            n = len(M)
            assert all(M[r][c] == 0 for r in range(n) for c in range(n) if r != c), 'non-diagonal Gamma'
            self.gam.append(tuple(0 if M[r][r] == 1 else 1 for r in range(n)))
        self.kgam = [tuple(0 if P[j][j] == 1 else 1 for P in sym['polyact']) for j in range(self.K)]
        assert all(sym['polyact'][t][r][c] == 0 for t in range(len(g)) for r in range(self.K) for c in range(self.K) if r != c)
        self.monos = [sym['monos'][j] for j in range(self.K)]
        # Gamma covariance sanity: every listed monomial of p_j has Gamma char kgam[j]
        for j in range(self.K):
            for mo in self.monos[j]:
                assert tuple(sum(a * b for a, b in zip(mo, gg)) % 2 for gg in self.gam) == self.kgam[j]

    def form_of(self, a, S):
        """Linear form (length nU) for the phase of Laurent monomial a in Koszul term S."""
        f = [0] * self.nU
        for v, av in enumerate(a):
            if av and v in self.col: f[self.col[v]] += av
        for j in S: f[self.nE + j] += 1
        return tuple(x % MOD for x in f)

    def gchar(self, a, S):
        return tuple((sum(x * y for x, y in zip(a, gg)) + sum(self.kgam[j][t] for j in S)) % 2
                     for t, gg in enumerate(self.gam))

    def omega_form(self):
        f = [0] * self.nU
        for c in range(self.nE): f[c] = 1
        for j in range(self.K): f[self.nE + j] = -1 % MOD
        return tuple(f)

def compositions(total, parts, lo):
    if parts == 1:
        if total >= lo: yield (total,)
        return
    for a in range(lo, total - lo * (parts - 1) + 1):
        for rest in compositions(total - a, parts - 1, lo): yield (a,) + rest

def pn_monomials(n, k):
    """(sign, list of exponent tuples) for H^*(P^n, O(k)); None if zero."""
    if k >= 0:
        return 0, [a for a in itertools.product(range(k + 1), repeat=n + 1) if sum(a) == k]
    if k <= -n - 1:
        return n, [tuple(-x for x in b) for b in compositions(-k, n + 1, 1)]
    return None

def virtual_char(G, kvec):
    """Equivariant Euler characteristic of O_X(kvec): Counter over (gamma_char, phase form) -> multiplicity."""
    out = collections.Counter()
    for r in range(G.K + 1):
        for S in itertools.combinations(range(G.K), r):
            kk = [kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m)]
            per = []; qdeg = 0; ok = True
            for i, sl in enumerate(G.slices):
                res = pn_monomials(G.dims[i], kk[i])
                if res is None: ok = False; break
                qdeg += res[0]; per.append((sl, res[1]))
            if not ok: continue
            sign = (-1) ** (r + qdeg)
            for combo in itertools.product(*[p[1] for p in per]):
                a = [0] * G.nvar
                for (sl, _), ex in zip(per, combo):
                    for v, x in zip(sl, ex): a[v] = x
                out[(G.gchar(a, S), G.form_of(a, S))] += sign
    return collections.Counter({k: v for k, v in out.items() if v})

# ---------------- model bookkeeping ----------------
PAIRS = [(a, b) for a in range(5) for b in range(a + 1, 5)]

def model_bundles(rec):
    L = [tuple(rec['LineSum'][i][a] for i in range(len(rec['LineSum']))) for a in range(5)]
    return L

def eq_twist(rec, idx):
    es = rec['EquivStr'] or [[0]] * 5
    return tuple(x % 2 for x in es[idx])

def add_char(c1, c2): return tuple((x + y) % 2 for x, y in zip(c1, c2))

# ---------------- per-model physics data ----------------
def parse_downspec(ds):
    """Counts of 10_a, 5bar_{ab}, H_{ab}, Hbar_{ab} from the DownSpec string (1-based indices)."""
    cnt = collections.Counter()
    for m in re.finditer(r'(?:(\d+)\*)?Subscript\[(OverBar\["5"\]|"10"|"H"|OverBar\["H"\]), ([\d, ]+)\]', ds or ''):
        mult = int(m.group(1) or 1); kind = {'OverBar["5"]': '5b', '"10"': '10', '"H"': 'H', 'OverBar["H"]': 'Hb'}[m.group(2)]
        idx = tuple(int(x) - 1 for x in m.group(3).split(','))
        cnt[(kind, idx)] += mult
    return cnt

def combine(counter_forms):
    out = collections.Counter()
    for f, m in counter_forms.items(): out[f] += m
    return collections.Counter({f: m for f, m in out.items() if m})

def model_components(G, rec):
    """Virtual characters (Counter form -> mult) of every SM component, and the Higgs data."""
    L = model_bundles(rec)
    chi3, chi2 = rec['WLine'][0][0] % 2, rec['WLine'][1][0] % 2
    ds = parse_downspec(rec.get('DownSpec_raw'))
    hp = re.findall(r'Subscript\["H", (\d), (\d)\]', rec['PhysHiggs'] or '')
    assert len(hp) == 1, rec['PhysHiggs']
    H = (int(hp[0][0]) - 1, int(hp[0][1]) - 1)
    def comp(kvec, tw, c):
        ch = virtual_char(G, kvec); out = collections.Counter()
        for (gc, f), m in ch.items():
            if add_char(gc, tw) == (c,): out[f] += m
        return combine(out)
    C = {'Q': {}, 'U': {}, 'Dc': {}, 'D': {}}
    for a in range(5):
        if rec['Coh'][a][1] or rec['Coh'][a][2]:
            C['Q'][a] = comp(L[a], eq_twist(rec, a), (chi3 + chi2) % 2)
            C['U'][a] = comp(L[a], eq_twist(rec, a), 0)
    for p, (a, b) in enumerate(PAIRS):
        h = rec['Coh2'][p]
        if any(h[1:3]):
            k = tuple(x + y for x, y in zip(L[a], L[b])); tw = add_char(eq_twist(rec, a), eq_twist(rec, b))
            C['Dc'][(a, b)] = comp(k, tw, chi3)
            C['D'][(a, b)] = comp(k, tw, chi2)
    nL_H = ds.get(('5b', H), 0)
    return C, H, {'h1_HD': 1 + nL_H, 'h2_HD': 1, 'chi': (chi3, chi2)}

def lin(counter_forms, sign, nU):
    """Sum over virtual states of the phase form: sign * Sum mult * form (as integer vector)."""
    v = np.zeros(nU, dtype=np.int64)
    for f, m in counter_forms.items(): v += sign * m * np.array(f, dtype=np.int64)
    return v

def physics_forms(G, C, H):
    nU = G.nU; om = np.array(G.omega_form(), dtype=np.int64)
    w = -om
    sQ = sum((lin(c, -1, nU) for c in C['Q'].values()), np.zeros(nU, dtype=np.int64))
    sU = sum((lin(c, -1, nU) for c in C['U'].values()), np.zeros(nU, dtype=np.int64))
    sDc = sum((lin(c, -1, nU) for c in C['Dc'].values()), np.zeros(nU, dtype=np.int64))
    sDn = sum((lin(c, -1, nU) for ab, c in C['D'].items() if ab != H), np.zeros(nU, dtype=np.int64))
    vHD = lin(C['D'][H], +1, nU)
    Fc = (w - sQ + sU + sDc - sDn + vHD) % MOD
    return om % MOD, Fc

def eval_counter(cf, U):
    """Evaluate a Counter(form->mult) at candidate rows U (n x nU): returns list of (phase array, mult)."""
    return [((U @ np.array(f, dtype=np.int64)) % MOD, m) for f, m in cf.items()]

def net_masses(terms, n):
    """Per candidate: net multiplicity per phase (n x MOD) from evaluated terms."""
    net = np.zeros((n, MOD), dtype=np.int64)
    for ph, m in terms:
        np.add.at(net, (np.arange(n), ph), m)
    return net

# ---------------- candidate enumeration (diagonal mu_4 class) ----------------
def gamma_monomial_matrices(G):
    mats = []
    for j in range(G.K):
        M = np.array([[m[v] for v in G.evars] for m in G.monos[j]], dtype=np.int64)
        mats.append(M)
    return mats

def coordinate_points(G):
    """All torus-fixed points: one coordinate per factor. For each, per j: e-form of the pure monomial if that
    monomial is Gamma-covariant for p_j (else None)."""
    sets = [set(G.monos[j]) for j in range(G.K)]
    pts = []
    for choice in itertools.product(*G.slices):
        row = []
        for j in range(G.K):
            a = [0] * G.nvar
            for i, v in enumerate(choice): a[v] += G.qs[j][i]
            row.append(np.array([a[v] for v in G.evars], dtype=np.int64) if tuple(a) in sets[j] else None)
        pts.append(row)
    return pts

def enumerate_candidates(G, log=None):
    """All (e, kappa) with every covariant family nonempty and no torus-fixed point on X (Gamma-freeness at
    coordinate points). Returns array U (n x nU)."""
    E = np.array(list(itertools.product(range(MOD), repeat=G.nE)), dtype=np.int64)
    mats = gamma_monomial_matrices(G)
    masks = []
    for M in mats:
        ph = (E @ M.T) % MOD
        mk = np.zeros(len(E), dtype=np.int64)
        for c in range(MOD): mk |= (np.any(ph == c, axis=1).astype(np.int64) << c)
        masks.append(mk)
    pts = coordinate_points(G)
    phiP = [[(E @ f) % MOD if f is not None else None for f in row] for row in pts]
    out = []
    for ie in range(len(E)):
        allowed = [[c for c in range(MOD) if masks[j][ie] >> c & 1] for j in range(G.K)]
        if any(not a for a in allowed): continue
        combos = np.array(list(itertools.product(*allowed)), dtype=np.int64)
        ok = np.ones(len(combos), dtype=bool)
        for row in phiP:
            cov = np.zeros(len(combos), dtype=bool)
            for j, ph in enumerate(row):
                if ph is not None: cov |= combos[:, j] == ph[ie]
            ok &= cov
            if not ok.any(): break
        for kap in combos[ok]: out.append(np.concatenate([E[ie], kap]))
    return np.array(out, dtype=np.int64).reshape(-1, G.nU)

def families(G, u):
    e = u[:G.nE]; kap = u[G.nE:]
    fam = []
    for j in range(G.K):
        fam.append([m for m in G.monos[j] if (sum(m[v] * e[c] for c, v in enumerate(G.evars)) - kap[j]) % MOD == 0])
    return fam

# ---------------- smoothness / freeness certificate ----------------
def all_orbits(G):
    per = [[frozenset(c) for r in range(1, len(sl) + 1) for c in itertools.combinations(sl, r)] for sl in G.slices]
    return [frozenset().union(*combo) for combo in itertools.product(*per)]

def bkk_nonempty(sup):
    diffs = [np.array([np.subtract(m, A[0]) for m in A[1:]], dtype=np.int64).reshape(-1, len(A[0])) for A in sup]
    K = len(sup)
    for r in range(1, K + 1):
        for J in itertools.combinations(range(K), r):
            V = np.vstack([diffs[j] for j in J]) if J else np.zeros((0, 1))
            rk = np.linalg.matrix_rank(V) if V.size else 0
            if rk < r: return False
    return True

def certificate(G, fam, orbits):
    """Smoothness and Gamma-freeness certificate for the generic member of the monomial families `fam`.

    By Bertini, X is smooth off the base loci, so only torus orbits O_T inside a base locus or a fixed locus need
    checking. On O_T let V = {j : p_j vanishes identically on O_T}.
    * Fixed locus of some gamma != 1: X must miss O_T (BKK emptiness of the nonvanishing restrictions).
    * Base locus only: X may meet O_T. If |V| = 1 (V = {j}), X is smooth there iff the augmented system
      {p_k|O_T = 0 (k != j)} together with {dp_j/dx_v |O_T = 0 for every coordinate v outside T} has no solution
      in O_T (BKK). Rows k != j already have full tangential rank by Bertini on the torus. If |V| >= 2 and X meets
      O_T, the certificate is inconclusive and counts as a fail.
    Returns (ok, reason)."""
    gam_elems = []
    for bits in itertools.product(range(2), repeat=len(G.gam)):
        if any(bits): gam_elems.append(tuple(sum(b * g[v] for b, g in zip(bits, G.gam)) % 2 for v in range(G.nvar)))
    for T in orbits:
        Ts = sorted(T); out = [v for v in range(G.nvar) if v not in T]
        R = [[m for m in M if all(m[v] == 0 for v in out)] for M in fam]
        V = [j for j, r in enumerate(R) if not r]
        fixed = any(all(len({ge[v] for v in sl if v in T}) <= 1 for sl in G.slices) for ge in gam_elems)
        if not (V or fixed): continue
        sup = [[tuple(m[v] for v in Ts) for m in r] for r in R if r]
        meets = (not sup) or bkk_nonempty(sup)
        if not meets: continue
        if fixed: return False, ('fixed point', Ts)
        # rank of the |V| x (normal coords) Jacobian block drops at some point of X cap O_T iff for some support
        # C of a null vector c (nonempty subset of V) the system {p_k|O_T = 0, k not in V} together with
        # {Sum_{j in C} c_j dp_j/dx_v = 0, all v outside T} has a solution in O_T x torus(c). Exact for generic
        # coefficients (BKK on the joint torus; c is projective, handled by difference vectors).
        nT = len(Ts); base = [k for k in range(len(R)) if k not in V]
        for r in range(1, len(V) + 1):
            for Cset in itertools.combinations(V, r):
                aug = [[tuple(m[w] for w in Ts) + (0,) * r for m in R[k]] for k in base]
                for v in out:
                    N = []
                    for ci, j in enumerate(Cset):
                        unit = tuple(1 if t == ci else 0 for t in range(r))
                        N += [tuple(m[w] for w in Ts) + unit for m in fam[j]
                              if m[v] == 1 and all(m[w] == 0 for w in out if w != v)]
                    if N: aug.append(N)
                if (not aug) or bkk_nonempty(aug): return False, ('singular', Ts, V, Cset)
    return True, None

# ---------------- driver ----------------
def clean_flags(C, H, info):
    pos_pure = sum(1 for k in ('Q', 'U', 'Dc') for c in C[k].values() for m in c.values() if m > 0)
    pos_pure += sum(1 for ab, c in C['D'].items() if ab != H for m in c.values() if m > 0)
    hd = C['D'][H]
    neg = -sum(m for m in hd.values() if m < 0); pos = sum(m for m in hd.values() if m > 0)
    return pos_pure == 0 and neg == info['h1_HD'] and pos == info['h2_HD']

def jump_mask(C, H, info, R):
    """True where the evaluated characters show extra states (the cohomology jumps at the special locus),
    so the spectrum is no longer the exact MSSM."""
    n = len(R); jump = np.zeros(n, dtype=bool)
    for k in ('Q', 'U', 'Dc'):
        for cf in C[k].values():
            net = net_masses(eval_counter(cf, R), n); exp = -sum(cf.values())
            jump |= (np.clip(net, 0, None).sum(1) > 0) | ((-np.clip(net, None, 0)).sum(1) != exp)
    for ab, cf in C['D'].items():
        net = net_masses(eval_counter(cf, R), n)
        if ab == H:
            jump |= ((-np.clip(net, None, 0)).sum(1) != info['h1_HD']) | (np.clip(net, 0, None).sum(1) != info['h2_HD'])
        else:
            exp = -sum(cf.values())
            jump |= (np.clip(net, 0, None).sum(1) > 0) | ((-np.clip(net, None, 0)).sum(1) != exp)
    return jump

def physics_labels(G, C, H, info, R):
    """family_jump, mu_forbidden (P-b), anomaly_universal (P-c), top_yukawa (P-d) for candidate rows R."""
    n = len(R); fam_jump = np.zeros(n, dtype=bool)
    for k in ('Q', 'U', 'Dc'):
        for cf in C[k].values():
            net = net_masses(eval_counter(cf, R), n); exp = -sum(cf.values())
            fam_jump |= (np.clip(net, 0, None).sum(1) > 0) | ((-np.clip(net, None, 0)).sum(1) != exp)
    for ab, cf in C['D'].items():
        if ab == H: continue
        net = net_masses(eval_counter(cf, R), n); exp = -sum(cf.values())
        fam_jump |= (np.clip(net, 0, None).sum(1) > 0) | ((-np.clip(net, None, 0)).sum(1) != exp)
    net = net_masses(eval_counter(C['D'][H], R), n)
    pb = ((-np.clip(net, None, 0)).sum(1) == info['h1_HD']) & (np.clip(net, 0, None).sum(1) == info['h2_HD'])
    h2ph = np.argmax(np.clip(net, 0, None), axis=1)
    omf, Fc = physics_forms(G, C, H); pc = (R @ Fc) % MOD == 0
    a, b = H; pd = np.zeros(n, dtype=bool)
    for x, y in ((a, b), (b, a)):
        if x in C['Q'] and y in C['U']:
            Qs = -np.clip(net_masses(eval_counter(C['Q'][x], R), n), None, 0)
            Us = -np.clip(net_masses(eval_counter(C['U'][y], R), n), None, 0)
            for q in range(MOD):
                for t in range(MOD):
                    pd |= (Qs[:, q] > 0) & (Us[:, t] > 0) & (((q + t - h2ph) % MOD) == 0)
    return fam_jump, pb, pc, pd

def orders(G, u, om):
    """(order of g on the ambient space, order of lambda_Omega) for candidate row u with Omega exponent om."""
    from math import gcd
    g0 = MOD
    for x in u[:G.nE]: g0 = gcd(g0, int(x))
    return MOD // g0, MOD // gcd(MOD, int(om))

def run_pair(cicys, models_here, cy, sy, log, sample=600, seed=0, exhaustive=False, nonR=False):
    """Default (the committed Z4^R run, PREREG_Z4R.md): physics first, then certify. Certified: every R-candidate
    that is jump-free, mu-forbidding and top-Yukawa-allowing for at least one model (the only ones that could pass),
    plus a seeded random sample of R-candidates for statistics.
    exhaustive=True (PREREG_ZN.md): certify every screened candidate, because products g2*g3 can pass where neither
    factor does, so a physics-first subset is not enough. nonR=True: also screen lambda_Omega = 1 (identity excluded)."""
    G = Geom(cicys[cy], cicys[cy]['syms'][sy - 1])
    orb = sorted(all_orbits(G), key=len)
    t = time.time(); U = enumerate_candidates(G)
    omv = (U @ np.array(G.omega_form(), dtype=np.int64)) % MOD
    nonid = np.any(U != 0, axis=1)
    keep = (omv != 0) | (nonR & nonid)
    R = U[keep]; om = omv[keep]
    mats = gamma_monomial_matrices(G)
    gen = [u for u in U if all(len(set(((M @ u[:G.nE]) % MOD).tolist())) == 1 for M in mats)]
    log(f'{cy}/{sy} [mu_{MOD}]: valid={len(U)} R={int((omv != 0).sum())} nonR(non-identity)={int(((omv == 0) & nonid).sum())} '
        f'screened={len(R)} [{time.time()-t:.0f}s]')
    comps = {rec['model']: model_components(G, rec) for rec in models_here}
    labs = {mn: physics_labels(G, C, H, info, R) for mn, (C, H, info) in comps.items()}
    need = np.zeros(len(R), dtype=bool)
    for mn, (fj, pb, pc, pd) in labs.items(): need |= ~fj & pb & pd
    samp = np.zeros(len(R), dtype=bool)
    if exhaustive:
        todo = np.arange(len(R))
    else:
        rng = np.random.default_rng(seed)
        if len(R): samp[rng.choice(len(R), min(sample, len(R)), replace=False)] = True
        todo = np.where(need | samp)[0]
    cache = {}; cert = np.zeros(len(R), dtype=bool); why = {}
    for i in todo:
        fam = families(G, R[i]); sig = tuple(frozenset(f) for f in fam)
        if sig not in cache: cache[sig] = certificate(G, fam, orb)
        cert[i] = cache[sig][0]
        if not cert[i]: why[cache[sig][1][0]] = why.get(cache[sig][1][0], 0) + 1
    isR = om != 0
    log(f'  certified: R {int((cert & isR).sum())}, nonR {int((cert & ~isR).sum())} of {len(todo)} checked '
        f'(need-set certified {int((cert & need).sum())}/{int(need.sum())}); distinct families {len(cache)}; '
        f'fail reasons {why} [{time.time()-t:.0f}s]')
    res = {'pair': [cy, sy], 'mod': MOD, 'mode': 'exhaustive' if exhaustive else 'physics-first',
           'n_valid': int(len(U)), 'n_R': int((omv != 0).sum()), 'n_nonR_nonidentity': int(((omv == 0) & nonid).sum()),
           'n_screened': int(len(R)), 'n_checked': int(len(todo)), 'n_distinct_families': len(cache),
           'n_need': int(need.sum()), 'n_need_certified': int((cert & need).sum()),
           'n_sample': int(samp.sum()), 'n_sample_certified': int((cert & samp).sum()),
           'n_R_certified': int((cert & isR).sum()),
           'certified_R': [[int(x) for x in R[i]] for i in np.where(cert & isR)[0]],
           'certified_nonR': [[int(x) for x in R[i]] for i in np.where(cert & ~isR)[0]],
           'certified_orders': {'R': [list(orders(G, R[i], om[i])) for i in np.where(cert & isR)[0]],
                                'nonR': [list(orders(G, R[i], om[i])) for i in np.where(cert & ~isR)[0]]},
           'cert_fail_reasons': why,
           'generic_diagonal': [[int(x) for x in g] for g in gen],
           'generic_diagonal_R': [[int(x) for x in g] for g in gen if (np.dot(g, G.omega_form()) % MOD) != 0],
           'models': {}}
    for rec in models_here:
        mn = rec['model']; C, H, info = comps[mn]; fj, pb, pc, pd = labs[mn]
        ok = cert & ~fj & pb & pc & pd
        jf = cert & ~fj
        tally = {}
        for kind, msk in (('R', isR), ('nonR', ~isR)):
            for i in np.where(cert & msk)[0]:
                key = 'family jump' if fj[i] else f'mu_forbidden={bool(pb[i])} top_yukawa={bool(pd[i])}'
                tally.setdefault(kind, {})[key] = tally.get(kind, {}).get(key, 0) + 1
        entry = {'clean': clean_flags(C, H, info), 'higgs_pair': [H[0] + 1, H[1] + 1],
                 'n_R_phys_pass_uncertified': int((~fj & pb & pc & pd).sum()),
                 'certified_jumpfree': int(jf.sum()), 'anomaly_consistency': f'{int((jf & pc).sum())}/{int(jf.sum())}',
                 'certified_jumpfree_mu_forbidden': int((jf & pb).sum()),
                 'certified_jumpfree_mu_forbidden_and_yukawa': int((jf & pb & pd).sum()),
                 'tally': tally,
                 'pass': [[int(x) for x in R[i]] for i in np.where(ok)[0]],
                 'pass_orders': [list(orders(G, R[i], om[i])) for i in np.where(ok)[0]]}
        res['models'][str(mn)] = entry
        log(f"  model {mn}: clean={entry['clean']} certified jump-free={entry['certified_jumpfree']} "
            f"anomaly={entry['anomaly_consistency']} tally={tally} PASS={len(entry['pass'])}")
    return res

def main(dbpath, outpath, only=None, syms=None, exhaustive=False, nonR=False):
    cicys, models = load(dbpath)
    sel = json.load(open('AGLP_SELECTION.json'))['survivors_F1_F6']
    keys = {(tuple(int(x) for x in re.findall(r'\d+', r['num'])), int(r['model'])) for r in sel}
    surv = [m for m in models if ((m['cicy'], m['order'], m['sym']), m['model']) in keys and m['cicy'] != 7487]
    pairs = sorted({(m['cicy'], m['sym']) for m in surv}, key=lambda p: (len(cicys[p[0]]['conf'][0]), p))
    if only: pairs = [p for p in pairs if p[0] in only]
    if syms: pairs = [p for p in pairs if p[1] in syms]
    prereg = 'PREREG_Z4R.md' if (MOD == 4 and not exhaustive and not nonR) else 'PREREG_ZN.md'
    out = {'prereg': prereg, 'mod': MOD, 'exhaustive': exhaustive, 'nonR': nonR, 'results': []}
    def log(msg):
        print(msg, flush=True)
    for cy, sy in pairs:
        here = [m for m in surv if (m['cicy'], m['sym']) == (cy, sy)]
        out['results'].append(run_pair(cicys, here, cy, sy, log, exhaustive=exhaustive, nonR=nonR))
        json.dump(out, open(outpath, 'w'), indent=1)
    return out

if __name__ == '__main__':
    only = None
    if '--only' in sys.argv: only = [int(x) for x in sys.argv[sys.argv.index('--only') + 1].split(',')]
    syms = None
    if '--syms' in sys.argv: syms = [int(x) for x in sys.argv[sys.argv.index('--syms') + 1].split(',')]
    if '--N' in sys.argv: set_mod(int(sys.argv[sys.argv.index('--N') + 1]))
    main(sys.argv[1], sys.argv[2], only, syms, exhaustive='--exhaustive' in sys.argv, nonR='--nonR' in sys.argv)

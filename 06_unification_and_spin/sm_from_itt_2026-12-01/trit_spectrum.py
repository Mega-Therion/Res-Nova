"""Trit pipeline, stage 2: the downstairs spectrum of the line-bundle models on CICY 7669, the "three trits" manifold
(P^2)^3 with three trilinear equations, under Braun's free Z3 and Z3xZ3 actions.

Method
- **Group elements.** Monomial matrices on the 9 coordinates, with phases in mu_6 (so omega and -1 are both available).
  The defining polynomials transform as p_j o h = sum_k rho(h)_jk p_k (Braun's `polyact`), where rho is a matrix,
  not just a set of eigenvalues: the cyclic shift permutes p1, p2, p3.
- **Characters on each Koszul E1 entry.** Every q_j = (1,1,1), so
  E1^{-s,t} = H^t(A, L - s(1,1,1)) (x) wedge^s rho, with trace e_s(eig rho(h)) * prod_i tr(h | H^{t_i}(P^2, O(k_i - s))).
- **Rigid E1 pages** (no differential can join two entries) give the exact Gamma-character content of every H^q.
  Pages that are not rigid are flagged.
- **Conventions are fixed by holomorphic Lefschetz.** For a free action, chi_gamma(X, L) = 0 for every gamma != 1. That is
  checked on every bundle, and it selects the matching orientation of `polyact` among {rho, rho^T, rho^-1, rho^-T}.
- **Equivariant structures.** Abelian (diagonal) only: each L_a carries a twist character t_a, with sum_a t_a = 0 (so det V
  is equivariantly trivial). Each L_a must also pass V-parity: the commutator of the lifted generators acts trivially on O(k_a).
- **Wilson line.** W(g) = diag(a, a, a, 1, 1) with a^3 = 1. So the triplet character is w and the doublet character is 0.
  A physical state needs (H^q character) + (component character) = 0, so:
  - Q: H^1(L_a) on -w; u^c: on w; e^c: on 0;
  - d^c: H^1(L_ab) on w; L and H_d: on 0;
  - Higgs triplet T (from the 5): H^2(L_ab) on w; H_u: H^2(L_ab) on 0.
- **Exact MSSM:** Q = u^c = e^c = d^c = 3, no Higgs triplets, n_H >= 1 Higgs pairs (so L + H_d = 3 + n_H),
  and no 10bar (H^2(L_a) = 0).

Usage: TRIT_DATA=<dir with trit_parse.py, cicylist.m, GUTall.m> python3 trit_spectrum.py
(cicylist.m and GUTall.m are the public Oxford CICY and AGLP GUT data files; not committed)"""
import os, sys, itertools, collections, cmath
from math import comb
import numpy as np
sys.path.insert(0, os.environ.get('TRIT_DATA', '.'))
from trit_parse import cicy, models

L6 = 6
Z = [cmath.exp(2j * cmath.pi * t / L6) for t in range(L6)]
PH = {'0': None, '1': 0, '-1': 3, 'rt[3]': 2, 'rt[3]^2': 4, '-rt[3]': 5, '-rt[3]^2': 1}

def cval(x):
    return 0 if PH[x] is None else Z[PH[x]]

class Elem:
    def __init__(self, pi, e, rho):
        self.pi = tuple(pi); self.e = tuple(x % L6 for x in e); self.rho = np.array(rho, dtype=complex)
    def __mul__(A, B):
        n = len(A.pi)
        return Elem([B.pi[A.pi[r]] for r in range(n)], [A.e[r] + B.e[A.pi[r]] for r in range(n)], A.rho @ B.rho)
    def is_scalar_on(self, sl):
        return all(self.pi[r] == r for r in sl) and len({self.e[r] for r in sl}) == 1

def from_matrix(M, rho):
    n = len(M); pi = [None] * n; e = [0] * n
    for r in range(n):
        cols = [c for c in range(n) if M[r][c] != '0']; assert len(cols) == 1, M[r]
        pi[r] = cols[0]; e[r] = PH[M[r][cols[0]].replace(' ', '')]
    return Elem(pi, e, rho)

def parse_rho(s, orient):
    rows = [[cval(x.strip().replace(' ', '')) for x in r.strip('{} ').split(',')] for r in s.strip('{}').split('}, {')]
    R = np.array(rows, dtype=complex)
    return {'rho': R, 'T': R.T, 'inv': np.linalg.inv(R), 'invT': np.linalg.inv(R).T}[orient]

SL = [[0, 1, 2], [3, 4, 5], [6, 7, 8]]

def cycles(h, sl):
    seen = set(); out = []
    for r in sl:
        if r in seen: continue
        c = []; x = r
        while x not in seen: seen.add(x); c.append(x); x = h.pi[x]
        assert set(c) <= set(sl), 'factor-permuting element'
        out.append((len(c), sum(h.e[x] for x in c) % L6))
    return out

def tr_h0(cyc, k):
    poly = {0: 1 + 0j}
    for ln, E in cyc:
        new = collections.defaultdict(complex)
        for d, w in poly.items():
            t = 0
            while d + ln * t <= k:
                new[d + ln * t] += w * Z[(E * t) % L6]; t += 1
        poly = new
    return poly.get(k, 0j)

def tr_p2(cyc, k):
    """(degree, trace) of h on H^*(P^2, O(k)); degree None if zero."""
    if k >= 0: return 0, tr_h0(cyc, k)
    if k <= -3:
        sgn = (-1) ** sum(ln - 1 for ln, _ in cyc); Et = sum(E for _, E in cyc) % L6
        neg = [(ln, (-E) % L6) for ln, E in cyc]
        return 2, sgn * Z[(-Et) % L6] * tr_h0(neg, -k - 3)
    return None, 0j

def esym(M, s):
    ev = np.linalg.eigvals(M)
    return sum(np.prod(c) for c in itertools.combinations(ev, s)) if s else 1.0

def e1_traces(h, kvec):
    """dict (s, t) -> trace of h on E1^{-s,t} for the line bundle O(kvec) on X."""
    out = collections.defaultdict(complex)
    cyc = [cycles(h, sl) for sl in SL]
    for s in range(4):
        kk = [k - s for k in kvec]; t = 0; tr = esym(h.rho, s)
        for i in range(3):
            d, v = tr_p2(cyc[i], kk[i])
            if d is None: tr = 0; break
            t += d; tr *= v
        if tr != 0 or all(tr_p2(cyc[i], kk[i])[0] is not None for i in range(3)):
            if all(tr_p2(cyc[i], kk[i])[0] is not None for i in range(3)): out[(s, t)] += tr
    return dict(out)

def e1_dims(kvec):
    out = {}
    for s in range(4):
        dims = []
        for k in kvec:
            k2 = k - s
            dims.append((0, comb(k2 + 2, 2)) if k2 >= 0 else ((2, comb(-k2 - 1, 2)) if k2 <= -3 else None))
        if any(d is None for d in dims): continue
        out[(s, sum(d[0] for d in dims))] = comb(3, s) * np.prod([d[1] for d in dims])
    return out

def rigid(page):
    return not any(r >= 1 and t2 == t1 - r + 1 for (s1, t1) in page for (s2, t2) in page for r in [s1 - s2])

def group(gens):
    """All words g1^a g2^b (a, b in Z3), with exponent labels."""
    I = Elem(range(9), [0] * 9, np.eye(3))
    els = {}
    for exps in itertools.product(range(3), repeat=len(gens)):
        h = I
        for g, a in zip(gens, exps):
            for _ in range(a): h = h * g
        els[exps] = h
    return els

def char_content(els, kvec, ngen):
    """For each E1 position, multiplicity of each character c in Z3^ngen (raw, untwisted)."""
    tr = {ex: e1_traces(h, kvec) for ex, h in els.items()}
    pos = set().union(*[set(t) for t in tr.values()])
    out = {}
    for p in pos:
        m = {}
        for c in itertools.product(range(3), repeat=ngen):
            v = sum(Z[(-2 * sum(ci * ai for ci, ai in zip(c, ex))) % L6] * tr[ex].get(p, 0) for ex in els) / len(els)
            if abs(v - round(v.real)) > 1e-6: raise ValueError(f'non-integral multiplicity {v}')
            if round(v.real): m[c] = int(round(v.real))
        out[p] = m
    return out

def commutator_ok(gens, kvec):
    if len(gens) < 2: return True
    a, b = gens
    def inv(h):
        n = len(h.pi); pi = [0] * n
        for r in range(n): pi[h.pi[r]] = r
        return Elem(pi, [-h.e[pi[s]] for s in range(n)], np.linalg.inv(h.rho))
    c = a * b * inv(a) * inv(b)
    for sl in SL: assert c.is_scalar_on(sl)
    ph = sum(c.e[sl[0]] * k for sl, k in zip(SL, kvec)) % L6
    return ph == 0 and np.allclose(c.rho, c.rho[0, 0] * np.eye(3))

def degree_content(cc, deg):
    """Characters of H^deg = sum over rigid E1 entries with t - s = deg."""
    m = collections.Counter()
    for (s, t), d in cc.items():
        if t - s == deg:
            for c, n in d.items(): m[c] += n
    return m

def run(orient):
    conf, syms = cicy(7669)
    res = []
    for si, s in enumerate(syms):
        if not s['blockdiag']: continue
        mats = s['gens']; rhos = [r for r in __import__('trit_parse').split_top(s['polyact'])]
        gens = [from_matrix(M, parse_rho(r, orient)) for M, r in zip(mats, rhos)]
        order = 3 ** len(gens); els = group(gens)
        for mi, V in enumerate(models(7669, order)):
            Ls = [tuple(V[i][a] for i in range(3)) for a in range(5)]
            res.append((si + 1, order, mi + 1, Ls, gens, els))
    return res

def lefschetz_ok(els, kvecs):
    bad = 0
    for ex, h in els.items():
        if not any(ex): continue
        for k in kvecs:
            tot = sum(((-1) ** (s + t)) * v for (s, t), v in e1_traces(h, k).items())
            bad += abs(tot) > 1e-8
    return bad == 0

if __name__ == '__main__':
    out = []
    for orient in ('rho', 'T', 'inv', 'invT'):
        cases = run(orient)
        ok = all(lefschetz_ok(els, Ls + [tuple(a + b for a, b in zip(Ls[x], Ls[y])) for x, y in itertools.combinations(range(5), 2)] + [(0, 0, 0)])
                 for (_, _, _, Ls, _, els) in cases)
        print(f'polyact orientation {orient}: Lefschetz {"PASS" if ok else "fail"}')
        if ok: break
    else:
        sys.exit('no polyact orientation passes holomorphic Lefschetz')
    PAIRS = list(itertools.combinations(range(5), 2))
    summary = []
    for sym, order, mi, Ls, gens, els in cases:
        ng = len(gens)
        bundles = {('L', a): Ls[a] for a in range(5)}
        bundles.update({('LL', a, b): tuple(x + y for x, y in zip(Ls[a], Ls[b])) for a, b in PAIRS})
        if not all(commutator_ok(gens, k) for k in Ls):
            summary.append((sym, order, mi, 'not equivariant: lifted generators fail to commute on some L_a')); continue
        nonrigid = [key for key, k in bundles.items() if not rigid(e1_dims(k))]
        cc = {key: char_content(els, k, ng) for key, k in bundles.items()}
        chars = list(itertools.product(range(3), repeat=ng))
        n_found = 0; examples = []
        for tw in itertools.product(chars, repeat=4):
            t5 = tuple((-sum(t[i] for t in tw)) % 3 for i in range(ng)); twist = list(tw) + [t5]
            for w in chars:
                if not any(w): continue
                neg = lambda v: tuple((-x) % 3 for x in v)
                add = lambda u, v: tuple((x + y) % 3 for x, y in zip(u, v))
                def cnt(key, deg, target, tw_):
                    m = degree_content(cc[key], deg)
                    return sum(n for c, n in m.items() if add(c, tw_) == target)
                Q = sum(cnt(('L', a), 1, neg(w), twist[a]) for a in range(5))
                U = sum(cnt(('L', a), 1, w, twist[a]) for a in range(5))
                E = sum(cnt(('L', a), 1, (0,) * ng, twist[a]) for a in range(5))
                tenbar = sum(sum(degree_content(cc[('L', a)], 2).values()) for a in range(5))
                D = T = LH = HU = 0
                for a, b in PAIRS:
                    t_ab = add(twist[a], twist[b])
                    D += cnt(('LL', a, b), 1, w, t_ab); LH += cnt(('LL', a, b), 1, (0,) * ng, t_ab)
                    T += cnt(('LL', a, b), 2, w, t_ab); HU += cnt(('LL', a, b), 2, (0,) * ng, t_ab)
                ok = (Q, U, E, D, T, tenbar) == (3, 3, 3, 3, 0, 0) and HU >= 1 and LH == 3 + HU
                if ok:
                    n_found += 1
                    if len(examples) < 3: examples.append({'twists': twist, 'wilson': w, 'n_higgs': HU})
        summary.append((sym, order, mi, {'nonrigid_bundles': nonrigid, 'MSSM_configurations': n_found, 'examples': examples}))
    for row in summary: print(row)

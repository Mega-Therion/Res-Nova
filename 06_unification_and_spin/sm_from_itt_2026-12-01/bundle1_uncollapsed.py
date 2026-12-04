#!/usr/bin/env python3
"""Uncollapsed Koszul x Cech complex for H*(X, O(kvec)) -- the non-minimal
model needed for Massey products (E1 page collapses each Koszul column to
ambient Bottstein cohomology and cannot carry m3).

Term: (S, Ic, u)
  S  : sorted tuple of Koszul indices, |S| = s
  Ic : tuple of per-factor chart subsets I_f (sorted tuples of local coord idx)
  u  : exponent tuple length nvar; per factor f, coords restricted to slice
       sl_f sum to m_f = kvec[f] - sum_{j in S} q_j[f];
       u_j >= 0 for j not in I_f ; -B <= u_j <= m_f+B for j in I_f.
Degree: n = c - s,  c = sum_f (|I_f| - 1).

Differential d = d_Cech + (-1)^c d_Koszul  (verified d^2 = 0 on B=0 model):
  d_Cech : insert chart k not in I_f -> I_f + k, sign (-1)^pos, preserves u,S.
           Closed under box: u_k>=0 stays in [-B,m_f+B].
           CORRECTION 2026-12-04 (BLK-1932 pickup): the per-factor insertion
           sign alone does NOT make d^2 = 0 on the tensor product of the
           per-factor Cech complexes. Each insertion into factor f carries
           the extra cross-factor sign (-1)^{sum_{g<f} (|I_g|-1)}.
  d_Koszul: for j in S (position posi): -> (S - {j}, Ic, u+mo) for each monomial
           mo of p_j coeff co, sign (-1)^{c+posi} * co, where c is the Cech
           degree of the source term.
           CORRECTION 2026-12-04 (BLK-1932 pickup): the committed code used
           (-1)^posi, dropping the (-1)^c factor the total-complex
           convention requires; with it dropped, d_Cech d_Koszul and
           d_Koszul d_Cech add instead of cancelling and d^2 != 0 on most
           patch terms (5128/5368 k45 terms, 80/280 k54 terms).
           Closed under box: target column multidegree m' = m + q_j, and
           u+mo per-factor degree = m_f + q_{j,f} = m'_f ; bounds preserved.
Both corrections verified by verify_substrate_fixes.py (d^2 = 0 on all
lift patch terms; Leibniz 30/30 aggregate; staircase-corrected lifts
d z = 0 with the recorded supports).
"""
import os, sys, itertools, collections
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import z4r_screen as zs
import bundle1_singlets as bs
import cech_factor as cf

P = 65521


def col_mvec(G, kvec, S):
    return tuple(kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m))


def gen_complex(G, kvec, B, degs, polys):
    """Materialize terms for total degrees in `degs`.
    Returns dict n -> list of (S, Ic, u), plus pos index (n,idx)->flat."""
    terms = collections.defaultdict(list)
    for r in range(G.K + 1):
        for S in itertools.combinations(range(G.K), r):
            s = len(S)
            m = col_mvec(G, kvec, S)
            per_factor = []
            for f in range(G.m):
                nch = G.dims[f] + 1
                by = collections.defaultdict(list)
                for rr in range(1, nch + 1):
                    for I in itertools.combinations(range(nch), rr):
                        by[rr - 1].append(I)
                per_factor.append(by)
            for n in degs:
                c = n + s
                def comps(idx, left, acc):
                    if idx == G.m - 1:
                        if 0 <= left <= G.dims[idx]:
                            yield acc + [left]
                        return
                    for cfv in range(0, min(G.dims[idx], left) + 1):
                        yield from comps(idx + 1, left - cfv, acc + [cfv])
                for comp in comps(0, c, []):
                    lists = [per_factor[f][comp[f]] for f in range(G.m)]
                    for Icomb in itertools.product(*lists):
                        per_monos = []
                        ok = True
                        for f in range(G.m):
                            monos = cf.chart_monoms(G.dims[f], m[f], Icomb[f], B)
                            if not monos:
                                ok = False; break
                            per_monos.append((G.slices[f], monos))
                        if not ok:
                            continue
                        for combo in itertools.product(*[pm[1] for pm in per_monos]):
                            u = [0] * G.nvar
                            for (sl, _), ex in zip(per_monos, combo):
                                for v, x in zip(sl, ex):
                                    u[v] = x
                            terms[n].append((S, Icomb, tuple(u)))
    # sort + index
    pos = {}
    for n in terms:
        terms[n].sort(key=lambda t: (t[0], t[1], t[2]))
        for i, t in enumerate(terms[n]):
            pos[(n, t)] = i
    return terms, pos


def boundary_sparse(G, kvec, B, terms, pos, polys, n):
    """Sparse boundary D_n: C^n -> C^{n+1} as dict-of-dicts {src_local: {tgt_local: coeff}}.
    Column = term index in terms[n]; row = term index in terms[n+1]."""
    tgt = terms.get(n + 1, [])
    tidx = {t: i for i, t in enumerate(tgt)}
    src = terms.get(n, [])
    out = [collections.Counter() for _ in src]
    for ci, (S, Ic, u) in enumerate(src):
        cdeg = sum(len(I) - 1 for I in Ic)
        # d_Cech: for each factor f, each chart k not in I_f.
        # Sign = (-1)^pos (insertion position within factor f) times the
        # tensor cross-factor sign (-1)^{sum_{g<f} (|I_g|-1)}: the Cech
        # complex is the tensor product of the per-factor complexes, and
        # the insertion into factor f must pass the Cech degrees of the
        # earlier factors. (Correction 2026-12-04, BLK-1932 pickup: the
        # per-factor sign alone gives d^2 != 0 on all patch terms.)
        for f in range(G.m):
            I_f = Ic[f]
            Is = set(I_f)
            extra = sum(len(Ic[g]) - 1 for g in range(f)) % 2
            for k in range(G.dims[f] + 1):
                if k in Is:
                    continue
                J = tuple(sorted(I_f + (k,)))
                posi = sum(1 for x in J if x < k)
                sg = -1 if (posi + extra) % 2 else 1
                # u_k must be >=0 (it was non-chart) -> automatically ok
                Ic2 = list(Ic); Ic2[f] = J; Ic2 = tuple(Ic2)
                ti = tidx.get((S, Ic2, u))
                if ti is not None:
                    out[ci][ti] = (out[ci][ti] + sg) % P
        # d_Koszul: for each j in S. Total sign (-1)^{c+posi}: the (-1)^c
        # factor is the total-complex convention (d = d_Cech + (-1)^c
        # d_Koszul) and is what makes d_Cech d_Koszul cancel
        # d_Koszul d_Cech. (Correction 2026-12-04, BLK-1932 pickup: the
        # committed code used (-1)^posi, dropping (-1)^c, and d^2 != 0.)
        for posi, j in enumerate(S):
            Sp = tuple(x for x in S if x != j)
            sg = -1 if (cdeg + posi) % 2 else 1
            for mo, co in polys[j].items():
                u2 = tuple(a + b for a, b in zip(u, mo))
                ti = tidx.get((Sp, Ic, u2))
                if ti is not None:
                    out[ci][ti] = (out[ci][ti] + sg * co) % P
    return out


def check_d2(G, kvec, B, degs, polys):
    terms, pos = gen_complex(G, kvec, B, degs, polys)
    # verify D_{n+1} o D_n = 0 on a sample
    Ds = {}
    for n in degs:
        if n + 1 in terms or True:
            Ds[n] = boundary_sparse(G, kvec, B, terms, pos, polys, n)
    # check on degree degs[0]
    n0 = min(degs)
    Dn = Ds.get(n0)
    Dn1 = Ds.get(n0 + 1)
    if Dn is None or Dn1 is None:
        print('missing boundary'); return
    # apply Dn then Dn1 to each basis vector, check zero
    tgt1 = terms.get(n0 + 1, [])
    tgt2 = terms.get(n0 + 2, [])
    idx1 = {t: i for i, t in enumerate(tgt1)}
    idx2 = {t: i for i, t in enumerate(tgt2)}
    # rebuild Dn1 keyed by tgt1 index -> need term lookup
    bad = 0
    for ci in range(len(terms.get(n0, []))):
        # v1 = Dn e_ci (sparse over tgt1 indices)
        v1 = Dn[ci]
        acc = collections.Counter()
        for ti, cf_ in v1.items():
            for tj, cf2 in Dn1[ti].items():
                acc[tj] = (acc[tj] + cf_ * cf2) % P
        if any(x % P for x in acc.values()):
            bad += 1
    print(f'kvec={kvec} B={B}: d^2 nonzero on {bad}/{len(terms.get(n0,[]))} basis vecs')


if __name__ == '__main__':
    cicys, models = zs.load(os.path.join(os.environ.get('ZN_SCRATCH', '.'),
                        'aglp_db', 'sms202.m'), need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (6890, 1, 14)][0]
    rng = np.random.default_rng(7)
    G1 = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    ps = bs.polys(G, G1, rng, gsym=False)
    check_d2(G, (0,) * 5, 0, [0, 1, 2], ps)
    check_d2(G, (0,) * 5, 1, [0, 1], ps)

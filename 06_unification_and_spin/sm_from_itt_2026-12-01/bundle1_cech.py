#!/usr/bin/env python3
"""Uncollapsed Koszul x Cech complex for H*(X, O(kvec)) on the ambient
product of projective spaces -- the non-minimal model needed for Massey
products (the E1 page collapses each Koszul column to ambient cohomology and
cannot carry m3).

Terms: (S, Ic, u)
  S  : sorted tuple of Koszul indices (which equations), |S| = s
  Ic : tuple of per-factor chart subsets I_f (sorted tuples of coord indices)
  u  : exponent tuple length nvar; per factor f, sum(u_f) = m_f where
       m = kvec - sum_{j in S} q_j  (the column bundle multidegree);
       u_f[j] >= 0 for j not in I_f (regular on chart), box [-B, m_f+B].
Degree: n = c - s with c = sum_f (|I_f| - 1)  (Cech degree minus Koszul degree).

Differential (total): d = d_Cech + (-1)^c d_Koszul  (sign fixed so d^2=0).
  d_Cech : insert chart k not in I_f -> I_f + k, sign (-1)^pos, preserves u,S.
  d_Koszul: for j in S (position posi): -> (S\{j}, Ic, u+mo) for each
           monomial mo of p_j, coeff co, sign (-1)^posi * co.
"""
import os, sys, itertools, collections
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import z4r_screen as zs
import bundle1_singlets as bs

P = 65521


def col_mvec(G, kvec, S):
    return tuple(kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m))


def factor_u_count(nf, mf, If, B):
    """Number of exponent tuples u in Z^{nf+1}, sum=mf, u_j>=0 for j not in If,
    -B <= u_j <= mf+B for j in If. Mirrors cech_factor.chart_monoms counting."""
    If = tuple(sorted(If)); Is = set(If)
    free = [j for j in range(nf + 1) if j in Is]
    fixed = [j for j in range(nf + 1) if j not in Is]
    lo, hi = -B, mf + B
    fhi = mf + B * len(free)
    total = 0
    # iterate over free coords; for each, count compositions of rem into fixed
    nf_ = len(fixed)
    for fv in itertools.product(range(lo, hi + 1), repeat=len(free)):
        rem = mf - sum(fv)
        if nf_ == 0:
            if rem == 0: total += 1
            continue
        if rem < 0 or rem > nf_ * fhi: continue
        # number of compositions of rem into nf_ parts each in [0, fhi]
        # = coeff; do it by DP
        # small nf_ (<=5) so enumerate
        def rec(k, left):
            if k == nf_ - 1:
                return 1 if left <= fhi else 0
            return sum(rec(k + 1, left - v) for v in range(min(left, fhi) + 1))
        total += rec(0, rem)
    return total


def gen_terms(G, kvec, S, B, degs):
    """Yield (Ic, u) terms for column S at Cech degrees c with c-s in degs.
    Returns count per total degree n."""
    m = col_mvec(G, kvec, S)
    s = len(S)
    # per factor: charts count = dims[f]+1 ; need chart subsets I_f with
    # c_f = |I_f|-1, total c = sum c_f, n = c - s in degs -> c in degs+s
    nfs = [G.dims[i] for i in range(G.m)]  # P^n -> n charts? dims[i]=n -> n+1 coords
    # Actually G.dims are projective dims; slices give coord ranges.
    # factor f occupies slice f with len = dims[f]+1 coords, charts = dims[f]+1.
    counts = collections.Counter()
    # iterate over per-factor chart subsets grouped by c_f
    per_factor = []
    for f in range(G.m):
        nch = G.dims[f] + 1
        by_cf = collections.defaultdict(list)
        for r in range(1, nch + 1):
            for I in itertools.combinations(range(nch), r):
                by_cf[r - 1].append(I)
        per_factor.append(by_cf)
    # compositions of c into 5 parts c_f each 0..dims[f]
    target_cs = sorted({d + s for d in degs})
    for c in target_cs:
        # iterate compositions c = sum c_f, c_f <= dims[f]
        def comps(idx, left, acc):
            if idx == G.m - 1:
                if 0 <= left <= G.dims[idx]:
                    yield acc + [left]
                return
            for cf in range(0, min(G.dims[idx], left) + 1):
                yield from comps(idx + 1, left - cf, acc + [cf])
        for comp in comps(0, c, []):
            # chart tuples for this composition
            lists = [per_factor[f][comp[f]] for f in range(G.m)]
            for Icomb in itertools.product(*lists):
                # count u: product over factors of factor_u_count
                cnt = 1
                ok = True
                for f in range(G.m):
                    sl = G.slices[f]
                    # coords of factor f = sl; local chart indices I_f index into sl
                    # u restricted to sl has length dims[f]+1, degree m[f]
                    c_f = factor_u_count(G.dims[f], m[f], Icomb[f], B)
                    if c_f == 0: ok = False; break
                    cnt *= c_f
                if ok:
                    counts[c - s] += cnt
    return counts


def main():
    cicys, models = zs.load(os.path.join(os.environ.get('ZN_SCRATCH', '.'),
                        'aglp_db', 'sms202.m'), need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    print('dims', G.dims, 'K', G.K, 'nvar', G.nvar)
    kO = (0,) * 5
    for B in (2, 3):
        tot = collections.Counter()
        for r in range(G.K + 1):
            for S in itertools.combinations(range(G.K), r):
                c = gen_terms(G, kO, S, B, {1, 2, 3})
                for n, v in c.items(): tot[n] += v
        print('O_X B=%d term counts by degree:' % B, dict(tot))


if __name__ == '__main__':
    main()

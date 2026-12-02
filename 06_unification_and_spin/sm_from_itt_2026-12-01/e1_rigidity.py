"""Koszul E1-page rigidity of a model's matter bundles: can any line-bundle cohomology jump at a special complex
structure?

For L on X = {p_1 = ... = p_K = 0} in A = prod P^{n_i}, the Koszul resolution gives a spectral sequence
E1^{-s,t} = H^t(A, L (x) wedge^s N*), converging to H^{t-s}(X, L), with N = sum_j O(q_j). Its differentials
d_r : E_r^{-s,t} -> E_r^{-s+r, t-r+1} (r >= 1) are the only places the complex structure enters. If no two nonzero E1
entries are joined by some d_r, then E1 = E_infinity at every complex structure. The cohomology, and its decomposition
under any symmetry, is then read off E1 directly, and no jump is possible.

Usage: python3 e1_rigidity.py CICY SYM MODEL   (the database path comes from the AGLP_DB environment variable)"""
import sys, os, itertools, collections
from math import comb
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import z4r_screen as zs

def bott(n, k):
    if k >= 0: return 0, comb(k + n, n)
    if k <= -n - 1: return n, comb(-k - 1, n)
    return None

def e1_page(G, kvec):
    page = collections.Counter()
    for s in range(G.K + 1):
        for S in itertools.combinations(range(G.K), s):
            kk = [kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m)]
            res = [bott(G.dims[i], kk[i]) for i in range(G.m)]
            if any(x is None for x in res): continue
            t = sum(x[0] for x in res); d = 1
            for x in res: d *= x[1]
            page[(s, t)] += d
    return dict(page)

def rigid(page):
    """True iff no differential d_r (r >= 1) joins two nonzero entries."""
    for (s1, t1) in page:
        for (s2, t2) in page:
            r = s1 - s2
            if r >= 1 and t2 == t1 - r + 1: return False
    return True

def model_rigidity(G, rec):
    L = zs.model_bundles(rec); out = []
    for a in range(5):
        pg = e1_page(G, L[a]); out.append((f'L{a+1}', L[a], pg, rigid(pg)))
    for a, b in zs.PAIRS:
        k = tuple(x + y for x, y in zip(L[a], L[b])); pg = e1_page(G, k)
        out.append((f'L{a+1}{b+1}', k, pg, rigid(pg)))
    return out

if __name__ == '__main__':
    cy, sy, mn = map(int, sys.argv[1:4])
    cicys, models = zs.load(os.environ['AGLP_DB'], need=(cy,))
    G = zs.Geom(cicys[cy], cicys[cy]['syms'][sy - 1])
    rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (cy, sy, mn)][0]
    rows = model_rigidity(G, rec)
    for name, k, pg, rg in rows:
        print(f'  {name:6s} k={k}  E1 {{(s,t): dim}} = {pg}  {"rigid" if rg else "NOT RIGID"}')
    print(f'{cy}/{sy} model {mn}: {sum(r[3] for r in rows)}/{len(rows)} matter bundles rigid')

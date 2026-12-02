"""Holomorphic top Yukawa of Bundle I (6890 description) when the Koszul types sum to dim A
(Blesneag-Buchbinder-Lukas, arXiv:1607.03461). The coupling is then the ambient cup product
H^t1(A, wedge^s1 N* L_a) x H^t2(A, wedge^s2 N* L_b) x H^t3(A, wedge^s3 N* (L_a L_b)^*) -> H^dimA(A, wedge^K N*) = H^top(A, K_A) = C,
computed exactly in the Bott (Laurent-monomial) model, with the wedge sign. It is independent of the complex structure.
Usage: python3 top_yukawa.py CICY SYM MODEL"""
import sys, os, itertools, collections, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import z4r_screen as zs
cy, sy, mn = map(int, sys.argv[1:4])
cicys, models = zs.load(os.environ['AGLP_DB'], need=(cy,))
G = zs.Geom(cicys[cy], cicys[cy]['syms'][sy-1]); rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (cy, sy, mn)][0]
L = zs.model_bundles(rec); import re
a, b = (int(x) - 1 for x in re.findall(r'Subscript\["H", (\d), (\d)\]', rec['PhysHiggs'])[0])
chi3, chi2 = rec['WLine'][0][0] % 2, rec['WLine'][1][0] % 2
def classes(kvec, deg):
    """H^deg(X,kvec) representatives from the unique E1 entry with t - s = deg: list of (S, monomial a)."""
    out = []
    for s in range(G.K + 1):
        for S in itertools.combinations(range(G.K), s):
            kk = [kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m)]
            res = [zs.pn_monomials(G.dims[i], kk[i]) for i in range(G.m)]
            if any(r is None for r in res) or sum(r[0] for r in res) - s != deg: continue
            for combo in itertools.product(*[r[1] for r in res]):
                mono = [0] * G.nvar
                for sl, ex in zip(G.slices, combo):
                    for v, x in zip(sl, ex): mono[v] = x
                out.append((S, tuple(mono)))
    return out
def gch(kvec, S, mono, tw): return (G.gchar(mono, S)[0] + tw) % 2
tw = lambda x: zs.eq_twist(rec, x)[0]
A = classes(L[a], 1); B = classes(L[b], 1); kH = tuple(-(x + y) for x, y in zip(L[a], L[b])); C = classes(kH, 1)
top = tuple(-1 for _ in range(G.nvar))
def sign(*Ss):
    seq = [j for S in Ss for j in S]
    if len(set(seq)) != len(seq): return 0
    inv = sum(1 for i in range(len(seq)) for k in range(i + 1, len(seq)) if seq[i] > seq[k]); return (-1) ** inv
def coupling(x, y, z):
    (S1, m1), (S2, m2), (S3, m3) = x, y, z
    sg = sign(S1, S2, S3)
    if not sg or len(S1) + len(S2) + len(S3) != G.K: return 0
    prod = tuple(p + q + r for p, q, r in zip(m1, m2, m3))
    return sg if prod == top else 0
# Gamma projections: Q on chi3+chi2, u^c on 0 (10 = L_a), H_u partner: H^1((L_aL_b)^*) on chi2 (5 of H_u)
twH = (tw(a) + tw(b)) % 2
Hu = [z for z in C if gch(kH, z[0], z[1], twH) == chi2]
print(f'{cy}/{sy} model {mn}: H^1 dims {len(A)}, {len(B)}, {len(C)}; H_u states {len(Hu)}')
for (xa, xb, la, lb) in ((A, B, a, b), (B, A, b, a)):
    Q = [x for x in xa if gch(L[la], x[0], x[1], tw(la)) == (chi3 + chi2) % 2]
    U = [y for y in xb if gch(L[lb], y[0], y[1], tw(lb)) == 0]
    M = np.array([[sum(coupling(q, u, h) for h in Hu) for u in U] for q in Q])
    print(f'  Q from L{la+1} ({len(Q)}) x u^c from L{lb+1} ({len(U)}): coupling matrix\n{M}\n  rank {np.linalg.matrix_rank(M) if M.size else 0}')
full = sum(1 for x in A for y in B for z in C if coupling(x, y, z))
print('  unprojected nonzero triples:', full, '| per-factor degrees:', [ (x[0], [sum(1 for v in sl if x[1][v] < 0) for sl in G.slices]) for x in (A[:1] + B[:1] + C[:1])])
for name, X in (('A', A), ('B', B), ('C', C)): print('  ', name, X[:2])

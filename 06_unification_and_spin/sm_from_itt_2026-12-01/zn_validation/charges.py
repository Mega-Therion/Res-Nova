"""Full charge table of a candidate g on a model: phases (exponent mod N) of every zero mode, and which MSSM operators
g allows. Usage: python3 charges.py CICY SYM MODEL N u0,u1,..."""
import os
import sys, pickle, re, json, collections, itertools
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import numpy as np
import z4r_screen as zs
cy, sy, mn, N = map(int, sys.argv[1:5]); u = np.array([int(x) for x in sys.argv[5].split(',')])
zs.set_mod(N)
cicys, models = zs.load(os.environ['ZN_SCRATCH'] + '/aglp_db/sms202.m', need=(cy,))
G = zs.Geom(cicys[cy], cicys[cy]['syms'][sy-1])
rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (cy, sy, mn)][0]
C, H, info = zs.model_components(G, rec)
om = int(np.dot(u, G.omega_form()) % N); w = (-om) % N
def states(cf):
    out = collections.Counter()
    for f, m in cf.items(): out[int(np.dot(u, f) % N)] += m
    return {k: v for k, v in out.items() if v}
print(f'{cy}/{sy} model {mn}, g = {u.tolist()}, lambda_Omega exponent {om}, W exponent {w} (mod {N}); Higgs pair {H}')
tab = {}
for k in ('Q', 'U', 'Dc'):
    for key, cf in C[k].items():
        s = states(cf); tab[(k, key)] = s; print(f'  {k}{key}: {s}   (negative = H^1 states)')
for key, cf in C['D'].items():
    s = states(cf); tab[('D', key)] = s; print(f'  D{key}: {s}' + ('   <- Higgs block: negative = H_d/L (H^1), positive = H^2 (H_u partner)' if key == H else ''))
# phases of fields (H^1 states: exponent r; H_u: w - r_H2)
def ph(k, key, sign=-1): return [r for r, m in tab[(k, key)].items() for _ in range(abs(m)) if (m < 0) == (sign < 0)]
Q = sorted(r for key in C['Q'] for r in ph('Q', key)); U = sorted(r for key in C['U'] for r in ph('U', key))
Dc = sorted(r for key in C['Dc'] for r in ph('Dc', key))
L = sorted(r for key in C['D'] for r in ph('D', key))          # all H^1 doublets: 3 L + H_d (H_d sits in the Higgs block)
hd_block = ph('D', H); h2 = ph('D', H, +1); Hu = [(w - r) % N for r in h2]
print('  Q', Q, ' u^c=e^c', U, ' d^c', Dc, ' doublets(L,H_d)', L, ' Higgs-block H^1', hd_block, ' H_u', Hu)
def allowed(*xs): return (sum(xs) - w) % N == 0
print('  mu (H_u H_d, any H^1 doublet of the Higgs block):', [allowed(Hu[0], d) for d in hd_block])
print('  top Yukawa Q u H_u allowed for some Q,u:', any(allowed(q, x, Hu[0]) for q in Q for x in U))
for name, fs in (('Q d^c D (down Yukawa / QLd RPV)', (Q, Dc, L)), ('D D e^c (lepton Yukawa / LLe RPV)', (L, L, U)),
                 ('u^c d^c d^c (RPV)', (U, Dc, Dc)), ('Q Q Q D (dim-5 p decay)', (Q, Q, Q, L)), ('u u d e (dim-5)', (U, U, Dc, U)),
                 ('D H_u D H_u (Weinberg)', (L, Hu, L, Hu))):
    combos = collections.Counter(allowed(*c) for c in itertools.product(*fs))
    print(f'  {name}: allowed combos {combos.get(True,0)} / {sum(combos.values())}')

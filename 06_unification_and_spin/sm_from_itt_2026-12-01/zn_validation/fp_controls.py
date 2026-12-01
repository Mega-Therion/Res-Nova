import sys, os, pickle, itertools
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import numpy as np, z4r_screen as zs, fp_certify as fc
cicys = pickle.load(open(os.environ['AGLP_PKL'], 'rb'))[0]
G0 = zs.Geom(cicys[6770], cicys[6770]['syms'][0]); p1, p2 = G0.monos
gam = [tuple(sum(b * g[v] for b, g in zip(bits, G0.gam)) % 2 for v in range(G0.nvar)) for bits in itertools.product(range(2), repeat=len(G0.gam)) if any(bits)]
cases = {'generic (smooth, free)': [p1, p2],
 'g4 family (smooth, free)': zs.families(G0, np.array([0,0,0,2,0,0,0])),
 'p1 = x7^2*A (non-reduced: SINGULAR)': [[m for m in p1 if m[7] == 0], p2],
 'p2 = x10*(..) (reducible: SINGULAR)': [p1, [m for m in p2 if m[8] < 2]],
 'cone over a fixed point (NOT FREE or SINGULAR)': [[m for m in p1 if m[1]+m[3]+m[5] == 0] or p1[:1], [m for m in p2 if m[1]+m[3]+m[5] == 0] or p2[:1]]}
rng = np.random.default_rng(5)
for k, fam in cases.items():
    print(f'{k:50s}', fc.check_member(G0, fc.member(G0, fam, rng), gam)[:2])

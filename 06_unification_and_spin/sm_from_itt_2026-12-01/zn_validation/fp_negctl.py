"""Negative controls for fp_certify's smoothness branch: candidates that the BKK certificate rejects as SINGULAR (not at
a fixed point) must also fail the F_p check, at the smoothness step."""
import sys, os, pickle, itertools
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import numpy as np, z4r_screen as zs, fp_certify as fc
cicys = pickle.load(open(os.environ['AGLP_PKL'], 'rb'))[0]
for cy, sy, want in ((6777, 1, 2), (6890, 1, 2)):
    G = zs.Geom(cicys[cy], cicys[cy]['syms'][sy - 1]); orb = sorted(zs.all_orbits(G), key=len)
    gam = [tuple(sum(b * g[v] for b, g in zip(bits, G.gam)) % 2 for v in range(G.nvar)) for bits in itertools.product(range(2), repeat=len(G.gam)) if any(bits)]
    pts = zs.coordinate_points(G); rs = np.random.default_rng(3); found = 0
    while found < want:
        u = rs.integers(0, 4, size=G.nU); fam = zs.families(G, u)
        if any(not f for f in fam): continue
        e = u[:G.nE]; kap = u[G.nE:]
        if not all(any(f is not None and (np.dot(f, e) - kap[j]) % 4 == 0 for j, f in enumerate(row)) for row in pts): continue
        ok, why = zs.certificate(G, fam, orb)
        if ok or why[0] != 'singular': continue
        found += 1
        res = fc.check_member(G, fc.member(G, fam, np.random.default_rng(found)), gam)
        print(cy, sy, u.tolist(), 'BKK: singular ->  F_p: smooth=%s free=%s %s' % (res[0], res[1], res[2][0] if res[2] else ''), flush=True)

"""Gate G2: V3 at N=3 (and N=4 for reference): the Koszul-Bott character of O_X equals 1 - lambda_Omega^{-1}
symbolically, on all 10 in-class (CICY, Gamma) pairs."""
import os
import sys, pickle
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import z4r_screen as zs
cicys, models = pickle.load(open(os.environ['ZN_SCRATCH'] + '/z4r/db.pkl', 'rb'))
pairs = [(6770,1),(6770,2),(6777,1),(6777,2),(6777,3),(6777,4),(6890,1),(6890,2),(6732,1),(6732,2)]
for N in (3, 4):
    zs.set_mod(N); ok = 0
    for cy, sy in pairs:
        G = zs.Geom(cicys[cy], cicys[cy]['syms'][sy-1])
        ch = zs.virtual_char(G, tuple([0]*G.m))
        negom = tuple((-x) % N for x in G.omega_form())
        exp = {((0,)*len(G.gam), tuple([0]*G.nU)): 1, ((0,)*len(G.gam), negom): -1}
        ok += dict(ch) == exp
    print(f'G2/V3 N={N}: {ok}/{len(pairs)} pairs match 1 - lambda_Omega^-1')

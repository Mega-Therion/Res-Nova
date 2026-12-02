"""Validation of nd_screen.py before any non-diagonal result is used.
V-ND1: on CICY 6770 (diagonal Gamma), every certified diagonal mu_4 element gives exactly the same per-component
       phase multiplicities and labels as the linear-form engine z4r_screen.py.
V-ND2: on CICY 7487 (Pauli Gamma), holomorphic Lefschetz: chi_gamma(X, L) = 0 for every gamma != 1 (free action)
       on O_X and all 15 bundles of the 4 survivors; chi_1(X, L) = database Euler characteristic.
V-ND3: chi_h(O_X) = 1 - lambda_Omega(h)^-1 for every element used."""
import os
import sys, json, re, collections, itertools
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import numpy as np, z4r_screen as zs, nd_screen as nd
cicys, models = zs.load(os.environ['ZN_SCRATCH'] + '/aglp_db/sms202.m', need=(6770, 7487))
sel = json.load(open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'AGLP_SELECTION.json')))['survivors_F1_F6']
keys = {(tuple(int(x) for x in re.findall(r'\d+', r['num'])), int(r['model'])) for r in sel}
surv = [m for m in models if ((m['cicy'], m['order'], m['sym']), m['model']) in keys]
# ---- V-ND1 ----
zs.set_mod(4)
Zn = json.load(open(os.environ['ZN_SCRATCH'] + '/zn/N4_small.json'))
ok = bad = 0
for res in Zn['results']:
    cy, sy = res['pair']
    if cy != 6770: continue
    G = zs.Geom(cicys[cy], cicys[cy]['syms'][sy - 1]); A = nd.Amb(cicys[cy])
    gens = nd.gamma_elems_from_db(A, cicys[cy]['syms'][sy - 1])
    for u in res['certified_R'] + res['certified_nonR']:
        u = np.array(u); e = [0] * G.nvar
        for c, v in enumerate(G.evars): e[v] = 2 * int(u[c])
        g = nd.Elem(range(G.nvar), e, [2 * int(x) for x in u[G.nE:]])
        Ng = nd.order(g)
        for rec in [m for m in surv if (m['cicy'], m['sym']) == (cy, sy)]:
            C, H, info = zs.model_components(G, rec)
            new = nd.physics(A, g, gens, rec, Ng)
            # compare components: old forms evaluated at u (mod 4) vs new exponents (mod 8) = 2 * old
            same = True
            for k_ in ('Q', 'U', 'Dc', 'D'):
                for key, cf in C[k_].items():
                    old = collections.Counter()
                    for f, m in cf.items(): old[(2 * int(np.dot(u, f))) % 8] += m
                    old = {s: m for s, m in old.items() if m}
                    nk = new['components'][k_][str(key)]
                    if old != nk: same = False
            fj, pb, pc, pd = (x[0] for x in zs.physics_labels(G, C, H, info, u.reshape(1, -1)))
            # top-Yukawa label is only defined when mu is forbidden: otherwise the H^2 state cancels against an H^1
            # state in the virtual character and its phase is not visible (z4r_screen's argmax then defaults to 0)
            same &= (bool(fj), bool(pb), bool(pc)) == (new['jump'], new['mu_forbidden'], new['anomaly_universal'])
            if pb: same &= bool(pd) == new['top_yukawa']
            ok += same; bad += not same
print(f'V-ND1 (6770 diagonal elements vs linear-form engine): {ok} match, {bad} mismatch')
# ---- V-ND2 / V-ND3 on 7487 ----
A = nd.Amb(cicys[7487]); n2 = n2bad = 0; n3 = n3bad = 0
for rec in [m for m in surv if m['cicy'] == 7487]:
    sym = cicys[7487]['syms'][rec['sym'] - 1]; gens = nd.gamma_elems_from_db(A, sym)
    L = zs.model_bundles(rec)
    bundles = [tuple([0] * A.m)] + [L[a] for a in range(5)] + [tuple(x + y for x, y in zip(L[a], L[b])) for a, b in zs.PAIRS]
    eul = [0] + [sum((-1) ** q * rec['Coh'][a][q] for q in range(4)) for a in range(5)] + \
          [sum((-1) ** q * rec['Coh2'][p][q] for q in range(4)) for p in range(10)]
    for bits in itertools.product(range(2), repeat=len(gens)):
        h = nd.gamma_word(gens, bits)
        for idx, k in enumerate(bundles):
            v = A.chi(h, k)
            if any(bits):
                n2 += 1; n2bad += abs(v) > 1e-9
            elif idx > 0:
                n2 += 1; n2bad += abs(v - eul[idx]) > 1e-9
        v0 = A.chi(h, tuple([0] * A.m)); expv = 1 - nd.Z8[(-A.omega_exp(h)) % 8]
        n3 += 1; n3bad += abs(v0 - expv) > 1e-9
print(f'V-ND2 (7487 Lefschetz: chi_gamma = 0 for gamma != 1, chi_1 = Euler): {n2 - n2bad}/{n2}')
print(f'V-ND3 (chi_h(O_X) = 1 - lambda_Omega^-1 on Gamma elements): {n3 - n3bad}/{n3}')

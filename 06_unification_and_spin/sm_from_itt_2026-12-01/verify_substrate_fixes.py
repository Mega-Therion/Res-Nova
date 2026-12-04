#!/usr/bin/env python3
"""Verify the BLK-1932 substrate-sign patch (Muse pickup, 2026-12-04).

Imports ONLY the patched substrate modules from this directory
(bundle1_uncollapsed, cech_cup, cech_lift, cech_staircase, sparse_solve)
plus the repo-identical setup files (z4r_screen, bundle1_singlets,
bundle1_quartic_Q, cech_factor) from the sibling work directory
~/workspace/bundle1-quartic-q-2026-12-03/ (diffed identical to Res-Nova
main 2026-12-04). The E1 construction (Complex/quotient_basis) and the
lift assembly (lift_rep, inlined below) are unchanged substrate code;
the patch under test is the differential, the cup, and the staircase.

Checks (exit 0 iff all pass):
  0. raw-lift fingerprints: S45=8, mu=80/120/120, top=20/20 (Devin's)
  1. d^2 = 0 via the patched term-wise d on every lift patch term
     (lifts + their d-images), k45 and k54
  2. term-wise d == patched boundary_sparse matrices on the lift terms,
     and D2 o D1 = 0 through the matrices themselves
  3. Leibniz, full identity d(x cup y) = dx cup y + (-1)^|x| x cup dy:
     single-term 16/16, random-cochain 14/14 (raw lift pools),
     aggregate 30/30 (corrected pools)
  4. staircase_correct on all six raw lifts: d z = 0, supports match
     the BLK-1932 record (2224 / 280,380,380 / 140,140), E1 leading
     term untouched
  5. Step-1 products via the patched cup: wL_i / wR_i supports
     6568/8586/8586/3708/3708, all cocycles, wL == -wR exactly

Note on check 2: the matrix terms dicts are built from the term-wise
d-images, so the comparison tests the SIGNS (the substance of the patch),
not the enumeration -- boundary_sparse and d_term iterate the same
loops over the same data, so their image sets coincide by construction;
a sign error anywhere shows up as a coefficient mismatch, and the
independent d^2 = 0 checks (1 and the matrix D2 o D1) guard completeness.
"""
import os, sys, random, collections
import importlib.util
PATCH = os.path.dirname(os.path.abspath(__file__))
WORK = os.path.expanduser('~/workspace/bundle1-quartic-q-2026-12-03')
# AGLP database location: override with BUNDLE1_AGLP when running outside
# the work directory (e.g. from a Res-Nova checkout, where the setup files
# live beside this script and only the AGLP file needs pointing at).
AGLP = os.environ.get('BUNDLE1_AGLP',
                      os.path.join(WORK, 'zn_scratch', 'aglp_db', 'sms202.m'))
sys.path.insert(0, PATCH)
sys.path.insert(1, WORK)


def load_patched(name):
    """Load a substrate module from the PATCH directory by explicit path
    and pin it in sys.modules under its plain name. (Plain imports are
    unreliable here: the setup files do sys.path.insert(0, dirname)
    at import time, so importing them first would silently re-resolve
    bundle1_uncollapsed / cech_cup / cech_lift to the UNPATCHED work
    copies -- exactly the failure that sank verification run 1.)"""
    path = os.path.join(PATCH, name + '.py')
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    assert mod.__file__.startswith(PATCH), mod.__file__
    return mod


sparse_solve = load_patched('sparse_solve')
bu = load_patched('bundle1_uncollapsed')
cech_cup = load_patched('cech_cup')
cech_lift = load_patched('cech_lift')
cs = load_patched('cech_staircase')
import numpy as np
import z4r_screen as zs
import bundle1_singlets as bs
import bundle1_quartic_Q as bq

P = 65521
K45 = (2, -3, 2, 0, -1)
K54 = (-2, 3, -2, 0, 1)
KO = (0, 0, 0, 0, 0)
FAIL = []


def check(name, ok, detail=''):
    print(f"[{'PASS' if ok else 'FAIL'}] {name} {detail}")
    if not ok:
        FAIL.append(name)


def deg(term):
    return cs.cech_deg(term) - len(term[0])


def cup_co(G, A, B):
    """Cochain cup via the patched cech_cup.uncollapsed_cup."""
    out = collections.Counter()
    for t1, c1 in A.items():
        for t2, c2 in B.items():
            for t, cf in cech_cup.uncollapsed_cup(G, t1, t2, 0, 0):
                out[t] = (out[t] + c1 * c2 * cf) % P
    return {t: v for t, v in out.items() if v}


def lift_rep(G, kvec, C, vec):
    """Lift a dense E1 cocycle vector over C.by_deg[1] to an uncollapsed
    Cech cochain (inlined from repro_lifts; unchanged substrate logic)."""
    out = collections.Counter()
    terms = C.by_deg.get(1, [])
    for i, coeff in enumerate(vec):
        c = int(coeff) % P
        if not c:
            continue
        S, a = terms[i]
        res = cech_lift.ambient_lift(G, kvec, S, a)
        if not res:
            continue
        lifted, tq = res
        for Ic, u in lifted:
            out[(S, Ic, u)] = (out[(S, Ic, u)] + c) % P
    return {k: v for k, v in out.items() if v % P}


def setup():
    cicys, models = zs.load(AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    k45 = tuple(a - b for a, b in zip(L[3], L[4]))
    k54 = tuple(a - b for a, b in zip(L[4], L[3]))
    assert k45 == K45 and k54 == K54
    tw = zs.add_char(zs.eq_twist(rec, 3), zs.eq_twist(rec, 4))
    u = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    rng = np.random.default_rng(2026)
    ps = bs.polys(G, u, rng, gsym=True)

    def sector_of(a, S):
        return (zs.add_char(G.gchar(a, S), tw),
                int(np.dot(u, G.form_of(a, S)) % zs.MOD))
    def keep(ph):
        return lambda a, S: sector_of(a, S)[1] == ph and \
            sector_of(a, S)[0] == (0,) * len(G.gam)

    C45s = bq.Complex(G, k45, keep(0))
    C54mu = bq.Complex(G, k54, keep(2))
    C54top = bq.Complex(G, k54, keep(0))
    h45 = bq.quotient_basis(C45s, ps, 1)
    hmu = bq.quotient_basis(C54mu, ps, 1)
    htop = bq.quotient_basis(C54top, ps, 1)
    L45 = lift_rep(G, k45, C45s, h45[0])
    mu = [lift_rep(G, k54, C54mu, v) for v in hmu]
    top = [lift_rep(G, k54, C54top, v) for v in htop]
    return G, ps, {'S45': L45, 'mu': mu, 'top': top}


def main():
    G, ps, lifts = setup()
    L45 = lifts['S45']
    mu, top = lifts['mu'], lifts['top']

    # 0. fingerprints
    fp = (len(L45), [len(m) for m in mu], [len(t) for t in top])
    check('0 raw-lift fingerprints', fp == (8, [80, 120, 120], [20, 20]), str(fp))

    # 1. d^2 = 0, term-wise patched d, on all lift patch terms
    for name, kvec, cos in (('k45', K45, [L45]),
                            ('k54', K54, mu + top)):
        terms = set()
        for co in cos:
            terms |= set(co)
            terms |= set(cs.d_co(G, kvec, ps, co))
        bad = 0
        for t in terms:
            dd = cs.d_co(G, kvec, ps, {t: 1})
            if cs.d_co(G, kvec, ps, dd):
                bad += 1
        check(f'1 d^2=0 term-wise ({name})', bad == 0,
              f'{bad} bad / {len(terms)} patch terms')

    # 2. term-wise d == patched boundary_sparse matrices; D2 o D1 = 0
    for name, kvec, cos in (('k45', K45, [L45]),
                            ('k54', K54, mu + top)):
        src = sorted(set().union(*[set(co) for co in cos]))
        img2 = sorted(set().union(*[set(cs.d_co(G, kvec, ps, {t: 1}))
                                     for t in src]))
        img3 = sorted(set().union(*[set(cs.d_co(G, kvec, ps, {t: 1}))
                                     for t in img2]))
        terms = {1: src, 2: img2, 3: img3}
        D1 = bu.boundary_sparse(G, kvec, 0, terms, {}, ps, 1)
        D2 = bu.boundary_sparse(G, kvec, 0, terms, {}, ps, 2)
        mismatch = 0
        for ci, t in enumerate(src):
            expect = cs.d_term(G, kvec, ps, t)
            got = {img2[ti]: v for ti, v in D1[ci].items()}
            if got != expect:
                mismatch += 1
        check(f'2a d_term == boundary_sparse ({name})', mismatch == 0,
              f'{mismatch} mismatched columns / {len(src)}')
        bad = 0
        for ci in range(len(src)):
            acc = collections.Counter()
            for ti, cf_ in D1[ci].items():
                for tj, cf2 in D2[ti].items():
                    acc[tj] = (acc[tj] + cf_ * cf2) % P
            if any(v % P for v in acc.values()):
                bad += 1
        check(f'2b D2 o D1 = 0 via matrices ({name})', bad == 0,
              f'{bad} bad / {len(src)} source terms')

    # 3. Leibniz, full identity
    def leibniz(x, y, kx, ky):
        dx = cs.d_co(G, kx, ps, x)
        dy = cs.d_co(G, ky, ps, y)
        xy = cup_co(G, x, y)
        lhs = cs.d_co(G, KO, ps, xy)
        sgn = -1 if deg(next(iter(x))) % 2 else 1
        rhs = cs.add(cup_co(G, dx, y), cs.scale(cup_co(G, x, dy), sgn))
        return lhs == rhs

    # 3a. single-term, corrected pools come later; here raw pools, degree-1 terms
    pool54 = sorted({t for co in mu + top for t in co
                     if deg(t) == 1} |
                    {t for co in mu + top for t in co
                     for t in cs.predecessors(G, K54, ps, t)
                     if deg(t) == 1})
    pool45 = sorted({t for t in L45 if deg(t) == 1} |
                    {t for t in L45 for t in cs.predecessors(G, K45, ps, t)
                     if deg(t) == 1})
    rng = random.Random(42)
    nbad = 0
    for _ in range(16):
        x = {rng.choice(pool54): 1}
        y = {rng.choice(pool45): 1}
        if not leibniz(x, y, K54, K45):
            nbad += 1
    check('3a Leibniz single-term (raw pools)', nbad == 0,
          f'{16 - nbad}/16 ok')
    # 3b. random cochains, raw pools
    def rand_co(r, terms, k):
        return {t: r.randrange(1, P) for t in r.sample(terms, min(k, len(terms)))}
    rng = random.Random(7)
    nbad = 0
    for _ in range(14):
        x = rand_co(rng, pool54, 4)
        y = rand_co(rng, pool45, 4)
        if not leibniz(x, y, K54, K45):
            nbad += 1
    check('3b Leibniz random cochains (raw pools)', nbad == 0,
          f'{14 - nbad}/14 ok')

    # 4. staircase correction of all six lifts
    jobs = [('S45', K45, L45)] + \
           [(f'mu{i}', K54, mu[i]) for i in range(3)] + \
           [(f'top{i}', K54, top[i]) for i in range(2)]
    expect_sup = {'S45': 2224, 'mu0': 280, 'mu1': 380, 'mu2': 380,
                  'top0': 140, 'top1': 140}
    Z = {}
    for name, kvec, L in jobs:
        z, stages = cs.staircase_correct(G, kvec, ps, L, name)
        ok = z is not None
        dz0 = ok and not cs.d_co(G, kvec, ps, z)
        sup = ok and len(z) == expect_sup[name]
        # leading term untouched: restriction to top Koszul level == lift
        s_top = max(len(t[0]) for t in L)
        lead = ok and {t: v for t, v in z.items() if len(t[0]) == s_top} == L
        check(f'4 staircase {name}', bool(ok and dz0 and sup and lead),
              f'stages={stages} |z|={len(z) if ok else None} '
              f'exp={expect_sup[name]} dz=0:{bool(dz0)} lead-ok:{bool(lead)}')
        if ok:
            Z[name] = z
    if len(Z) != 6:
        print('ABORT: staircase failed for some lift; skipping checks 3c/5')
        print('FAILURES:', FAIL)
        return 1

    # 3c. aggregate Leibniz on corrected pools
    poolA = sorted(Z['mu0'])
    poolB = sorted(Z['S45'])
    rng = random.Random(99)
    nbad = 0
    for _ in range(30):
        x = rand_co(rng, poolA, 18)
        y = rand_co(rng, poolB, 18)
        if not leibniz(x, y, K54, K45):
            nbad += 1
    check('3c Leibniz aggregate (corrected pools)', nbad == 0,
          f'{30 - nbad}/30 ok')

    # 5. Step-1 products via the patched cup
    expect_w = {'mu0': 6568, 'mu1': 8586, 'mu2': 8586,
                'top0': 3708, 'top1': 3708}
    for nm, kn in (('mu0', 'mu0'), ('mu1', 'mu1'), ('mu2', 'mu2'),
                   ('top0', 'top0'), ('top1', 'top1')):
        z_i = Z[nm]
        z45 = Z['S45']
        wL = cup_co(G, z_i, z45)
        wR = cup_co(G, z45, z_i)
        ok = (len(wL) == expect_w[nm] and len(wR) == expect_w[nm]
              and not cs.d_co(G, KO, ps, wL)
              and not cs.d_co(G, KO, ps, wR)
              and wL == {t: (-v) % P for t, v in wR.items()})
        check(f'5 products {nm}', ok,
              f'|wL|={len(wL)} |wR|={len(wR)} exp={expect_w[nm]} '
              f'cocycles + wL=-wR: {ok}')

    print()
    if FAIL:
        print('FAILURES:', FAIL)
        return 1
    print('ALL CHECKS PASSED')
    return 0


if __name__ == '__main__':
    sys.exit(main())

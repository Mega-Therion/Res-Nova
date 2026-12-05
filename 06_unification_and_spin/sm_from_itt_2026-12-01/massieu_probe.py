#!/usr/bin/env python3
"""Massey-product probe on the uncollapsed Koszul x Cech complex (2026-12-04,
devin-cli). Next rung after BUNDLE1_QUARTIC_Q_STATUS.md: the raw Bottstein
lifts have identically-zero cup products, but staircase-corrected total
cocycles give NONZERO product cocycles wL = z_s cup z_45, wR = z_45 cup z_s
(verify_substrate_fixes.py check 5). This script attempts the null-homotopy
solve d u = wL in the kO uncollapsed complex via a lazily-built predecessor
cone, then assembles m3 = z_s cup v - u cup z_s' and pairs against the
H^3(O_X) generator -- the uncollapsed analog of bundle1_quartic_Q.Qblock.

Feasibility probe: runs ONE (s, s') pair (mu0 x mu0) end to end and reports
cone sizes / solve outcome. Linear algebra over F_65521 via sparse_solve.
"""
import os, sys, collections, json, time
import importlib.util
PATCH = os.path.dirname(os.path.abspath(__file__))
WORK = os.path.expanduser('~/workspace/bullquartic-q-2026-12-03')
AGLP = os.environ.get('BUNDLE1_AGLP',
                      os.path.join(PATCH, 'zn_scratch', 'aglp_db', 'sms202.m'))
sys.path.insert(0, PATCH)
sys.path.insert(1, PATCH)  # setup files live beside the substrate here


def load_patched(name):
    path = os.path.join(PATCH, name + '.py')
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    return mod


sparse_solve = load_patched('sparse_solve')
cs = load_patched('cech_staircase')
cech_cup = load_patched('cech_cup')
cech_lift = load_patched('cech_lift')
import numpy as np
import z4r_screen as zs
import bundle1_singlets as bs
import bundle1_quartic_Q as bq

P = 65521
K45 = (2, -3, 2, 0, -1)
K54 = (-2, 3, -2, 0, 1)
KO = (0,) * 5


def deg(term):
    return cs.cech_deg(term) - len(term[0])


def cup_co(G, A, B):
    out = collections.Counter()
    for t1, c1 in A.items():
        for t2, c2 in B.items():
            for t, cf in cech_cup.uncollapsed_cup(G, t1, t2, 0, 0):
                out[t] = (out[t] + c1 * c2 * cf) % P
    return {t: v for t, v in out.items() if v}


def lift_rep(G, kvec, C, vec):
    out = collections.Counter()
    for i, coeff in enumerate(vec):
        c = int(coeff) % P
        if not c:
            continue
        S, a = C.by_deg[1][i]
        res = cech_lift.ambient_lift(G, kvec, S, a)
        if not res:
            continue
        lifted, tq = res
        for Ic, u in lifted:
            out[(S, Ic, u)] = (out[(S, Ic, u)] + c) % P
    return {k: v for k, v in out.items() if v % P}


def cone_solve(G, kvec, polys, target, label='', max_cols=400_000,
               max_iters=8):
    """Solve d u = target (target: dict term->coeff, all terms at degree D)
    for u at degree D-1, using a lazily grown predecessor cone.
    Returns (u_dict, stats) or (None, stats)."""
    t0 = time.time()
    D = deg(next(iter(target)))
    rows = set(target)
    cols = set()
    stats = {'iters': 0, 'rows': 0, 'cols': 0}
    for it in range(max_iters):
        # predecessor cone of current row set at degree D-1
        new_preds = set()
        for t in rows:
            for pr in cs.predecessors(G, kvec, polys, t):
                if deg(pr) == D - 1 and pr not in cols:
                    new_preds.add(pr)
        cols |= new_preds
        stats['iters'] = it + 1
        stats['rows'] = len(rows)
        stats['cols'] = len(cols)
        print(f'   [{label}] iter {it}: rows={len(rows)} cols={len(cols)} '
              f'(+{len(new_preds)} preds) {time.time()-t0:.0f}s', flush=True)
        if not new_preds and it > 0:
            break
        if len(cols) > max_cols:
            stats['aborted'] = 'col_cap'
            return None, stats
        # compute stray degree-D outputs of the current column pool:
        # d(col) restricted to rows not in target-support must vanish.
        stray = set()
        for t in cols:
            for t2 in cs.d_term(G, kvec, polys, t):
                if t2 not in rows and t2 not in target:
                    stray.add(t2)
        # also rows outside original target that appear
        extra = {t2 for t2 in stray if deg(t2) == D}
        new_rows = extra - rows
        if not new_rows:
            break
        rows |= new_rows
        if len(rows) > max_cols:
            stats['aborted'] = 'row_cap'
            return None, stats
    # assemble sparse system: unknowns = cols (degree D-1 terms),
    # equations = rows (degree D terms). rhs = target on its support, 0 else.
    ridx = {t: i for i, t in enumerate(sorted(rows))}
    columns = []
    for t in sorted(cols):
        dt = cs.d_term(G, kvec, polys, t)
        columns.append({ridx[t2]: c for t2, c in dt.items() if t2 in ridx})
    rhs = {ridx[t]: (-v) % P for t, v in target.items()}
    stats['nnz_cols'] = sum(len(c) for c in columns)
    print(f'   [{label}] solving: {len(columns)} cols x {len(ridx)} rows, '
          f'nnz={stats["nnz_cols"]}', flush=True)
    x = sparse_solve.solve(columns, rhs)
    stats['solve_s'] = time.time() - t0
    if x is None:
        return None, stats
    # A x = rhs = -target, so the cochain with d u = target is -x.
    # Confirmed by massieu_probe_lazy.py: negated u verifies, raw x does not.
    u = {sorted(cols)[c]: (-v) % P for c, v in x.items()}
    stats['u_support'] = len(u)
    return u, stats


def verify_d_zero(G, kvec, polys, co):
    return not cs.d_co(G, kvec, polys, co)


def main():
    cicys, models = zs.load(AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    k45 = tuple(a - b for a, b in zip(L[3], L[4]))
    k54 = tuple(a - b for a, b in zip(L[4], L[3]))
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
    h45 = bq.quotient_basis(C45s, ps, 1)
    hmu = bq.quotient_basis(C54mu, ps, 1)
    print('dims: H45=', len(h45), 'Hmu=', len(hmu), flush=True)

    L45 = lift_rep(G, k45, C45s, h45[0])
    mu = [lift_rep(G, k54, C54mu, v) for v in hmu]
    print('raw lifts:', len(L45), [len(m) for m in mu], flush=True)

    t0 = time.time()
    z45, st = cs.staircase_correct(G, k45, ps, L45, 'S45')
    print(f'S45 corrected: |z|={len(z45)} stages={st} {time.time()-t0:.0f}s',
          flush=True)
    zm = []
    for i, L in enumerate(mu):
        t0 = time.time()
        z, st = cs.staircase_correct(G, k54, ps, L, f'mu{i}')
        print(f'mu{i} corrected: |z|={len(z)} stages={st} {time.time()-t0:.0f}s',
              flush=True)
        zm.append(z)

    # Step 1 products for the probe pair (mu0, mu0)
    z_s = zm[0]
    z_sp = zm[0]
    wL = cup_co(G, z_s, z45)
    wR = cup_co(G, z45, z_sp)
    print(f'wL |supp|={len(wL)} deg={deg(next(iter(wL)))} cocycle='
          f'{verify_d_zero(G, KO, ps, wL)}', flush=True)
    print(f'wR |supp|={len(wR)} deg={deg(next(iter(wR)))} cocycle='
          f'{verify_d_zero(G, KO, ps, wR)}', flush=True)

    # Null-homotopy solves in the kO complex
    uL, stL = cone_solve(G, KO, ps, wL, 'uL(wL)')
    print('uL stats:', stL, flush=True)
    if uL is not None:
        chk = cs.d_co(G, KO, ps, uL)
        print('d uL == wL:', chk == wL, f'|duL|={len(chk)}', flush=True)
    uR, stR = cone_solve(G, KO, ps, wR, 'uR(wR)')
    print('uR stats:', stR, flush=True)
    if uR is not None:
        chk = cs.d_co(G, KO, ps, uR)
        print('d uR == wR:', chk == wR, f'|duR|={len(chk)}', flush=True)

    json.dump({'staircase': 'ok', 'wL': len(wL), 'wR': len(wR),
               'uL': stL, 'uR': stR},
              open(os.path.join(PATCH, 'MASSEY_PROBE.json'), 'w'), indent=2)


if __name__ == '__main__':
    main()

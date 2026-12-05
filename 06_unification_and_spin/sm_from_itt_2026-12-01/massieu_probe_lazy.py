#!/usr/bin/env python3
"""Demand-driven Massey null-homotopy probe (2026-12-05, devin-cli).

massieu_probe_sector.py measured that the blanket predecessor cone is
already sector-pure (sector filter vacuous: iter1 cols identical at
1,620,607 with and without it) and u-bounded (exponent window +/-25 cut
zero columns). The cone explodes in (S, Ic) chart/Koszul combinatorics,
~30x per iteration -- breadth-first closure is infeasible.

This probe grows the column set LAZILY instead: start with the direct
predecessors of supp(wL) (49,764 cols), solve d u = wL on
rows = target + all d(col) outputs. If inconsistent, sparse_solve_diag
reports exactly which degree-2 rows reduced to 0 = nonzero; add ONLY
the predecessors of those obstructing rows and resolve. Columns are
never added speculatively -- the cone grows along the obstruction.

Any returned u is verified exactly by d_co == wL, so a found solution
is rigorous regardless of how the column set was chosen. Non-termination
or col-cap is reported as [O], never as a false negative claim.

Usage: python3 massieu_probe_lazy.py
Writes MASSEY_LAZY_PROBE.json.
"""
import os, sys, collections, json, time
import importlib.util
PATCH = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, PATCH)


def load_patched(name):
    path = os.path.join(PATCH, name + '.py')
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    return mod


sparse_solve = load_patched('sparse_solve')
cs = load_patched('cech_staircase')
mp = load_patched('massieu_probe')
import numpy as np
import z4r_screen as zs
import bundle1_singlets as bs
import bundle1_quartic_Q as bq

P = mp.P
KO = mp.KO
MAX_COLS = 2_000_000
MAX_ROUNDS = 12


def solve_diag(columns, rhs, nnz_cap=8_000_000):
    """sparse_solve.solve + obstruction rows. Returns (x or None,
    bad_row_indices)."""
    n = len(columns)
    A = {}
    for c, col in enumerate(columns):
        for r, v in col.items():
            if v % P:
                A.setdefault(r, {})[c] = v % P
    for r in rhs:
        A.setdefault(r, {})
    bb = {r: rhs.get(r, 0) % P for r in A}
    col_rows = collections.defaultdict(set)
    for r, row in A.items():
        for c in row:
            col_rows[c].add(r)
    piv_row_of_col = {}
    used_rows = set()
    total_nnz = sum(len(v) for v in A.values())
    for c in range(n):
        cand = None
        for r in col_rows.get(c, ()):
            if r in used_rows:
                continue
            if cand is None or len(A[r]) < len(A[cand]):
                cand = r
        if cand is None:
            continue
        r = cand
        used_rows.add(r)
        piv_row_of_col[c] = r
        inv = pow(A[r][c], P - 2, P)
        if inv != 1:
            A[r] = {cc: (v * inv) % P for cc, v in A[r].items()}
            bb[r] = (bb[r] * inv) % P
        prow = A[r]; pb = bb[r]
        targets = [r2 for r2 in col_rows.get(c, ()) if r2 != r]
        for r2 in targets:
            row2 = A[r2]
            f = row2.pop(c, 0)
            col_rows[c].discard(r2)
            if not f:
                continue
            for cc, v in prow.items():
                if cc == c:
                    continue
                old = row2.get(cc, 0)
                nv = (old - f * v) % P
                if nv:
                    if not old:
                        col_rows[cc].add(r2)
                    row2[cc] = nv
                elif old:
                    del row2[cc]
                    col_rows[cc].discard(r2)
            bb[r2] = (bb[r2] - f * pb) % P
            total_nnz += len(row2)
            if total_nnz > nnz_cap:
                raise sparse_solve.FillInError(f'fill-in exceeded {nnz_cap}')
    bad = [r for r, row in A.items() if not row and bb[r] % P]
    if bad:
        return None, bad
    x = {}
    for c, r in piv_row_of_col.items():
        if bb[r] % P:
            x[c] = bb[r] % P
    return x, []


def main():
    cicys, models = zs.load(mp.AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    k45 = tuple(a - b for a, b in zip(L[3], L[4]))
    k54 = tuple(a - b for a, b in zip(L[4], L[3]))
    tw = zs.add_char(zs.eq_twist(rec, 3), zs.eq_twist(rec, 4))
    U13 = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    rng = np.random.default_rng(2026)
    ps = bs.polys(G, U13, rng, gsym=True)

    def keep(ph):
        return lambda a, S: (zs.add_char(G.gchar(a, S), tw) ==
                             (0,) * len(G.gam) and
                             int(np.dot(U13, G.form_of(a, S)) % zs.MOD) == ph)

    C45s = bq.Complex(G, k45, keep(0))
    C54mu = bq.Complex(G, k54, keep(2))
    h45 = bq.quotient_basis(C45s, ps, 1)
    hmu = bq.quotient_basis(C54mu, ps, 1)
    print('dims: H45=', len(h45), 'Hmu=', len(hmu), flush=True)

    L45 = mp.lift_rep(G, k45, C45s, h45[0])
    mu = [mp.lift_rep(G, k54, C54mu, v) for v in hmu]
    t0 = time.time()
    z45, _ = cs.staircase_correct(G, k45, ps, L45, 'S45')
    zm = []
    for i, Lr in enumerate(mu):
        z, _ = cs.staircase_correct(G, k54, ps, Lr, f'mu{i}')
        zm.append(z)
    print(f'staircases done {time.time()-t0:.0f}s', flush=True)

    z_s = zm[0]
    wL = mp.cup_co(G, z_s, z45)
    wR = mp.cup_co(G, z45, zm[0])
    print(f'wL |supp|={len(wL)} deg={mp.deg(next(iter(wL)))} '
          f'cocycle={not cs.d_co(G, KO, ps, wL)}', flush=True)
    print(f'wR |supp|={len(wR)} deg={mp.deg(next(iter(wR)))} '
          f'cocycle={not cs.d_co(G, KO, ps, wR)}', flush=True)

    def lazy_solve(target, label):
        """Demand-driven d u = target. Returns (u_dict or None, stats).
        rhs convention: columns carry d_term coefficients, rhs = -target,
        so the raw solution satisfies d u_raw = -target; we negate."""
        D = mp.deg(next(iter(target)))
        cols = set()
        for t in target:
            for pr in cs.predecessors(G, KO, ps, t):
                if mp.deg(pr) == D - 1:
                    cols.add(pr)
        print(f'[{label}] initial cols={len(cols)}', flush=True)
        stats = {'rounds': [], 'final_cols': 0}
        u = None
        for rnd in range(MAX_ROUNDS):
            t0 = time.time()
            rows = set(target)
            col_list = sorted(cols)
            dcols = []
            for t in col_list:
                dt = cs.d_term(G, KO, ps, t)
                dcols.append(dt)
                for t2 in dt:
                    if mp.deg(t2) == D:
                        rows.add(t2)
            ridx = {t: i for i, t in enumerate(sorted(rows))}
            columns = []
            for dt in dcols:
                columns.append({ridx[t2]: c for t2, c in dt.items()
                                if t2 in ridx})
            rhs = {ridx[t]: (-v) % P for t, v in target.items()}
            nnz = sum(len(c) for c in columns)
            print(f'[{label}] round {rnd}: cols={len(col_list)} '
                  f'rows={len(ridx)} nnz={nnz} build={time.time()-t0:.0f}s',
                  flush=True)
            try:
                x, bad = solve_diag(columns, rhs)
            except sparse_solve.FillInError as e:
                stats['rounds'].append({'round': rnd, 'cols': len(col_list),
                                        'rows': len(ridx), 'nnz': nnz,
                                        'fillin_abort': str(e)})
                print(f'   [{label}] FILL-IN ABORT:', e, flush=True)
                break
            stats['rounds'].append({'round': rnd, 'cols': len(col_list),
                                    'rows': len(ridx), 'nnz': nnz,
                                    'bad': len(bad)})
            if x is not None:
                u = {col_list[c]: (-v) % P for c, v in x.items()}
                stats['final_cols'] = len(col_list)
                break
            bad_terms = [sorted(rows)[r] for r in bad]
            new_preds = set()
            for t in bad_terms:
                for pr in cs.predecessors(G, KO, ps, t):
                    if mp.deg(pr) == D - 1 and pr not in cols:
                        new_preds.add(pr)
            print(f'   [{label}] obstructed rows={len(bad_terms)} '
                  f'new_preds={len(new_preds)}', flush=True)
            if not new_preds:
                stats['cone_closed'] = True
                break
            cols |= new_preds
            if len(cols) > MAX_COLS:
                stats['aborted'] = 'col_cap'
                break
        return u, stats

    results = {}
    for label, w in (('uL', wL), ('uR', wR)):
        u, stats = lazy_solve(w, label)
        verified = False
        if u is not None:
            chk = cs.d_co(G, KO, ps, u)
            verified = (chk == w)
            print(f'[{label}] d u == target:', verified,
                  f'|du|={len(chk)} |u|={len(u)}', flush=True)
        stats['verified'] = verified
        stats['u_support'] = len(u) if u else 0
        results[label] = {'stats': stats, 'u': u}
        if u is not None:
            json.dump({json.dumps(list(t)): v for t, v in u.items()},
                      open(os.path.join(PATCH, f'MASSEY_{label}.json'), 'w'))

    json.dump({k: {'stats': v['stats'], 'has_u': v['u'] is not None}
               for k, v in results.items()},
              open(os.path.join(PATCH, 'MASSEY_LAZY_PROBE.json'), 'w'),
              indent=2)
    print('wrote MASSEY_LAZY_PROBE.json + MASSEY_uL/uR.json', flush=True)


if __name__ == '__main__':
    main()

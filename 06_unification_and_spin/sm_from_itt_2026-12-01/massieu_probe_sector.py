#!/usr/bin/env python3
"""Sector-pure Massey null-homotopy probe (2026-12-05, devin-cli).

Follow-up to massieu_probe.py / MASSEY_PROBE.json: the unrestricted
predecessor cone exploded ~30x/stage (6.5k rows -> 377k rows, 1.6M cols,
aborted at the 400k col cap). This probe restricts the cone to the
sector of the target cocycle wL = z_s cup z_45.

Why the restriction is RIGOROUS, not heuristic: the total differential
preserves the sector grading exactly. d_Cech changes only Ic; d_Koszul
sends (S,Ic,u) -> (S\\{j},Ic,u+mo) and both gradings are conserved:
  - Gamma char: mo . gam = kgam[j] (asserted in Geom.__init__), so
    gchar(u+mo, S\\{j}) = gchar(u,S);
  - g-phase: polys() keeps only monomials with
    sum_{v in evars} u13[col[v]]*mo[v] == u13[nE+j] (mod MOD), which is
    exactly the form_of shift, so dot(u13, form_of) is conserved.
Hence d u = wL splits by sector; the sigma(wL)-component u_sigma already
satisfies d u_sigma = wL (wL is sector-pure: cup adds sectors,
tw+tw=0 char, phase 2+0=2). Solving inside the sector is WLOG, and any
solution is verified exactly by d_co afterwards.

An optional exponent window (componentwise box around supp(target),
margin W) can tighten the cone further; it IS heuristic -- a failed
solve only means 'no solution in the window', never a false proof.

Usage: python3 massieu_probe_sector.py [window_margin]
Writes MASSEY_SECTOR_PROBE.json.
"""

import os, sys, collections, json, time
import importlib.util

PATCH = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, PATCH)


def load_patched(name):
    path = os.path.join(PATCH, name + ".py")
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    return mod


sparse_solve = load_patched("sparse_solve")
cs = load_patched("cech_staircase")
cech_cup = load_patched("cech_cup")
cech_lift = load_patched("cech_lift")
mp = load_patched("massieu_probe")  # reuses its setup + helpers
import numpy as np
import z4r_screen as zs
import bundle1_singlets as bs
import bundle1_quartic_Q as bq

P = mp.P
KO = mp.KO


def term_sector(G, u13, tw, term):
    """Sector of an uncollapsed term (S, Ic, u): the E1 sector of (u, S);
    Ic does not enter (d_Cech preserves it trivially)."""
    S, Ic, u = term
    return (zs.add_char(G.gchar(u, S), tw), int(np.dot(u13, G.form_of(u, S)) % zs.MOD))


def cone_solve_sector(
    G, kvec, polys, target, sec, label="", max_cols=1_500_000, max_iters=10, window=None
):
    """cone_solve restricted to one sector (+ optional u-window).
    window = (lo, hi) componentwise bounds on the exponent tuple u, or
    None. Returns (u_dict, stats)."""
    t0 = time.time()
    D = mp.deg(next(iter(target)))
    rows = set(target)
    cols = set()
    stats = {"iters": 0, "rows": 0, "cols": 0, "sector": str(sec)}

    def keep_pr(pr):
        if mp.deg(pr) != D - 1 or pr in cols:
            return False
        if term_sector(G, U13, TW, pr) != sec:
            return False
        if window is not None:
            lo, hi = window
            u = pr[2]
            for v in range(G.nvar):
                if u[v] < lo[v] or u[v] > hi[v]:
                    return False
        return True

    for it in range(max_iters):
        new_preds = set()
        for t in rows:
            for pr in cs.predecessors(G, kvec, polys, t):
                if keep_pr(pr):
                    new_preds.add(pr)
        cols |= new_preds
        stats["iters"] = it + 1
        stats["rows"] = len(rows)
        stats["cols"] = len(cols)
        print(
            f"   [{label}] iter {it}: rows={len(rows)} cols={len(cols)} "
            f"(+{len(new_preds)} preds) {time.time()-t0:.0f}s",
            flush=True,
        )
        if not new_preds and it > 0:
            break
        if len(cols) > max_cols:
            stats["aborted"] = "col_cap"
            return None, stats
        stray = set()
        for t in cols:
            for t2 in cs.d_term(G, kvec, polys, t):
                if t2 not in rows and t2 not in target:
                    stray.add(t2)
        extra = {t2 for t2 in stray if mp.deg(t2) == D}
        new_rows = extra - rows
        if not new_rows:
            break
        rows |= new_rows
        if len(rows) > max_cols:
            stats["aborted"] = "row_cap"
            return None, stats
    ridx = {t: i for i, t in enumerate(sorted(rows))}
    columns = []
    for t in sorted(cols):
        dt = cs.d_term(G, kvec, polys, t)
        columns.append({ridx[t2]: c for t2, c in dt.items() if t2 in ridx})
    rhs = {ridx[t]: (-v) % P for t, v in target.items()}
    stats["nnz_cols"] = sum(len(c) for c in columns)
    print(
        f"   [{label}] solving: {len(columns)} cols x {len(ridx)} rows, "
        f'nnz={stats["nnz_cols"]}',
        flush=True,
    )
    x = sparse_solve.solve(columns, rhs)
    stats["solve_s"] = time.time() - t0
    if x is None:
        stats["inconsistent"] = True
        return None, stats
    # A x = rhs = -target, so the cochain with d u = target is -x.
    # Same convention massieu_probe_lazy.py verified on wL and wR.
    u = {sorted(cols)[c]: (-v) % P for c, v in x.items()}
    stats["u_support"] = len(u)
    return u, stats


def main():
    global U13, TW
    window_margin = int(sys.argv[1]) if len(sys.argv) > 1 else None
    cicys, models = zs.load(mp.AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]["syms"][0])
    rec = [m for m in models if (m["cicy"], m["sym"], m["model"]) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    k45 = tuple(a - b for a, b in zip(L[3], L[4]))
    k54 = tuple(a - b for a, b in zip(L[4], L[3]))
    tw = zs.add_char(zs.eq_twist(rec, 3), zs.eq_twist(rec, 4))
    U13 = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    TW = tw
    rng = np.random.default_rng(2026)
    ps = bs.polys(G, U13, rng, gsym=True)

    def keep(ph):
        return lambda a, S: mp_sector(a, S)[1] == ph and mp_sector(a, S)[0] == (
            0,
        ) * len(G.gam)

    def mp_sector(a, S):
        return (
            zs.add_char(G.gchar(a, S), tw),
            int(np.dot(U13, G.form_of(a, S)) % zs.MOD),
        )

    C45s = bq.Complex(G, k45, keep(0))
    C54mu = bq.Complex(G, k54, keep(2))
    h45 = bq.quotient_basis(C45s, ps, 1)
    hmu = bq.quotient_basis(C54mu, ps, 1)
    print("dims: H45=", len(h45), "Hmu=", len(hmu), flush=True)

    L45 = mp.lift_rep(G, k45, C45s, h45[0])
    mu = [mp.lift_rep(G, k54, C54mu, v) for v in hmu]
    print("raw lifts:", len(L45), [len(m) for m in mu], flush=True)

    t0 = time.time()
    z45, st = cs.staircase_correct(G, k45, ps, L45, "S45")
    print(
        f"S45 corrected: |z|={len(z45)} stages={st} {time.time()-t0:.0f}s", flush=True
    )
    zm = []
    for i, Lr in enumerate(mu):
        t0 = time.time()
        z, st = cs.staircase_correct(G, k54, ps, Lr, f"mu{i}")
        print(
            f"mu{i} corrected: |z|={len(z)} stages={st} {time.time()-t0:.0f}s",
            flush=True,
        )
        zm.append(z)

    z_s = zm[0]
    z_sp = zm[0]
    wL = mp.cup_co(G, z_s, z45)
    wR = mp.cup_co(G, z45, z_sp)
    print(
        f"wL |supp|={len(wL)} deg={mp.deg(next(iter(wL)))} cocycle="
        f"{cs.d_co(G, KO, ps, wL) == {}}",
        flush=True,
    )
    print(
        f"wR |supp|={len(wR)} deg={mp.deg(next(iter(wR)))} cocycle="
        f"{cs.d_co(G, KO, ps, wR) == {}}",
        flush=True,
    )

    # sector purity check on targets
    secL = {term_sector(G, U13, tw, t) for t in wL}
    secR = {term_sector(G, U13, tw, t) for t in wR}
    print("wL sectors:", secL, " wR sectors:", secR, flush=True)
    assert len(secL) == 1 and len(secR) == 1, "target not sector-pure"
    secL, secR = secL.pop(), secR.pop()

    # optional exponent window around target support
    window = None
    if window_margin is not None:
        los = [min(t[2][v] for t in wL) - window_margin for v in range(G.nvar)]
        his = [max(t[2][v] for t in wL) + window_margin for v in range(G.nvar)]
        window = (tuple(los), tuple(his))
        print("window margin", window_margin, "lo", los, "hi", his, flush=True)

    # sanity: d preserves sector on a sample of terms
    sample = list(wL)[:20]
    bad = 0
    for t in sample:
        for t2 in cs.d_term(G, KO, ps, t):
            if term_sector(G, U13, tw, t2) != secL:
                bad += 1
    print(
        f"sector-preservation check: {bad} violations on {len(sample)} "
        f"terms x d_term",
        flush=True,
    )
    assert bad == 0, "d does NOT preserve sector -- aborting"

    uL, stL = cone_solve_sector(G, KO, ps, wL, secL, "uL(wL)", window=window)
    print("uL stats:", stL, flush=True)
    okL = False
    if uL is not None:
        chk = cs.d_co(G, KO, ps, uL)
        okL = chk == wL
        print("d uL == wL:", okL, f"|duL|={len(chk)}", flush=True)
    uR, stR = cone_solve_sector(G, KO, ps, wR, secR, "uR(wR)", window=window)
    print("uR stats:", stR, flush=True)
    okR = False
    if uR is not None:
        chk = cs.d_co(G, KO, ps, uR)
        okR = chk == wR
        print("d uR == wR:", okR, f"|duR|={len(chk)}", flush=True)

    json.dump(
        {
            "sector_L": str(secL),
            "sector_R": str(secR),
            "window_margin": window_margin,
            "sector_violations": bad,
            "wL": len(wL),
            "wR": len(wR),
            "uL": stL,
            "uR": stR,
            "verified_L": okL,
            "verified_R": okR,
        },
        open(os.path.join(PATCH, "MASSEY_SECTOR_PROBE.json"), "w"),
        indent=2,
    )


if __name__ == "__main__":
    main()

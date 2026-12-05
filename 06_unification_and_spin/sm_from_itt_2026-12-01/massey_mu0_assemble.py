#!/usr/bin/env python3
"""Assemble the mu0 Massey cochain from the verified null-homotopies.

massieu_probe_lazy.py found uL, uR with
  d uL = wL = z_mu0 cup z_45,   d uR = wR = z_45 cup z_mu0,
both exact (exit check d u == target). In a strict dga the cochain
  m_s = z_mu0 cup uR + s * (uL cup z_mu0),   s in {+1, -1},
represents <z_mu0, z_45, z_mu0> for the sign that makes d m_s = 0.
This script measures that sign and whether m is a coboundary in the
valid kO complex. It does not compute rank Q_mu or rank Q_top.
Writes MASSEY_MU0_ASSEMBLE.json.
"""

import collections, json, os, sys, time
import importlib.util

import numpy as np

PATCH = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, PATCH)


def load_patched(name):
    path = os.path.join(PATCH, name + ".py")
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    return mod


cs = load_patched("cech_staircase")
mp = load_patched("massieu_probe")
lazy = load_patched("massieu_probe_lazy")
import z4r_screen as zs
import bundle1_singlets as bs
import bundle1_quartic_Q as bq

P = mp.P
KO = mp.KO


def load_u(path):
    raw = json.load(open(path))
    out = {}
    for k, v in raw.items():
        S, Ic, u = json.loads(k)
        term = (tuple(S), tuple(tuple(I) for I in Ic), tuple(u))
        out[term] = int(v) % P
    return out


def add(A, B, s):
    out = collections.Counter()
    for t, v in A.items():
        out[t] = (out[t] + v) % P
    for t, v in B.items():
        out[t] = (out[t] + s * v) % P
    return {t: v for t, v in out.items() if v}


def lazy_null(G, ps, target, max_cols=250_000, max_rounds=3):
    """One bounded attempt at d u = target. A found u is an exact
    null-homotopy. Hitting the cap is [O], not a proof the class is nonzero."""
    D = mp.deg(next(iter(target)))
    cols = set()
    deg_hist = collections.Counter()
    empty = 0
    for t in target:
        preds = cs.predecessors(G, KO, ps, t)
        if not preds:
            empty += 1
        for pr in preds:
            deg_hist[mp.deg(pr)] += 1
            if mp.deg(pr) == D - 1:
                cols.add(pr)
    print(
        f"[m] initial cols={len(cols)} deg={D} "
        f"terms_with_no_predecessor={empty} pred_degrees={dict(deg_hist)}",
        flush=True,
    )
    out = {
        "degree": D,
        "initial_cols": len(cols),
        "terms_with_no_predecessor": empty,
        "predecessor_degree_hits": {str(k): v for k, v in sorted(deg_hist.items())},
    }
    if len(cols) > max_cols:
        out["aborted"] = "col_cap"
        return out
    for rnd in range(max_rounds):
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
            columns.append({ridx[t2]: c for t2, c in dt.items() if t2 in ridx})
        rhs = {ridx[t]: (-v) % P for t, v in target.items()}
        nnz = sum(len(c) for c in columns)
        print(
            f"[m] round {rnd}: cols={len(col_list)} rows={len(ridx)} "
            f"nnz={nnz} build={time.time()-t0:.0f}s",
            flush=True,
        )
        try:
            x, bad = lazy.solve_diag(columns, rhs)
        except Exception as e:
            out.update(
                {
                    "round": rnd,
                    "aborted": type(e).__name__,
                    "detail": str(e),
                    "cols": len(col_list),
                    "rows": len(ridx),
                }
            )
            print(f"   [m] abort {e}", flush=True)
            return out
        if x is not None:
            u = {col_list[c]: (-v) % P for c, v in x.items()}
            chk = cs.d_co(G, KO, ps, u)
            ok = chk == target
            print(f"[m] d u == m: {ok} |u|={len(u)}", flush=True)
            out.update(
                {
                    "verified": ok,
                    "u_support": len(u),
                    "cols": len(col_list),
                    "rows": len(ridx),
                    "round": rnd,
                }
            )
            return out
        new_preds = set()
        row_list = sorted(rows)
        for r in bad:
            t = row_list[r]
            for pr in cs.predecessors(G, KO, ps, t):
                if mp.deg(pr) == D - 1 and pr not in cols:
                    new_preds.add(pr)
        print(f"   [m] obstructed={len(bad)} new_preds={len(new_preds)}", flush=True)
        out.update(
            {
                "round": rnd,
                "obstructed": len(bad),
                "new_preds": len(new_preds),
                "cols": len(col_list),
            }
        )
        if not new_preds:
            out["cone_closed"] = True
            out["verified"] = False
            return out
        if len(cols) + len(new_preds) > max_cols:
            out["aborted"] = "col_cap"
            return out
        cols |= new_preds
    out["aborted"] = "round_cap"
    return out


def main():
    cicys, models = zs.load(mp.AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]["syms"][0])
    rec = [m for m in models if (m["cicy"], m["sym"], m["model"]) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    k45 = tuple(a - b for a, b in zip(L[3], L[4]))
    k54 = tuple(a - b for a, b in zip(L[4], L[3]))
    tw = zs.add_char(zs.eq_twist(rec, 3), zs.eq_twist(rec, 4))
    U13 = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    rng = np.random.default_rng(2026)
    ps = bs.polys(G, U13, rng, gsym=True)

    def keep(ph):
        return lambda a, S: (
            zs.add_char(G.gchar(a, S), tw) == (0,) * len(G.gam)
            and int(np.dot(U13, G.form_of(a, S)) % zs.MOD) == ph
        )

    C45s = bq.Complex(G, k45, keep(0))
    C54mu = bq.Complex(G, k54, keep(2))
    h45 = bq.quotient_basis(C45s, ps, 1)
    hmu = bq.quotient_basis(C54mu, ps, 1)
    L45 = mp.lift_rep(G, k45, C45s, h45[0])
    Lmu = mp.lift_rep(G, k54, C54mu, hmu[0])
    t0 = time.time()
    z45, _ = cs.staircase_correct(G, k45, ps, L45, "S45")
    zmu, _ = cs.staircase_correct(G, k54, ps, Lmu, "mu0")
    print(
        f"staircases {time.time()-t0:.0f}s |z45|={len(z45)} " f"|zmu|={len(zmu)}",
        flush=True,
    )

    uL = load_u(os.path.join(PATCH, "MASSEY_uL.json"))
    uR = load_u(os.path.join(PATCH, "MASSEY_uR.json"))
    print(f"loaded |uL|={len(uL)} |uR|={len(uR)}", flush=True)

    # Re-check the defining system against this process's cochains.
    wL = mp.cup_co(G, zmu, z45)
    wR = mp.cup_co(G, z45, zmu)
    duL = cs.d_co(G, KO, ps, uL)
    duR = cs.d_co(G, KO, ps, uR)
    print(f"d uL == wL: {duL == wL}  d uR == wR: {duR == wR}", flush=True)

    t0 = time.time()
    left = mp.cup_co(G, zmu, uR)  # a cup v
    right = mp.cup_co(G, uL, zmu)  # u cup c
    print(
        f"cups {time.time()-t0:.0f}s |a cup v|={len(left)} " f"|u cup c|={len(right)}",
        flush=True,
    )

    report = {
        "defining_system_ok": duL == wL and duR == wR,
        "wL": len(wL),
        "wR": len(wR),
        "uL": len(uL),
        "uR": len(uR),
        "a_cup_v": len(left),
        "u_cup_c": len(right),
        "signs": {},
    }
    for s, name in ((1, "+"), (-1, "-")):
        m = add(left, right, s)
        dm = cs.d_co(G, KO, ps, m)
        report["signs"][name] = {
            "support": len(m),
            "d_support": len(dm),
            "cocycle": not dm,
        }
        print(f"sign {name}: |m|={len(m)} |dm|={len(dm)} cocycle={not dm}", flush=True)
        if not dm:
            report["cocycle_sign"] = name
            report["m_support"] = len(m)
            report["m_nullhomotopy"] = lazy_null(G, ps, m)
    json.dump(
        report, open(os.path.join(PATCH, "MASSEY_MU0_ASSEMBLE.json"), "w"), indent=2
    )
    print("wrote MASSEY_MU0_ASSEMBLE.json", flush=True)


if __name__ == "__main__":
    main()

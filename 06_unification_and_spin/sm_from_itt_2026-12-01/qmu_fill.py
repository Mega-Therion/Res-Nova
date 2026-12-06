#!/usr/bin/env python3
"""Fill Q_mu over F_65521 for the g1 seed used by massieu_probe_lazy.py.

Q(s, s') = <S45^vee, m3(s, S45, s')>, the coefficient of the Serre
monomial tau in m cup z_45. tau represents the unique H^3(O_X) class and
has an empty predecessor set, so that coefficient is unchanged by
coboundaries. m3 = z_s cup uR + uL cup z_s' with d uL = z_s cup z_45
and d uR = z_45 cup z_s'.

Writes QMU_F65521.json. Does not compute Q_top.
"""

import argparse
import collections
import json
import os
import sys
import time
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
cupmod = load_patched("cech_cup")
import z4r_screen as zs
import bundle1_singlets as bs
import bundle1_quartic_Q as bq

P = mp.P
KO = mp.KO
TAU = (
    (0, 1, 2, 3, 4),
    ((0, 1), (0, 1), (0, 1), (0, 1), (0, 1, 2, 3, 4)),
    (-1,) * 13,
)


def add(A, B, s=1):
    out = collections.Counter()
    for t, v in A.items():
        out[t] = (out[t] + v) % P
    for t, v in B.items():
        out[t] = (out[t] + s * v) % P
    return {t: v for t, v in out.items() if v}


def null_homotopy(
    G, ps, target, label, max_cols=400_000, max_rounds=4, nnz_cap=40_000_000
):
    """d u = target. Same sign convention massieu_probe_lazy.py verified."""
    if not target:
        return {}, {"zero_target": True, "verified": True}
    D = mp.deg(next(iter(target)))
    cols = set()
    for t in target:
        for pr in cs.predecessors(G, KO, ps, t):
            if mp.deg(pr) == D - 1:
                cols.add(pr)
    print(f"[{label}] initial cols={len(cols)} |target|={len(target)}", flush=True)
    stats = {"rounds": []}
    u = None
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
        row_list = sorted(rows)
        ridx = {t: i for i, t in enumerate(row_list)}
        columns = []
        for dt in dcols:
            columns.append({ridx[t2]: c for t2, c in dt.items() if t2 in ridx})
        rhs = {ridx[t]: (-v) % P for t, v in target.items()}
        nnz = sum(len(c) for c in columns)
        print(
            f"[{label}] round {rnd}: cols={len(col_list)} rows={len(ridx)} "
            f"nnz={nnz} build={time.time() - t0:.0f}s",
            flush=True,
        )
        try:
            x, bad = lazy.solve_diag(columns, rhs, nnz_cap=nnz_cap)
        except Exception as e:
            stats["aborted"] = type(e).__name__
            stats["detail"] = str(e)
            print(f"   [{label}] abort {e}", flush=True)
            return None, stats
        stats["rounds"].append(
            {"round": rnd, "cols": len(col_list), "rows": len(ridx), "bad": len(bad)}
        )
        if x is not None:
            u = {col_list[c]: (-v) % P for c, v in x.items()}
            break
        new_preds = set()
        for r in bad:
            t = row_list[r]
            for pr in cs.predecessors(G, KO, ps, t):
                if mp.deg(pr) == D - 1 and pr not in cols:
                    new_preds.add(pr)
        print(
            f"   [{label}] obstructed={len(bad)} new_preds={len(new_preds)}", flush=True
        )
        if not new_preds:
            stats["cone_closed"] = True
            return None, stats
        if len(cols) + len(new_preds) > max_cols:
            stats["aborted"] = "col_cap"
            stats["new_preds"] = len(new_preds)
            return None, stats
        cols |= new_preds
    if u is None:
        stats["aborted"] = "round_cap"
        return None, stats
    chk = cs.d_co(G, KO, ps, u)
    stats["verified"] = chk == target
    stats["u_support"] = len(u)
    print(f"[{label}] d u == target: {stats['verified']} |u|={len(u)}", flush=True)
    return u, stats


def residue(G, left, right):
    """Coefficient of TAU in left cup right. Only pairs that can hit TAU."""
    by = collections.defaultdict(list)
    for (S, Ic, u), c in left.items():
        by[(S, u)].append((Ic, c))
    St, Ict, ut = TAU
    Sts = set(St)
    acc = 0
    hits = 0
    for (S2, Ic2, u2), c2 in right.items():
        if not set(S2) <= Sts:
            continue
        S1 = tuple(x for x in St if x not in set(S2))
        u1 = tuple(a - b for a, b in zip(ut, u2))
        bucket = by.get((S1, u1))
        if not bucket:
            continue
        for Ic1, c1 in bucket:
            for (S, Ic, u), cf in cupmod.uncollapsed_cup(
                G, (S1, Ic1, u1), (S2, Ic2, u2), 0, 0
            ):
                if (S, Ic, u) == TAU and cf % P:
                    acc = (acc + c1 * c2 * cf) % P
                    hits += 1
    return acc, hits


def rank_mod(M):
    A = [row[:] for row in M]
    n = len(A)
    r = 0
    for c in range(n):
        p = next((i for i in range(r, n) if A[i][c] % P), None)
        if p is None:
            continue
        A[r], A[p] = A[p], A[r]
        inv = pow(A[r][c], P - 2, P)
        A[r] = [(v * inv) % P for v in A[r]]
        for i in range(n):
            if i != r and A[i][c] % P:
                f = A[i][c]
                A[i] = [(A[i][k] - f * A[r][k]) % P for k in range(n)]
        r += 1
    return r


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lift", choices=["g1", "g2"], default="g1")
    ap.add_argument("--trial", type=int, default=0)
    ap.add_argument("--seed", type=int, default=2026)
    ap.add_argument("--out", default="QMU_F65521.json")
    args = ap.parse_args()

    cicys, models = zs.load(mp.AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]["syms"][0])
    rec = [m for m in models if (m["cicy"], m["sym"], m["model"]) == (6890, 1, 14)][0]
    L = zs.model_bundles(rec)
    k45 = tuple(a - b for a, b in zip(L[3], L[4]))
    k54 = tuple(a - b for a, b in zip(L[4], L[3]))
    tw = zs.add_char(zs.eq_twist(rec, 3), zs.eq_twist(rec, 4))
    G1 = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    G2 = np.array([2, 2, 0, 0, 0, 0, 2, 2, 2, 0, 2, 0, 0])
    lifts = {
        "g1": {"u": G1, "s45_phase": 0, "mu_phase": 2, "top_phase": 0},
        "g2": {"u": G2, "s45_phase": 2, "mu_phase": 0, "top_phase": 2},
    }
    cfg = lifts[args.lift]
    u = cfg["u"]
    # Reproduce bundle1_quartic_Q.py's shared rng stream: g1 t0, g1 t1, g2 t0, g2 t1.
    order = [("g1", 0), ("g1", 1), ("g2", 0), ("g2", 1)]
    target = order.index((args.lift, args.trial))
    rng = np.random.default_rng(args.seed)
    ps = None
    for idx, (lname, _trial) in enumerate(order[: target + 1]):
        step_u = lifts[lname]["u"]
        cand = bs.polys(G, step_u, rng, gsym=True)
        if idx == target:
            ps = cand
    assert ps is not None

    def keep(ph):
        return lambda a, S: (
            zs.add_char(G.gchar(a, S), tw) == (0,) * len(G.gam)
            and int(np.dot(u, G.form_of(a, S)) % zs.MOD) == ph
        )

    C45s = bq.Complex(G, k45, keep(cfg["s45_phase"]))
    C54mu = bq.Complex(G, k54, keep(cfg["mu_phase"]))
    C54top = bq.Complex(G, k54, keep(cfg["top_phase"]))
    h45 = bq.quotient_basis(C45s, ps, 1)
    hmu = bq.quotient_basis(C54mu, ps, 1)
    htop = bq.quotient_basis(C54top, ps, 1)
    print(f"dims H45={len(h45)} Hmu={len(hmu)} Htop={len(htop)}", flush=True)
    if len(h45) != 1 or len(hmu) != 3 or len(htop) != 2:
        raise SystemExit("sector dimensions are not 1, 3, and 2")

    assert cs.predecessors(G, KO, ps, TAU) == set()
    L45 = mp.lift_rep(G, k45, C45s, h45[0])
    t0 = time.time()
    z45, _ = cs.staircase_correct(G, k45, ps, L45, "S45")
    zmu = []
    for i, v in enumerate(hmu):
        Lr = mp.lift_rep(G, k54, C54mu, v)
        z, _ = cs.staircase_correct(G, k54, ps, Lr, f"mu{i}")
        zmu.append(z)
    ztop = []
    for i, v in enumerate(htop):
        Lr = mp.lift_rep(G, k54, C54top, v)
        z, _ = cs.staircase_correct(G, k54, ps, Lr, f"top{i}")
        ztop.append(z)
    print(
        f"staircases {time.time() - t0:.0f}s |z45|={len(z45)} "
        f"|zmu|={[len(z) for z in zmu]} |ztop|={[len(z) for z in ztop]}",
        flush=True,
    )

    uL, uR = [], []
    hstats = []
    for i, z in enumerate(zmu):
        wL = mp.cup_co(G, z, z45)
        wR = mp.cup_co(G, z45, z)
        print(
            f"mu{i} |wL|={len(wL)} cocycleL={not cs.d_co(G, KO, ps, wL)} "
            f"|wR|={len(wR)} cocycleR={not cs.d_co(G, KO, ps, wR)}",
            flush=True,
        )
        a, sa = null_homotopy(G, ps, wL, f"uL{i}")
        b, sb = null_homotopy(G, ps, wR, f"uR{i}")
        if a is None or b is None or not sa.get("verified") or not sb.get("verified"):
            raise SystemExit(f"null-homotopy failed for mu{i}: {sa} {sb}")
        uL.append(a)
        uR.append(b)
        hstats.append({"i": i, "wL": len(wL), "wR": len(wR), "uL": sa, "uR": sb})
        # Resume aid: the cochains are large, the stats are the receipt.
        json.dump(
            hstats,
            open(os.path.join(PATCH, "QMU_HOMOTOPY_STATS.json"), "w"),
            indent=2,
        )

    Q = [[None] * 3 for _ in range(3)]
    detail = []
    for i in range(3):
        for j in range(3):
            t0 = time.time()
            left = mp.cup_co(G, zmu[i], uR[j])
            right = mp.cup_co(G, uL[i], zmu[j])
            m = add(left, right, 1)
            dm = cs.d_co(G, KO, ps, m)
            # Ordered pairing matches bundle1_quartic_Q.Qblock: m3 cup S45.
            coeff, hits = residue(G, m, z45)
            recd = {
                "i": i,
                "j": j,
                "m_support": len(m),
                "dm_support": len(dm),
                "cocycle": not dm,
                "Q": coeff,
                "residue_hits": hits,
                "seconds": round(time.time() - t0, 1),
            }
            Q[i][j] = coeff
            detail.append(recd)
            print(
                f"Q[{i},{j}]={coeff} |m|={len(m)} cocycle={not dm} "
                f"hits={hits} {recd['seconds']}s",
                flush=True,
            )

    # Q_top: same defining-system pairing on the top phase block (dim 2).
    uLt, uRt = [], []
    hstats_t = []
    for i, z in enumerate(ztop):
        wL = mp.cup_co(G, z, z45)
        wR = mp.cup_co(G, z45, z)
        print(
            f"top{i} |wL|={len(wL)} cocycleL={not cs.d_co(G, KO, ps, wL)} "
            f"|wR|={len(wR)} cocycleR={not cs.d_co(G, KO, ps, wR)}",
            flush=True,
        )
        a, sa = null_homotopy(G, ps, wL, f"uLt{i}")
        b, sb = null_homotopy(G, ps, wR, f"uRt{i}")
        if a is None or b is None or not sa.get("verified") or not sb.get("verified"):
            raise SystemExit(f"null-homotopy failed for top{i}: {sa} {sb}")
        uLt.append(a)
        uRt.append(b)
        hstats_t.append({"i": i, "wL": len(wL), "wR": len(wR), "uL": sa, "uR": sb})
        json.dump(
            {"mu": hstats, "top": hstats_t},
            open(os.path.join(PATCH, "QMU_HOMOTOPY_STATS.json"), "w"),
            indent=2,
        )

    Qt = [[None] * 2 for _ in range(2)]
    detailt = []
    for i in range(2):
        for j in range(2):
            t0 = time.time()
            left = mp.cup_co(G, ztop[i], uRt[j])
            right = mp.cup_co(G, uLt[i], ztop[j])
            m = add(left, right, 1)
            dm = cs.d_co(G, KO, ps, m)
            coeff, hits = residue(G, m, z45)
            recd = {
                "i": i,
                "j": j,
                "m_support": len(m),
                "dm_support": len(dm),
                "cocycle": not dm,
                "Q": coeff,
                "residue_hits": hits,
                "seconds": round(time.time() - t0, 1),
            }
            Qt[i][j] = coeff
            detailt.append(recd)
            print(
                f"Qtop[{i},{j}]={coeff} |m|={len(m)} cocycle={not dm} "
                f"hits={hits} {recd['seconds']}s",
                flush=True,
            )

    sym = [
        [((Q[i][j] + Q[j][i]) * pow(2, P - 2, P)) % P for j in range(3)]
        for i in range(3)
    ]
    symt = [
        [((Qt[i][j] + Qt[j][i]) * pow(2, P - 2, P)) % P for j in range(2)]
        for i in range(2)
    ]
    report = {
        "field": P,
        "model": {"cicy": 6890, "sym": 1, "model": 14, "seed": args.seed, "lift": args.lift, "trial": args.trial},
        "Q_ordered": Q,
        "rank_ordered": rank_mod(Q),
        "Q_symmetrized": sym,
        "rank_symmetrized": rank_mod(sym),
        "pairs": detail,
        "homotopies": hstats,
        "Qtop_ordered": Qt,
        "rank_top_ordered": rank_mod(Qt),
        "Qtop_symmetrized": symt,
        "rank_top_symmetrized": rank_mod(symt),
        "pairs_top": detailt,
        "homotopies_top": hstats_t,
        "tau_predecessors": 0,
    }
    path = os.path.join(PATCH, args.out)
    json.dump(report, open(path, "w"), indent=2)
    print(
        f"rank mu ordered {report['rank_ordered']}/3 sym {report['rank_symmetrized']}/3 | "
        f"rank top ordered {report['rank_top_ordered']}/2 sym {report['rank_top_symmetrized']}/2",
        flush=True,
    )
    print("wrote", path, flush=True)


if __name__ == "__main__":
    main()

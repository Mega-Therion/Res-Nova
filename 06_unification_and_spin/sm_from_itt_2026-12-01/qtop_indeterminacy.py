#!/usr/bin/env python3
"""Q_top indeterminacy adjoint -- the qmu_indeterminacy.py check mirrored
onto the top phase block, on all four members (g1t0, g1t1, g2t0, g2t1).

Math (identical structure to the mu check; only the inner cochain changes):

    Q_top(i,j) = coeff of TAU in m3(z_top_i, z45, z_top_j) cup z45,
    m3 = z_i cup uR_j + uL_i cup z_j,  d uL_i = z_i cup z45,
    d uR_j = z45 cup z_j.

A second null-homotopy adds degree-1 kO cocycles eta, zeta:
    uR_j -> uR_j + eta,   uL_i -> uL_i + zeta.
The Serre residue of Q_top(i,j) then changes by
    <tau, (z_i cup eta) cup z45> + <tau, (zeta cup z_j) cup z45>,
which is LINEAR in eta / zeta. qmu_indeterminacy.linear_form computes that
linear form on degree-1 terms of the kO complex from the z45->TAU bridges;
kernel_witness below checks whether the form vanishes on every degree-1
cocycle, i.e. whether it lies in im(d*) -- the "indeterminacy adjoint".
If every form is in im(d*) (or has no valid degree-1 terms), Massey
indeterminacy cannot move any Q_top entry on this defining system.

This script does NOT recompute Q_top itself (see qmu_fill.py /
QMU_F65521_*.json for the 2x2 zeros); it only tests the indeterminacy
coset, exactly as QMU_INDETERMINACY.json did for Q_mu on g1t0.

Per member it writes QTOP_INDETERMINACY_F65521_<MEMBER>.json containing,
for each (i, order) form: the full linear form (term -> coeff), the
known-cocycle predicted-vs-measured residue checks, and the adjoint
witness (valid degree-1 restriction, image column terms, the lambda
solution or the bad rows) -- not just scalar summaries.

Requires BUNDLE1_AGLP pointing at aglp_db/sms202.m (the worktree does not
carry zn_scratch). Uses the venv python for numpy:
    BUNDLE1_AGLP=... /home/mega/.chyren/chyren_venv/bin/python3 qtop_indeterminacy.py
"""

import argparse
import collections
import json
import os
import sys
import time

import numpy as np

PATCH = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, PATCH)

import qmu_fill as q          # mp, cs, cupmod, KO, TAU, P, lazy, zs, bs, bq
import qmu_indeterminacy as qi  # deg, bridges, linear_form, summarize, ...

P = q.P
TAU = q.TAU
KO = q.KO
cs = q.cs
mp = q.mp
cupmod = q.cupmod
bq = q.bq
zs = q.zs
bs = q.bs

G1 = np.array([0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0])
G2 = np.array([2, 2, 0, 0, 0, 0, 2, 2, 2, 0, 2, 0, 0])
LIFTS = {
    "g1": {"u": G1, "s45_phase": 0, "mu_phase": 2, "top_phase": 0},
    "g2": {"u": G2, "s45_phase": 2, "mu_phase": 0, "top_phase": 2},
}
ORDER = [("g1", 0), ("g1", 1), ("g2", 0), ("g2", 1)]
MEMBER_TAG = {("g1", 0): "G1T0", ("g1", 1): "G1T1", ("g2", 0): "G2T0", ("g2", 1): "G2T1"}


def deg(term):
    return qi.deg(term)


def term_json(term):
    """Nested tuples -> nested lists for JSON witnesses."""
    return json.loads(json.dumps(term))


def pairs_json(co):
    return [[term_json(t), int(c) % P] for t, c in sorted(co.items()) if c % P]


def kernel_witness(G, ps, form):
    """qmu_indeterminacy.kernel_status, extended to return the adjoint
    witness data (valid form, image column terms, lambda solution or bad
    rows) so the 'vanishes on cocycles' claim is reproducible from the
    JSON alone. Same linear algebra, same solve_diag call."""
    valid = {
        t: c % P
        for t, c in form.items()
        if c % P and deg(t) == 1 and cs.valid(G, KO, t)
    }
    if not valid:
        return (
            {
                "valid_terms": 0,
                "vanishes_on_cocycles": True,
                "reason": "no valid terms",
            },
            None,
        )
    hit = set()
    pure = []
    for t in valid:
        dt = {k: v % P for k, v in cs.d_term(G, KO, ps, t).items() if v % P}
        if not dt:
            pure.append(t)
        hit.update(dt)
    if pure:
        return (
            {
                "valid_terms": len(valid),
                "single_term_cocycles": len(pure),
                "vanishes_on_cocycles": False,
                "reason": "a valid term in the support is already a cocycle",
            },
            None,
        )
    rows = set()
    for r in hit:
        rows |= cs.predecessors(G, KO, ps, r)
    missing = [t for t in valid if t not in rows]
    if missing:
        raise SystemExit(f"predecessor list missed {len(missing)} support terms")
    col_list = sorted(hit)
    index = {r: i for i, r in enumerate(col_list)}
    columns = [{} for _ in col_list]
    for t in rows:
        for r, v in cs.d_term(G, KO, ps, t).items():
            i = index.get(r)
            if i is not None and v % P:
                columns[i][t] = v % P
    rhs = {t: valid[t] for t in valid}
    t0 = time.time()
    try:
        sol, bad = q.lazy.solve_diag(columns, rhs, nnz_cap=40_000_000)
    except Exception as exc:
        return (
            {
                "valid_terms": len(valid),
                "image_terms": len(hit),
                "equations": len(rows),
                "aborted": str(exc),
                "vanishes_on_cocycles": None,
            },
            None,
        )
    info = {
        "valid_terms": len(valid),
        "image_terms": len(hit),
        "equations": len(rows),
        "solvable": sol is not None,
        "bad_rows": 0 if sol is not None else len(bad),
        "seconds": round(time.time() - t0, 1),
        "vanishes_on_cocycles": sol is not None,
        "reason": (
            "ell is d* lambda" if sol is not None else "ell does not vanish on ker d"
        ),
    }
    wit = None
    if sol is not None:
        wit = {
            "valid_form": pairs_json(valid),
            "image_terms": [term_json(t) for t in col_list],
            "lambda": [
                [term_json(col_list[c]), int(v) % P]
                for c, v in sorted(sol.items())
                if v % P
            ],
        }
    else:
        wit = {
            "valid_form": pairs_json(valid),
            "image_terms": [term_json(t) for t in col_list],
            "bad_rows": [term_json(t) for t in sorted(bad)],
        }
    return info, wit


def member_setup(G, rec, lift, trial, seed):
    """Reproduce qmu_fill.py's shared rng stream up to (lift, trial) and
    build the sector-filtered S45 / S54-top complexes + corrected reps."""
    L = zs.model_bundles(rec)
    k45 = tuple(a - b for a, b in zip(L[3], L[4]))
    k54 = tuple(a - b for a, b in zip(L[4], L[3]))
    tw = zs.add_char(zs.eq_twist(rec, 3), zs.eq_twist(rec, 4))
    cfg = LIFTS[lift]
    u = cfg["u"]
    target = ORDER.index((lift, trial))
    rng = np.random.default_rng(seed)
    ps = None
    for idx, (lname, _trial) in enumerate(ORDER[: target + 1]):
        step_u = LIFTS[lname]["u"]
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
    C54top = bq.Complex(G, k54, keep(cfg["top_phase"]))
    h45 = bq.quotient_basis(C45s, ps, 1)
    htop = bq.quotient_basis(C54top, ps, 1)
    print(f"  dims H45={len(h45)} Htop={len(htop)}", flush=True)
    if len(h45) != 1 or len(htop) != 2:
        raise SystemExit("sector dimensions are not 1 and 2")

    t0 = time.time()
    L45 = mp.lift_rep(G, k45, C45s, h45[0])
    z45, st45 = cs.staircase_correct(G, k45, ps, L45, "S45")
    ztop = []
    sts = []
    for i, v in enumerate(htop):
        Lr = mp.lift_rep(G, k54, C54top, v)
        z, st = cs.staircase_correct(G, k54, ps, Lr, f"top{i}")
        if z is None:
            raise SystemExit(f"staircase_correct failed for top{i} at stage {st}")
        ztop.append(z)
        sts.append(st)
    if z45 is None:
        raise SystemExit(f"staircase_correct failed for S45 at stage {st45}")
    # Exact cocycle checks in their own bundle complexes.
    if cs.d_co(G, k45, ps, z45):
        raise SystemExit("z45 is not a cocycle in the k45 complex")
    for i, z in enumerate(ztop):
        if cs.d_co(G, k54, ps, z):
            raise SystemExit(f"ztop{i} is not a cocycle in the k54 complex")
    print(
        f"  staircases {time.time() - t0:.0f}s |z45|={len(z45)} "
        f"|ztop|={[len(z) for z in ztop]} stages45={st45} stages_top={sts}",
        flush=True,
    )
    return ps, k45, k54, z45, ztop


def run_member(G, rec, lift, trial, seed):
    tag = MEMBER_TAG[(lift, trial)]
    print(f"=== member {tag} (lift={lift} trial={trial}) ===", flush=True)
    ps, k45, k54, z45, ztop = member_setup(G, rec, lift, trial, seed)
    assert cs.predecessors(G, KO, ps, TAU) == set()

    t0 = time.time()
    br = qi.bridges(G, z45)
    print(f"  z45 bridges onto tau: {len(br)} in {time.time() - t0:.1f}s", flush=True)

    known = [("z45", z45)] + [(f"ztop{i}", z) for i, z in enumerate(ztop)]
    rows = []
    for i, z in enumerate(ztop):
        for order, on_left in (("z_i cup eta", False), ("zeta cup z_i", True)):
            t0 = time.time()
            form = qi.linear_form(G, z, br, on_left)
            info = qi.summarize(G, form)
            checks = []
            if br:
                for name, cochain in known:
                    predicted = qi.apply_form(form, cochain)
                    built = mp.cup_co(
                        G, cochain if on_left else z, z if on_left else cochain
                    )
                    measured, hits = q.residue(G, built, z45)
                    checks.append(
                        {
                            "partner": name,
                            "predicted": predicted,
                            "measured": measured,
                            "hits": hits,
                            "match": predicted == measured,
                        }
                    )
                    if predicted != measured:
                        raise SystemExit(
                            f"form mismatch {tag} {order} i={i} partner={name}: "
                            f"predicted {predicted} != measured {measured}"
                        )
            kern, wit = kernel_witness(G, ps, form)
            info.update(
                {
                    "i": i,
                    "order": order,
                    "seconds": round(time.time() - t0, 1),
                    "form": pairs_json(form),
                    "known_cocycle_checks": checks,
                    "kernel": kern,
                    "adjoint_witness": wit,
                }
            )
            rows.append(info)
            print(
                f"  top{i} {order}: support={info['support']} "
                f"valid_degree1={info['valid_degree1']} "
                f"vanishes={kern.get('vanishes_on_cocycles')} "
                f"{kern.get('reason')} eqs={kern.get('equations')} "
                f"bad={kern.get('bad_rows')} {info['seconds']}s",
                flush=True,
            )

    moved = any(row["kernel"].get("vanishes_on_cocycles") is False for row in rows)
    report = {
        "field": P,
        "model": {
            "cicy": 6890,
            "sym": 1,
            "model": 14,
            "seed": seed,
            "lift": lift,
            "trial": trial,
        },
        "dims": {"H45": 1, "Htop": 2},
        "supports": {"z45": len(z45), "ztop": [len(z) for z in ztop]},
        "z45_bridges_onto_tau": len(br),
        "indeterminacy_can_move_Q_top": moved,
        "rows": rows,
    }
    path = os.path.join(
        PATCH, f"QTOP_INDETERMINACY_F65521_{tag}.json"
    )
    json.dump(report, open(path, "w"), indent=1)
    print(
        f"  wrote {path} {'MOVE' if moved else 'invariant'}", flush=True
    )
    return moved


def self_test():
    """Same synthetic TAU-pair / residue checks as qmu_indeterminacy.main."""
    S1 = (1, 2, 3, 4)
    S2 = (0,)
    Ic1 = ((0,), (0,), (0,), (0,), (0, 1, 2))
    Ic2 = ((0, 1), (0, 1), (0, 1), (0, 1), (2, 3, 4))
    u2 = (0,) * 13
    u1 = tuple(-1 - x for x in u2)
    t1 = (S1, Ic1, u1)
    t2 = (S2, Ic2, u2)
    if qi.left_factor(TAU, t2) != t1 or qi.right_factor(TAU, t1) != t2:
        raise SystemExit("complement does not recover the synthetic tau pair")
    cicys, _models = zs.load(mp.AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]["syms"][0])
    if qi.cup_coeff(G, t1, t2, TAU) != 1:
        raise SystemExit("synthetic cup coefficient is not 1")
    acc, hits = q.residue(G, {t1: 1}, {t2: 1})
    if (acc, hits) != (1, 1):
        raise SystemExit(f"residue extractor mismatch on synthetic pair: {acc} {hits}")
    print("self-test: synthetic TAU pair + residue extractor OK", flush=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--members",
        default="g1t0,g1t1,g2t0,g2t1",
        help="comma list of g1t0,g1t1,g2t0,g2t1",
    )
    ap.add_argument("--seed", type=int, default=2026)
    args = ap.parse_args()

    sel = []
    for tok in args.members.split(","):
        tok = tok.strip().lower()
        lift, tr = tok[:2], int(tok[3])
        sel.append((lift, tr))

    self_test()

    cicys, models = zs.load(mp.AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]["syms"][0])
    rec = [m for m in models if (m["cicy"], m["sym"], m["model"]) == (6890, 1, 14)][0]

    summary = {}
    for lift, trial in sel:
        summary[MEMBER_TAG[(lift, trial)]] = run_member(
            G, rec, lift, trial, args.seed
        )
    print("summary:", summary, flush=True)


if __name__ == "__main__":
    main()

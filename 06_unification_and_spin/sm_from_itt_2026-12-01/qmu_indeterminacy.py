#!/usr/bin/env python3
"""Whether Massey indeterminacy moves the Q_mu Serre residues.

A second null-homotopy adds a degree-1 cocycle: uR -> uR + eta,
uL -> uL + zeta. The Massey cochain changes by
    z_i cup eta + zeta cup z_j.
Q_ij changes by the two Serre residues
    <tau, (z_i cup eta) cup z_45> and <tau, (zeta cup z_j) cup z_45>.

Alexander-Whitney fixes the partner chart. For each term of z_45 there is
at most one cochain term w such that w cup that term can be tau, and then
at most one eta (or zeta) such that the inner cup produces w. The resulting
linear form is evaluated on every valid degree-1 term of the kO complex.
If that form is zero, no allowed indeterminacy changes Q_ij.

Writes QMU_INDETERMINACY.json. Does not recompute the 3x3.
"""

import collections
import json
import os
import time

import qmu_fill as q

P = q.P
TAU = q.TAU
cs = q.cs
cupmod = q.cupmod
KO = q.KO


def deg(term):
    return cs.cech_deg(term) - len(term[0])


def right_factor(output_term, left_term):
    """Unique R with left cup R able to hit output_term, or None."""
    So, Ico, uo = output_term
    Sl, Icl, ul = left_term
    if not set(Sl) <= set(So):
        return None
    Sr = tuple(x for x in So if x not in set(Sl))
    Ic_r = []
    for Ia, K in zip(Icl, Ico):
        p = len(Ia) - 1
        if tuple(K[: p + 1]) != tuple(Ia):
            return None
        Ib = tuple(K[p:])
        if not Ib or Ib[0] != Ia[-1]:
            return None
        Ic_r.append(Ib)
    ur = tuple(a - b for a, b in zip(uo, ul))
    return (Sr, tuple(Ic_r), ur)


def left_factor(output_term, right_term):
    """Unique L with L cup right able to hit output_term, or None."""
    So, Ico, uo = output_term
    Sr, Icr, ur = right_term
    if not set(Sr) <= set(So):
        return None
    Sl = tuple(x for x in So if x not in set(Sr))
    Ic_l = []
    for K, Ib in zip(Ico, Icr):
        q = len(Ib) - 1
        p = len(K) - (q + 1)
        if p < 0 or tuple(K[p:]) != tuple(Ib):
            return None
        Ia = tuple(K[: p + 1])
        if not Ia or Ia[-1] != Ib[0]:
            return None
        Ic_l.append(Ia)
    ul = tuple(a - b for a, b in zip(uo, ur))
    return (Sl, tuple(Ic_l), ul)


def cup_coeff(G, left, right, target):
    acc = 0
    for term, cf in cupmod.uncollapsed_cup(G, left, right, 0, 0):
        if term == target:
            acc = (acc + cf) % P
    return acc


def bridges(G, right):
    """Terms of `right` that occur as the right factor of a cup onto TAU."""
    out = []
    for term, coeff in right.items():
        w = left_factor(TAU, term)
        if w is None:
            continue
        cf = cup_coeff(G, w, term, TAU)
        if cf == 0:
            raise SystemExit("left_factor produced a chart that does not cup to tau")
        out.append((term, coeff % P, w, cf))
    return out


def linear_form(G, inner, bridges_r, inner_on_left):
    """Coeff of each partner term in the residue against z_45.

    inner_on_left False: residue((inner cup eta) cup z_45), eta on the right.
    inner_on_left True:  residue((zeta cup inner) cup z_45), zeta on the left.
    """
    form = collections.Counter()
    for t_r, c_r, w, cf_outer in bridges_r:
        for t_in, c_in in inner.items():
            if inner_on_left:
                partner = left_factor(w, t_in)
                if partner is None:
                    continue
                cf_inner = cup_coeff(G, partner, t_in, w)
            else:
                partner = right_factor(w, t_in)
                if partner is None:
                    continue
                cf_inner = cup_coeff(G, t_in, partner, w)
            if cf_inner == 0:
                continue
            form[partner] = (form[partner] + c_in * c_r * cf_inner * cf_outer) % P
    return {term: c for term, c in form.items() if c % P}


def summarize(G, form):
    deg_hist = collections.Counter()
    valid_d1 = 0
    invalid = 0
    for term, coeff in form.items():
        d = deg(term)
        ok = cs.valid(G, KO, term)
        deg_hist[f"deg{d}_{'valid' if ok else 'invalid'}"] += 1
        if not ok:
            invalid += 1
        if ok and d == 1:
            valid_d1 += 1
    return {
        "support": len(form),
        "valid_degree1": valid_d1,
        "invalid": invalid,
        "by_degree": dict(sorted(deg_hist.items())),
    }


def apply_form(form, cochain):
    acc = 0
    for term, coeff in cochain.items():
        acc = (acc + coeff * form.get(term, 0)) % P
    return acc


def kernel_status(G, ps, form):
    """Does this linear form vanish on degree-1 cocycles?

    The form is a vector ell on C^1. It vanishes on ker(d: C^1 -> C^2)
    exactly when ell = d* lambda for some degree-2 cochain lambda.
    Columns of that system are the degree-2 terms hit by d of the
    support; rows are every valid predecessor of those terms.
    """
    valid = {
        t: c % P
        for t, c in form.items()
        if c % P and deg(t) == 1 and cs.valid(G, KO, t)
    }
    if not valid:
        return {
            "valid_terms": 0,
            "vanishes_on_cocycles": True,
            "reason": "no valid terms",
        }
    images = {}
    hit = set()
    pure = []
    for t in valid:
        dt = {k: v % P for k, v in cs.d_term(G, KO, ps, t).items() if v % P}
        images[t] = dt
        if not dt:
            pure.append(t)
        hit.update(dt)
    if pure:
        return {
            "valid_terms": len(valid),
            "single_term_cocycles": len(pure),
            "vanishes_on_cocycles": False,
            "reason": "a valid term in the support is already a cocycle",
        }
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
        return {
            "valid_terms": len(valid),
            "image_terms": len(hit),
            "equations": len(rows),
            "aborted": str(exc),
            "vanishes_on_cocycles": None,
        }
    return {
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


def main():
    # Synthetic pair used to test residue() in the Q_mu run.
    S1 = (1, 2, 3, 4)
    S2 = (0,)
    Ic1 = ((0,), (0,), (0,), (0,), (0, 1, 2))
    Ic2 = ((0, 1), (0, 1), (0, 1), (0, 1), (2, 3, 4))
    u2 = (0,) * 13
    u1 = tuple(-1 - x for x in u2)
    t1 = (S1, Ic1, u1)
    t2 = (S2, Ic2, u2)
    if left_factor(TAU, t2) != t1 or right_factor(TAU, t1) != t2:
        raise SystemExit("complement does not recover the synthetic tau pair")

    import numpy as np
    import z4r_screen as zs
    import bundle1_singlets as bs
    import bundle1_quartic_Q as bq

    mp = q.mp
    cicys, models = zs.load(mp.AGLP, need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]["syms"][0])
    if cup_coeff(G, t1, t2, TAU) != 1:
        raise SystemExit("synthetic cup coefficient is not 1")
    acc, hits = q.residue(G, {t1: 1}, {t2: 1})
    if (acc, hits) != (1, 1):
        raise SystemExit(f"residue extractor mismatch on synthetic pair: {acc} {hits}")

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
    print(f"dims H45={len(h45)} Hmu={len(hmu)}", flush=True)
    if len(h45) != 1 or len(hmu) != 3:
        raise SystemExit("sector dimensions are not 1 and 3")
    assert cs.predecessors(G, KO, ps, TAU) == set()

    t0 = time.time()
    L45 = mp.lift_rep(G, k45, C45s, h45[0])
    z45, _ = cs.staircase_correct(G, k45, ps, L45, "S45")
    zmu = []
    for i, v in enumerate(hmu):
        Lr = mp.lift_rep(G, k54, C54mu, v)
        z, _ = cs.staircase_correct(G, k54, ps, Lr, f"mu{i}")
        zmu.append(z)
    print(
        f"staircases {time.time() - t0:.0f}s |z45|={len(z45)} "
        f"|zmu|={[len(z) for z in zmu]} degs "
        f"z45={collections.Counter(deg(t) for t in z45)} "
        f"zmu={[collections.Counter(deg(t) for t in z) for z in zmu]}",
        flush=True,
    )

    t0 = time.time()
    br = bridges(G, z45)
    print(f"z45 bridges onto tau: {len(br)} in {time.time() - t0:.1f}s", flush=True)
    if not br:
        # No term of this z_45 is a right factor of tau. Every cup into z_45
        # has Serre residue 0, so the linear forms are the zero form.
        sample, hits = q.residue(G, q.mp.cup_co(G, zmu[0], zmu[0]), z45)
        print(
            f"sample residue (zmu0 cup zmu0) cup z45 = {sample} hits={hits}", flush=True
        )
        if sample != 0:
            raise SystemExit("bridge finder missed a residue")

    known = [("z45", z45)] + [(f"zmu{i}", z) for i, z in enumerate(zmu)]
    rows = []
    for i, z in enumerate(zmu):
        for order, on_left in (("z_i cup eta", False), ("zeta cup z_i", True)):
            t0 = time.time()
            form = linear_form(G, z, br, on_left)
            info = summarize(G, form)
            checks = []
            if br:
                for name, cochain in known:
                    predicted = apply_form(form, cochain)
                    built = q.mp.cup_co(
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
                        raise SystemExit(f"form mismatch {order} i={i} {name}")
            kern = kernel_status(G, ps, form)
            info.update(
                {
                    "i": i,
                    "order": order,
                    "seconds": round(time.time() - t0, 1),
                    "known_cocycle_checks": checks,
                    "kernel": kern,
                }
            )
            rows.append(info)
            print(
                f"i={i} {order}: support={info['support']} "
                f"valid_degree1={info['valid_degree1']} "
                f"vanishes={kern.get('vanishes_on_cocycles')} "
                f"{kern.get('reason')} "
                f"eqs={kern.get('equations')} bad={kern.get('bad_rows')} "
                f"{info['seconds']}s",
                flush=True,
            )

    moved = any(row["kernel"].get("vanishes_on_cocycles") is False for row in rows)
    report = {
        "field": P,
        "model": {"cicy": 6890, "sym": 1, "model": 14, "seed": 2026, "lift": "g1"},
        "z45_bridges_onto_tau": len(br),
        "indeterminacy_can_move_Q": moved,
        "rows": rows,
    }
    path = os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "QMU_INDETERMINACY.json"
    )
    json.dump(report, open(path, "w"), indent=2)
    print("wrote", path, "move" if moved else "invariant", flush=True)


if __name__ == "__main__":
    main()

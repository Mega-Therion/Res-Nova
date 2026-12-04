#!/usr/bin/env python3
"""Koszul staircase correction for Bottstein lifts on the uncollapsed
Koszul x Cech complex (BLK-1932 pickup, 2026-12-04).

A raw Bottstein lift (cech_lift.ambient_lift) is a cocycle of the E1
complex only: d_Cech(lift) = 0 but d_Koszul(lift) != 0, so it is not a
representative in the total complex. This module lifts an E1 cocycle to
a genuine total cocycle by the standard staircase: while err = d z != 0,
take the top Koszul level s* in supp(err); err|_{s*} is a Cech cocycle
in each column S (|S| = s*) and is Cech-exact there, so solve
d_Cech w = -err|_{s*} column by column (d_Cech preserves (S, u), so each
(S, u) group is an independent small Cech system on the full u-graded
piece of the column); z += w lowers the error's top level by >= 1 per
stage. Corrections never touch columns |S| >= s_top(lift), so the E1
leading term (the state) is untouched by construction.

Signs: the term-wise differential d_term below mirrors
bundle1_uncollapsed.boundary_sparse EXACTLY (tensor cross-factor Cech
sign (-1)^{sum_{g<f} (|I_g|-1)}; Koszul sign (-1)^{c+posi} with c the
Cech degree of the source term). verify_substrate_fixes.py cross-checks
the two implementations against each other and checks d^2 = 0.

Requires sparse_solve.py (same directory) for the Cech primitives.
"""
import collections, itertools
import sparse_solve as ss

P = 65521


def cech_deg(term):
    return sum(len(I) - 1 for I in term[1])


def col_mvec(G, kvec, S):
    return tuple(kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m))


def valid(G, kvec, term):
    """Honest validity (no box truncation): per-factor slice sums are the
    column multidegree and u_j >= 0 for j not in I_f."""
    S, Ic, u = term
    m = col_mvec(G, kvec, S)
    for f in range(G.m):
        sl = G.slices[f]
        if sum(u[v] for v in sl) != m[f]:
            return False
        Is = set(Ic[f])
        for v in sl:
            if v not in [sl[k] for k in Is] and u[v] < 0:
                return False
    return True


def d_term(G, kvec, polys, term):
    """Total differential of a single term -> dict term->coeff.
    Mirrors bundle1_uncollapsed.boundary_sparse (corrected signs)."""
    S, Ic, u = term
    out = collections.Counter()
    c = cech_deg(term)
    # d_Cech with the tensor cross-factor sign
    for f in range(G.m):
        I_f = Ic[f]
        Is = set(I_f)
        extra = sum(len(Ic[g]) - 1 for g in range(f)) % 2
        for k in range(G.dims[f] + 1):
            if k in Is:
                continue
            J = tuple(sorted(I_f + (k,)))
            posi = sum(1 for x in J if x < k)
            sg = -1 if (posi + extra) % 2 else 1
            Ic2 = list(Ic); Ic2[f] = J
            out[(S, tuple(Ic2), u)] += sg
    # d_Koszul with total sign (-1)^{c+posi}
    for posi, j in enumerate(S):
        Sp = tuple(x for x in S if x != j)
        sg = -1 if (c + posi) % 2 else 1
        for mo, co in polys[j].items():
            u2 = tuple(a + b for a, b in zip(u, mo))
            out[(Sp, Ic, u2)] += sg * int(co)
    return {t: v % P for t, v in out.items() if v % P}


def d_co(G, kvec, polys, cochain):
    out = collections.Counter()
    for t, cf in cochain.items():
        for t2, c2 in d_term(G, kvec, polys, t).items():
            out[t2] = (out[t2] + cf * c2) % P
    return {t: v for t, v in out.items() if v}


def add(*cos):
    out = collections.Counter()
    for co in cos:
        for t, v in co.items():
            out[t] = (out[t] + v) % P
    return {t: v for t, v in out.items() if v}


def neg(co):
    return {t: (-v) % P for t, v in co.items()}


def scale(co, a):
    a %= P
    return {t: (v * a) % P for t, v in co.items()} if a else {}


def cech_terms(G, kvec, S, u, cdeg):
    """All chart tuples Ic with sum(|I_f|-1) == cdeg and (S, Ic, u) a valid
    term of the kvec complex."""
    per_factor = []
    for f in range(G.m):
        n = G.dims[f] + 1
        by = collections.defaultdict(list)
        for r in range(1, n + 1):
            for I in itertools.combinations(range(n), r):
                by[r - 1].append(I)
        per_factor.append(by)
    out = []

    def rec(f, left, acc):
        if f == G.m - 1:
            for I in per_factor[f].get(left, []):
                t = (S, tuple(acc + [I]), u)
                if valid(G, kvec, t):
                    out.append(tuple(acc + [I]))
            return
        for d in range(0, min(G.dims[f], left) + 1):
            for I in per_factor[f].get(d, []):
                rec(f + 1, left - d, acc + [I])

    rec(0, cdeg, [])
    return out


def d_cech_term(G, term):
    """Cech part of d (tensor signs) of a single term -> dict term->coeff."""
    S, Ic, u = term
    out = collections.Counter()
    for f in range(G.m):
        I_f = Ic[f]
        Is = set(I_f)
        extra = sum(len(Ic[g]) - 1 for g in range(f)) % 2
        for k in range(G.dims[f] + 1):
            if k in Is:
                continue
            J = tuple(sorted(I_f + (k,)))
            posi = sum(1 for x in J if x < k)
            sg = -1 if (posi + extra) % 2 else 1
            Ic2 = list(Ic); Ic2[f] = J
            out[(S, tuple(Ic2), u)] += sg
    return {t: v % P for t, v in out.items() if v % P}


def cech_primitive(G, kvec, S, u, target):
    """Solve d_Cech w = target on the (S, u) Cech piece. target: dict
    term->coeff, all terms (S, *, u) of one Cech degree c+1. Unknowns: all
    terms (S, *, u) of Cech degree c. Returns w dict or None."""
    terms_tgt = sorted(target)
    cdeg = cech_deg(terms_tgt[0]) - 1
    srcs = cech_terms(G, kvec, S, u, cdeg)
    tgts = cech_terms(G, kvec, S, u, cdeg + 1)
    tidx = {t: i for i, t in enumerate(tgts)}
    cols = []
    for t in srcs:
        dt = d_cech_term(G, (S, t, u))
        cols.append({tidx[t2[1]]: c for t2, c in dt.items()})
    rhs = {tidx[t[1]]: (-v) % P for t, v in target.items()}
    x = ss.solve(cols, rhs)
    if x is None:
        return None
    return {(S, srcs[c], u): v for c, v in x.items()}


def staircase_correct(G, kvec, polys, L, label=''):
    """Correct an E1 cocycle lift L to a genuine total cocycle z.
    Returns (z, stages) with d z == 0, or (None, stage) if obstructed
    (no Cech primitive in some column -- should not happen for the
    Bundle I lifts; the E1 differential of the shadow vanishes stage
    by stage). The E1 leading term is untouched: corrections are
    strictly below the lift's own Koszul level."""
    z = dict(L)
    s_top = max(len(t[0]) for t in L)
    for stage in range(s_top + 2):
        err = d_co(G, kvec, polys, z)
        if not err:
            return z, stage
        s_star = max(len(t[0]) for t in err)
        top = {t: v for t, v in err.items() if len(t[0]) == s_star}
        groups = collections.defaultdict(dict)
        for t, v in top.items():
            groups[(t[0], t[2])][t] = v
        w = {}
        for (S, u), grp in sorted(groups.items()):
            sol = cech_primitive(G, kvec, S, u, grp)
            if sol is None:
                print(f"   !! {label} stage {stage}: no Cech primitive in "
                      f"column S={S} (group size {len(grp)}) -- OBSTRUCTED")
                return None, stage
            w.update(sol)
        z = add(z, w)
        print(f"   {label} stage {stage}: err top s={s_star} |err_top|={len(top)} "
              f"groups={len(groups)} |w|={len(w)} -> |z|={len(z)}")
    return None, s_top + 2


def predecessors(G, kvec, polys, term):
    """All terms tau (in the kvec complex, honest validity) with term in
    supp(d tau): Koszul predecessors (S+{j}, Ic, u-mo) and Cech predecessors
    (S, Ic minus one chart, u) with u_k >= 0 for the removed chart coord."""
    S, Ic, u = term
    out = set()
    Ss = set(S)
    for j in range(G.K):
        if j in Ss:
            continue
        Sp = tuple(sorted(S + (j,)))
        for mo, co in polys[j].items():
            u2 = tuple(a - b for a, b in zip(u, mo))
            t2 = (Sp, Ic, u2)
            if valid(G, kvec, t2):
                out.add(t2)
    for f in range(G.m):
        if len(Ic[f]) <= 1:
            continue
        sl = G.slices[f]
        for k in Ic[f]:
            if u[sl[k]] < 0:
                continue
            J = tuple(x for x in Ic[f] if x != k)
            Ic2 = list(Ic); Ic2[f] = J
            t2 = (S, tuple(Ic2), u)
            if valid(G, kvec, t2):
                out.add(t2)
    return out

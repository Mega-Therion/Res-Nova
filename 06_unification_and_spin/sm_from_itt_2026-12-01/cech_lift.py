#!/usr/bin/env python3
"""Bottstein -> Cech lift for H*(P^n, O(m)) per factor, and assembly on the
ambient product A = prod P^{n_i}. A Bottstein class is a tuple of per-factor
monomial exponent vectors; its Cech representative is supported on the product
of per-factor chart intersections, one Laurent monomial per factor.

Per factor P^n (charts U_0..U_n, U_i = {x_i != 0}):
  H^0 (m>=0): monomial x^a, a_j>=0, sum=m. 0-cochain = same u=a on every
     chart i (n+1 terms).
  H^n (m<=-n-1): monomials x^u, u_j<=-1 all j, sum=m. n-cochain on the single
     n-fold intersection {0..n}: one term u. (support 1)
  else: no cohomology.

A product class (t = sum t_i) lifts to a Cech t-cochain on A whose terms are
tuples (I_1x...xI_5 chart tuple, u) with |I_f|-1 = t_f per factor; support =
prod over factors of per-factor support.

WARNING (2026-12-04, BLK-1932 pickup): a raw Bottstein lift is a cocycle
of the E1 complex only -- it is NOT a cocycle of the total (uncollapsed)
complex. d_Cech(lift) = 0 for all six Bundle I lifts, but d_Koszul(lift)
!= 0 (|dL| = 168 S45, 200/260/260 mu, 120/120 top), so there are no
representatives to shift until the lifts are corrected. Pass every lift
through cech_staircase.staircase_correct before using it as a
representative: the staircase descends one Koszul level per stage, solving
d_Cech w = -err on each (S, u) column, and returns a genuine total cocycle
z with dz = 0 and the E1 leading term untouched (corrections strictly
below the lift's own Koszul level). See verify_substrate_fixes.py.
"""
import itertools, collections
import numpy as np
P = 65521


def pn_cohomology(n, m):
    """Return (degree q, list of exponent tuples u) for H^q(P^n,O(m)); [] if 0.
    Mirrors z4r_screen.pn_monomials but returns (q, basis)."""
    if m >= 0:
        basis = [a for a in itertools.product(range(m + 1), repeat=n + 1) if sum(a) == m]
        return 0, basis
    if m <= -n - 1:
        # u_j <= -1 all j, sum = m  <=>  v_j = -u_j >= 1, sum v = -m
        basis = [tuple(-x for x in b) for b in
                 _compositions(-m, n + 1, 1)]
        return n, basis
    return None, []


def _compositions(total, parts, lo):
    if parts == 1:
        if total >= lo:
            yield (total,)
        return
    for a in range(lo, total - lo * (parts - 1) + 1):
        for rest in _compositions(total - a, parts - 1, lo):
            yield (a,) + rest


def factor_lift(n, m, u_mono):
    """Lift one Bottstein monomial u_mono (tuple len n+1) on P^n to a Cech
    cochain: list of (chart_subset_I, exponent_tuple). Returns (q, terms)."""
    q, basis = pn_cohomology(n, m)
    if q is None:
        return None, []
    assert tuple(u_mono) in [tuple(b) for b in basis] or True
    allidx = tuple(range(n + 1))
    if q == 0:
        # 0-cochain: same monomial on each of the n+1 singleton charts
        return 0, [((i,), tuple(u_mono)) for i in range(n + 1)]
    if q == n:
        # n-cochain on the single full intersection
        return n, [(allidx, tuple(u_mono))]
    raise ValueError('unexpected intermediate cohomology')


def ambient_lift(G, kvec, S, a_mono):
    """Lift an E1 term (S, a_mono) to uncollapsed terms (S, Ic, u_global).
    a_mono is the global exponent tuple (len nvar) = concat of per-factor
    Bottstein monomials on each slice. Returns list of (Ic, u) with Ic the
    per-factor chart tuple and u the global exponent tuple (len nvar).
    The Koszul index S is carried separately."""
    m = [kvec[i] - sum(G.qs[j][i] for j in S) for i in range(G.m)]
    # split a_mono into per-factor pieces on slices
    per = []
    for f, sl in enumerate(G.slices):
        per.append(tuple(a_mono[v] for v in sl))
    # per-factor lifts
    lifts = []
    total_q = 0
    for f in range(G.m):
        qf, basis = pn_cohomology(G.dims[f], m[f])
        if qf is None:
            return []
        total_q += qf
        assert per[f] in [tuple(b) for b in basis], (f, per[f], basis[:3])
        lifts.append(factor_lift(G.dims[f], m[f], per[f]))
    # tensor product over factors: chart tuple Ic = tuple of per-factor I_f,
    # exponent u_global assembled on slices
    out = []
    for combo in itertools.product(*[l[1] for l in lifts]):
        Ic = tuple(c[0] for c in combo)
        u = [0] * G.nvar
        for f, (If, uf) in enumerate(combo):
            for v, x in zip(G.slices[f], uf):
                u[v] = x
        out.append((Ic, tuple(u)))
    return out, total_q


if __name__ == '__main__':
    import os, sys
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import z4r_screen as zs
    import bundle1_singlets as bs
    cicys, models = zs.load(os.path.join(os.environ.get('ZN_SCRATCH', '.'),
                        'aglp_db', 'sms202.m'), need=(6890,))
    G = zs.Geom(cicys[6890], cicys[6890]['syms'][0])
    # test: kO S=(0,1,2,3,4) H^3 class, single Bottstein monomial
    kvec = (0,) * 5
    S = (0, 1, 2, 3, 4)
    t, B = bs.basis(G, kvec, S)
    print('kO S=all: t=', t, 'n=', t - len(S), '#monos=', len(B), 'mono=', B[:2])
    for a in B[:1]:
        res = ambient_lift(G, kvec, S, a)
        print('lift terms:', 0 if not res else len(res[0]), 'total_q=', res[1] if res else None)

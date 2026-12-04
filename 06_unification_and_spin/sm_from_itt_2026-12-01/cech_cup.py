#!/usr/bin/env python3
"""Cup product on the ambient Cech complex of A = prod P^{n_i}.

A term is (Ic, u): Ic = per-factor chart tuple (I_1,...,I_5), u = global
exponent tuple (len nvar). Cech degree c = sum_f (|I_f|-1).

The ambient Cech complex is the tensor product of per-factor Cech complexes.
Cup product = tensor product of per-factor cup products with Koszul signs.

Per-factor cup product on P^n for monomial cochains alpha=(I_a,u_a) [deg p]
and beta=(I_b,u_b) [deg q]: the (p+q)-cochain is nonzero only on the
(p+q+1)-subset K obtained by concatenating, giving monomial u_a+u_b when it
is regular on U_K. We implement the standard Alexander-Whitney-type formula:
  (alpha cup beta)_{k_0<...<k_{p+q}} = alpha_{k_0..k_p} * beta_{k_p..k_{p+q}}
nonzero iff {k_0..k_p}=I_a and {k_p..k_{p+q}}=I_b, i.e. I_a and I_b share
exactly the single index a_p = b_0 positioned as the junction.
"""
import itertools, collections
P = 65521


def pn_cup_terms(n, alpha, beta):
    """alpha=(I_a,u_a), beta=(I_b,u_b) exponent tuples len n+1.
    Returns list of (K, u_a+u_b, sign)."""
    I_a, u_a = alpha
    I_b, u_b = beta
    p, q = len(I_a) - 1, len(I_b) - 1
    out = []
    # K must satisfy: first p+1 elements = I_a, last q+1 = I_b.
    # Enumerate K as merge: K = sorted(I_a[:-?] ...). Simpler: K is determined
    # by requiring K[0:p+1]==list(I_a) and K[p:p+q+1]==list(I_b).
    # This forces I_a[p] == I_b[0] (the shared junction) and the union sorted.
    if I_a[p] != I_b[0]:
        return out
    # Build K: elements a_0..a_{p-1}, then junction j=I_a[p]=I_b[0], then b_1..b_q
    # but must be globally sorted and consistent: need a_{p-1} < j < b_1 and
    # all of I_a < = junction appropriately. Since I_a sorted, a_{p-1}<a_p=j.
    # I_b sorted b_0=j<b_1. K = sorted(set) but positions fixed:
    K = tuple(sorted(set(I_a) | set(I_b)))
    if len(K) != p + q + 1:
        return out
    # verify positional split
    if tuple(K[:p + 1]) != tuple(I_a):
        return out
    if tuple(K[p:p + q + 1]) != tuple(I_b):
        return out
    u = tuple(x + y for x, y in zip(u_a, u_b))
    # validity: exponents on coords NOT in K must be >=0
    Ks = set(K)
    if any(u[j] < 0 for j in range(n + 1) if j not in Ks):
        return out
    # sign convention: (-1)^{p*q}? use +1 base; refine if d fails
    out.append((K, u, 1))
    return out


def ambient_cup(G, Ic1, u1, Ic2, u2, deg1, deg2):
    """Cup product of two ambient Cech terms -> list of (Ic, u, coeff).
    Ic = per-factor chart tuple; u global exponent len nvar.
    deg_f = per-factor Cech degree |I_f|-1; total c = sum deg_f.
    Product degree c1+c2. Koszul signs handled by caller (S part)."""
    # per-factor cup, then tensor with Koszul sign for reordering factors.
    # For each factor f: (I1_f,u1_f) cup (I2_f,u2_f) -> list of (K_f, u_f, s_f)
    per_factor_results = []
    for f in range(G.m):
        sl = G.slices[f]
        n_f = G.dims[f]
        u1_f = tuple(u1[v] for v in sl)
        u2_f = tuple(u2[v] for v in sl)
        res = pn_cup_terms(n_f, (Ic1[f], u1_f), (Ic2[f], u2_f))
        if not res:
            return []
        per_factor_results.append(res)
    # tensor product over factors; sign = prod s_f (per-factor AW signs,
    # +1 in pn_cup_terms). The Koszul/tensor signs that make the cup
    # satisfy Leibniz live in uncollapsed_cup (they need S1/S2 and the
    # per-factor Cech degrees, which ambient_cup does not see); do NOT
    # add a cross sign here or the signs will be applied twice.
    out = []
    for combo in itertools.product(*per_factor_results):
        Ic = tuple(c[0] for c in combo)
        sgn = 1
        u = [0] * G.nvar
        for f, (K_f, u_f, s_f) in enumerate(combo):
            sgn = sgn * s_f % P
            for v, x in zip(G.slices[f], u_f):
                u[v] = x
        out.append((Ic, tuple(u), sgn % P))
    return out


def wedge_sign(S1, S2):
    if set(S1) & set(S2):
        return None
    inv = sum(1 for i in S1 for j in S2 if i > j)
    return -1 if inv % 2 else 1


def uncollapsed_cup(G, t1, t2, deg1, deg2):
    """t1=(S1,Ic1,u1), t2=(S2,Ic2,u2) -> list of ((S12,Ic,u), coeff).
    Koszul wedge on S, ambient cup on (Ic,u).

    Sign (CORRECTED 2026-12-04, BLK-1932 pickup): the substrate's
    wedge_sign x per-factor AW cup does NOT satisfy Leibniz. The working
    cup is
      wedge_sign(S1,S2) x (-1)^{|S1| * c2} x (-1)^{sum_{i<j} c2_i * c1_j}
        x (per-factor Alexander-Whitney cup),
    where c1_f, c2_f are the per-factor Cech degrees |I_f|-1 and
    c2 = sum_f c2_f. The (-1)^{|S1|*c2} moves the Koszul part of the first
    factor past the Cech part of the second; the cross exponent moves
    the second factor's Cech degree at earlier factors past the first
    factor's at later ones (the exponent runs i<j on c2_i*c1_j -- the
    reversed exponent sum_{f>g} c2_f*c1_g is wrong and was pinned by a
    concrete defect pair, phase0f). Verified: single-term Leibniz 16/16,
    aggregate random-cochain Leibniz 30/30; z_mu0 cup z45 is a cocycle.
    See verify_substrate_fixes.py.
    """
    S1, Ic1, u1 = t1
    S2, Ic2, u2 = t2
    sg = wedge_sign(S1, S2)
    if sg is None:
        return []
    c1f = [len(I) - 1 for I in Ic1]
    c2f = [len(I) - 1 for I in Ic2]
    if (len(S1) * sum(c2f)) % 2:
        sg = -sg
    if sum(c2f[i] * c1f[j] for i in range(len(Ic1))
           for j in range(i + 1, len(Ic1))) % 2:
        sg = -sg
    S12 = tuple(sorted(set(S1) | set(S2)))
    res = []
    for Ic, u, cf in ambient_cup(G, Ic1, u1, Ic2, u2, deg1, deg2):
        res.append(((S12, Ic, u), (sg * cf) % P))
    return res


if __name__ == '__main__':
    # self-test: P^1 H^0 x H^0 -> H^0 (polynomial multiplication)
    print(pn_cup_terms(1, ((0,), (1, 0)), ((0,), (0, 1))))
    print(pn_cup_terms(1, ((1,), (1, 0)), ((1,), (0, 1))))

#!/usr/bin/env python3
"""Per-factor Cech complex for H*(P^n, O(m)) on the standard affine cover.

Charts I subseteq {0..n}; a t-cochain assigns to each (t+1)-subset I a
section of O(m)|_{U_I}: Laurent monomials x^u, sum(u)=m, u_j>=0 for j not in I.
Exponents truncated to a box; the Cech differential preserves u, so the
complex is a direct sum of tiny u-graded pieces.
"""
import itertools, collections
import numpy as np

P = 65521


def chart_monoms(n, m, I, B):
    """All u in Z^{n+1} with sum m, u_j>=0 for j not in I, u_j in [-B, m+B] for j in I.
    Returns list of tuples. Enumerates free (I) coords then solves fixed coords."""
    I = tuple(sorted(I))
    Is = set(I)
    free = [j for j in range(n + 1) if j in Is]
    fixed = [j for j in range(n + 1) if j not in Is]
    lo, hi = -B, m + B
    out = []
    nf = len(fixed)
    # precompute allowed values for fixed coords: 0..m+B (upper safe since sum=m and free>=-B*nf? use m+B*len(free))
    fhi = m + B * len(free)
    for fv in itertools.product(range(lo, hi + 1), repeat=len(free)):
        rem = m - sum(fv)
        if nf == 0:
            if rem == 0:
                u = [0] * (n + 1)
                for j, v in zip(free, fv): u[j] = v
                out.append(tuple(u))
            continue
        # fixed coords >=0, sum=rem, each <= fhi
        if rem < 0 or rem > nf * fhi: continue
        # enumerate compositions of rem into nf parts <= fhi
        acc = [0] * nf
        def rec(k, left):
            if k == nf - 1:
                if left <= fhi:
                    acc[k] = left
                    u = [0] * (n + 1)
                    for j, v in zip(free, fv): u[j] = v
                    for j, v in zip(fixed, acc): u[j] = v
                    out.append(tuple(u))
                return
            for v in range(min(left, fhi) + 1):
                acc[k] = v
                rec(k + 1, left - v)
        rec(0, rem)
    return out


def build(n, m, B):
    """by_t[t] = sorted list of (I, u). t = |I|-1."""
    by_t = collections.defaultdict(list)
    for r in range(1, n + 2):
        for I in itertools.combinations(range(n + 1), r):
            for u in chart_monoms(n, m, I, B):
                by_t[r - 1].append((I, u))
    for t in by_t: by_t[t].sort()
    return dict(by_t)


def boundary_mats(by_t, n):
    """Return dict t -> dense (dim C^{t+1}) x (dim C^t) matrix mod P."""
    mats = {}
    for t, lst in by_t.items():
        tgt = by_t.get(t + 1, [])
        tidx = {term: i for i, term in enumerate(tgt)}
        M = np.zeros((len(tgt), len(lst)), dtype=np.int64)
        allidx = list(range(n + 1))
        for c, (I, u) in enumerate(lst):
            Is = set(I)
            for k in allidx:
                if k in Is: continue
                J = tuple(sorted(I + (k,)))
                pos = sum(1 for x in J if x < k)
                sg = -1 if pos % 2 else 1
                ok = all(u[j] >= 0 for j in allidx if j not in J)
                if not ok: continue
                ti = tidx.get((J, u))
                if ti is None: continue
                M[ti, c] = (M[ti, c] + sg) % P
        mats[t] = M
    return mats


def dims(by_t, mats):
    """Cohomology dims via ranks."""
    out = {}
    ts = sorted(by_t)
    def rmod(M):
        if M.size == 0: return 0
        M = M.copy() % P; rows, cols = M.shape; r = 0
        for c in range(cols):
            p = next((i for i in range(r, rows) if M[i, c] % P), None)
            if p is None: continue
            M[[r, p]] = M[[p, r]]
            M[r] = M[r] * pow(int(M[r, c]), P - 2, P) % P
            for i in range(rows):
                if i != r and M[i, c] % P: M[i] = (M[i] - M[i, c] * M[r]) % P
            r += 1
            if r == rows: break
        return r
    rk = {t: rmod(mats[t]) for t in ts}
    for t in ts:
        ker = by_t[t].__len__() - rk.get(t, 0)
        im = rk.get(t - 1, 0)
        out[t] = ker - im
    return out


if __name__ == '__main__':
    import sys
    for (n, m, B) in [(1, 0, 4), (1, -2, 4), (1, 2, 4), (4, 0, 3), (4, -5, 3), (4, 1, 3)]:
        by = build(n, m, B)
        sizes = {t: len(v) for t, v in sorted(by.items())}
        mats = boundary_mats(by, n)
        hd = dims(by, mats)
        print(f'P^{n} O({m}) B={B}: sizes={sizes} H*={hd}')

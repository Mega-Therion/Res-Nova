#!/usr/bin/env python3
"""Sparse linear algebra over F_65521: solve A x = b with A given as a list of
columns (dict row->coeff). Deterministic RREF with min-fill pivot choice and a
maintained column->rows index. Returns solution dict {col: coeff} or None if
inconsistent. Raises FillInError if intermediate nonzeros exceed the cap."""
import collections

P = 65521


class FillInError(Exception):
    pass


def solve(columns, rhs, nnz_cap=6_000_000):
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
                raise FillInError(f'fill-in exceeded cap {nnz_cap}')
    for r, row in A.items():
        if not row and bb[r] % P:
            return None
    x = {}
    for c, r in piv_row_of_col.items():
        if bb[r] % P:
            x[c] = bb[r] % P
    return x


def apply_cols(columns, x):
    out = collections.Counter()
    for c, v in x.items():
        for r, cv in columns[c].items():
            out[r] = (out[r] + v * cv) % P
    return {r: v for r, v in out.items() if v}

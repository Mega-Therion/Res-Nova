#!/usr/bin/env python3
"""Chi-squared versus alignment for the Milky Way dwarfs.

The Cassini 1-sigma ceiling is s <= 0.534. This scan asks where the dwarf
chi-squared is lowest, on the same mixture as dwarf_alignment_test.py.
"""

import json
from pathlib import Path

import numpy as np

import dwarf_alignment_test as A
import dwarf_screening_test as D
from efe_quadrupole_q2 import A0_DERIVED
from shear_selective import S_CASSINI

HERE = Path(__file__).resolve().parent
GRID = np.round(np.linspace(0.0, 1.0, 21), 4)


def best(ds, ml, vmw, a0):
    rows = []
    for s in GRID:
        chi, n = A.score(ds, float(s), ml, vmw, a0, None)
        rows.append((float(s), chi, n))
    s_star, chi_star, n = min(rows, key=lambda r: r[1])
    # Delta chi2 = 1 rough one-parameter window.
    inside = [r for r in rows if r[1] <= chi_star + 1.0]
    return {
        "ml": ml,
        "vmw": vmw,
        "s_best": s_star,
        "chi2_best": chi_star,
        "n": n,
        "s_lo_dchi1": inside[0][0],
        "s_hi_dchi1": inside[-1][0],
        "inside_cassini": bool(s_star <= S_CASSINI + 1e-9),
        "chi2_at_0": rows[0][1],
        "chi2_at_cassini": min(rows, key=lambda r: abs(r[0] - S_CASSINI))[1],
        "chi2_at_1": rows[-1][1],
    }


def main():
    ds = D.load()
    a0 = A0_DERIVED
    primary = best(ds, 2.0, 200, a0)
    brackets = [
        best(ds, ml, vmw, a0) for ml in (1.0, 2.0, 3.0) for vmw in (180, 200, 220)
    ]
    out = {
        "s_cassini": S_CASSINI,
        "grid": GRID.tolist(),
        "primary": primary,
        "brackets": brackets,
    }
    print(
        f"primary M/L=2 V=200  s_best={primary['s_best']:.2f}"
        f"  chi2={primary['chi2_best']:.1f}"
        f"  dchi2=1 window [{primary['s_lo_dchi1']:.2f}, {primary['s_hi_dchi1']:.2f}]"
        f"  inside Cassini: {primary['inside_cassini']}"
    )
    n_in = sum(1 for b in brackets if b["inside_cassini"])
    print(f"brackets with s_best <= {S_CASSINI}: {n_in}/{len(brackets)}")
    for b in brackets:
        print(
            f"  M/L={b['ml']:.0f} V={b['vmw']:.0f}"
            f"  s={b['s_best']:.2f}  chi2={b['chi2_best']:.1f}"
            f"  window [{b['s_lo_dchi1']:.2f}, {b['s_hi_dchi1']:.2f}]"
        )
    dest = HERE / "DWARF_ALIGNMENT_SCAN.json"
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(f"wrote {dest}")


if __name__ == "__main__":
    main()

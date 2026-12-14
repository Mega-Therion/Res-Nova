#!/usr/bin/env python3
"""Acceleration and tide where half-light radii agree within a factor of 1.5.

Same dark-fraction bins and the same gas-on fractions as the tide comparison:
MaNGA Salpeter share times 1.10, SPARC with Vgas. Inside each bin both samples are cut to the radii that lie within a factor
of 1.5 of both medians. That is the overlap in which the half-light radii
agree.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import run_dynpop_anchor as R
import tide_compare as T

FACTOR = 1.5


def common_window(rad_m, rad_s):
    """Radii within a factor FACTOR of both sample medians."""
    if len(rad_m) == 0 or len(rad_s) == 0:
        return None
    med_m = float(np.median(rad_m))
    med_s = float(np.median(rad_s))
    lo = max(med_m / FACTOR, med_s / FACTOR)
    hi = min(med_m * FACTOR, med_s * FACTOR)
    if not (lo < hi):
        return None
    return lo, hi


def main() -> None:
    g_m, rad_m, share = T.manga()
    f_m = 1.0 - share * (1.0 + R.MU_GAS_LATE)
    g_s, f_s, rad_s = T.sparc(True)
    print(
        f"factor {FACTOR:.1f}  manga {len(f_m)}  sparc {len(f_s)}  gas on",
        flush=True,
    )
    rows = []
    for lo, hi in zip(T.EDGES[:-1], T.EDGES[1:]):
        mm = (f_m > lo) & (f_m <= hi)
        ss = (f_s > lo) & (f_s <= hi)
        window = common_window(rad_m[mm], rad_s[ss])
        label = f"f ({lo:.2f},{hi:.2f}]"
        if window is None:
            med_m = np.median(rad_m[mm]) / M.KPC if mm.sum() else float("nan")
            med_s = np.median(rad_s[ss]) / M.KPC if ss.sum() else float("nan")
            print(
                f"  {label}  manga {int(mm.sum())}  sparc {int(ss.sum())}"
                f"  med_R_kpc {med_m:.2f} {med_s:.2f}"
                f"  no common radius within {FACTOR:.1f}",
                flush=True,
            )
            continue
        wlo, whi = window
        keep_m = (rad_m[mm] >= wlo) & (rad_m[mm] <= whi)
        keep_s = (rad_s[ss] >= wlo) & (rad_s[ss] <= whi)
        gm, rm = g_m[mm][keep_m], rad_m[mm][keep_m]
        gs, rs = g_s[ss][keep_s], rad_s[ss][keep_s]
        if len(gm) == 0 or len(gs) == 0:
            print(
                f"  {label}  manga {int(mm.sum())}->{len(gm)}"
                f"  sparc {int(ss.sum())}->{len(gs)}  missing",
                flush=True,
            )
            continue
        tide_ratio = np.median(gm / rm) / np.median(gs / rs)
        g_ratio = np.median(gm) / np.median(gs)
        r_ratio = np.median(rm) / np.median(rs)
        rows.append((label, len(gm), len(gs), g_ratio, tide_ratio, r_ratio))
        print(
            f"  {label}  manga {int(mm.sum())}->{len(gm)}"
            f"  sparc {int(ss.sum())}->{len(gs)}"
            f"  g_ratio {g_ratio:.3f}  tide_ratio {tide_ratio:.3f}"
            f"  R_ratio {r_ratio:.3f}"
            f"  med_R_kpc {np.median(rm) / M.KPC:.2f} {np.median(rs) / M.KPC:.2f}",
            flush=True,
        )
    dark = [row for row in rows if row[0].startswith("f (0.60")]
    if dark:
        _, _, _, g_ratio, tide_ratio, r_ratio = dark[0]
        if g_ratio >= 2.5:
            verdict = "stays near 3"
        elif g_ratio <= 2.0:
            verdict = "falls"
        else:
            verdict = "between 2 and 2.5"
        print(
            f"darkest g_ratio {g_ratio:.3f} {verdict}"
            f"  tide_ratio {tide_ratio:.3f}  R_ratio {r_ratio:.3f}",
            flush=True,
        )
    print("radius_match CHECK_OK", flush=True)
    print("NOT claimed: a new mu or a recovered SPARC a0", flush=True)


if __name__ == "__main__":
    main()

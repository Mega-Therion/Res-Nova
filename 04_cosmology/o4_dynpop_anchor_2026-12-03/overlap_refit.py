#!/usr/bin/env python3
"""Forward Salpeter a0 where MaNGA sits inside the SPARC acceleration range.

The dark-fraction bins are the same edges as accel_compare.py. A MaNGA galaxy
is kept when its acceleration lies between the 10th and 90th percentile of
the SPARC half-light points in its bin. Galaxies with f outside (0, 0.95)
are not in those bins.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import accel_compare as A
import run_dynpop_anchor as R


def report(name, g, f):
    share = 1.0 - f
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    out = R.fit(R.view(g, f, s_f))
    lo, hi = [None if x is None else x / R.A0_REF for x in out["ci95"]]
    print(
        f"{name}: n_in {len(f)}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
        f"  ci95 {[None if x is None else round(x, 3) for x in (lo, hi)]}"
        f"  n_fit {out['n_fit']}  dropped {out['n_dropped_f']}"
        f"  at_edge {out['at_edge']}",
        flush=True,
    )


def main() -> None:
    g_m, share = A.imf_zero.sample()
    f_m = 1.0 - share
    g_s, f_s = A.sparc_half_light()
    keep = np.zeros(len(f_m), dtype=bool)
    for lo, hi in zip(A.EDGES[:-1], A.EDGES[1:]):
        sm = (f_s > lo) & (f_s <= hi)
        mm = (f_m > lo) & (f_m <= hi)
        if sm.sum() < 5:
            print(
                f"bin ({lo:.2f},{hi:.2f}] sparc n {int(sm.sum())} skipped", flush=True
            )
            continue
        glo, ghi = np.quantile(g_s[sm], [0.10, 0.90])
        inside = mm & (g_m >= glo) & (g_m <= ghi)
        keep |= inside
        print(
            f"bin ({lo:.2f},{hi:.2f}]  sparc g [{glo:.3e},{ghi:.3e}]"
            f"  manga {int(mm.sum())}  inside {int(inside.sum())}",
            flush=True,
        )
    report("overlap", g_m[keep], f_m[keep])
    dark = (f_m > 0.6) & (f_m <= 0.95)
    report("drop f>0.6", g_m[~dark], f_m[~dark])
    print("overlap_refit CHECK_OK", flush=True)
    print("NOT claimed: the overlap is the SPARC law", flush=True)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Score the registered joint profile at the canon SPARC scale.

The scale is T1_baseline_175.a0_best in
02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json, the value CANON.md
prints as 1.1607e-10. The profile, the keep gate, and the 95% threshold
3.841 are the ones R.fit uses. dchi2 is 2 times (peak minus the profile) at
that scale. The three pieces are the full sample, the galaxies at or below
the quartile edge, and the galaxies above it.
"""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R

THR95 = 3.841
JSON = (
    Path(__file__).resolve().parents[2]
    / "02_galaxy_dynamics"
    / "A0_DISTANCE_CORRECTED_2026-09-16.json"
)


def load_canon() -> tuple[float, float, float]:
    t1 = json.loads(JSON.read_text())["treatments"]["T1_baseline_175"]
    lo, hi = t1["bootstrap_95"]
    return float(t1["a0_best"]), float(lo), float(hi)


def profile(g: np.ndarray, share: np.ndarray):
    f = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    view = R.view(g, f, s_f)
    keep = (
        np.isfinite(view["f"])
        & np.isfinite(view["lng"])
        & (view["f"] > R.F_KEEP[0])
        & (view["f"] < R.F_KEEP[1])
    )
    kept = {k: np.asarray(x)[keep] for k, x in view.items()}
    like = M.JointA0Likelihood(kept, "fdm")
    summary = like.fit(R.GRID)
    extended = False
    if summary["sig_best"] >= 0.35 - 1e-12:
        summary = like.fit(R.GRID, sig_grid=R.SIG_EXT)
        extended = True
    return summary, int(keep.sum()), int((~keep).sum()), extended


def report(
    name: str,
    g: np.ndarray,
    share: np.ndarray,
    canon: float,
    sparc_lo: float,
    sparc_hi: float,
) -> None:
    summary, n_fit, dropped, extended = profile(g, share)
    a0 = math.exp(summary["lna0_hat"])
    ci = [None if x is None else math.exp(x) for x in summary["ci95"]]
    d_ref = M.dchi2_at(summary, math.log(R.A0_REF))
    d_canon = M.dchi2_at(summary, math.log(canon))
    lo, hi = ci
    print(
        f"{name}: n_in {len(g)}  n_fit {n_fit}  dropped {dropped}"
        f"  at_edge {summary['at_edge']}  sig_extended {extended}",
        flush=True,
    )
    print(
        f"  a0 {a0:.6e}  a0/A0_REF {a0 / R.A0_REF:.3f}  a0/canon {a0 / canon:.3f}"
        f"  ci95_abs {[None if x is None else f'{x:.6e}' for x in ci]}"
        f"  ci95_over_ref {[None if x is None else round(x / R.A0_REF, 3) for x in ci]}",
        flush=True,
    )
    print(
        f"  dchi2_at_A0_REF {d_ref:.2f}  inside95 {d_ref <= THR95}"
        f"  dchi2_at_canon {d_canon:.2f}  inside95 {d_canon <= THR95}"
        f"  peak_inside_sparc_bootstrap {sparc_lo <= a0 <= sparc_hi}"
        f"  canon_inside_ci95 {lo is not None and hi is not None and lo <= canon <= hi}",
        flush=True,
    )


def main() -> None:
    canon, sparc_lo, sparc_hi = load_canon()
    g, share = imf_zero.sample()
    f = 1.0 - share
    view = R.view(g, f, np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS))
    in_gate = (
        np.isfinite(view["f"])
        & np.isfinite(view["lng"])
        & (view["f"] > R.F_KEEP[0])
        & (view["f"] < R.F_KEEP[1])
    )
    edge = float(np.quantile(view["f"][in_gate], 0.75))
    above = f > edge
    print(
        f"canon {canon:.16e}  canon/A0_REF {canon / R.A0_REF:.4f}"
        f"  sparc_bootstrap_95 {[f'{sparc_lo:.6e}', f'{sparc_hi:.6e}']}"
        f"  q4_edge {edge:.3f}  above {int(above.sum())}  below {int((~above).sum())}",
        flush=True,
    )
    report("full", g, share, canon, sparc_lo, sparc_hi)
    report("below the quartile", g[~above], share[~above], canon, sparc_lo, sparc_hi)
    report("the quartile", g[above], share[above], canon, sparc_lo, sparc_hi)
    print("canon_scale_likelihood CHECK_OK", flush=True)
    print("NOT claimed: agreement with the canon scale is a new mu", flush=True)


if __name__ == "__main__":
    main()

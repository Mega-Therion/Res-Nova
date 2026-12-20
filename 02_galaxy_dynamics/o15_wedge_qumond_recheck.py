#!/usr/bin/env python3
"""O15 stage-1.5: QUMOND+nuisance recheck of the feasible wedge.

Registered under O15 (MONOGRAPH_NAMED_OPENS_2026-12-17): the stage-1 algebraic
map (O15_MAP_REPAIR_FEASIBILITY.md) named the feasible wedge {mu_rar,
(p~1, kappa~1.7-1.8)} on the shapes-only channel. This driver runs the wedge
members through the identical frozen Tier-1 2D axisymmetric QUMOND pipeline
(phantom-halo solve, (Yd,Yb,fd,inc) nuisance marginalization, galaxy
bootstrap) at eta=0 — same gate definitions as SPARC_TIER1_QUMOND_2D.json —
and reports whether the algebraic {mu_rar, (1,1.75)} tie survives the solve
or breaks (sets whether the derivation-hunt brief carries one target or two).

Added wedge members (Gate-1 status from O15_MAP_FEASIBILITY.json):
  (1.0,1.70)  pass, margin ~14x     (deep inside wedge)
  (1.25,1.75) pass, margin ~4.2x
  (0.75,1.75) pass, margin ~1.26x   (thin)
  (1.5,1.80)  pass, margin ~1.33x   (thin, other edge)
  (1.0,1.80)  FAIL algebraically    (boundary probe — tests whether the
                                     solve agrees with the Gate-1 exclusion)

Usage: python3 o15_wedge_qumond_recheck.py [--workers 8] [--out PATH]
Writes O15_WEDGE_QUMOND.json.
"""
import argparse
import json
from pathlib import Path

import sparc_mu_shape_sweep as mu_lib
import sparc_tier1_qumond_2d as q

WEDGE = {
    "1,1.7": (1.0, 1.70),
    "1.25,1.75": (1.25, 1.75),
    "0.75,1.75": (0.75, 1.75),
    "1.5,1.8": (1.5, 1.80),
    "1,1.8": (1.0, 1.80),
}

_orig_build = q.build_models


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--n-quad", type=int, default=q.N_QUAD)
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    models = _orig_build()
    for name, pk in WEDGE.items():
        models[name] = mu_lib.build_inverse(pk=pk)
    q.build_models = lambda: models

    res = q.run_benchmark(workers=args.workers, n_quad=args.n_quad)
    res["wedge_recheck"] = {
        "purpose": "O15 stage-1.5: does the algebraic {mu_rar,(1,1.75)} tie "
                   "survive the QUMOND+nuisance solve?",
        "added_models": {k: {"p": v[0], "kappa": v[1]} for k, v in WEDGE.items()},
        "gate1_status": {
            "1,1.7": "pass (margin ~14x)", "1.25,1.75": "pass (~4.2x)",
            "0.75,1.75": "pass (~1.26x)", "1.5,1.8": "pass (~1.33x)",
            "1,1.8": "FAIL algebraically (boundary probe)",
        },
        "eta": 0.0,
    }
    out_path = Path(args.out or str(
        Path(__file__).with_name("O15_WEDGE_QUMOND.json")))
    out_path.write_text(json.dumps(res, indent=2, allow_nan=False) + "\n",
                        encoding="utf-8")
    print(f"Wrote {out_path}")
    for key in ("canon_tier1_374_all_171", "li2018_545_all_171",
                "li2018_545_clean_Q12_inc30"):
        blk = res[key]
        print(f"  {key}:")
        for pk, pw in blk["pairwise_vs_mu_std"].items():
            ci = pw["bootstrap_95ci_total_chi2"]
            print(f"    {pk}: dChi2={pw['delta_total_chi2']:+.1f} "
                  f"wins={pw['rival_wins_galaxies']}/{blk['n_galaxies']} "
                  f"95%CI=[{ci[0]:+.1f},{ci[2]:+.1f}]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

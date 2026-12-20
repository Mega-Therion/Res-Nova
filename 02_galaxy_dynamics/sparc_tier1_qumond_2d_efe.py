#!/usr/bin/env python3
"""EFE-inclusive Tier-1 2D axisymmetric QUMOND refit (O15 / R15 obligation).

Registered obligation under RULINGS.md R15 + named open O15
(MONOGRAPH_NAMED_OPENS_2026-12-17): does the quantified mu_std deficit in
Tier-1 2D QUMOND survive including the external-field effect, or does the
deficit live in the pipeline rather than the mu-shape?

Method — zero surgery to the frozen instrument: the corpus's declared
environmental screening (environment_screening.py) is
    nu_eff = 1 + S(eta) (nu - 1),   S_i(eta) = 1 - mu_i(eta),
evaluated per candidate total law mu_i. Since nu = x(y)/y, this is exactly a
remapped interpolating law
    x_eff(y) = y + S_i (x_i(y) - y),
so each model's monotone inverse is wrapped and the identical Tier-1 2D
pipeline (phantom-halo solve, nuisance marginalization, bootstrap) runs
unchanged. At eta = 0 every S_i = 1 and the frozen SPARC_TIER1_QUMOND_2D.json
receipt is reproduced exactly.

Scope note: this implements the scalar-suppression EFE form (uniform external
field, leading term for eta << 1 field galaxies). The full nonspherical
quadrupole EFE is a different instrument (NONSPHERICAL_EFE_SOLVER) and is
explicitly out of scope for this refit.

Usage:  python3 sparc_tier1_qumond_2d_efe.py --eta 0.1 [--workers 8] [--out PATH]
Writes SPARC_TIER1_QUMOND_2D_EFE_<eta>.json.
"""
import argparse
import json
from pathlib import Path

import numpy as np

import sparc_mu_shape_sweep as mu_lib
import sparc_tier1_qumond_2d as q


def _rar_mu_of_x():
    """mu_rar as mu(x) = y(x)/x: RAR gives x(y); tabulate the inverse."""
    y = np.logspace(-8, 8, 4000)
    x = np.clip(q.mu_rar_x_of_y(y), 1e-12, None)
    mu = y / x
    keep = np.concatenate(([True], np.diff(x) > 0))
    return lambda xx: np.interp(
        np.log10(np.clip(xx, 1e-12, None)), np.log10(x[keep]), mu[keep],
        left=0.0, right=mu[-1])


def _pk_mu_of_x():
    mu_arr, x_arr = mu_lib.x_of_mu_ode(1.0, 1.75)
    return lambda xx: np.interp(
        np.log10(np.clip(xx, 1e-12, None)), np.log10(x_arr), mu_arr,
        left=mu_arr[0], right=mu_arr[-1])


def mu_of_x(name: str):
    if name == "mu_rar":
        return _rar_mu_of_x()
    if name == "1,1.75":
        return _pk_mu_of_x()
    return mu_lib.RIVALS[name]


def screened_models(base_models: dict, eta: float) -> tuple[dict, dict]:
    """Each model's inverse wrapped as x_eff(y) = y + S_i (x_i(y) - y)."""
    eff, s_map = {}, {}
    for name, inv in base_models.items():
        s = 1.0 - float(np.asarray(mu_of_x(name)(eta)))
        s_map[name] = s
        def wrapped(y, _inv=inv, _s=s):
            y = np.asarray(y, dtype=float)
            return y + _s * (_inv(y) - y)
        eff[name] = wrapped
    return eff, s_map


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--eta", type=float, required=True,
                    help="external field eta = g_ext / a0 (uniform scalar screening)")
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--n-quad", type=int, default=q.N_QUAD)
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    eff, s_map = screened_models(q.build_models(), args.eta)
    q.build_models = lambda: eff
    res = q.run_benchmark(workers=args.workers, n_quad=args.n_quad)
    res["efe"] = {
        "eta": args.eta,
        "screening_form": "nu_eff = 1 + S_i (nu - 1),  S_i = 1 - mu_i(eta)  per candidate law",
        "S_per_model": s_map,
        "scope": "scalar suppression (uniform external field); nonspherical quadrupole EFE out of scope",
        "obligation": "O15 / R15 registered refit",
    }
    out_path = Path(args.out or str(
        Path(__file__).with_name(f"SPARC_TIER1_QUMOND_2D_EFE_{args.eta:g}.json")))
    out_path.write_text(json.dumps(res, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    print(f"Wrote {out_path}  (eta={args.eta}, S={s_map})")
    for key in ("canon_tier1_374_all_171", "li2018_545_all_171", "li2018_545_clean_Q12_inc30"):
        blk = res[key]
        for pk, pw in blk["pairwise_vs_mu_std"].items():
            ci = pw["bootstrap_95ci_total_chi2"]
            print(f"  {key} {pk}: dChi2={pw['delta_total_chi2']:+.1f} "
                  f"wins={pw['rival_wins_galaxies']}/{blk['n_galaxies']} "
                  f"95%CI=[{ci[0]:+.1f},{ci[2]:+.1f}]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

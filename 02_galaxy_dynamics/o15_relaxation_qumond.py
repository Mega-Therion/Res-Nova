#!/usr/bin/env python3
"""O15 stage-3.5: QUMOND+nuisance check of the capacity-relaxation mechanism
kernel K_j = e^{-sqrt(y)}(1-e^{-lambda j}), lambda* in {2.5, 3.0}.
Same frozen pipeline/gates as O15_KERNEL_QUMOND.json."""
import argparse, json, math
from pathlib import Path
import numpy as np
from scipy.interpolate import interp1d
import sparc_tier1_qumond_2d as q

YG = np.logspace(-8, 10, 120000)

def nu_relax(y, lam, nmax=700):
    s = np.sqrt(np.asarray(y, dtype=float))
    j = np.arange(1, nmax + 1)
    p_cum = np.cumprod(1.0 - np.exp(-lam * j))
    P_inf = float(p_cum[-1])
    corr = (1.0 - P_inf) + (np.exp(-np.outer(j, s)) * (p_cum - P_inf)[:, None]).sum(axis=0)
    return corr + P_inf / (1.0 - np.exp(-s))

def x_of_y_from_nu(nu_arr):
    x_tab = YG * nu_arr
    keep = np.diff(np.concatenate(([-1e-300], x_tab))) > 0
    f = interp1d(np.log10(YG[keep]), np.log10(x_tab[keep]), kind="linear",
                 fill_value="extrapolate", assume_sorted=True)
    return lambda y: 10.0 ** f(np.log10(np.clip(np.asarray(y, dtype=float), 1e-300, None)))

MODELS = {
    "relax_lam2.5": ("capacity ramp lam=2.5, pole 0.911", x_of_y_from_nu(nu_relax(YG, 2.5))),
    "relax_lam3.0": ("capacity ramp lam=3.0, pole 0.948", x_of_y_from_nu(nu_relax(YG, 3.0))),
}
_orig_build = q.build_models

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--out", default=None)
    args = ap.parse_args()
    models = _orig_build()
    for k, (_, fn) in MODELS.items():
        models[k] = fn
    q.build_models = lambda: models
    res = q.run_benchmark(workers=args.workers, n_quad=q.N_QUAD)
    res["relaxation_recheck"] = {
        "purpose": "O15 stage-3.5: does the mechanism-named capacity-relaxation "
                   "kernel beat RAR ruling-grade?",
        "added_models": {k: v[0] for k, v in MODELS.items()},
        "mechanism": "fiber capacity sigma^2 relaxes (1-e^{-lambda j}) per "
                     "return-order; lam->inf = instantaneous = RAR",
        "eta": 0.0}
    out_path = Path(args.out or str(Path(__file__).with_name("O15_RELAXATION_QUMOND.json")))
    out_path.write_text(json.dumps(res, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    print(f"Wrote {out_path}")
    for key in ("canon_tier1_374_all_171", "li2018_545_all_171", "li2018_545_clean_Q12_inc30"):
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

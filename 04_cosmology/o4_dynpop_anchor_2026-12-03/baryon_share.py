#!/usr/bin/env python3
"""Dark fraction from the baryon share of the JAM mass, not from the NFW fit.

f = 1 - M_bar/M_JAM. M_bar/M_JAM is the stellar M/L over the dynamical M/L.
Two definitions: Salpeter with no gas, and the route-B Chabrier shift plus 10% gas.
The fast end is the same fit as disk_floor: log(ratio) on lambda_Re and log10 g,
evaluated at the 90th percentile of lambda_Re and the median acceleration.
"""

from __future__ import annotations

import numpy as np

import offset_shape as S
import run_dynpop_anchor as R


def fast_end(g, f, lam, ref):
    ok = (f > 0) & (f < 1) & np.isfinite(g) & (g > 0) & np.isfinite(lam)
    g, f, lam = g[ok], f[ok], lam[ok]
    ratio = f / (1.0 - 1.0 / np.sqrt(1.0 + (ref / g) ** 2))
    y = np.log(ratio)
    design = np.column_stack([np.ones(len(y)), lam, np.log10(g)])
    coef, *_ = np.linalg.lstsq(design, y, rcond=None)
    lam90 = float(np.quantile(lam, 0.9))
    g_med = float(np.median(g))
    pred = float(np.exp(coef[0] + coef[1] * lam90 + coef[2] * np.log10(g_med)))
    return {
        "n": int(ok.sum()),
        "median_ratio": float(np.median(ratio)),
        "lambda90": lam90,
        "predicted": pred,
        "slope_lambda": float(coef[1]),
    }


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    prim, _ = S.primary(d, e)
    ref = R.A0_REF
    g = e["g_Re_PLcyl"][prim]
    lam = d["Lambda_Re"][prim]
    ml_star = d["logMLobs_Re_SPS_Salp"][prim]
    ml_dyn = d["logMLdyn_Re_PLcyl"][prim]
    salpeter = 10 ** (ml_star - ml_dyn)
    route_b = salpeter / (10**R.DIMF) * (1.0 + R.MU_GAS_LATE)
    above = int(np.sum(np.isfinite(route_b) & (route_b > 1)))
    print(f"route B baryons heavier than JAM: {above} of {len(prim)}")
    for name, share in (
        ("Salpeter no gas", salpeter),
        ("route B Chabrier+gas", route_b),
    ):
        row = fast_end(g, 1.0 - share, lam, ref)
        print(
            f"{name}: n {row['n']}  median ratio {row['median_ratio']:.3f}"
            f"  lambda slope {row['slope_lambda']:+.3f}"
            f"  fast-end prediction {row['predicted']:.3f}"
        )
    print("baryon_share CHECK_OK")
    print("NOT claimed: a new mu")


if __name__ == "__main__":
    main()

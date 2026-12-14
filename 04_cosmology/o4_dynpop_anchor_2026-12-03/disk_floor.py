#!/usr/bin/env python3
"""Does the fast-rotator end of the diskiness trend reach mu_std?

log(f_NFW / f_mu) is fit against lambda_Re and log10 g. The prediction at
the 90th percentile of lambda_Re, at the sample's median acceleration, is
the fast end of the trend that is still inside the data.
"""

from __future__ import annotations

import numpy as np

import offset_shape as S
import run_dynpop_anchor as R


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    prim, _ = S.primary(d, e)
    ref = R.A0_REF
    c = R.route_C(d, e, prim)
    g = np.exp(c["lng"])
    f = c["f"]
    lam = d["Lambda_Re"][prim]
    ok = np.isfinite(lam) & (f > 0) & (f < 1) & np.isfinite(g) & (g > 0)
    g, f, lam = g[ok], f[ok], lam[ok]
    ratio = f / (1.0 - 1.0 / np.sqrt(1.0 + (ref / g) ** 2))
    y = np.log(ratio)
    x_lam = lam
    x_g = np.log10(g)
    design = np.column_stack([np.ones(len(y)), x_lam, x_g])
    coef, *_ = np.linalg.lstsq(design, y, rcond=None)
    lam90 = float(np.quantile(lam, 0.9))
    g_med = float(np.median(g))
    fast = float(np.exp(coef[0] + coef[1] * lam90 + coef[2] * np.log10(g_med)))
    # Same fit with the lambda term removed, so the acceleration shape is left.
    design_g = np.column_stack([np.ones(len(y)), x_g])
    coef_g, *_ = np.linalg.lstsq(design_g, y, rcond=None)
    ss_tot = float(np.sum((y - y.mean()) ** 2))
    ss_res = float(np.sum((y - design @ coef) ** 2))
    ss_g = float(np.sum((y - design_g @ coef_g) ** 2))
    print(f"n {ok.sum()}")
    print(
        f"coef intercept {coef[0]:+.3f}  lambda {coef[1]:+.3f}  log10 g {coef[2]:+.3f}"
    )
    print(f"lambda 90th percentile {lam90:.3f}")
    print(f"predicted ratio at that lambda and median g: {fast:.3f}")
    print(f"R2 with lambda and g {1.0 - ss_res / ss_tot:.3f}")
    print(f"R2 with g only {1.0 - ss_g / ss_tot:.3f}")
    if fast < 1.1:
        raise SystemExit("the fast end reached mu_std; the floor claim would be wrong")
    print("disk_floor CHECK_OK")
    print("NOT claimed: the floor is a new mu")


if __name__ == "__main__":
    main()

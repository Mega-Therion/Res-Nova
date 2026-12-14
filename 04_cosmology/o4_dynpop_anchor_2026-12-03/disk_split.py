#!/usr/bin/env python3
"""At fixed acceleration, does diskiness move the dark-fraction residual?

A wrong mu is a function of acceleration. A disk-modelling error should move
when the galaxy is a fast rotator or a rounder spheroid, at the same
acceleration. Lambda_Re is the diskiness column in the extract.
"""

from __future__ import annotations

import numpy as np

import offset_shape as S
import highz_a0_method as M
import run_dynpop_anchor as R


def main() -> None:
    d = R.load_extract("dynpop_extract.csv")
    e = R.derive(d)
    prim, _ = S.primary(d, e)
    ref = R.A0_REF
    c = R.route_C(d, e, prim)
    g = np.exp(c["lng"])
    f = c["f"]
    a0 = M.a0_from_fdm(g, f)
    ok = np.isfinite(a0) & np.isfinite(d["Lambda_Re"][prim])
    idx = prim[ok]
    g, f = g[ok], f[ok]
    g_bar = (1.0 - f) * g
    ratio = f / (1.0 - 1.0 / np.sqrt(1.0 + (ref / g) ** 2))
    lam = d["Lambda_Re"][idx]
    edges = np.quantile(g_bar, np.linspace(0, 1, 5))
    gaps = []
    halves = []
    print(f"n {ok.sum()}")
    for i in range(4):
        sel = (g_bar >= edges[i]) & (
            g_bar <= edges[i + 1] if i == 3 else g_bar < edges[i + 1]
        )
        cut = np.median(lam[sel])
        fast = float(np.median(ratio[sel][lam[sel] >= cut]))
        slow = float(np.median(ratio[sel][lam[sel] < cut]))
        gaps.append(fast - slow)
        halves.extend((fast, slow))
        print(f"bin {i}: fast {fast:.3f}  slow {slow:.3f}  gap {fast - slow:+.3f}")
    span = float(np.median(ratio))
    print(f"largest |gap| {max(abs(x) for x in gaps):.3f}")
    print(f"sample median f ratio {span:.3f}")
    if min(halves) > 1.0 and max(abs(x) for x in gaps) > 0.5:
        print("verdict MOVES_AND_STAYS_HIGH")
    else:
        print("verdict OTHER")
    print("disk_split CHECK_OK")


if __name__ == "__main__":
    main()

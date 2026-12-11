#!/usr/bin/env python3
"""Acceleration at fixed dark fraction, with and without gas.

MaNGA gas is the late-type term already in route B: the Salpeter share times
1.10. It is not the Chabrier shift. SPARC gas is Vgas in the rotation curve.
Stars-only SPARC drops Vgas and keeps the 3.6 micron disk and bulge ratios.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import flat_radius as F
import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R

EDGES = np.array([0.0, 0.2, 0.4, 0.6, 0.95])


def sparc_points(with_gas):
    g, f = [], []
    for name, meta in F.catalogue().items():
        if meta["Q"] > 2 or meta["Vflat"] <= 0 or meta["Re"] <= 0:
            continue
        c = F.curve(name)
        if c is None:
            continue
        i = int(np.argmin(np.abs(c["R"] - meta["Re"])))
        if abs(c["R"][i] - meta["Re"]) > max(0.3 * meta["Re"], 1.0):
            continue
        V = c["V"][i]
        radius = c["R"][i]
        if not (V > 0 and radius > 0):
            continue
        vb2 = F.UPS_DISK * c["Vdisk"][i] ** 2 + F.UPS_BULGE * c["Vbul"][i] ** 2
        if with_gas:
            vb2 = vb2 + c["Vgas"][i] ** 2
        g.append((V * 1e3) ** 2 / (radius * M.KPC))
        f.append(1.0 - vb2 / V**2)
    return np.array(g), np.array(f)


def bins(name, g, f):
    print(
        f"{name}  n {len(f)}  f<=0 {int(np.sum(f <= 0))}" f"  med_f {np.median(f):.3f}",
        flush=True,
    )
    out = {}
    for lo, hi in zip(EDGES[:-1], EDGES[1:]):
        m = (f > lo) & (f <= hi)
        if m.sum() == 0:
            print(f"  f ({lo:.2f},{hi:.2f}]  n 0", flush=True)
            continue
        a0 = M.a0_from_fdm(g[m], f[m])
        ok = np.isfinite(a0)
        med_g = float(np.median(g[m]))
        out[(lo, hi)] = med_g
        print(
            f"  f ({lo:.2f},{hi:.2f}]  n {int(m.sum())}"
            f"  med_f {np.median(f[m]):.3f}"
            f"  med_g {med_g:.3e}"
            f"  med_a0/A0 {np.median(a0[ok]) / R.A0_REF:.3f}",
            flush=True,
        )
    return out


def ratios(label, a, b):
    print(label, flush=True)
    for key in a:
        if key not in b:
            continue
        lo, hi = key
        print(f"  f ({lo:.2f},{hi:.2f}]  g_ratio {a[key] / b[key]:.3f}", flush=True)


def main() -> None:
    g_m, share = imf_zero.sample()
    f_stars = 1.0 - share
    f_gas = 1.0 - share * (1.0 + R.MU_GAS_LATE)
    manga_stars = bins("MaNGA Salpeter", g_m, f_stars)
    manga_gas = bins("MaNGA Salpeter x 1.10", g_m, f_gas)
    sparc_gas = bins("SPARC with gas", *sparc_points(True))
    sparc_stars = bins("SPARC stars only", *sparc_points(False))
    ratios("g ratio, gas off: MaNGA stars / SPARC stars", manga_stars, sparc_stars)
    ratios("g ratio, gas on: MaNGA x1.10 / SPARC with gas", manga_gas, sparc_gas)
    print("gas_compare CHECK_OK", flush=True)
    print("NOT claimed: the 10 percent gas term is the galaxy law", flush=True)


if __name__ == "__main__":
    main()

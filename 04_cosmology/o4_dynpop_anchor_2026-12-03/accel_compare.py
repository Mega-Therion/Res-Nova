#!/usr/bin/env python3
"""Median acceleration at the same dark fraction, MaNGA against SPARC.

At fixed f the one-point a0 scales with g. MaNGA is the matched late-type
Salpeter share. SPARC is the half-light point on quality 1 and 2 curves,
with the 3.6 micron mass-to-light ratios fixed at 0.5 and 0.7.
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


def sparc_half_light():
    g, f = [], []
    for name, meta in F.catalogue().items():
        if meta["Q"] > 2 or meta["Vflat"] <= 0 or meta["Re"] <= 0:
            continue
        c = F.curve(name)
        if c is None:
            continue
        i_re = int(np.argmin(np.abs(c["R"] - meta["Re"])))
        if abs(c["R"][i_re] - meta["Re"]) > max(0.3 * meta["Re"], 1.0):
            continue
        p = F.point(c, i_re)
        if p is None:
            continue
        g.append(p[0])
        f.append(p[1])
    return np.array(g), np.array(f)


def line(name, g, f):
    print(
        f"{name}  n {len(f)}  f<0 {int(np.sum(f <= 0))}  f>=0.95 {int(np.sum(f >= 0.95))}",
        flush=True,
    )
    for lo, hi in zip(EDGES[:-1], EDGES[1:]):
        m = (f > lo) & (f <= hi)
        if m.sum() == 0:
            print(f"  f ({lo:.2f},{hi:.2f}]  n 0", flush=True)
            continue
        a0 = M.a0_from_fdm(g[m], f[m])
        ok = np.isfinite(a0)
        print(
            f"  f ({lo:.2f},{hi:.2f}]  n {int(m.sum())}"
            f"  med_f {np.median(f[m]):.3f}"
            f"  med_g {np.median(g[m]):.3e}"
            f"  med_a0/A0 {np.median(a0[ok]) / R.A0_REF:.3f}",
            flush=True,
        )


def main() -> None:
    g_m, share = imf_zero.sample()
    f_m = 1.0 - share
    g_s, f_s = sparc_half_light()
    line("MaNGA Salpeter", g_m, f_m)
    line("SPARC half-light", g_s, f_s)
    print("g ratio MaNGA/SPARC by bin", flush=True)
    for lo, hi in zip(EDGES[:-1], EDGES[1:]):
        mm = (f_m > lo) & (f_m <= hi)
        ss = (f_s > lo) & (f_s <= hi)
        if mm.sum() == 0 or ss.sum() == 0:
            print(f"  f ({lo:.2f},{hi:.2f}]  missing", flush=True)
            continue
        print(
            f"  f ({lo:.2f},{hi:.2f}]  g_ratio {np.median(g_m[mm]) / np.median(g_s[ss]):.3f}",
            flush=True,
        )
    print("accel_compare CHECK_OK", flush=True)
    print("NOT claimed: equal dark fraction means equal galaxy", flush=True)


if __name__ == "__main__":
    main()

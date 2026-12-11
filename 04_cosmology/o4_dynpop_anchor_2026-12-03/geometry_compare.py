#!/usr/bin/env python3
"""Disk geometry versus the spherical GM/R^2 reading, on SPARC.

k = V^2 R / (G M_total) at one effective radius. MaNGA's g is G M(<R) / R^2.
For a thin exponential disk the enclosed fraction is the cylindrical mass
inside Re. Baryons use that disk. The dark remainder is treated as spherical,
so its centripetal acceleration equals G M_dm(<R) / R^2.

The predicted ratio is g(GM/R^2) / g(V^2/R) = (1-f) * f_enc / k + f.
A spherical mass gives 1. The ratio is largest where the baryons dominate.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from scipy import special

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import gas_compare as G
import highz_a0_method as M

EDGES = G.EDGES
# Measured MaNGA/SPARC median-g ratios, gas on, from gas_compare.py.
MEASURED = {
    (0.0, 0.2): 0.649,
    (0.2, 0.4): 1.176,
    (0.4, 0.6): 1.385,
    (0.6, 0.95): 2.975,
}


def factors():
    k_thin = float(M.k_freeman_thin(1.0))
    k_q = float(M.k_spheroid(1.0, 1.0, 0.2))
    f_enc = float(special.gammainc(2.0, M.sersic_b(1.0)))
    return k_thin, k_q, f_enc


def main() -> None:
    k_thin, k_q, f_enc = factors()
    disk_ratio = f_enc / k_thin
    print(
        f"k_thin {k_thin:.3f}  k_q0.2 {k_q:.3f}  f_enc {f_enc:.3f}"
        f"  pure_disk_ratio {disk_ratio:.3f}  pure_sphere_ratio 1",
        flush=True,
    )
    g, f = G.sparc_points(True)
    usable = (f > 0.0) & (f < 1.0)
    ratio = (1.0 - f) * disk_ratio + f
    print(
        f"SPARC n {len(f)}  usable {int(usable.sum())}"
        f"  median_predicted_ratio {np.median(ratio[usable]):.3f}",
        flush=True,
    )
    for lo, hi in zip(EDGES[:-1], EDGES[1:]):
        m = usable & (f > lo) & (f <= hi)
        if m.sum() == 0:
            print(f"  f ({lo:.2f},{hi:.2f}]  n 0", flush=True)
            continue
        pred = float(np.median(ratio[m]))
        got = MEASURED[(lo, hi)]
        print(
            f"  f ({lo:.2f},{hi:.2f}]  n {int(m.sum())}"
            f"  med_f {np.median(f[m]):.3f}"
            f"  predicted_g_ratio {pred:.3f}"
            f"  measured_g_ratio {got:.3f}",
            flush=True,
        )
    print("geometry_compare CHECK_OK", flush=True)
    print("NOT claimed: the disk factor is the MaNGA offset", flush=True)


if __name__ == "__main__":
    main()

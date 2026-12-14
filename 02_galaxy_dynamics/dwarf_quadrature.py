#!/usr/bin/env python3
"""Dwarf dispersions from Y = |g_int|^2 + |g_e|^2, the chosen s = 0 scalar.

The earlier mixture at s = 0 dropped the host entirely. This uses the scalar.
The external Newtonian field is the one whose QUMOND image is the observed
Milky Way acceleration. The prefactor is fixed so that g_e = 0 returns the
corpus isolated dispersion (4 G M a0 / 81)^(1/4).
"""

import json
from pathlib import Path

import numpy as np

import dwarf_screening_test as D
from efe_quadrupole_q2 import A0_DERIVED

HERE = Path(__file__).resolve().parent


def nu(y):
    y = np.maximum(y, 1e-12)
    return np.sqrt(0.5 * (1.0 + np.sqrt(1.0 + 4.0 / y**2)))


def sigma_quadrature(d, ml, vmw, a0):
    M = ml * d["L"] * D.MSUN
    rh = d["rh_pc"] * D.PC
    g_phys = (vmw * 1e3) ** 2 / (d["D_gc_kpc"] * 1e3 * D.PC)
    eta = g_phys / a0
    # y = mu(x) x for mu_std, with x the physical external acceleration.
    y_ext = eta**2 / np.sqrt(1.0 + eta**2)
    g_int = D.G * M / (3.0 * rh**2)
    y_int = g_int / a0
    y_q = np.sqrt(g_int**2 + (y_ext * a0) ** 2) / a0
    siso = (4.0 * D.G * M * a0 / 81.0) ** 0.25
    sig = siso * np.sqrt(nu(y_q) / nu(y_int))
    return sig / 1e3, eta


def score(ds, ml, vmw, a0):
    chi = 0.0
    for d in ds:
        pred, _ = sigma_quadrature(d, ml, vmw, a0)
        lo = np.log10(d["sig"])
        err = 0.5 * (
            np.log10(d["sig"] + d["ep"]) - np.log10(max(d["sig"] - d["em"], 1e-3))
        )
        chi += (lo - np.log10(pred)) ** 2 / (err**2 + 0.1**2)
    return chi


def main():
    ds = D.load()
    a0 = A0_DERIVED
    # g_e = 0 must return the isolated dispersion.
    fake = dict(ds[0])
    M = 2.0 * fake["L"] * D.MSUN
    siso = (4.0 * D.G * M * a0 / 81.0) ** 0.25 / 1e3
    saved = fake["D_gc_kpc"]
    fake["D_gc_kpc"] = 1e9
    got, _ = sigma_quadrature(fake, 2.0, 200, a0)
    if abs(got - siso) / siso > 1e-6:
        raise SystemExit((got, siso))
    fake["D_gc_kpc"] = saved
    chi = score(ds, 2.0, 200, a0)
    out = {
        "n": len(ds),
        "ml": 2.0,
        "vmw": 200,
        "chi2_quadrature": chi,
        "isolated_limit_ok": True,
    }
    print(f"n={len(ds)}  chi2 quadrature s=0  {chi:.1f}")
    print("isolated limit at huge distance: ok")
    print("corpus anchors: isolated mixture 306.1, full EFE 625.2, Newton 1628.4")
    dest = HERE / "DWARF_QUADRATURE.json"
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(f"wrote {dest}")


if __name__ == "__main__":
    main()

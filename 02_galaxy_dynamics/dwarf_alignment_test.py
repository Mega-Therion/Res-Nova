#!/usr/bin/env python3
"""Milky Way dwarfs at a reduced external-field alignment.

The corpus EFE dispersion is sigma_efe. The isolated deep-MOND dispersion is
sigma_iso. The shear-selective factor s mixes them:

    sigma(s)^2 = (1 - s) sigma_iso^2 + s * min(sigma_iso, sigma_efe)^2

s = 1 is the McGaugh-Milgrom prescription already in dwarf_screening_test.py.
s = 0.533 is the Cassini ceiling. s = 0 is a dwarf that ignores its host.
"""

import json
from pathlib import Path

import numpy as np

import dwarf_screening_test as D
from efe_quadrupole_q2 import A0_DERIVED
from shear_selective import S_CASSINI

HERE = Path(__file__).resolve().parent


def sigma_s(d, ml, vmw, a0, s):
    M = ml * d["L"] * D.MSUN
    rh = d["rh_pc"] * D.PC
    ge = (vmw * 1e3) ** 2 / (d["D_gc_kpc"] * 1e3 * D.PC)
    eta = ge / a0
    sN2 = D.G * M / (3 * rh)
    siso = (4 * D.G * M * a0 / 81) ** 0.25
    sefe = np.sqrt(sN2 / D.mu(eta))
    capped = min(siso, sefe)
    sig2 = (1.0 - s) * siso**2 + s * capped**2
    return np.sqrt(sig2) / 1e3, eta


def score(ds, s, ml, vmw, a0, subset=None):
    chi = 0.0
    n = 0
    for d in ds:
        pred, eta = sigma_s(d, ml, vmw, a0, s)
        if subset == "efe" and not eta > 0.3:
            continue
        if subset == "iso" and not eta < 0.15:
            continue
        lo = np.log10(d["sig"])
        err = 0.5 * (
            np.log10(d["sig"] + d["ep"]) - np.log10(max(d["sig"] - d["em"], 1e-3))
        )
        chi += (lo - np.log10(pred)) ** 2 / (err**2 + 0.1**2)
        n += 1
    return chi, n


def main():
    ds = D.load()
    a0 = A0_DERIVED
    ml, vmw = 2.0, 200
    out = {
        "n": len(ds),
        "a0": a0,
        "ml": ml,
        "vmw": vmw,
        "s_cassini": S_CASSINI,
        "scores": {},
    }
    print(f"{len(ds)} dwarfs, M/L={ml}, V_MW={vmw}")
    for subset in (None, "efe", "iso"):
        label = subset or "all"
        row = {}
        for name, s in (("isolated", 0.0), ("cassini", S_CASSINI), ("full_efe", 1.0)):
            chi, n = score(ds, s, ml, vmw, a0, subset)
            row[name] = {"s": s, "chi2": chi, "n": n, "chi2_per_n": chi / n}
            print(
                f"  {label:4s} {name:10s} s={s:.3f}  n={n:3d}  chi2={chi:8.1f}  chi2/n={chi/n:.2f}"
            )
        out["scores"][label] = row
    dest = HERE / "DWARF_ALIGNMENT.json"
    dest.write_text(json.dumps(out, indent=2) + "\n")
    print(f"wrote {dest}")


if __name__ == "__main__":
    main()

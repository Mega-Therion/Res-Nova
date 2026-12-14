#!/usr/bin/env python3
"""Which free function makes host subtraction exact?

In one dimension the flux is mu(|u|) * u = enclosed mass. Subtraction of the
host solution is the isolated dwarf for every mass pair exactly when the
inverse map f is additive. A constant mu gives f(m) = m/mu and the defect is
zero. The standard MOND maps are not additive.
"""

from __future__ import annotations

import numpy as np
from scipy.optimize import brentq


def mass(rho: np.ndarray, x: np.ndarray) -> np.ndarray:
    dx = float(x[1] - x[0])
    cumulative = np.cumsum(rho) * dx
    return cumulative - 0.5 * cumulative[-1]


def invert(flux_positive, m: np.ndarray) -> np.ndarray:
    out = np.zeros_like(m)
    for i, value in enumerate(m):
        a = abs(float(value))
        if a < 1e-15:
            continue
        hi = 1.0
        while flux_positive(hi) < a:
            hi *= 2.0
            if hi > 1e6:
                raise RuntimeError("flux did not reach the enclosed mass")
        root = brentq(lambda u: flux_positive(u) - a, 0.0, hi)
        out[i] = np.sign(value) * root
    return out


def defect(f_values_joint, f_host, f_dwarf) -> float:
    missed = f_values_joint - f_host - f_dwarf
    return float(np.max(np.abs(missed)) / np.max(np.abs(f_dwarf)))


def main() -> None:
    x = np.linspace(-1.0, 1.0, 401)
    host = np.exp(-0.5 * ((x + 0.45) / 0.08) ** 2)
    dwarf = np.exp(-0.5 * ((x - 0.45) / 0.08) ** 2)
    m_host = mass(host, x)
    m_dwarf = mass(dwarf, x)
    m_joint = mass(host + dwarf, x)

    fluxes = {
        "newton": lambda u: u,
        "mu_std": lambda u: u * u / np.sqrt(1.0 + u * u),
        "simple": lambda u: u * u / (1.0 + u),
        "deep": lambda u: u * u,
    }
    for n in (1, 2, 4, 8):
        fluxes[f"mu_n={n}"] = lambda u, n=n: u * u / (1.0 + u**n) ** (1.0 / n)

    rows = {}
    for name, flux in fluxes.items():
        rel = defect(
            invert(flux, m_joint),
            invert(flux, m_host),
            invert(flux, m_dwarf),
        )
        rows[name] = rel
        print(f"{name:8s}  relative defect {rel:.6e}")

    if rows["newton"] > 1e-8:
        raise SystemExit("constant mu did not split")
    mond = [v for k, v in rows.items() if k != "newton"]
    if min(mond) < 1e-3:
        raise SystemExit("a MOND free function split exactly")
    print("host_free_function CHECK_OK")
    print("NOT claimed: a discontinuous additive map is a free function")


if __name__ == "__main__":
    main()

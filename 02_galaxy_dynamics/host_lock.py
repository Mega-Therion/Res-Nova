#!/usr/bin/env python3
"""Does the field equation lock the second scalar to the host?

Linear Poisson: the source of Phi - Chi is the difference of the sources.
The same source cancels. Putting only the host into Chi leaves the dwarf.

One-dimensional AQUAL does not. mu_std(u) * u = enclosed mass, with
mu_std(u) = |u| / sqrt(1 + u^2) in units a0 = 1. Subtracting the host
solution from the joint solution is not the isolated dwarf.
"""

from __future__ import annotations

import numpy as np


def mass(rho: np.ndarray, x: np.ndarray) -> np.ndarray:
    dx = float(x[1] - x[0])
    cumulative = np.cumsum(rho) * dx
    return cumulative - 0.5 * cumulative[-1]


def aqual_u(enclosed: np.ndarray) -> np.ndarray:
    """Invert u |u| / sqrt(1+u^2) = m. Odd in m."""
    m = np.asarray(enclosed, dtype=float)
    a = np.abs(m)
    y = 0.5 * (a * a + a * np.sqrt(a * a + 4.0))
    return np.sign(m) * np.sqrt(y)


def main() -> None:
    x = np.linspace(-1.0, 1.0, 401)
    host = np.exp(-0.5 * ((x + 0.45) / 0.08) ** 2)
    dwarf = np.exp(-0.5 * ((x - 0.45) / 0.08) ** 2)
    # Linear: difference of solutions is the dwarf solution.
    linear_gap = np.max(
        np.abs((mass(host + dwarf, x) - mass(host, x)) - mass(dwarf, x))
    )
    u_joint = aqual_u(mass(host + dwarf, x))
    u_host = aqual_u(mass(host, x))
    u_dwarf = aqual_u(mass(dwarf, x))
    missed = u_joint - u_host - u_dwarf
    scale = np.max(np.abs(u_dwarf))
    rel = float(np.max(np.abs(missed)) / scale)
    print(f"linear source split max error: {linear_gap:.3e}")
    print(f"AQUAL subtraction vs isolated dwarf: {rel:.6f} of the dwarf peak")
    if linear_gap > 1e-9:
        raise SystemExit("linear split failed")
    if rel < 1e-3:
        raise SystemExit("AQUAL subtraction reproduced the isolated dwarf")
    print("host_lock CHECK_OK")
    print("NOT claimed: a local equation forces Chi onto the host")


if __name__ == "__main__":
    main()

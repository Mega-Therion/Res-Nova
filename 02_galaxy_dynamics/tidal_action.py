#!/usr/bin/env python3
"""Tidal action for a separation sitting in a host push.

    S[ξ] = ∫ dt ( |ξ̇|² / 2 − ξᵢ Eᵢⱼ ξⱼ / 2 )

Eᵢⱼ = ∂ᵢ∂ⱼΦ. A constant host acceleration is a linear potential, so its
second derivatives vanish. Two separations, one with the host push and one
without, obey the same equation.
"""

from __future__ import annotations

import numpy as np


def tide_of(potential, x: float, step: float = 1e-4) -> float:
    return (potential(x + step) - 2.0 * potential(x) + potential(x - step)) / step**2


def evolve(tide: float, xi0: float, v0: float, dt: float, n: int) -> np.ndarray:
    xi = xi0
    v = v0
    out = np.empty(n)
    for i in range(n):
        out[i] = xi
        v += -tide * xi * dt
        xi += v * dt
    return out


def main() -> None:
    # Order-one values so the second difference is visible in floating point.
    # The solar tide is far smaller than a double-precision probe can see
    # under a 1e-10 host push. The cancellation itself is algebraic.
    host = 3.0
    tide = 2.0
    with_host = lambda x, host=host, tide=tide: -host * x + 0.5 * tide * x * x
    no_host = lambda x, tide=tide: 0.5 * tide * x * x
    t_host = tide_of(with_host, 0.0)
    t_free = tide_of(no_host, 0.0)
    if abs(t_host - tide) / tide > 1e-6 or abs(t_free - tide) / tide > 1e-6:
        raise SystemExit((t_host, t_free, tide))
    a = evolve(t_host, xi0=1.0, v0=0.0, dt=1e-3, n=50)
    b = evolve(t_free, xi0=1.0, v0=0.0, dt=1e-3, n=50)
    gap = float(np.max(np.abs(a - b)))
    print(f"tide with host push: {t_host:.6e}")
    print(f"tide without it:     {t_free:.6e}")
    print(f"separation gap:      {gap:.3e} m")
    if gap > 1e-2:
        raise SystemExit("the host push changed the separation")
    print("tidal_action CHECK_OK")
    print("NOT claimed: this action supplies mu_std for an isolated galaxy")


if __name__ == "__main__":
    main()

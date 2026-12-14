#!/usr/bin/env python3
"""Dynamical direction for the shear-selective operator.

The effective scalar Y_s needs a direction e_hat. Here that direction is a
unit angle θ(x) with the static action

    S[θ] = ∫ dx [ (K/2) (dθ/dx)² + (λ/2) sin²(θ − ψ) ]

ψ(x) is the direction of the local acceleration, the star's field along an
offset line. The galaxy fixes the boundary value θ = 0. The Euler–Lagrange
equation is

    −K θ'' + (λ/2) sin 2(θ − ψ) = 0.

κ = λ/K. Small κ freezes θ on the galactic boundary value across the solar
system. That frozen θ is the e_hat passed to Y_s.

This is a Newtonian unit-angle field. It does not fix the speed of
gravitational waves. A relativistic aether built from the same idea would
have to be checked against c_T = 1 separately.

The chosen scalar keeps the host, so Y is the full magnitude and the angle
still enters it. Subtracting g_e by hand ignores the direction. That
subtraction is not the chosen operator.
"""

from __future__ import annotations

import numpy as np
from scipy.linalg import solve_banded

from shear_selective import S_CASSINI, Y_s


def solar_angle(x: np.ndarray, impact: float) -> np.ndarray:
    """Direction of the solar acceleration along the line y = impact."""
    return np.arctan2(-impact, -x)


def solve_theta(
    kappa: float,
    n: int = 501,
    half: float = 2.0,
    impact: float = 0.3,
    theta0: np.ndarray | None = None,
) -> dict:
    x = np.linspace(-half, half, n)
    dx = float(x[1] - x[0])
    psi = solar_angle(x, impact)

    theta = np.zeros(n) if theta0 is None else np.array(theta0, dtype=float, copy=True)
    m = n - 2
    lower = np.zeros(m)
    diag = np.zeros(m)
    upper = np.zeros(m)
    inv_dx2 = 1.0 / dx**2
    for _ in range(80):
        torque = 0.5 * kappa * np.sin(2.0 * (theta - psi))
        slope = kappa * np.cos(2.0 * (theta - psi))
        second = np.zeros(n)
        second[1:-1] = (theta[2:] - 2.0 * theta[1:-1] + theta[:-2]) * inv_dx2
        resid = second[1:-1] - torque[1:-1]
        if np.max(np.abs(resid)) < 1e-10:
            break
        # Jacobian of (θ'' − torque) w.r.t. interior θ.
        lower.fill(inv_dx2)
        upper.fill(inv_dx2)
        diag[:] = -2.0 * inv_dx2 - slope[1:-1]
        band = np.zeros((3, m))
        band[0, 1:] = upper[:-1]
        band[1, :] = diag
        band[2, :-1] = lower[1:]
        step = solve_banded((1, 1), band, resid)
        theta[1:-1] -= step
    else:
        raise RuntimeError("Newton iteration did not converge")
    return {
        "x": x,
        "psi": psi,
        "theta": theta,
        "kappa": kappa,
        "max_abs_theta": float(np.max(np.abs(theta))),
    }


def frozen_direction_feeds_Y(theta_max: float, s: float = S_CASSINI) -> dict:
    """A field frozen at angle θ uses ê = (sin θ, 0, cos θ). θ = 0 is galactic z."""
    g_e = np.array([0.0, 0.0, 1.9e-10])
    g_int = np.linalg.norm(g_e) * np.array([0.3, 0.0, -0.5])
    ehat = np.array([np.sin(theta_max), 0.0, np.cos(theta_max)])
    # Y_s takes g_e as the vector whose direction is ê. Rebuild it along ehat.
    g_dyn = ehat * np.linalg.norm(g_e)
    got = Y_s(g_int + g_dyn, g_dyn, s)
    gal = Y_s(g_int + g_e, g_e, s)
    return {
        "theta_used": theta_max,
        "Y": got,
        "Y_galactic": gal,
        "relative_difference": abs(got - gal) / abs(gal),
    }


def chosen_scalar_ignores_constant_host() -> float:
    """A constant host is free fall, so turning it does not change Y."""
    g_int = np.array([0.3, 0.0, -0.5]) * 1.9e-10
    target = float(np.dot(g_int, g_int))
    worst = 0.0
    for ang in np.linspace(0.0, np.pi, 9):
        g_e = 1.9e-10 * np.array([np.sin(ang), 0.0, np.cos(ang)])
        got = float(Y_s(g_int + g_e, g_e))
        worst = max(worst, abs(got - target) / target)
    return worst


def main() -> None:
    rows = []
    previous = None
    for kappa in (0.01, 0.1, 1.0, 10.0, 100.0):
        row = solve_theta(kappa, theta0=previous)
        previous = row["theta"]
        feed = frozen_direction_feeds_Y(row["max_abs_theta"])
        rows.append((kappa, row["max_abs_theta"], feed["relative_difference"]))
        print(
            f"kappa={kappa:8.2f}  max|θ|={row['max_abs_theta']:.4e} rad"
            f"  Y differs from galactic by {feed['relative_difference']:.3e}"
        )
    # The dynamical field is usable when the freeze is tighter than 10^-2 rad.
    if rows[0][1] > 1e-2:
        raise SystemExit("weak coupling did not freeze the galactic direction")
    spread = chosen_scalar_ignores_constant_host()
    print(f"chosen Y relative spread over a constant host: {spread:.3e}")
    if spread > 1e-12:
        raise SystemExit("a constant host entered the operating scalar")
    print("dynamical_external CHECK_OK")


if __name__ == "__main__":
    main()

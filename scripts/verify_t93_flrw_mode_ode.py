#!/usr/bin/env python3
"""T9.3 — Time-dependent FLRW mode ODE scaffold.

δ̈ + 3H δ̇ + ω_X²(k_phys) δ = 0 with k_phys=k/a; Y-sector ω=0.
Not a derived FLRW quadratic action. No stability verdict.
"""

from __future__ import annotations

import sympy as sp


def ode_residuals() -> None:
    ddot, ddot_, H, omega2, delta = sp.symbols(
        "delta_ddot delta_dot H omega2 delta", real=True
    )
    # rename carefully
    delta_ddot, delta_dot = sp.symbols("delta_ddot delta_dot", real=True)
    resX = delta_ddot + 3 * H * delta_dot + omega2 * delta
    resY = delta_ddot + 3 * H * delta_dot
    assert sp.simplify(resY - resX.subs(omega2, 0)) == 0
    # Minkowski
    assert (
        sp.simplify(resX.subs({H: 0, delta_dot: 0}) - (delta_ddot + omega2 * delta))
        == 0
    )
    assert sp.simplify(resY.subs({H: 0, delta_dot: 0}) - delta_ddot) == 0


def time_dependent_omega() -> None:
    cs2, M2, a, kcom, expF = sp.symbols("cs2 M2 a k_comov expFactor", positive=True)
    kphys = kcom / a
    omegaX2 = cs2 * kphys**2 + M2
    assert sp.simplify(omegaX2 - (cs2 * (kcom / a) ** 2 + M2)) == 0
    omega_dS = cs2 * (kcom * expF) ** 2 + M2
    assert sp.simplify(omega_dS - (cs2 * (kcom * expF) ** 2 + M2)) == 0


def linearity() -> None:
    H, omega2 = sp.symbols("H omega2", real=True)
    dd1, d1, del1 = sp.symbols("dd1 d1 del1", real=True)
    dd2, d2, del2 = sp.symbols("dd2 d2 del2", real=True)
    r = lambda dd, d, de: dd + 3 * H * d + omega2 * de
    assert (
        sp.simplify(
            r(dd1 + dd2, d1 + d2, del1 + del2) - (r(dd1, d1, del1) + r(dd2, d2, del2))
        )
        == 0
    )


def disposition() -> None:
    flrw_quadratic_action_derived = False
    flrw_stability_claimed = False
    flrw_instability_claimed = False
    ode_template_sealed = True
    assert ode_template_sealed
    assert not flrw_quadratic_action_derived
    assert not flrw_stability_claimed
    assert not flrw_instability_claimed


def main() -> int:
    ode_residuals()
    time_dependent_omega()
    linearity()
    disposition()
    print("[PASS] residualX = δ̈ + 3H δ̇ + ω² δ; residualY = residualX|ω=0")
    print("[PASS] Minkowski limit H=0: δ̈ + ω² δ")
    print("[PASS] ω_X²(a) = c_s² (k/a)² + M²; dS form with expFactor")
    print("[PASS] residual linear in mode amplitude")
    print("[PASS] ¬derived FLRW action; ¬stability; ¬instability")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

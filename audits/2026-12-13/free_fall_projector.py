#!/usr/bin/env python3
"""Free-fall projector and tidal Hessian, the identities behind R12.

This checks four facts already in the repo. It does not fit a galaxy,
choose a new interpolating function, or derive the quasistatic AeST
equation in the free-fall frame.

  1. A constant host is a linear potential. Its Hessian vanishes, and
     adding it does not change the Hessian of any other potential.
  2. The AeST free-fall projector P^{00} = g^{00} + A^0 A^0 is zero
     for g^{00} = -1 and A^0 = 1, so a purely timelike gradient has
     Y = 0. Same algebra as AeSTStealthSector.Y_stealth_is_zero.
  3. The Einstein-frame tensor speed is 1 for any Maxwellian coupling
     K, because c1 + c3 = 0. Same algebra as TensorSpeed.
     einstein_frame_tensor_speed_luminal. The argument of mu never
     enters that identity.
  4. mu_std of a total acceleration is not the sum of mu_std on the
     pieces. A constant host fed to mu_std is visible. The ledger
     host g_e = 1.9e-10 m s^{-2} at the canon a0 gives mu_std about
     0.85. The tide g_e/R at 8.2 kpc reproduces the ledger's
     7.51e-31 s^{-2}.

R12 already says one free function of g does not do both the galaxy
law and the removal of a constant host. This script is that
obstruction, plus the frame operation that does the removal.
"""

from __future__ import annotations

import math

import sympy as sp

LEDGER_G_E = 1.9e-10  # m s^-2, CURRENT_STATE 2026-12-11
LEDGER_R_KPC = 8.2
CANON_A0 = 1.1607e-10  # m s^-2, CANON.md
KPC_M = 3.0856775814913673e19
Q_EFE = 16.661e-27  # s^-2, constant-host quadrupole in the ledger
PARK_CENTER = 1.6e-27
PARK_SIGMA = 1.8e-27


def mu_std(x: sp.Expr) -> sp.Expr:
    return x / sp.sqrt(1 + x**2)


def check_hessian() -> None:
    x, y, z = sp.symbols("x y z", real=True)
    gx, gy, gz = sp.symbols("g_ex g_ey g_ez", real=True)
    linear = -(gx * x + gy * y + gz * z)
    if sp.hessian(linear, (x, y, z)) != sp.zeros(3):
        raise SystemExit("linear potential has a nonzero Hessian")
    kxx, kxy, kxz, kyy, kyz, kzz = sp.symbols(
        "K_xx K_xy K_xz K_yy K_yz K_zz", real=True
    )
    tidal = sp.Matrix([[kxx, kxy, kxz], [kxy, kyy, kyz], [kxz, kyz, kzz]])
    r = sp.Matrix([x, y, z])
    phi_tide = sp.Rational(1, 2) * (r.T * tidal * r)[0]
    both = sp.hessian(linear + phi_tide, (x, y, z))
    only = sp.hessian(phi_tide, (x, y, z))
    if sp.simplify(both - only) != sp.zeros(3):
        raise SystemExit("a linear host changes the tidal Hessian")
    if sp.simplify(only - tidal) != sp.zeros(3):
        raise SystemExit("tidal Hessian is not K")


def check_projector_and_tensor_speed() -> None:
    if (-1 + 1 * 1) != 0:
        raise SystemExit("P00 did not vanish")
    q0 = sp.symbols("Q0", real=True, positive=True)
    if sp.simplify((-1 + 1) * q0**2) != 0:
        raise SystemExit("Y did not vanish")
    coupling = sp.symbols("K", real=True)
    c13 = sp.simplify(coupling / 2 + (-coupling / 2))
    if c13 != 0 or sp.simplify(1 / (1 - c13)) != 1:
        raise SystemExit("tensor speed is not luminal")


def check_mu_and_tide() -> dict:
    g1, g2 = sp.symbols("g1 g2", real=True, positive=True)

    def response(g: sp.Expr) -> sp.Expr:
        return mu_std(g) * g

    defect = sp.simplify(response(g1 + g2) - response(g1) - response(g2))
    if defect == 0:
        raise SystemExit("mu_std was additive")
    if sp.simplify((g1 + g2) - g1 - g2) != 0:
        raise SystemExit("a constant response was not additive")
    at_equal = float(defect.subs({g1: 1, g2: 1}))
    x_host = LEDGER_G_E / CANON_A0
    mu_host = x_host / math.sqrt(1.0 + x_host**2)
    q_tide = LEDGER_G_E / (LEDGER_R_KPC * KPC_M)
    tide_sigma = (q_tide - PARK_CENTER) / PARK_SIGMA
    efe_sigma = (Q_EFE - PARK_CENTER) / PARK_SIGMA
    # Ledger rounding: 7.51e-31 and -0.89 sigma.
    if abs(q_tide - 7.51e-31) / 7.51e-31 > 0.002:
        raise SystemExit(f"tide {q_tide} does not match the ledger")
    if abs(tide_sigma - (-0.89)) > 0.01:
        raise SystemExit(f"tide sigma {tide_sigma} does not match the ledger")
    if abs(efe_sigma - 8.37) > 0.01:
        raise SystemExit(f"constant-host sigma {efe_sigma} does not match the ledger")
    return {
        "additive_defect_at_a0": at_equal,
        "x_host": x_host,
        "mu_std_of_host": mu_host,
        "Q_tide": q_tide,
        "tide_sigma": tide_sigma,
        "efe_sigma": efe_sigma,
        "efe_over_tide": Q_EFE / q_tide,
    }


def main() -> None:
    check_hessian()
    check_projector_and_tensor_speed()
    row = check_mu_and_tide()
    print("hessian_of_constant_host: 0")
    print("linear_host_drops_out_of_hessian: yes")
    print("P00: 0")
    print("Y_of_timelike_gradient: 0")
    print("c_T_sq: 1")
    for key, value in row.items():
        print(f"{key}: {value:.6g}")
    print("RESULT: PASS")


if __name__ == "__main__":
    main()

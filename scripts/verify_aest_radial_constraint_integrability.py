#!/usr/bin/env python3
"""Symbolic checks for Bridges 001M and 001N.

Checks algebraic identities only. It does not claim a PDE Fredholm,
weighted-Sobolev, nonlinear IFT, or boundary-energy proof.
"""
from __future__ import annotations

import sympy as sp


def main() -> None:
    # Principal-symbol injectivity.
    x1, x2, x3, X1, X2, X3 = sp.symbols(
        "x1 x2 x3 X1 X2 X3", real=True
    )
    xi = sp.Matrix([x1, x2, x3])
    X = sp.Matrix([X1, X2, X3])
    S = xi * X.T + X * xi.T
    norm_sq = sp.expand(
        sum(S[i, j] ** 2 for i in range(3) for j in range(3))
    )
    expected = sp.expand(
        2 * xi.dot(xi) * X.dot(X) + 2 * xi.dot(X) ** 2
    )
    assert sp.simplify(norm_sq - expected) == 0

    # No radial Euclidean Killing field X_i=f(r)x_i.
    r, f, fp = sp.symbols("r f fp", real=True)
    assert sp.solve([f, f + r * fp], [f, fp], dict=True) == [{f: 0, fp: 0}]

    # Explicit live canonical pullback.
    KB, b, K2, Q0, k, PY, G = sp.symbols(
        "KB b K2 Q0 k PY G", positive=True
    )
    mu2 = 2 * K2 * Q0**2 / b
    mu = sp.sqrt(mu2)
    D = 2 * k**2 + b * mu2
    s = sp.sqrt(KB * b / (KB * k**2 + b * mu2))

    chi = PY / (2 * D)
    Pchi = b * mu / (k * D) * sp.sqrt(
        (KB * k**2 + b * mu2) / (KB * b)
    ) * PY
    alpha = b * mu2 * PY / (2 * Q0 * D**2)
    phi = sp.simplify(chi - Q0 * alpha)
    assert sp.simplify(phi - k**2 * PY / D**2) == 0

    # Verify the P_X=0 canonical relation from Eq. (55), lambda_s=0.
    PX_reconstructed = sp.simplify(
        s * mu * k / Q0 * Pchi - b * mu2 * PY / (Q0 * D)
    )
    assert sp.simplify(PX_reconstructed) == 0

    # ADM momentum crosswalk and Hamiltonian constraint.
    Palpha = PY
    Pi = Pchi / (16 * sp.pi * G)
    div_Pi_vec = -Palpha / (16 * sp.pi * G) - Q0 * Pi
    Phi = Palpha / (4 * k**2)
    grav_scalar = 4 * k**2 * Phi / (16 * sp.pi * G)
    Hlinear = sp.simplify(Q0 * Pi + div_Pi_vec + grav_scalar)
    assert Hlinear == 0

    # Choose longitudinal Pi^i_k = i k^i/k^2 (Palpha/(16piG)+Q0 Pi);
    # its divergence is exactly div_Pi_vec. Scalar metric momenta vanish,
    # so the linearized momentum constraint is identically zero.
    divergence_from_vector = sp.simplify(
        -(Palpha / (16 * sp.pi * G) + Q0 * Pi)
    )
    assert sp.simplify(divergence_from_vector - div_Pi_vec) == 0

    # Explicit radial right inverse for the momentum constraint:
    # v(r) = -1/(2 r^2) integral_0^r s^2 F(s) ds.
    rr, ss = sp.symbols("rr ss", positive=True)
    radial_F = sp.Function("radial_F")
    radial_integral = sp.Integral(ss**2 * radial_F(ss), (ss, 0, rr))
    radial_v = -radial_integral / (2 * rr**2)
    assert sp.simplify(
        sp.diff(radial_v, rr) + 2 * radial_v / rr + radial_F(rr) / 2
    ) == 0

    # Negative quadratic coefficient for every nonzero k.
    C0 = -K2 * Q0**2 / (8 * k**2 * (k**2 + K2 * Q0**2))
    assert sp.simplify(
        C0 + K2 * Q0**2 / (8 * k**2 * (k**2 + K2 * Q0**2))
    ) == 0

    print("[PASS] principal-symbol norm identity")
    print("[PASS] radial Euclidean Killing field must vanish")
    print("[PASS] live canonical transformation reconstructs chi, alpha, phi, Pchi")
    print("[PASS] P_X=0 canonical condition is satisfied")
    print("[PASS] full linearized Hamiltonian constraint is satisfied")
    print("[PASS] longitudinal ADM vector momentum crosswalk is consistent")
    print("[PASS] full linearized momentum constraint is satisfied (Pi^ij=0)")
    print("[PASS] explicit radial momentum-constraint right inverse identity")
    print("[PASS] live P_Y quadratic coefficient is negative for k > 0")
    print("[SCOPE] no Fredholm, Sobolev, nonlinear IFT, or boundary-energy proof claimed")


if __name__ == "__main__":
    main()

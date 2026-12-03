#!/usr/bin/env python3
"""Companion SymPy/NumPy verification for Angles 4-8 of the Inward Bridge Walk.

Angles covered:
  4. R0.GKSL <-> math.ST  (GKSLMinimaxBridge.lean)
  5. R3.WLENS <-> math.DG (LensingMetricGeometry.lean)
  6. F4.RH <-> quant-ph   (ExpanderQuantumChannel.lean)
  7. R1.ORB9 <-> math.OA  (OrbifoldUCPBridge.lean)
  8. F4.BSD <-> math.PR   (MestreNagaoConcentration.lean)
"""
from __future__ import annotations

import math
import sys
import numpy as np
import sympy as sp


def verify_angle4_gksl_minimax() -> None:
    p, gamma, t, theta, eps = sp.symbols("p gamma t theta eps", real=True)
    c_re, c_im = sp.symbols("c_re c_im", real=True)
    c = c_re + sp.I * c_im
    rho = sp.Matrix([[p, c], [sp.conjugate(c), 1 - p]])
    damp = sp.exp(-gamma * t)
    rho_t = sp.Matrix([[p, damp * c], [damp * sp.conjugate(c), 1 - p]])
    assert sp.simplify(sp.trace(rho_t) - sp.trace(rho)) == 0
    assert sp.simplify(sp.trace(rho_t) - 1) == 0

    # Quantum Fisher attenuation & Cramér-Rao minimax lower bound
    I0 = sp.Symbol("I0", positive=True)
    n = sp.Symbol("n", positive=True)
    I_t = I0 * sp.exp(-2 * gamma * t)
    risk_lb = 1 / (n * I_t)
    assert sp.simplify(risk_lb - sp.exp(2 * gamma * t) / (n * I0)) == 0
    drisk_dt = sp.diff(risk_lb, t)
    assert sp.simplify(drisk_dt - 2 * gamma * sp.exp(2 * gamma * t) / (n * I0)) == 0

    # Numeric sanity check
    assert abs(math.exp(-2 * 0.3 * 1.5) - 0.4065696597405991) < 1e-12


def verify_angle5_lensing_metric_geometry() -> None:
    R, Sigma0, alpha = sp.symbols("R Sigma0 alpha", positive=True)
    r = sp.Symbol("r", positive=True)
    # Power-law Sigma(r) = Sigma0 * r^(-alpha) with alpha in (0, 2)
    alpha_sub = sp.Rational(1, 2)  # test explicit symbolic + general formula
    M_R = 2 * sp.pi * sp.integrate(r * Sigma0 * r ** (-alpha_sub), (r, 0, R))
    Sbar_R = M_R / (sp.pi * R ** 2)
    Sigma_R = Sigma0 * R ** (-alpha_sub)
    DeltaSigma = sp.simplify(Sbar_R - Sigma_R)
    assert sp.simplify(sp.diff(Sbar_R, R) - 2 * (Sigma_R - Sbar_R) / R) == 0
    assert sp.simplify(DeltaSigma + (R / 2) * sp.diff(Sbar_R, R)) == 0
    assert sp.simplify(DeltaSigma - (alpha_sub / (2 - alpha_sub)) * Sigma_R) == 0

    # General symbolic check for arbitrary differentiable M(R)
    M = sp.Function("M")
    Sbar = M(R) / (sp.pi * R ** 2)
    Sigma_gen = sp.diff(M(R), R) / (2 * sp.pi * R)
    assert sp.simplify(sp.diff(Sbar, R) - 2 * (Sigma_gen - Sbar) / R) == 0

    # Weyl potential slip factor: Phi_W = (Phi + Psi)/2 = ((1 + eta)/2) * Phi
    Phi, eta = sp.symbols("Phi eta", real=True)
    Psi = eta * Phi
    Phi_W = (Phi + Psi) / 2
    assert sp.simplify(Phi_W - ((1 + eta) / 2) * Phi) == 0


def verify_angle6_expander_quantum_channel() -> None:
    q = sp.Symbol("q", positive=True)
    mu2 = 2 * sp.sqrt(q) / (q + 1)
    gap = sp.simplify(1 - mu2)
    assert sp.simplify(gap - (sp.sqrt(q) - 1) ** 2 / (q + 1)) == 0
    for q_val in (2, 3, 5, 7, 11):
        assert 2 * math.sqrt(q_val) < q_val + 1
        assert abs((1 - 2 * math.sqrt(q_val) / (q_val + 1)) - ((math.sqrt(q_val) - 1) ** 2 / (q_val + 1))) < 1e-13

    # Concrete Petersen graph (degree d = 3, q = 2, n = 10): nontrivial |lambda| <= 2 < 2*sqrt(2)
    # Build Petersen adjacency matrix and verify doubly stochastic P = A/3 & spectral gap
    edges = [
        (0, 1), (1, 2), (2, 3), (3, 4), (4, 0),
        (5, 7), (7, 9), (9, 6), (6, 8), (8, 5),
        (0, 5), (1, 6), (2, 7), (3, 8), (4, 9),
    ]
    A = np.zeros((10, 10), dtype=float)
    for u, v in edges:
        A[u, v] = 1.0
        A[v, u] = 1.0
    P = A / 3.0
    assert np.allclose(P.sum(axis=1), 1.0)
    assert np.allclose(P.sum(axis=0), 1.0)
    eigs = np.sort(np.linalg.eigvalsh(A))
    nontrivial = eigs[:-1]
    assert np.all(np.abs(nontrivial) <= 2.0 + 1e-12)
    assert 2.0 <= 2.0 * math.sqrt(2.0)


def verify_angle7_orbifold_ucp_bridge() -> None:
    # Z9 character orthogonality and UCP twirling projection on M_3(C)
    omega = np.exp(2j * np.pi / 9)
    F9 = np.array([[omega ** (j * k) for k in range(9)] for j in range(9)])
    gram = F9.conj().T @ F9
    assert np.allclose(gram, 9.0 * np.eye(9), atol=1e-11)

    # Diagonal Z9 gauge unitary on C^3 with charges (q0, q1, q2) = (0, 1, 2) mod 3 (distinct mod 3 -> full commutant is diagonal)
    rng = np.random.default_rng(20261202)
    M = rng.normal(size=(3, 3)) + 1j * rng.normal(size=(3, 3))
    w3 = np.exp(2j * np.pi / 3)
    def twirl(mat: np.ndarray) -> np.ndarray:
        acc = np.zeros_like(mat, dtype=complex)
        for g in range(9):
            U = np.diag([w3 ** (0 * g), w3 ** (1 * g), w3 ** (2 * g)])
            acc += U @ mat @ U.conj().T
        return acc / 9.0

    EM = twirl(M)
    E2M = twirl(EM)
    assert np.allclose(twirl(np.eye(3)), np.eye(3), atol=1e-12)
    assert np.allclose(np.trace(EM), np.trace(M), atol=1e-12)
    assert np.allclose(EM, np.diag(np.diag(M)), atol=1e-12)
    assert np.allclose(E2M, EM, atol=1e-12)


def verify_angle8_mestre_nagao_concentration() -> None:
    x = sp.Symbol("x", real=True)
    T2 = 2 * x ** 2 - 1
    assert sp.simplify(T2.subs(x, sp.cos(sp.Symbol("t"))) - sp.cos(2 * sp.Symbol("t"))) == 0
    # |x| <= 1 => |T2(x)| <= 1
    for xv in np.linspace(-1.0, 1.0, 101):
        assert abs(2 * xv ** 2 - 1) <= 1.0 + 1e-14

    # Cauchy-Schwarz Mestre-Nagao bound and weighted Chebyshev inequality on sample primes
    primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]
    a_p = [0, -1, 1, -2, 3, -2, -1, 0, 4, -3]  # illustrative Hasse-valid traces |a_p| <= 2*sqrt(p)
    for p, ap in zip(primes, a_p):
        assert abs(ap) <= 2.0 * math.sqrt(p)
    mn_sum = sum(ap * math.log(p) / p for p, ap in zip(primes, a_p))
    lhs = mn_sum ** 2
    rhs = sum(4 * (math.log(p) ** 2) / p for p in primes) * sum((ap ** 2) / (4 * p) for p, ap in zip(primes, a_p))
    assert lhs <= rhs + 1e-12


def main() -> int:
    verify_angle4_gksl_minimax()
    verify_angle5_lensing_metric_geometry()
    verify_angle6_expander_quantum_channel()
    verify_angle7_orbifold_ucp_bridge()
    verify_angle8_mestre_nagao_concentration()
    print("PASS — Angles 4-8 SymPy & NumPy verification checks succeeded")
    return 0


if __name__ == "__main__":
    if "--self-test" in sys.argv:
        raise SystemExit(main())
    raise SystemExit(main())

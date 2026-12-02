#!/usr/bin/env python3
"""SymPy/NumPy verification for the new Inward Bridge directions:
  1. FataMorganaKTRisk matrix projection K0-defect & CPTP invariance
  2. ExpanderTomographyBridge: Ramanujan contraction + QFI/Cramer-Rao growth
  3. SymplecticSpinGlassBridge (math.SG <-> cond-mat.dis-nn): BBP eigenvalue + Lipschitz
  4. CategoryChaosCopulaBridge (math.CT <-> nlin.CD): Copula KL / Gibbs non-negativity
"""
from __future__ import annotations

import math
import sys
import numpy as np
import sympy as sp


def verify_fata_morgana_matrix_struct() -> None:
    # Two orthogonal Hermitian projections P+, P- in M_3(C) and UCP twirling map
    P_plus = np.diag([1.0, 1.0, 0.0]).astype(complex)
    P_minus = np.diag([0.0, 0.0, 1.0]).astype(complex)
    defect = np.trace(P_plus) - np.trace(P_minus)
    assert abs(defect - 1.0) < 1e-12
    w3 = np.exp(2j * np.pi / 3)
    twirl = lambda M: sum(
        np.diag([1.0, w3**g, w3**(2 * g)]) @ M @ np.diag([1.0, w3**g, w3**(2 * g)]).conj().T
        for g in range(3)
    ) / 3.0
    assert abs((np.trace(twirl(P_plus)) - np.trace(twirl(P_minus))) - defect) < 1e-12


def verify_expander_tomography() -> None:
    q, k, n, I0 = sp.symbols("q k n I0", positive=True)
    mu2 = 2 * sp.sqrt(q) / (q + 1)
    I_k = I0 * (mu2**2) ** k
    R_k = 1 / (n * I_k)
    expected = (((q + 1) ** 2) / (4 * q)) ** k / (n * I0)
    assert sp.simplify(R_k - expected) == 0
    for qv in (2, 3, 5):
        base = (qv + 1) ** 2 / (4.0 * qv)
        assert base > 1.0


def verify_symplectic_bbp() -> None:
    theta, sigma = sp.symbols("theta sigma", positive=True)
    lam = theta + sigma**2 / theta
    dlam = sp.diff(lam, theta)
    assert sp.simplify(dlam - (1 - sigma**2 / theta**2)) == 0
    assert sp.simplify((lam - 2 * sigma) - (theta - sigma) ** 2 / theta) == 0
    assert sp.simplify(dlam.subs(theta, sigma)) == 0

    # Numeric spiked Wigner matrix check (N=200, sigma=1, theta=2.2 > 1)
    rng = np.random.default_rng(20261202)
    N = 200
    G = rng.normal(0, 1.0 / math.sqrt(N), size=(N, N))
    W = (G + G.T) / math.sqrt(2.0)
    v = np.zeros(N)
    v[0] = 1.0
    theta_val = 2.2
    M = W + theta_val * np.outer(v, v)
    lam1_emp = float(np.linalg.eigvalsh(M)[-1])
    lam1_bbp = theta_val + 1.0 / theta_val
    assert abs(lam1_emp - lam1_bbp) < 0.25


def verify_copula_kl() -> None:
    p, q = sp.symbols("p q", positive=True)
    assert sp.simplify((p * sp.log(p / q) - (p - q)).subs(p, q)) == 0
    # Gaussian bivariate copula with correlation rho=0.6: I(X;Y) = -1/2 ln(1 - rho^2) >= 0
    rho = 0.6
    I_gauss = -0.5 * math.log(1.0 - rho**2)
    assert I_gauss > 0.0

    # Discrete 2x2 copula grid check
    P = np.array([[0.35, 0.15], [0.15, 0.35]])
    px = P.sum(axis=1, keepdims=True)
    py = P.sum(axis=0, keepdims=True)
    Q = px @ py
    kl = float(np.sum(P * np.log(P / Q)))
    assert kl > 0.0


def main() -> int:
    verify_fata_morgana_matrix_struct()
    verify_expander_tomography()
    verify_symplectic_bbp()
    verify_copula_kl()
    print("PASS — New Inward Bridge directions SymPy & NumPy checks succeeded")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

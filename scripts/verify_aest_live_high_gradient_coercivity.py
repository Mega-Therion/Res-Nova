#!/usr/bin/env python3
"""Verify the exact high-gradient AeST Appendix-B kernel quadratic form.

This checks the determinant identity and benchmark eigenvalue signature for
the conditional regular-sector reduction. It does not verify the full live
ADM Hamiltonian or functional Dirac algorithm.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
import sympy as sp


def symbolic_checks() -> dict:
    k, KB, lam, cs2, M2 = sp.symbols(
        "k K_B lambda_s c_s_sq M_sq", positive=True
    )
    b = 2 - KB
    GW2 = (KB * cs2 * k**2 / 2 + M2) / (
        k**2 * b * (M2 + cs2 * k**2)
    )
    GZ2 = cs2 * k**2 / (2 * M2 * (M2 + cs2 * k**2))
    alpha = b * lam * k**2

    det_from_matrix = sp.factor(-1 + alpha * (GZ2 - GW2))
    det_expected = (
        lam * b * cs2 * k**4 / (2 * M2)
        - cs2 * (1 + lam * KB / 2) * k**2
        - (1 + lam) * M2
    ) / (M2 + cs2 * k**2)
    assert sp.simplify(det_from_matrix - det_expected) == 0

    A = lam * b * cs2 / (2 * M2)
    B = cs2 * (1 + lam * KB / 2)
    C = (1 + lam) * M2
    xcrit = (B + sp.sqrt(B**2 + 4 * A * C)) / (2 * A)
    assert sp.simplify(A * xcrit**2 - B * xcrit - C) == 0

    x = sp.symbols("x", nonnegative=True)
    g = x**2 - x * sp.sqrt(1 + x**2) + sp.asinh(x)
    assert sp.simplify(
        sp.diff(g, x) - 2*x*(1 - x/sp.sqrt(1+x**2))
    ) == 0

    return {
        "determinant_identity": str(sp.factor(det_expected)),
        "positive_root_k_squared": str(sp.simplify(xcrit)),
        "potential_upper_bound_derivative": str(sp.diff(g, x)),
    }


def kernel_matrix(k: float, KB: float, lam: float,
                  cs2: float, M2: float) -> np.ndarray:
    b = 2.0 - KB
    GW = math.sqrt(KB * cs2 * k*k / 2.0 + M2) / (
        k * math.sqrt(b) * math.sqrt(M2 + cs2*k*k)
    )
    GZ = math.sqrt(cs2) * k / (
        math.sqrt(2.0) * math.sqrt(M2) * math.sqrt(M2 + cs2*k*k)
    )
    alpha = b * lam * k*k
    return np.array([
        [1.0 + alpha*GW*GW, alpha*GW*GZ],
        [alpha*GW*GZ, -1.0 + alpha*GZ*GZ],
    ])


def main() -> None:
    symbolic = symbolic_checks()

    KB = 0.5
    b = 2.0 - KB
    K2 = 1250.0 / 33.0
    Q0 = 0.1
    lam = 1.0
    cs2 = b / (K2 * KB)
    M2 = b * Q0**2 / KB

    A = lam * b * cs2 / (2.0 * M2)
    B = cs2 * (1.0 + lam * KB / 2.0)
    C = (1.0 + lam) * M2
    kcrit2 = (B + math.sqrt(B*B + 4.0*A*C)) / (2.0*A)
    kcrit = math.sqrt(kcrit2)

    below = np.linalg.eigvalsh(kernel_matrix(0.2, KB, lam, cs2, M2))
    above = np.linalg.eigvalsh(kernel_matrix(0.8, KB, lam, cs2, M2))
    assert below[0] < 0.0 < below[1]
    assert above[0] > 0.0 and above[1] > 0.0

    result = {
        "scope": "conditional regular-sector high-gradient quadratic kernel",
        "symbolic": symbolic,
        "benchmark": {
            "K_B": KB, "K_2": K2, "Q_0_Mpc_inv": Q0,
            "lambda_s": lam, "c_s_squared": cs2,
            "M_squared_Mpc_inv_squared": M2,
            "kcrit_squared_Mpc_inv_squared": kcrit2,
            "kcrit_Mpc_inv": kcrit,
            "eigenvalues_at_k_0p2": below.tolist(),
            "eigenvalues_at_k_0p8": above.tolist(),
        },
        "full_live_ADM_and_Dirac_closed": False,
    }
    out = Path(__file__).resolve().parents[1] / "benchmarks"
    out.mkdir(parents=True, exist_ok=True)
    receipt = out / "aest_live_high_gradient_coercivity_2026-12-09.json"
    receipt.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print("[PASS] exact determinant identity")
    print("[PASS] unique positive kcrit root")
    print("[PASS] potential bound derivative identity")
    print(f"[PASS] benchmark kcrit = {kcrit:.10f} Mpc^-1")
    print(f"[PASS] k=0.2 eigenvalues = {below.tolist()}")
    print(f"[PASS] k=0.8 eigenvalues = {above.tolist()}")
    print("[NOTE] conditional reduction only; full ADM/Dirac remains open")
    print(f"[RECEIPT] {receipt}")


if __name__ == "__main__":
    main()

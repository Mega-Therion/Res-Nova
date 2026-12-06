"""Res-Nova Lean-to-Physics Bridge (SymPy + NumPy + SciPy + optional PyTorch)."""

from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import asdict, dataclass
from typing import Any, Sequence

import numpy as np
import scipy.constants as const
import sympy as sp

try:
    import torch  # type: ignore[import-not-found]

    HAS_TORCH = True
except ImportError:
    torch = None
    HAS_TORCH = False


@dataclass(frozen=True)
class DimVector:
    M: int = 0
    L: int = 0
    T: int = 0
    Q: int = 0

    def __mul__(self, other: "DimVector") -> "DimVector":
        return DimVector(self.M + other.M, self.L + other.L, self.T + other.T, self.Q + other.Q)

    def __truediv__(self, other: "DimVector") -> "DimVector":
        return DimVector(self.M - other.M, self.L - other.L, self.T - other.T, self.Q - other.Q)


DIM_VELOCITY = DimVector(L=1, T=-1)
DIM_ACCEL = DimVector(L=1, T=-2)
DIM_FREQ = DimVector(T=-1)


def mu_std_np(x: np.ndarray) -> np.ndarray:
    x_arr = np.asarray(x, dtype=np.float64)
    return x_arr / np.sqrt(1.0 + x_arr * x_arr)


def f_std_np(x: np.ndarray) -> np.ndarray:
    x_arr = np.asarray(x, dtype=np.float64)
    return 0.5 * (x_arr * np.sqrt(1.0 + x_arr * x_arr) - np.arcsinh(x_arr))


def mu_dual_np(x: np.ndarray) -> np.ndarray:
    x_arr = np.asarray(x, dtype=np.float64)
    return x_arr / (1.0 + x_arr)


def verify_symbolic_potential() -> dict[str, Any]:
    x = sp.Symbol("x", real=True, positive=True)
    mu_std = x / sp.sqrt(1 + x**2)
    f_std = sp.Rational(1, 2) * (x * sp.sqrt(1 + x**2) - sp.asinh(x))

    df = sp.simplify(sp.diff(f_std, x) - x * mu_std)
    d2f = sp.simplify(sp.diff(f_std, x, 2))
    d2f_positive = all(float(d2f.subs(x, val)) > 0.0 for val in (1e-3, 1.0, 1e3))
    return {
        "derivative_residual_zero": df == 0,
        "second_derivative_expr": str(d2f),
        "strictly_convex_sampled": d2f_positive,
        "passed": bool(df == 0 and d2f_positive),
    }


def verify_dimensions() -> dict[str, Any]:
    kms_dim = DIM_VELOCITY * DIM_FREQ
    matches_accel = kms_dim == DIM_ACCEL
    c_kms = const.c * (2.19e-18) / (2.0 * np.pi)
    return {
        "kms_dim": asdict(kms_dim),
        "accel_dim": asdict(DIM_ACCEL),
        "dimensionally_consistent": matches_accel,
        "a0_kms_si_sample": float(c_kms),
        "passed": matches_accel,
    }


def verify_limits_and_falsifiers() -> dict[str, Any]:
    x_deep = np.array([1e-4, 1e-5, 1e-6], dtype=np.float64)
    deep_err = float(np.max(np.abs(mu_std_np(x_deep) / x_deep - 1.0)))

    x_high = np.array([1e4, 1e5, 1e6], dtype=np.float64)
    newt_err = float(np.max(np.abs(1.0 - mu_std_np(x_high))))

    x_solar = np.array([1e8], dtype=np.float64)
    dev_std = float(1.0 - mu_std_np(x_solar)[0])
    dev_dual = float(1.0 - mu_dual_np(x_solar)[0])

    passed = (deep_err < 1e-7) and (newt_err < 1e-7) and (dev_std < 1e-14) and (dev_dual > 1e-9)
    return {
        "deep_mond_rel_err": deep_err,
        "newtonian_rel_err": newt_err,
        "solar_deviation_mu_std": dev_std,
        "solar_deviation_mu_dual_X": dev_dual,
        "mu_dual_properly_killed": dev_dual > dev_std * 1e6,
        "passed": passed,
    }


def verify_lean_differential_oracle() -> dict[str, Any]:
    rho = np.linspace(0.0, 0.5, 1001)
    chirality = 2.0 * np.sqrt(np.maximum(0.0, rho * (1.0 - 2.0 * rho)))
    max_chirality = float(np.max(chirality))
    lean_ceiling = 1.0 / np.sqrt(2.0)
    chirality_ok = abs(max_chirality - lean_ceiling) < 1e-12

    two_eta = float(np.arctanh(np.sqrt(2.0 / 3.0)))
    cosh2 = float(np.cosh(two_eta) ** 2)
    sinh2 = float(np.sinh(two_eta) ** 2)
    rapidity_ok = abs(cosh2 - 3.0) < 1e-12 and abs(sinh2 - 2.0) < 1e-12

    torch_checked = False
    torch_err = None
    if HAS_TORCH and torch is not None:
        xt = torch.tensor([0.1, 1.0, 10.0], dtype=torch.float64, requires_grad=True)
        ft = 0.5 * (xt * torch.sqrt(1.0 + xt * xt) - torch.asinh(xt))
        grad = torch.autograd.grad(ft.sum(), xt)[0]
        expected = xt * (xt / torch.sqrt(1.0 + xt * xt))
        torch_err = float(torch.max(torch.abs(grad - expected)).item())
        torch_checked = torch_err < 1e-12

    return {
        "chirality_ceiling_err": abs(max_chirality - lean_ceiling),
        "rapidity_cosh2": cosh2,
        "rapidity_sinh2": sinh2,
        "torch_available": HAS_TORCH,
        "torch_autograd_passed": torch_checked if HAS_TORCH else None,
        "torch_autograd_err": torch_err,
        "passed": bool(chirality_ok and rapidity_ok and (not HAS_TORCH or torch_checked)),
    }


def score_frozen_residuals(
    g_bar: np.ndarray,
    g_obs: np.ndarray,
    sigma_obs: np.ndarray,
    a0: float = 1.1607e-10,
) -> dict[str, Any]:
    x = np.asarray(g_bar, dtype=np.float64) / a0
    g_std = np.asarray(g_bar, dtype=np.float64) / mu_std_np(x)
    g_dual = np.asarray(g_bar, dtype=np.float64) / mu_dual_np(x)

    dof = max(1, len(g_bar) - 1)
    chi2_baryons = float(np.sum(((g_obs - g_bar) / sigma_obs) ** 2) / dof)
    chi2_std = float(np.sum(((g_obs - g_std) / sigma_obs) ** 2) / dof)
    chi2_dual = float(np.sum(((g_obs - g_dual) / sigma_obs) ** 2) / dof)
    return {
        "n_points": int(len(g_bar)),
        "a0_m_s2": a0,
        "chi2_nu_baryons": round(chi2_baryons, 4),
        "chi2_nu_mu_std": round(chi2_std, 4),
        "chi2_nu_mu_dual_X": round(chi2_dual, 4),
    }


def run_all_checks() -> tuple[dict[str, Any], int]:
    sym = verify_symbolic_potential()
    dim = verify_dimensions()
    lim = verify_limits_and_falsifiers()
    ora = verify_lean_differential_oracle()

    g_bar = np.logspace(-12, -9, 25)
    a0_ref = 1.1607e-10
    g_obs = g_bar / mu_std_np(g_bar / a0_ref)
    sigma = 0.05 * g_obs
    res = score_frozen_residuals(g_bar, g_obs, sigma, a0=a0_ref)

    all_passed = sym["passed"] and dim["passed"] and lim["passed"] and ora["passed"]
    report: dict[str, Any] = {
        "symbolic_potential": sym,
        "dimensional_analysis": dim,
        "limits_and_falsifiers": lim,
        "lean_differential_oracle": ora,
        "synthetic_residual_sanity": res,
        "all_passed": all_passed,
    }
    report["report_sha256"] = hashlib.sha256(
        json.dumps(report, sort_keys=True).encode("utf-8")
    ).hexdigest()
    return report, (0 if all_passed else 1)


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Res-Nova Lean-to-Physics Bridge")
    parser.parse_args(argv)
    report, rc = run_all_checks()
    print(json.dumps(report, indent=2))
    return rc


if __name__ == "__main__":
    raise SystemExit(main())

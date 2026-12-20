#!/usr/bin/env python3
"""Instrument A — Weak-field time-dependent AeST condensate survival baseline.

1. Verifies the linear weak-field Euler-Lagrange equation symbolically via SymPy:
       K_2 d^2(phi)/dt^2 - C (1 + J') d^2(phi)/dx^2 + C d^2(Phi)/dx^2 = 0
2. Integrates a single cluster-scale mode with a Q-sector cubic vertex eps = K_3 / K_2:
       (1 + eps * u_dot) * u_ddot + kappa^2 * u = f(tau),  kappa = k / mu
   across a grid of (kappa, eps, forcing amplitude) to map the BOUNDED vs. ESCAPE
   boundary under a Gaussian cluster core-passage impulse.

Epistemic status: [D] exploratory single-mode baseline. Does NOT replace a full
multimode/3D derivation of K_3/K_2 from the exact Res Nova K(Q) parameters.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
import sympy as sp
from scipy.integrate import solve_ivp


def verify_symbolic_eom() -> dict:
    t, x = sp.symbols("t x", real=True)
    phi = sp.Function("phi")(t, x)
    Phi = sp.Function("Phi")(t, x)
    C, K2, Jp = sp.symbols("C K2 Jp", positive=True, real=True)

    phi_t = sp.diff(phi, t)
    phi_x = sp.diff(phi, x)
    Phi_x = sp.diff(Phi, x)

    L = sp.Rational(1, 2) * K2 * phi_t**2 - sp.Rational(1, 2) * C * (1 + Jp) * phi_x**2 + C * Phi_x * phi_x
    EL = sp.simplify(sp.diff(sp.diff(L, phi_t), t) + sp.diff(sp.diff(L, phi_x), x) - sp.diff(L, phi))
    expected = K2 * sp.diff(phi, t, 2) - C * (1 + Jp) * sp.diff(phi, x, 2) + C * sp.diff(Phi, x, 2)
    assert sp.simplify(EL - expected) == 0, f"Unexpected EL: {EL}"

    omega, k = sp.symbols("omega k", real=True)
    disp = sp.simplify(
        EL.subs({phi: sp.exp(sp.I * (k * x - omega * t)), Phi: 0}).doit()
        * sp.exp(-sp.I * (k * x - omega * t))
    )
    c_s_sq = sp.simplify(sp.solve(disp, omega**2)[0] / k**2)
    assert sp.simplify(c_s_sq - C * (1 + Jp) / K2) == 0

    return {
        "euler_lagrange": str(EL),
        "c_s_sq": str(c_s_sq),
        "linear_stability_condition": "K2 > 0, C > 0, 1 + Jp > 0",
    }


def run_mode(kappa: float, eps: float, amp_f: float = 0.25, t_max: float = 30.0) -> dict:
    def rhs(t: float, y: list[float]) -> list[float]:
        u, v = y
        denom = 1.0 + eps * v
        if denom <= 0.05:
            return [v, 0.0]
        f = amp_f * np.exp(-0.5 * ((t - 5.0) / 1.5) ** 2)
        return [v, (f - (kappa**2) * u) / denom]

    def hit_singular(t: float, y: list[float]) -> float:
        return (1.0 + eps * y[1]) - 0.05

    hit_singular.terminal = True
    hit_singular.direction = -1

    sol = solve_ivp(rhs, (0.0, t_max), [0.1, 0.0], events=hit_singular, max_step=0.05, rtol=1e-8, atol=1e-10)
    escaped = len(sol.t_events[0]) > 0
    return {
        "kappa": kappa,
        "eps": eps,
        "amp_f": amp_f,
        "status": "ESCAPE" if escaped else "BOUNDED",
        "t_end": round(float(sol.t[-1]), 4),
        "max_abs_u": round(float(np.max(np.abs(sol.y[0]))), 5),
        "min_denom": round(float(np.min(1.0 + eps * sol.y[1])), 5),
    }


def build_receipt() -> dict:
    sym = verify_symbolic_eom()
    kappas = [0.2, 0.3, 0.35, 0.5, 1.0, 2.0, 3.0]
    eps_list = [0.0, 0.5, 1.0, 1.5]
    amps = [0.1, 0.25, 0.5]

    rows = [run_mode(k, e, a) for a in amps for e in eps_list for k in kappas]
    n_escape = sum(1 for r in rows if r["status"] == "ESCAPE")
    n_bounded = len(rows) - n_escape

    return {
        "instrument": "INSTRUMENT_A_SINGLE_MODE_BASELINE",
        "status": "EXPLORATORY_BASELINE_COMPLETE",
        "symbolic_check": sym,
        "summary": {
            "total_runs": len(rows),
            "bounded": n_bounded,
            "escape": n_escape,
        },
        "caveat": (
            "Single-mode exploratory integration with illustrative Gaussian forcing. "
            "Does not derive K_3/K_2 from a fixed Res Nova K(Q) parameterization or replace a 3D multimode solver."
        ),
        "runs": rows,
    }


def self_test() -> None:
    sym = verify_symbolic_eom()
    assert "K2" in sym["euler_lagrange"]
    lin = run_mode(1.0, 0.0, 0.25)
    assert lin["status"] == "BOUNDED" and lin["min_denom"] == 1.0
    strong = run_mode(0.5, 1.5, 0.25)
    assert strong["status"] == "ESCAPE"
    print("Instrument A self-test PASS")


def main() -> int:
    if "--self-test" in sys.argv:
        self_test()
        return 0
    out_path = Path(__file__).with_name("INSTRUMENT_A_SURVIVAL_RECEIPT.json")
    receipt = build_receipt()
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {out_path} ({receipt['summary']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

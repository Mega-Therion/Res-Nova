#!/usr/bin/env python3
"""Exact nonlinear Legendre-sector checks for the live Res-Nova AeST branch.

This is an algebraic audit, not a full field-theory Dirac closure or a proof
that the reduced nonlinear Hamiltonian is globally bounded.
"""
from __future__ import annotations

import json
from pathlib import Path

import sympy as sp


def run_checks() -> dict:
    y, s, t, a_t, lam, b, mu = sp.symbols(
        "Y s t a_tilde lambda_s b mu", positive=True, finite=True
    )
    mu_max = b * lam
    u = sp.sqrt(y) / a_t

    # J_std(Y) = lambda_s a_tilde^2 [u sqrt(1+u^2) - asinh(u)].
    J = lam * a_t**2 * (u * sp.sqrt(1 + u**2) - sp.asinh(u))
    mu_of_y = sp.simplify(b * sp.diff(J, y))
    mu_expected = mu_max * sp.sqrt(y) / sp.sqrt(a_t**2 + y)
    assert sp.simplify(mu_of_y - mu_expected) == 0

    # Exact inverse and auxiliary potential U_mu.
    y_of_mu = a_t**2 * mu**2 / (mu_max**2 - mu**2)
    U_mu = a_t**2 * (mu - mu_max * sp.atanh(mu / mu_max))
    assert sp.simplify(sp.diff(U_mu, mu) + y_of_mu) == 0

    U_mu_series = sp.series(U_mu, mu, 0, 7)
    U_mu_poly = U_mu_series.removeO()
    assert sp.simplify(U_mu_poly.coeff(mu, 3) + a_t**2 / (3 * mu_max**2)) == 0
    assert sp.simplify(U_mu_poly.coeff(mu, 5) + a_t**2 / (5 * mu_max**4)) == 0

    # On the regular positive branch, mu*Y + U_mu = b*J_std(Y).
    mu_of_s = mu_max * s / sp.sqrt(a_t**2 + s**2)
    V_from_legendre = mu_of_s * s**2 + U_mu.subs(mu, mu_of_s)
    V_exact = b * lam * (
        s * sp.sqrt(a_t**2 + s**2) - a_t**2 * sp.asinh(s / a_t)
    )
    difference = sp.simplify(V_from_legendre - V_exact)
    assert sp.simplify(sp.diff(difference, s)) == 0
    assert sp.simplify(difference.subs(s, 0)) == 0

    dV_ds = sp.simplify(sp.diff(V_exact, s))
    d2V_ds2 = sp.simplify(sp.diff(V_exact, s, 2))
    assert sp.simplify(
        dV_ds - 2 * b * lam * s**2 / sp.sqrt(a_t**2 + s**2)
    ) == 0
    assert sp.simplify(
        d2V_ds2
        - 2 * b * lam * s * (2 * a_t**2 + s**2)
        / (a_t**2 + s**2)**sp.Rational(3, 2)
    ) == 0

    # Expand in t=sqrt(Y) to avoid fractional-power series handling.
    J_std_series = sp.series(J.subs(y, t**2), t, 0, 7)
    J_sz11 = lam * a_t**2 * (
        y / a_t**2 - 2 * sp.sqrt(y) / a_t
        + 2 * sp.log(1 + sp.sqrt(y) / a_t)
    )
    J_sz11_series = sp.series(J_sz11.subs(y, t**2), t, 0, 7)
    V_series = sp.series(V_exact.subs(s, t), t, 0, 10)

    # Both interpolations share the leading t^3 term, but differ at t^4.
    std_poly = J_std_series.removeO()
    sz11_poly = J_sz11_series.removeO()
    cubic = sp.Rational(2, 3) * lam / a_t
    assert sp.simplify(std_poly.coeff(t, 3) - cubic) == 0
    assert sp.simplify(sz11_poly.coeff(t, 3) - cubic) == 0
    assert sp.simplify(std_poly.coeff(t, 4)) == 0
    assert sp.simplify(sz11_poly.coeff(t, 4) + lam / (2 * a_t**2)) == 0

    # Endpoint irregularity: S_mu=Y-Y(mu) has vanishing first differential
    # at Y=mu=0, and U_mu''(0)=0. The inverse mu(Y) is square-root shaped.
    S_mu = y - y_of_mu
    dS_dmu_at_zero = sp.simplify(
        sp.diff(S_mu, mu).subs({mu: 0, y: 0})
    )
    U2_at_zero = sp.simplify(sp.diff(U_mu, mu, 2).subs(mu, 0))
    assert dS_dmu_at_zero == 0
    assert U2_at_zero == 0
    dmu_dy = sp.simplify(sp.diff(mu_expected, y))

    return {
        "mu_of_Y": str(mu_expected),
        "Y_of_mu": str(y_of_mu),
        "U_mu": str(U_mu),
        "U_mu_low_mu_series": str(U_mu_series),
        "on_shell_auxiliary_H_term": str(V_exact),
        "V_low_gradient_series": str(V_series),
        "J_std_low_Y_series_in_sqrtY": str(J_std_series),
        "SZ_2022_Eq11_low_Y_series_in_sqrtY": str(J_sz11_series),
        "dV_ds": str(dV_ds),
        "d2V_ds2": str(d2V_ds2),
        "high_gradient_asymptote": (
            "b*lambda_s*[s^2 + a_tilde^2*(1/2 - log(2*s/a_tilde)) "
            "- 3*a_tilde^4/(8*s^2) + O(s^-4)]"
        ),
        "V_over_s2_limits": {
            "s_to_0_plus": "0",
            "s_to_infinity": "b*lambda_s",
        },
        "U_mu_second_derivative_at_zero": str(U2_at_zero),
        "dmu_dY": str(dmu_dy),
        "interpretation": {
            "proved_algebraically": [
                "Exact live mu(Y) and inverse Y(mu) on the positive regular branch",
                "Exact U_mu derivative and on-shell identity mu*Y+U_mu=b*J_std(Y)",
                "Positive increasing convex gradient potential for s>0",
                "Shared leading cubic term with the 2022 illustrative interpolation",
                "Different finite-gradient expansions beyond the leading cubic term",
                "Vanishing first differential of S_mu at Y=mu=0",
            ],
            "not_proved": [
                "Full nonlinear reduction of the complete metric-vector-scalar Hamiltonian",
                "Global lower boundedness of the non-propagating scalar Hamiltonian",
                "Functional Dirac closure and endpoint degree-of-freedom count",
            ],
        },
    }


def main() -> None:
    result = run_checks()
    out = Path(__file__).resolve().parents[1] / "benchmarks"
    out.mkdir(parents=True, exist_ok=True)
    path = out / "aest_live_nonlinear_2026-12-09.json"
    path.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print("[PASS] exact live mu(Y) and Y(mu) inversion")
    print("[PASS] exact U_mu derivative and on-shell Legendre identity")
    print("[PASS] exact gradient-potential derivatives and low-Y series")
    print("[PASS] auxiliary constraint loses regularity at Y=mu=0")
    print("[NOTE] global nonlinear boundedness and full Dirac closure remain open")
    print(f"[RECEIPT] {path}")


if __name__ == "__main__":
    main()

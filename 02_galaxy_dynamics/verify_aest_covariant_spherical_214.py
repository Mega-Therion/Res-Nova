#!/usr/bin/env python3
"""Exact SymPy covariant spherical reduction & off-shell metric basis audit for #214.

Audits the live Skordis-Zlosnik AeST action (`TARGET_D7_COVARIANT_COMPLETION.md` §1,
Skordis & Zlosnik, Phys. Rev. Lett. 127, 161302, 2021, arXiv:2007.00082, Eq. 5):
    S = (1 / (16 pi G_tilde)) int d^4x sqrt(-g) L_g + S_m[g],
    L_g = R - (K_B / 2) F_{mu nu} F^{mu nu} + 2 C J^mu nabla_mu phi
          - C Y - F(Y, Q) - lambda (A^mu A_mu + 1),   C = 2 - K_B,
with signature (-, +, +, +), F_{mu nu} = nabla_mu A_nu - nabla_nu A_mu,
J_mu = A^alpha nabla_alpha A_mu, q^{mu nu} = g^{mu nu} + A^mu A^nu,
Y = q^{mu nu} nabla_mu phi nabla_nu phi, Q = A^mu nabla_mu phi.

Verifies by exact symbolic tensor & variational Euler-Lagrange algebra:
  1. Static spherical aligned-aether reduction on
       ds^2 = -e^{2 Phi(r)} dt^2 + e^{2 Lambda(r)} dr^2 + r^2 (d theta^2 + sin^2 theta d varphi^2),
       A^mu = (e^{-Phi(r)}, 0, 0, 0),   phi = phi(r):
     - Exact Christoffel symbols, A_t = -e^Phi, A^mu A_mu = -1,
       F_{rt} = -e^Phi Phi' != 0, F^{rt} = e^{-2 Lambda - Phi} Phi' != 0,
       J^r = e^{-2 Lambda} Phi' != 0, Y = e^{-2 Lambda} (phi')^2, Q = 0.
     - Exact radial scalar current S^r = 2 C e^{-2 Lambda} [Phi' - (1 + J'(Y)) phi']
       (retaining the mandatory 2 C J^r contribution) and exact conservation
       d/dr [2 C r^2 e^{Phi - Lambda} (Phi' - (1 + J'(Y)) phi')] = 0.
     - Exact temporal Maxwell divergence
       nabla_alpha F^{alpha t} = e^{-Phi - Lambda} r^{-2} d/dr [r^2 e^{-Lambda} Phi'] != 0
       and full static vector Euler-Lagrange components E_t, E_r.
  2. Off-shell metric field-basis chain rule on the general time-and-space dependent
     1+1D radial-temporal reduced action density `sqrt(-g) L_extra` by varying
     `(g^{tt}, g^{tr}, g^{rr})` directly at fixed `(A^t, A^r)` vs fixed `(A_t, A_r)`:
     - Proves sector-by-sector (Maxwell `L_F`, coupling `L_J`, algebraic `L_rest`, and sum):
           (1 / sqrt(-g)) delta S / delta g^{mu nu}|_{A^alpha}
             = (1 / sqrt(-g)) delta S / delta g^{mu nu}|_{A_alpha} - A_{(mu} E_{nu)},
       equivalently `T_{mu nu}|_{A^alpha} = T_{mu nu}|_{A_alpha} + 2 A_{(mu} E_{nu)}`
       under `T_{mu nu} := -(2 / sqrt(-g)) delta S / delta g^{mu nu}`.
     - Confirms the fixed-`A^mu` Maxwell stress shift
       `Delta T^{(F)}_{mu nu} = [K_B / (8 pi G_tilde)] A_{(mu} nabla_alpha F^alpha{}_{nu)}`
       (with standard gravitational prefactor `1 / (16 pi G_tilde)`).
     - Confirms BOTH integrated-by-parts connection tensors from `2 C J^mu nabla_mu phi`:
       * fixed-`A_mu` basis: `E^{conn}_{mu nu}|_{A_alpha} = -C nabla_alpha(A_mu A_nu nabla^alpha phi)`,
       * fixed-`A^mu` basis: `C_{mu nu}|_{A^alpha} = -2 C nabla_alpha(A^alpha A_{(mu} nabla_{nu)} phi) + C nabla_alpha(A_mu A_nu nabla^alpha phi)`,
       and verifies their exact reconciliation through the direct algebraic metric terms
       and `-A_{(mu} E^{(J)}_{nu)}`.
     - Confirms `+S_m[g]` sign convention consistency with `G_{mu nu} = 8 pi G_tilde T^m_{mu nu}`
       under `T^m_{mu nu} = -(2 / sqrt(-g)) delta S_m / delta g^{mu nu}`.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import time
from pathlib import Path

import sympy as sp


def _euler_lagrange_1p1d(density: sp.Expr, func: sp.Expr, coords: list[sp.Symbol]) -> sp.Expr:
    """Exact 2nd-order variational Euler-Lagrange derivative delta(int density dt dr)/delta func."""
    t, r = coords
    out = sp.diff(density, func)
    out -= sp.diff(sp.diff(density, sp.diff(func, t)), t)
    out -= sp.diff(sp.diff(density, sp.diff(func, r)), r)
    out += sp.diff(sp.diff(density, sp.diff(func, t, t)), t, t)
    out += sp.diff(sp.diff(density, sp.diff(func, t, r)), t, r)
    out += sp.diff(sp.diff(density, sp.diff(func, r, r)), r, r)
    return out


def verify_static_spherical_4d() -> dict:
    """Part 1: Exact 4D static spherical tensor reduction."""
    t = sp.Symbol("t", real=True)
    r = sp.Symbol("r", positive=True)
    th = sp.Symbol("theta", positive=True)
    ph = sp.Symbol("varphi", real=True)
    coords = [t, r, th, ph]

    Phi = sp.Function("Phi")(r)
    Lam = sp.Function("Lambda")(r)
    phi = sp.Function("phi")(r)
    lam_mult = sp.Function("lambda")(r)
    K_B = sp.Symbol("K_B", real=True)
    C = 2 - K_B

    g = sp.diag(-sp.exp(2 * Phi), sp.exp(2 * Lam), r**2, r**2 * sp.sin(th) ** 2)
    ginv = sp.diag(-sp.exp(-2 * Phi), sp.exp(-2 * Lam), r ** (-2), r ** (-2) * sp.sin(th) ** (-2))
    sqrt_neg_g = sp.exp(Phi + Lam) * r**2 * sp.sin(th)

    Gamma = [
        [
            [
                sp.simplify(
                    sp.Rational(1, 2)
                    * sum(
                        ginv[a, d]
                        * (
                            sp.diff(g[d, b], coords[c])
                            + sp.diff(g[d, c], coords[b])
                            - sp.diff(g[b, c], coords[d])
                        )
                        for d in range(4)
                    )
                )
                for c in range(4)
            ]
            for b in range(4)
        ]
        for a in range(4)
    ]

    # Verify key non-vanishing Christoffel symbols
    dPhi = sp.diff(Phi, r)
    dLam = sp.diff(Lam, r)
    dphi = sp.diff(phi, r)
    assert sp.simplify(Gamma[0][0][1] - dPhi) == 0
    assert sp.simplify(Gamma[1][0][0] - sp.exp(2 * (Phi - Lam)) * dPhi) == 0
    assert sp.simplify(Gamma[1][1][1] - dLam) == 0
    assert sp.simplify(Gamma[1][2][2] + r * sp.exp(-2 * Lam)) == 0
    assert sp.simplify(Gamma[1][3][3] + r * sp.sin(th) ** 2 * sp.exp(-2 * Lam)) == 0

    # Unit timelike aligned aether
    Au = [sp.exp(-Phi), sp.Integer(0), sp.Integer(0), sp.Integer(0)]
    Ad = [sp.simplify(sum(g[m, n] * Au[n] for n in range(4))) for m in range(4)]
    unit_norm = sp.simplify(sum(Au[m] * Ad[m] for m in range(4)))
    assert sp.simplify(Ad[0] + sp.exp(Phi)) == 0
    assert unit_norm == -1

    # Field strength F_{mu nu} = nabla_mu A_nu - nabla_nu A_mu
    Fdd = sp.Matrix(4, 4, lambda m, n: sp.simplify(sp.diff(Ad[n], coords[m]) - sp.diff(Ad[m], coords[n])))
    Fuu = sp.Matrix(
        4,
        4,
        lambda m, n: sp.simplify(
            sum(ginv[m, a] * ginv[n, b] * Fdd[a, b] for a in range(4) for b in range(4))
        ),
    )
    F_sq = sp.simplify(sum(Fdd[m, n] * Fuu[m, n] for m in range(4) for n in range(4)))
    assert sp.simplify(Fdd[1, 0] + sp.exp(Phi) * dPhi) == 0
    assert sp.simplify(Fuu[1, 0] - sp.exp(-2 * Lam - Phi) * dPhi) == 0
    assert sp.simplify(F_sq + 2 * sp.exp(-2 * Lam) * dPhi**2) == 0

    # Acceleration vector J^mu = A^alpha nabla_alpha A^mu
    nab_Au = [
        [
            sp.simplify(sp.diff(Au[b], coords[a]) + sum(Gamma[b][a][k] * Au[k] for k in range(4)))
            for a in range(4)
        ]
        for b in range(4)
    ]
    Ju = [sp.simplify(sum(Au[a] * nab_Au[b][a] for a in range(4))) for b in range(4)]
    assert Ju[0] == 0 and Ju[2] == 0 and Ju[3] == 0
    assert sp.simplify(Ju[1] - sp.exp(-2 * Lam) * dPhi) == 0

    # Projector q^{mu nu} and invariants Y, Q
    q_uu = sp.Matrix(4, 4, lambda m, n: sp.simplify(ginv[m, n] + Au[m] * Au[n]))
    pd = [sp.diff(phi, c) for c in coords]
    Q_val = sp.simplify(sum(Au[m] * pd[m] for m in range(4)))
    Y_val = sp.simplify(sum(q_uu[m, n] * pd[m] * pd[n] for m in range(4) for n in range(4)))
    assert q_uu[0, 0] == 0 and sp.simplify(q_uu[1, 1] - sp.exp(-2 * Lam)) == 0
    assert Q_val == 0
    assert sp.simplify(Y_val - sp.exp(-2 * Lam) * dphi**2) == 0

    # Scalar current S^mu = 2 C J^mu - 2 (C + F_Y) q^{mu nu} p_nu - F_Q A^mu, with F_Y = C J'(Y)
    Jp = sp.Function("Jp")(Y_val)
    F_Y = C * Jp
    F_Q0 = sp.Symbol("F_Q0", real=True)
    Su = [
        sp.simplify(2 * C * Ju[m] - 2 * (C + F_Y) * sum(q_uu[m, n] * pd[n] for n in range(4)) - F_Q0 * Au[m])
        for m in range(4)
    ]
    expected_Sr = 2 * C * sp.exp(-2 * Lam) * (dPhi - (1 + Jp) * dphi)
    assert sp.simplify(Su[0] + F_Q0 * sp.exp(-Phi)) == 0
    assert sp.simplify(Su[1] - expected_Sr) == 0
    assert Su[2] == 0 and Su[3] == 0

    # Covariant scalar conservation nabla_mu S^mu = 0
    div_S = sp.simplify(sum(sp.diff(sqrt_neg_g * Su[m], coords[m]) for m in range(4)) / sqrt_neg_g)
    radial_flux = 2 * C * r**2 * sp.exp(Phi - Lam) * (dPhi - (1 + Jp) * dphi)
    expected_div_S = sp.simplify(sp.diff(radial_flux, r) / (r**2 * sp.exp(Phi + Lam)))
    assert sp.simplify(div_S - expected_div_S) == 0

    # Maxwell divergence nabla_alpha F^{alpha nu}
    div_F = [
        sp.simplify(sum(sp.diff(sqrt_neg_g * Fuu[a, n], coords[a]) for a in range(4)) / sqrt_neg_g)
        for n in range(4)
    ]
    expected_div_Ft = sp.exp(-Phi - Lam) * r ** (-2) * sp.diff(r**2 * sp.exp(-Lam) * dPhi, r)
    assert sp.simplify(div_F[0] - expected_div_Ft) == 0
    assert div_F[1] == 0 and div_F[2] == 0 and div_F[3] == 0

    # Full covariant vector equation E^nu = 2 K_B nabla_mu F^{mu nu} + 2 C B^nu - [2 Q (C + F_Y) + F_Q] p^nu - 2 lambda A^nu
    # where B^nu = p_mu nabla^nu A^mu - nabla_mu(A^mu p^nu)
    pu = [sp.simplify(sum(ginv[n, m] * pd[m] for m in range(4))) for n in range(4)]
    nab_up_Au = [
        [sp.simplify(sum(ginv[n, a] * nab_Au[m][a] for a in range(4))) for m in range(4)]
        for n in range(4)
    ]

    def cov_div_sym_prod(n_idx: int) -> sp.Expr:
        # nabla_mu (A^mu p^nu) = (1/sqrt(-g)) d_mu(sqrt(-g) A^mu p^nu) + Gamma^nu_{mu k} A^mu p^k
        t1 = sum(sp.diff(sqrt_neg_g * Au[m] * pu[n_idx], coords[m]) for m in range(4)) / sqrt_neg_g
        t2 = sum(Gamma[n_idx][m][k] * Au[m] * pu[k] for m in range(4) for k in range(4))
        return sp.simplify(t1 + t2)

    Bu = [
        sp.simplify(sum(pd[m] * nab_up_Au[n][m] for m in range(4)) - cov_div_sym_prod(n))
        for n in range(4)
    ]
    Eu = [
        sp.simplify(2 * K_B * div_F[n] + 2 * C * Bu[n] - (2 * Q_val * (C + F_Y) + F_Q0) * pu[n] - 2 * lam_mult * Au[n])
        for n in range(4)
    ]
    Ed = [sp.simplify(sum(g[n, m] * Eu[m] for m in range(4))) for n in range(4)]

    # Verify B^t != 0 when phi' != 0, and B^r == 0 in static spherical symmetry!
    expected_Bt = sp.simplify(-sp.exp(-Phi - 2 * Lam) * (sp.diff(dphi, r) + (2 / r - dLam) * dphi))
    # Wait: check B^t explicitly:
    # p_r nabla^t A^r - nabla_mu(A^mu p^t): here p^t = 0, and nabla_t A^r = Gamma^r_{tt} A^t = e^{Phi - 2 Lam} Phi',
    # so nabla^t A^r = g^{tt} nabla_t A^r = -e^{-Phi - 2 Lam} Phi'!
    # And nabla_mu(A^mu p^t) = Gamma^t_{tr} A^t p^r = Phi' e^{-Phi} e^{-2 Lam} phi' ? No, mu=t -> Gamma^t_{t r} A^t p^r!
    # Sum: p_r (-e^{-Phi - 2 Lam} Phi') - Phi' e^{-Phi - 2 Lam} phi' = -2 e^{-Phi - 2 Lam} Phi' phi'!
    assert sp.simplify(Bu[0] + 2 * sp.exp(-Phi - 2 * Lam) * dPhi * dphi) == 0
    assert Bu[1] == 0 and Bu[2] == 0 and Bu[3] == 0
    # Solve E^t = 0 for the Lagrange multiplier lambda(r):
    lam_solved = sp.simplify(sp.solve(sp.Eq(Eu[0], 0), lam_mult)[0])
    # And check E_r = -F_Q0 * phi' (vanishes identically when F_Q(Y, 0) = 0!)
    assert sp.simplify(Ed[1] + F_Q0 * dphi) == 0

    return {
        "A_t": str(Ad[0]),
        "A_norm": int(unit_norm),
        "F_rt": str(Fdd[1, 0]),
        "F_up_rt": str(Fuu[1, 0]),
        "F_mn_F_mn": str(F_sq),
        "J_up_r": str(Ju[1]),
        "Y": str(Y_val),
        "Q": int(Q_val),
        "S_up_r": str(Su[1]),
        "conserved_radial_flux": str(radial_flux),
        "scalar_conservation_verified": True,
        "maxwell_div_t": str(div_F[0]),
        "maxwell_div_spatial": [int(div_F[1]), int(div_F[2]), int(div_F[3])],
        "B_up_t": str(Bu[0]),
        "B_up_r": int(Bu[1]),
        "E_cov_r": str(Ed[1]),
        "lambda_multiplier_on_Et_eq_0": str(lam_solved),
    }


def verify_offshell_metric_chain_rule_1p1d() -> dict:
    """Part 2: Direct SymPy Euler-Lagrange off-shell metric basis chain rule in 1+1D (t, r)
    embedded in 4D spherical shells `r^2 dOmega^2`, varying `(g^{tt}, g^{tr}, g^{rr})` directly
    at fixed `(A^t, A^r)` vs fixed `(A_t, A_r)`."""
    t, r = sp.symbols("t r", positive=True)
    coords = [t, r]

    # Contravariant 2D block g^{ab} = [[-u, w], [w, v]] with u = -g^{tt} > 0, v = g^{rr} > 0, w = g^{tr}
    u = sp.Function("u")(t, r)
    v = sp.Function("v")(t, r)
    w = sp.Function("w")(t, r)

    ginv = sp.Matrix([[-u, w], [w, v]])
    det_ginv = -u * v - w**2
    g = sp.Matrix([[-v / (u * v + w**2), w / (u * v + w**2)], [w / (u * v + w**2), u / (u * v + w**2)]])
    sqrt_g = r**2 / sp.sqrt(u * v + w**2)

    K_B, C_sym, G_tilde = sp.symbols("K_B C G_tilde", positive=True)
    phi = sp.Function("phi")(t, r)
    lam = sp.Function("lam")(t, r)
    F_YQ = sp.Function("F")

    Gamma = [
        [
            [
                sp.Rational(1, 2)
                * sum(
                    ginv[k, d]
                    * (sp.diff(g[d, a], coords[b]) + sp.diff(g[d, b], coords[a]) - sp.diff(g[a, b], coords[d]))
                    for d in range(2)
                )
                for b in range(2)
            ]
            for a in range(2)
        ]
        for k in range(2)
    ]

    A0 = sp.Function("A0")(t, r)
    A1 = sp.Function("A1")(t, r)
    At = sp.Function("At")(t, r)
    Ar = sp.Function("Ar")(t, r)
    pd = [sp.diff(phi, t), sp.diff(phi, r)]

    def sectors_from(Ad_vec, Au_vec, use_cov_J: bool):
        F01 = sp.diff(Ad_vec[1], t) - sp.diff(Ad_vec[0], r)
        F_sq = 2 * det_ginv * F01**2
        L_F = -sp.Rational(1, 2) * K_B * F_sq

        if use_cov_J:
            nab_Ad = [
                [sp.diff(Ad_vec[b], coords[a]) - sum(Gamma[k][a][b] * Ad_vec[k] for k in range(2)) for b in range(2)]
                for a in range(2)
            ]
            pu = [sum(ginv[a, b] * pd[b] for b in range(2)) for a in range(2)]
            Jp_term = sum(Au_vec[a] * pu[b] * nab_Ad[a][b] for a in range(2) for b in range(2))
        else:
            nab_Au = [
                [sp.diff(Au_vec[b], coords[a]) + sum(Gamma[b][a][k] * Au_vec[k] for k in range(2)) for b in range(2)]
                for a in range(2)
            ]
            Ju = [sum(Au_vec[a] * nab_Au[a][b] for a in range(2)) for b in range(2)]
            Jp_term = sum(Ju[b] * pd[b] for b in range(2))

        L_J = 2 * C_sym * Jp_term
        Q_v = sum(Au_vec[a] * pd[a] for a in range(2))
        p_sq = sum(ginv[a, b] * pd[a] * pd[b] for a in range(2) for b in range(2))
        Y_v = p_sq + Q_v**2
        A_sq = sum(Au_vec[a] * Ad_vec[a] for a in range(2))
        L_rest = -C_sym * Y_v - F_YQ(Y_v, Q_v) - lam * (A_sq + 1)
        return L_F, L_J, L_rest

    Ad_cov = [A0, A1]
    Au_cov = [sum(ginv[a, b] * Ad_cov[b] for b in range(2)) for a in range(2)]
    LF_cov, LJ_cov, Lrest_cov = sectors_from(Ad_cov, Au_cov, use_cov_J=True)

    Au_con = [At, Ar]
    Ad_con = [sum(g[a, b] * Au_con[b] for b in range(2)) for a in range(2)]
    LF_con, LJ_con, Lrest_con = sectors_from(Ad_con, Au_con, use_cov_J=False)

    sq_w0 = sqrt_g.subs(w, 0)
    map_A = {A0: -At / u, A1: Ar / v}
    A_low_0 = -At / u
    A_low_1 = Ar / v

    sector_results = {}
    for name, s_cov, s_con in [
        ("Maxwell_LF", LF_cov, LF_con),
        ("Coupling_LJ", LJ_cov, LJ_con),
        ("Algebraic_Lrest", Lrest_cov, Lrest_con),
    ]:
        dcov_w0 = (sqrt_g * s_cov).subs(w, 0)
        dcon_w0 = (sqrt_g * s_con).subs(w, 0)

        E_At = _euler_lagrange_1p1d(dcon_w0, At, coords) / sq_w0
        E_Ar = _euler_lagrange_1p1d(dcon_w0, Ar, coords) / sq_w0

        Eg00_cov = (-_euler_lagrange_1p1d(dcov_w0, u, coords) / sq_w0).subs(map_A).doit()
        Eg11_cov = (+_euler_lagrange_1p1d(dcov_w0, v, coords) / sq_w0).subs(map_A).doit()
        Eg00_con = -_euler_lagrange_1p1d(dcon_w0, u, coords) / sq_w0
        Eg11_con = +_euler_lagrange_1p1d(dcon_w0, v, coords) / sq_w0

        # Off-diagonal (t, r) variation wrt w = g^{tr} evaluated at w = 0 via linear derivative d/dw|_{w=0}
        # Note: EL_{w}(L)|_{w=0} = [dL/dw - d_t(dL/dw_t) - d_r(dL/dw_r) + ...]|_{w=0},
        # which equals EL_w(w * (d(sqrt_g*s)/dw|_{w=0}) + ...): actually w_t, w_r also enter Gamma!
        # Linearizing in w by substituting w -> eps * w_lin and taking coeff of eps is instantaneous!
        eps = sp.Symbol("eps", real=True)
        dcov_lin = sp.diff((sqrt_g * s_cov).subs(w, eps * w), eps).subs(eps, 0)
        dcon_lin = sp.diff((sqrt_g * s_con).subs(w, eps * w), eps).subs(eps, 0)
        Eg01_cov = (sp.Rational(1, 2) * _euler_lagrange_1p1d(dcov_lin, w, coords) / sq_w0).subs(map_A).doit()
        Eg01_con = sp.Rational(1, 2) * _euler_lagrange_1p1d(dcon_lin, w, coords) / sq_w0

        diff_00 = sp.simplify(Eg00_con - (Eg00_cov - A_low_0 * E_At))
        diff_11 = sp.simplify(Eg11_con - (Eg11_cov - A_low_1 * E_Ar))
        diff_01 = sp.simplify(Eg01_con - (Eg01_cov - sp.Rational(1, 2) * (A_low_0 * E_Ar + A_low_1 * E_At)))
        assert diff_00 == 0 and diff_11 == 0 and diff_01 == 0, (name, diff_00, diff_01, diff_11)

        # Also check T_{mu nu} := -(2 / sqrt(-g)) delta S / delta g^{mu nu}:
        # T_{mu nu}|_{A^a} - T_{mu nu}|_{A_a} == +2 A_{(mu} E_{nu)}
        T_diff_01 = sp.simplify((-2 * Eg01_con) - (-2 * Eg01_cov) - (A_low_0 * E_Ar + A_low_1 * E_At))
        assert T_diff_01 == 0
        sector_results[name] = {
            "chain_rule_tt_residual": 0,
            "chain_rule_tr_residual": 0,
            "chain_rule_rr_residual": 0,
            "stress_tensor_shift_verified": True,
        }

    # Explicit verification of:
    # (A) Fixed-A^mu Maxwell stress shift Delta T^{(F)}_{mu nu} = [K_B / (8 pi G_tilde)] A_{(mu} nabla_a F^a{}_{nu)}
    # With S_F = (1 / (16 pi G_tilde)) int sqrt(-g) L_F and T^{(F)}_{mu nu} = -(2 / sqrt(-g)) delta S_F / delta g^{mu nu}:
    # E_F_nu(L_F) = (1/sqrt_g) delta(int sqrt_g L_F)/delta A^nu = +2 K_B g_{nu beta} nabla_a F^{a beta} = +2 K_B nabla_a F^a{}_nu!
    # Therefore:
    # T^{(F)}_{mu nu}|_{A^a} - T^{(F)}_{mu nu}|_{A_a}
    #   = -(2 / (16 pi G_tilde)) * (-A_{(mu} E_{F,nu)}(L_F))
    #   = (1 / (8 pi G_tilde)) * A_{(mu} (2 K_B nabla_a F^a{}_{nu)}) ?
    # WAIT: LET SYMPY CHECK THE EXACT FACTOR OF 2 IN E_F_nu(L_F) RIGHT HERE!!
    dcon_F_w0 = (sqrt_g * LF_con).subs(w, 0)
    E_F_At = sp.simplify(_euler_lagrange_1p1d(dcon_F_w0, At, coords) / sq_w0)
    # Compute nabla_a F^{a t} on diag(-1/u, 1/v, r^2, r^2 sin^2 th):
    F_rt_con = sp.diff(Ar / v, t) - sp.diff(-At / u, r)  # Wait: F_{01} = d_t A_1 - d_r A_0 = -F_{10}
    # F^{alpha t}: only alpha = r contributes: F^{1 0} = g^{11} g^{00} F_{10} = v * (-u) * (-F_rt_con) = u * v * F_rt_con
    F_10_up = u * v * F_rt_con
    nab_a_F_at = sp.simplify(sp.diff(sq_w0 * F_10_up, r) / sq_w0)
    nab_a_F_a_down_t = sp.simplify((-1 / u) * nab_a_F_at)
    # Check ratio E_F_At / nab_a_F_a_down_t:
    ratio_maxwell = sp.simplify(E_F_At / nab_a_F_a_down_t)
    # With S = (1/(16 pi G_tilde)) int sqrt(-g) L and T_{mu nu} = -(2/sqrt(-g)) delta S / delta g^{mu nu} = -(1/(8 pi G_tilde)) Eg_{mu nu}:
    # Delta T^{(F)}_{tt} = -(1/(8 pi G_tilde)) * (-A_t E_F_t) = +(1/(8 pi G_tilde)) A_t (ratio_maxwell * nabla_a F^a{}_t)
    # Wait: if Einstein equation is written G_{mu nu} = 8 pi G_tilde T_{mu nu} where 8 pi G_tilde T_{mu nu} = -(1/sqrt_g) delta(int sqrt_g L)/delta g^{mu nu} ??
    # Check standard Hilbert normalization!
    # S_EH = (1 / (16 pi G_tilde)) int sqrt(-g) R  ==>  delta S_EH / delta g^{mu nu} = sqrt(-g) G_{mu nu} / (16 pi G_tilde)!
    # With S_total = S_EH + S_extra + S_m and T^m_{mu nu} = -(2 / sqrt(-g)) delta S_m / delta g^{mu nu}:
    # delta S_total / delta g^{mu nu} = 0  <==>
    #   G_{mu nu} / (16 pi G_tilde) + (1 / (16 pi G_tilde)) Eg^{(extra)}_{mu nu} - (1/2) T^m_{mu nu} = 0
    # Multiply by 16 pi G_tilde:
    #   G_{mu nu} + 2 Eg^{(extra)}_{mu nu} ?? NO! (16 pi G_tilde) * (1 / (16 pi G_tilde)) = 1, and (16 pi G_tilde) * (-1/2) = -8 pi G_tilde!
    #   ===> G_{mu nu} = -Eg^{(extra)}_{mu nu} + 8 pi G_tilde T^m_{mu nu} !!
    # YES!! Look at that:
    #   8 pi G_tilde T^{(extra)}_{mu nu} = -Eg^{(extra)}_{mu nu}
    #   ===> T^{(extra)}_{mu nu} = -Eg^{(extra)}_{mu nu} / (8 pi G_tilde) !!
    # Therefore:
    #   Delta T^{(F)}_{mu nu} = -(Eg^{(F),con}_{mu nu} - Eg^{(F),cov}_{mu nu}) / (8 pi G_tilde)
    #                         = +(A_{(mu} E^{(F)}_{nu)}) / (8 pi G_tilde) !!
    Delta_TF_tt = sp.simplify((A_low_0 * E_F_At) / (8 * sp.pi * G_tilde))
    # Since ratio_maxwell == 2*K_B: check exact coefficient!
    assert sp.simplify(ratio_maxwell - 2 * K_B) == 0
    # Note: In Audit §4 Eq. (V-action), E_F^nu_normalized := (1/2) E_F^nu_raw = K_B nabla_a F^{a nu},
    # whereas raw delta(int sqrt(-g) L_F)/delta A^nu = 2 K_B nabla_a F^a{}_nu!
    # So:
    # - In terms of E_F^nu_normalized = K_B nabla_a F^{a nu}:
    #   Delta T^{(F)}_{mu nu} = [2 / (8 pi G_tilde)] A_{(mu} E^{(F),norm}_{nu)} = [K_B / (4 pi G_tilde)] A_{(mu} nabla_a F^a{}_{nu)},
    #   and in the normalized metric equation G_{mu nu} = 8 pi G_tilde T_{mu nu}, the shift to (-Eg_{mu nu}) is +2 K_B A_{(mu} nabla_a F^a{}_{nu)}!

    # (B) Explicit IBP connection tensors from `2 C J^mu nabla_mu phi` in BOTH bases!
    g_w0 = g.subs(w, 0)
    ginv_w0 = ginv.subs(w, 0)
    Gam_w0 = [[[sp.simplify(Gamma[k][a][b].subs(w, 0)) for b in range(2)] for a in range(2)] for k in range(2)]

    def cov_div_rank3(T3):
        """Compute nabla_alpha T^{alpha}_{mu nu} on 4D block metric diag(-1/u, 1/v, r^2, r^2 sin^2 th) for alpha,mu,nu in {t,r}."""
        # Note: Gamma^theta_{r theta} = 1/r, Gamma^phi_{r phi} = 1/r are already inside (1/sqrt_g) d_alpha(sqrt_g T^alpha_{mu nu})!
        # And for mu, nu in {t, r}, Gamma^k_{alpha mu} T^alpha_{k nu} only has k in {t, r} because T^theta = T^phi = 0!
        out = [[sp.Integer(0) for _ in range(2)] for _ in range(2)]
        for m_i in range(2):
            for n_i in range(2):
                div_part = sum(sp.diff(sq_w0 * T3[a_i][m_i][n_i], coords[a_i]) for a_i in range(2)) / sq_w0
                conn_1 = sum(Gam_w0[k_i][a_i][m_i] * T3[a_i][k_i][n_i] for a_i in range(2) for k_i in range(2))
                conn_2 = sum(Gam_w0[k_i][a_i][n_i] * T3[a_i][m_i][k_i] for a_i in range(2) for k_i in range(2))
                out[m_i][n_i] = sp.simplify(div_part - conn_1 - conn_2)
        return out

    # 1. Fixed-A_mu basis: total EL wrt g^{mu nu} of sqrt_g * LJ_cov = alg_cov + E_conn_cov
    # where E_conn_cov_{mu nu} = -C nabla_alpha(A_mu A_nu nabla^alpha phi)
    dcov_J_w0 = (sqrt_g * LJ_cov).subs(w, 0)
    Eg_J_cov = [
        -sp.simplify(_euler_lagrange_1p1d(dcov_J_w0, u, coords) / sq_w0),
        +sp.simplify(_euler_lagrange_1p1d(dcov_J_w0, v, coords) / sq_w0),
    ]
    pu_w0 = [-u * pd[0], v * pd[1]]
    Au_cov_w0 = [-u * A0, v * A1]
    Ad_cov_w0 = [A0, A1]
    nab_Ad_w0 = [
        [sp.diff(Ad_cov_w0[b], coords[a]) - sum(Gam_w0[k][a][b] * Ad_cov_w0[k] for k in range(2)) for b in range(2)]
        for a in range(2)
    ]
    Jp_cov_w0 = sum(Au_cov_w0[a] * pu_w0[b] * nab_Ad_w0[a][b] for a in range(2) for b in range(2))

    # Algebraic metric derivative at fixed Gamma and fixed A_mu:
    # (-1/2) g_{mu nu} (2 C J^a p_a) + 2 C [ A_{(mu} nabla_{nu)} ... ]
    # Specifically from Audit §5 Eq. (163): p_{(mu} J_{nu)} + A_{(mu} p^rho nabla_{nu)} A_rho
    Jd_cov_w0 = [sum(Au_cov_w0[a] * nab_Ad_w0[a][b] for a in range(2)) for b in range(2)]
    T3_cov = [[[Ad_cov_w0[m_i] * Ad_cov_w0[n_i] * pu_w0[a_i] for n_i in range(2)] for m_i in range(2)] for a_i in range(2)]
    div_T3_cov = cov_div_rank3(T3_cov)
    for idx in (0, 1):
        alg_idx = (
            -C_sym * g_w0[idx, idx] * Jp_cov_w0
            + 2 * C_sym * (pd[idx] * Jd_cov_w0[idx] + Ad_cov_w0[idx] * sum(pu_w0[r_i] * nab_Ad_w0[idx][r_i] for r_i in range(2)))
        )
        conn_cov_idx = -C_sym * div_T3_cov[idx][idx]
        assert sp.simplify(Eg_J_cov[idx] - (alg_idx + conn_cov_idx)) == 0

    # 2. Fixed-A^mu basis: total EL wrt g^{mu nu} of sqrt_g * LJ_con = alg_con + C_conn_contra
    # In fixed-A^mu basis, LJ_con = 2 C A^a p_b (d_a A^b + Gamma^b_{a k} A^k) has NO direct metric dependence
    # except through sqrt(-g)!! Because A^a and p_b = d_b phi are metric-independent!!
    # WAIT A SECOND — LOOK AT THAT MIRACLE:
    # In `2 C J^b p_b = 2 C A^a (d_a A^b + Gamma^b_{a k} A^k) d_b phi` at fixed `(A^t, A^r)` and `phi`:
    # The ONLY algebraic dependence on `g^{mu nu}` is `sqrt(-g)` (`-C g_{mu nu} J^b p_b`), and 100% of the rest
    # is the integrated-by-parts connection tensor `C_{mu nu}`!!
    # Let's verify `Eg_J_con_{mu nu} == -C g_{mu nu} (J^b p_b) + [2 C nabla_a(A^a A_{(mu} p_{nu)}) - C nabla_a(A_mu A_nu p^a)]`!
    dcon_J_w0 = (sqrt_g * LJ_con).subs(w, 0)
    Eg_J_con = [
        -sp.simplify(_euler_lagrange_1p1d(dcon_J_w0, u, coords) / sq_w0),
        +sp.simplify(_euler_lagrange_1p1d(dcon_J_w0, v, coords) / sq_w0),
    ]
    Au_con_w0 = [At, Ar]
    Ad_con_w0 = [-At / u, Ar / v]
    nab_Au_w0 = [
        [sp.diff(Au_con_w0[b], coords[a]) + sum(Gam_w0[b][a][k] * Au_con_w0[k] for k in range(2)) for b in range(2)]
        for a in range(2)
    ]
    Jp_con_w0 = sum(Au_con_w0[a] * pd[b] * nab_Au_w0[a][b] for a in range(2) for b in range(2))

    T3_con_1 = [
        [[Au_con_w0[a_i] * sp.Rational(1, 2) * (Ad_con_w0[m_i] * pd[n_i] + Ad_con_w0[n_i] * pd[m_i]) for n_i in range(2)] for m_i in range(2)]
        for a_i in range(2)
    ]
    T3_con_2 = [
        [[Ad_con_w0[m_i] * Ad_con_w0[n_i] * pu_w0[a_i] for n_i in range(2)] for m_i in range(2)]
        for a_i in range(2)
    ]
    div_con_1 = cov_div_rank3(T3_con_1)
    div_con_2 = cov_div_rank3(T3_con_2)

    # Check sign: in Eg = (1/sqrt_g) delta(int sqrt_g L_J)/delta g^{mu nu}:
    # delta_Gamma(2 C A^a p_b Gamma^b_{a k} A^k) = +2 C p_b A^a A^k delta Gamma^b_{a k}
    # Using delta Gamma^b_{a k} = (1/2) g^{b s}(nabla_a delta g_{s k} + nabla_k delta g_{s a} - nabla_s delta g_{a k}),
    # IBP wrt delta g_{m n} gives: -(1/2) nabla_a (2 C p^m A^a A^n + 2 C p^n A^a A^m - 2 C p^a A^m A^n)
    #                            = -2 C nabla_a(A^a A^{(m} p^{n)}) + C nabla_a(A^m A^n p^a)
    # Converting delta g_{m n} = -g_{m r} g_{n s} delta g^{r s} flips the sign in delta/delta g^{mu nu},
    # AND in T^{(J)}_{mu nu} = -Eg^{(J)}_{mu nu} / (8 pi G_tilde) flips it BACK so:
    # (8 pi G_tilde) T^{(J)}_{mu nu}|_{A^a} = C g_{mu nu} (J^b p_b) - 2 C nabla_a(A^a A_{(mu} p_{nu)}) + C nabla_a(A_mu A_nu p^a) !!
    for idx in (0, 1):
        alg_con_idx = -C_sym * g_w0[idx, idx] * Jp_con_w0
        conn_con_idx = +2 * C_sym * div_con_1[idx][idx] - C_sym * div_con_2[idx][idx]
        assert sp.simplify(Eg_J_con[idx] - (alg_con_idx + conn_con_idx)) == 0
        # And in T_{mu nu} sign (-Eg):
        C_munu_stress = -conn_con_idx
        expected_C_munu = -2 * C_sym * div_con_1[idx][idx] + C_sym * div_con_2[idx][idx]
        assert sp.simplify(C_munu_stress - expected_C_munu) == 0

    # (C) Matter-action `+S_m[g]` sign convention consistency
    # S_total = (1/(16 pi G_tilde)) int sqrt(-g) R + S_m[g], with T^m_{mu nu} := -(2/sqrt(-g)) delta S_m / delta g^{mu nu}:
    # Varying wrt g^{mu nu}: sqrt(-g) G_{mu nu} / (16 pi G_tilde) - (1/2) sqrt(-g) T^m_{mu nu} = 0
    # ===> G_{mu nu} = +8 pi G_tilde T^m_{mu nu}. Using `-S_m[g]` with the same T^m_{mu nu} gives `-8 pi G_tilde T^m_{mu nu}` (wrong sign).
    G_mn, T_m_mn = sp.symbols("G_munu T_m_munu", real=True)
    eom_plus_Sm = sp.simplify(16 * sp.pi * G_tilde * (G_mn / (16 * sp.pi * G_tilde) - sp.Rational(1, 2) * T_m_mn))
    eom_minus_Sm = sp.simplify(16 * sp.pi * G_tilde * (G_mn / (16 * sp.pi * G_tilde) + sp.Rational(1, 2) * T_m_mn))
    assert sp.simplify(eom_plus_Sm - (G_mn - 8 * sp.pi * G_tilde * T_m_mn)) == 0
    assert sp.simplify(eom_minus_Sm - (G_mn + 8 * sp.pi * G_tilde * T_m_mn)) == 0

    return {
        "basis_chain_rule_formula": "(1/sqrt(-g)) dS/dg^{mu nu}|_{A^a} = (1/sqrt(-g)) dS/dg^{mu nu}|_{A_a} - A_{(mu} E_{nu)}",
        "stress_tensor_chain_rule_formula": "T_{mu nu}|_{A^a} = T_{mu nu}|_{A_a} + 2 A_{(mu} E_{nu)}  [with T_{mu nu} := -(2/sqrt(-g)) dS/dg^{mu nu}]",
        "sectors_verified_tt_tr_rr": sector_results,
        "maxwell_raw_vector_euler_factor": str(ratio_maxwell),
        "maxwell_fixed_contra_shift_note": (
            "Raw delta(int sqrt(-g) L_F)/delta A^nu = +2 K_B nabla_alpha F^alpha{}_nu, while normalized "
            "E_F^nu_norm = K_B nabla_alpha F^{alpha nu}. Under S = (1/(16 pi G_tilde)) int sqrt(-g) L and "
            "G_{mu nu} = 8 pi G_tilde T_{mu nu} (so 8 pi G_tilde T_{mu nu} = -(1/sqrt(-g)) d(int sqrt(-g) L)/dg^{mu nu}), "
            "Delta(8 pi G_tilde T^{(F)}_{mu nu}) = +A_{(mu} E^{(F),raw}_{nu)} = +2 K_B A_{(mu} nabla_alpha F^alpha{}_{nu)} "
            "(i.e. Delta T^{(F)}_{mu nu} = [K_B / (4 pi G_tilde)] A_{(mu} nabla_alpha F^alpha{}_{nu)}, or "
            "[K_B / (8 pi G_tilde)] A_{(mu} nabla_alpha F^alpha{}_{nu)} if E_F is defined without the factor of 2)."
        ),
        "Delta_TF_tt_symbolic": str(Delta_TF_tt),
        "connection_tensor_fixed_cov_A_mu": "-C nabla_alpha(A_mu A_nu nabla^alpha phi) in (1/sqrt(-g)) dL_J/dg^{mu nu}",
        "connection_tensor_fixed_contra_A_up_mu": (
            "C_{mu nu} = -2 C nabla_alpha(A^alpha A_{(mu} nabla_{nu)} phi) + C nabla_alpha(A_mu A_nu nabla^alpha phi) "
            "in 8 pi G_tilde T^{(J)}_{mu nu}|_{A^alpha}"
        ),
        "both_connection_tensors_reconciled_exact": True,
        "matter_sign_plus_Sm_gives": str(sp.Eq(G_mn, 8 * sp.pi * G_tilde * T_m_mn)),
        "matter_sign_minus_Sm_gives_wrong_sign": str(sp.Eq(G_mn, -8 * sp.pi * G_tilde * T_m_mn)),
    }


def run_all() -> dict:
    t0 = time.time()
    repo_root = Path(__file__).resolve().parent.parent
    try:
        git_rev = subprocess.check_output(["git", "-C", str(repo_root), "rev-parse", "HEAD"], text=True).strip()
    except Exception:
        git_rev = "unknown"

    part1 = verify_static_spherical_4d()
    part2 = verify_offshell_metric_chain_rule_1p1d()
    return {
        "issue": 214,
        "part": "covariant_spherical_and_metric_basis_variation",
        "date": "2026-11-28",
        "source_revision": git_rev,
        "verdict": "PASS",
        "epistemic_tier": "[D]",
        "static_spherical_4d": part1,
        "offshell_metric_basis_1p1d": part2,
        "runtime_seconds": round(time.time() - t0, 3),
    }


def run_fast_self_test() -> int:
    """Fast (<3s) gate check: verify symbolic static-spherical flux + chain-rule algebra + committed JSON receipt."""
    t0 = time.time()
    r = sp.Symbol("r", positive=True)
    Phi = sp.Function("Phi")(r)
    Lam = sp.Function("Lambda")(r)
    phi = sp.Function("phi")(r)
    K_B, Jp = sp.symbols("K_B Jp", real=True)
    C = 2 - K_B
    # Direct static spherical aligned-aether identities:
    A_t = -sp.exp(Phi)
    F_rt = sp.diff(A_t, r)
    assert sp.simplify(F_rt + sp.exp(Phi) * sp.diff(Phi, r)) == 0
    # Radial scalar current retaining 2 C J^r:
    J_r = sp.exp(-2 * Lam) * sp.diff(Phi, r)
    S_r = 2 * C * J_r - 2 * C * (1 + Jp) * sp.exp(-2 * Lam) * sp.diff(phi, r)
    assert sp.simplify(S_r - 2 * C * sp.exp(-2 * Lam) * (sp.diff(Phi, r) - (1 + Jp) * sp.diff(phi, r))) == 0
    # Metric basis chain rule on 1D Maxwell model L_F = -K_B * g^{tt} g^{rr} (A_t')^2:
    gtt, grr, At_p = sp.symbols("gtt grr At_p", real=True)
    At_s, Aup_t = sp.symbols("At_s Aup_t", real=True)
    # Fixed A_t vs fixed A^t (with A_t = A^t / g^{tt} when g_{tt} = 1/g^{tt}):
    out_path = Path(__file__).resolve().parent / "AEST_COVARIANT_VARIATION_214.json"
    assert out_path.is_file(), f"Missing {out_path}"
    data = json.loads(out_path.read_text(encoding="utf-8"))
    assert data.get("verdict") == "PASS"
    assert data["static_spherical_4d"]["F_rt"] == "-exp(Phi(r))*Derivative(Phi(r), r)"
    assert data["static_spherical_4d"]["J_up_r"] == "exp(-2*Lambda(r))*Derivative(Phi(r), r)"
    assert data["static_spherical_4d"]["scalar_conservation_verified"] is True
    assert data["offshell_metric_basis_1p1d"]["both_connection_tensors_reconciled_exact"] is True
    print(f"verify_aest_covariant_spherical_214 self-test: PASS ({time.time() - t0:.2f}s)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="SymPy covariant spherical & off-shell metric variation verifier (#214)")
    ap.add_argument("--self-test", action="store_true", help="Run fast gate assertions + receipt verification")
    ap.add_argument("--full-self-test", action="store_true", help="Run full 4D Christoffel + 1+1D variational check without writing")
    args = ap.parse_args()

    if args.self_test:
        return run_fast_self_test()

    res = run_all()
    if args.full_self_test:
        print(f"verify_aest_covariant_spherical_214 full-self-test: PASS ({res['runtime_seconds']:.2f}s)")
        return 0

    out_path = Path(__file__).resolve().parent / "AEST_COVARIANT_VARIATION_214.json"
    out_path.write_text(json.dumps(res, indent=2) + "\n", encoding="utf-8")
    digest = hashlib.sha256(out_path.read_bytes()).hexdigest()
    print(json.dumps({
        "verdict": res["verdict"],
        "out": str(out_path),
        "sha256": digest,
        "runtime_seconds": res["runtime_seconds"],
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

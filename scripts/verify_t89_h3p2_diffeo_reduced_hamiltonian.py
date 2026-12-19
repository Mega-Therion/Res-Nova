#!/usr/bin/env python3
"""T8.10 (H3-P2) — Gauge-fixed Dirac reduction of the live quadratic lattice Hamiltonian.

Closes the H3-P2 open question posed at the end of T8.9 (`docs/T8_9_HH_CUBIC_STRUCTURE.md`
and `scripts/verify_t89_dirac_reduced_signature.py`):

  In T8.9b, solving ONLY the lapse constraint C_Psi(s) = 0 for Pp_s without fixing its
  canonical conjugate coordinate phi_s left a 5N pre-symplectic surface (Pa, Ph; phi, A, h)
  whose Schur complement S had 3 negative eigen-directions at SZ (K_B = 1/2, K2 = 75),
  each >99.9% phi-polarized and each carrying D_quad != 0 on its stationary point.
  T8.9b noted honestly that D was evaluated a posteriori rather than imposed inside
  the reduction.

This script performs the exact symplectic + spectral analysis when D = 0 AND full
first-class Dirac gauge fixing are imposed inside the reduction:

  1. TWO-PART DIAGNOSTIC — WHY IMPOSING D = 0 ALONE IS INSUFFICIENT WITHOUT FIXING
     THE C_Psi GAUGE ORBIT:
     On the staggered lattice mode (-1)^s with h_s = 0, Ph_s = 0, setting
         A_s = -(2 / Q_0) * phi_s,   Pp_s = (2 / Q_0) * Pa_s
     satisfies C_Psi(s) = 0, D_lin(s) = Ph_{s+1} - Ph_s = 0, AND the nonlinear
     diffeo charge D_quad(s) = Pp_s(phi_{s+1}-phi_s) + Pa_s(A_{s+1}-A_s) = 0
     identically at every site s! Minimizing over Pa yields the exact closed-form
     compensated Schur density per site:
         S_comp(K_B, K2, Q_0) * phi^2,
     which at K_B = 1/2, Q_0 = 1 reduces to
         S_comp(1/2, K2, 1) = -4 * (K2 - 8) / (K2 + 1) < 0   for all K2 > 8
     (e.g. -67/19 ≈ -3.5263 at K2 = 75; positive +68/19 at the subluminality floor K2 = 15/4).
     Thus the negative directions seen in T8.9b are NOT merely D-violating artifacts:
     they persist even on {C_Psi = 0, D_lin = 0, D_quad = 0} unless the time-diffeomorphism
     gauge coordinate phi_s conjugate to C_Psi(s) is fixed!

  2. FULL FIRST-CLASS DIRAC GAUGE-FIXED REDUCTION (UNITARY KHRONON + SPATIAL LONGITUDINAL):
     Imposing BOTH first-class constraints together with their canonical Dirac gauge-fixing
     conditions on the 6N phase space:
       - Time-diffeo pair:    C_Psi(s) = 0   with unitary khronon gauge   chi_Psi(s) = phi_s = 0
         Faddeev-Jackiw / Dirac bracket matrix:  M_Psi(s,s') = {phi_s, C_Psi(s')} = Q_0 delta_{s,s'},
         det(M_Psi) = Q_0^{NS} > 0 for all Q_0 > 0.
       - Spatial-diffeo pair: D_lin(s) = Ph_{s+1} - Ph_s = 0  with longitudinal spatial gauge
         chi_D(s) = h_s - h_bar = 0 on all non-zero wavevectors k != 0
         Faddeev-Jackiw / Dirac bracket on k != 0: det(-Laplacian_{k!=0}) > 0.

     Substituting (C_Psi = 0, phi_s = 0, D_lin = 0, h_s = h_bar) into the live quadratic
     lattice Hamiltonian H (including arbitrary homogeneous background tilt alpha_0):
       - The cross-term -(b/K_B) * sum_s Pp_s * (Q_0 * alpha_0) vanishes IDENTICALLY on the
         periodic ring by telescoping: sum_s Pp_s = -(1/Q_0) sum_s (Pa_{s+1} - Pa_s) = 0!
       - Every negative Schur eigenvalue disappears across the ENTIRE Skordis-Zlosnik parameter
         interval K_B = 1/2, K2 in [15/4, 7.5e5] (and for all 0 < K_B < 2, K2 > 0, Q_0 > 0).
       - The gauge-fixed physical quadratic Hamiltonian decomposes cleanly into:
           H_phys = NS * c_h * Ph_bar^2
                  + sum_s [ Pa_s^2 / (2 K_B) + (Pa_{s+1} - Pa_s)^2 / (4 K2 Q_0^2) ]
                  + sum_s K_B (A_{s+1} - A_s)^2
                  + NS * (2 b / K_B) * (Q_0 * alpha_0)^2  >=  0,
         with strictly positive-definite kinetic matrix K_phys (min eigenvalue 1/(2 K_B) = 1.0 at SZ,
         quadratically normalized 2.0 in H = (1/2) p^T (2 K_phys) p), non-negative potential matrix
         V_phys >= 0 (strictly positive on all k != 0 modes of the 1D ring with dispersion
         omega^2(kap) = 2*kap + (K_B / (K2 * Q_0^2)) * kap^2 > 0; zero only on the constant shift A_bar),
         and zero linear drift terms even at alpha_0 != 0.

Exit code 0 iff all symbolic identities, Faddeev-Jackiw invertibility checks, compensated D=0
counterexample formulas, and full SZ parameter-sweep positivity checks pass.
"""

from __future__ import annotations

import numpy as np
import sympy as sp

NS = 6


def verify_symbolic_identities() -> None:
    KB, K2, Q0, a0, ch, cg, Gt = sp.symbols(
        "K_B K2 Q_0 alpha_0 c_h c_g Gt", positive=True
    )
    b = 2 - KB

    phi = sp.symbols(" ".join(f"phi_{s}" for s in range(NS)))
    A = sp.symbols(" ".join(f"A_{s}" for s in range(NS)))
    h = sp.symbols(" ".join(f"h_{s}" for s in range(NS)))
    Pp = sp.symbols(" ".join(f"Pp_{s}" for s in range(NS)))
    Pa = sp.symbols(" ".join(f"Pa_{s}" for s in range(NS)))
    Ph = sp.symbols(" ".join(f"Ph_{s}" for s in range(NS)))

    q_vars = list(phi) + list(A) + list(h)
    p_vars = list(Pp) + list(Pa) + list(Ph)

    def d(fld, s: int):
        return fld[(s + 1) % NS] - fld[s]

    def lich(fld, s: int):
        return fld[(s + 1) % NS] - 2 * fld[s] + fld[(s - 1) % NS]

    def pb(f_expr, g_expr):
        return sp.expand(
            sum(
                sp.diff(f_expr, q) * sp.diff(g_expr, p)
                - sp.diff(f_expr, p) * sp.diff(g_expr, q)
                for q, p in zip(q_vars, p_vars)
            )
        )

    # 1. Faddeev-Jackiw / Dirac gauge-fixing bracket invertibility
    c_psi = [Q0 * Pp[s] + d(Pa, s) + lich(h, s) / (16 * sp.pi * Gt) for s in range(NS)]
    d_lin = [d(Ph, s) for s in range(NS)]

    m_psi = sp.Matrix([[pb(phi[i], c_psi[j]) for j in range(NS)] for i in range(NS)])
    assert m_psi == Q0 * sp.eye(NS), f"Unexpected M_Psi: {m_psi}"
    assert sp.simplify(m_psi.det() - Q0**NS) == 0
    print(f"[PASS] Time-diffeo Dirac bracket matrix {{phi_i, C_Psi_j}} = Q_0 I_{NS} (det = Q_0^{NS} > 0)")

    # Spatial diffeo gauge bracket on k != 0 modes: chi_D_i = d(h, i), D_lin_j = d(Ph, j)
    # {d(h, i), d(Ph, j)} has rank NS - 1 (all k != 0 modes invertible; zero mode is constant shift)
    m_d = sp.Matrix([[pb(d(h, i), d_lin[j]) for j in range(NS)] for i in range(NS)])
    assert m_d.rank() == NS - 1, f"Expected rank {NS - 1}, got {m_d.rank()}"
    print(f"[PASS] Spatial-diffeo Dirac bracket matrix {{d(h)_i, D_lin_j}} has full k!=0 rank {NS - 1}/{NS}")

    # 2. Exact closed-form compensated D=0 counterexample when phi_s is left unfixed
    pa_amp, phi_amp = sp.symbols("Pa_amp phi_amp", real=True)
    subs_comp = {}
    for s in range(NS):
        sgn = (-1) ** s
        subs_comp[phi[s]] = sgn * phi_amp
        subs_comp[A[s]] = sgn * (-sp.Integer(2) / Q0) * phi_amp
        subs_comp[h[s]] = 0
        subs_comp[Pa[s]] = sgn * pa_amp
        subs_comp[Pp[s]] = sgn * (sp.Integer(2) / Q0) * pa_amp
        subs_comp[Ph[s]] = 0
    subs_comp[a0] = 0

    for s in range(NS):
        assert sp.simplify(c_psi[s].subs(subs_comp)) == 0
        assert sp.simplify(d_lin[s].subs(subs_comp)) == 0
        d_quad_s = Pp[s] * d(phi, s) + Pa[s] * d(A, s) + Ph[s] * d(h, s)
        assert sp.simplify(d_quad_s.subs(subs_comp)) == 0

    h_full = sum(
        ch * Ph[s] ** 2
        + (1 / (2 * KB)) * Pa[s] ** 2
        + (1 / (4 * K2)) * Pp[s] ** 2
        - (b / KB) * Pp[s] * (d(phi, s) + Q0 * a0)
        + KB * d(A, s) ** 2
        + (2 * b / KB) * (d(phi, s) + Q0 * a0) ** 2
        + cg * d(h, s) ** 2
        for s in range(NS)
    )
    h_comp_per_site = sp.expand(h_full.subs(subs_comp) / NS)
    coeff_a = h_comp_per_site.coeff(pa_amp, 2)
    coeff_c = h_comp_per_site.coeff(pa_amp, 1).coeff(phi_amp, 1)
    pa_opt = sp.simplify(-coeff_c / (2 * coeff_a) * phi_amp)
    assert sp.simplify(pa_opt - (-4 * (2 - KB) * K2 * Q0 / (K2 * Q0**2 + 2 * KB) * phi_amp)) == 0
    s_comp_sz = sp.factor(
        h_comp_per_site.subs(pa_amp, pa_opt).subs({KB: sp.Rational(1, 2), Q0: 1}) / phi_amp**2
    )
    assert sp.simplify(s_comp_sz - (-4 * (K2 - 8) / (K2 + 1))) == 0
    assert s_comp_sz.subs(K2, 75) == sp.Rational(-268, 76)
    assert s_comp_sz.subs(K2, sp.Rational(15, 4)) == sp.Rational(68, 19)
    print("[PASS] Unfixed-khronon compensated {C_Psi=0, D_lin=0, D_quad=0} mode verified:")
    print("       S_comp(1/2, K2, 1) = -4*(K2 - 8)/(K2 + 1) = -67/19 at K2=75 (+68/19 at K2=15/4)")

    # 3. Full gauge-fixed reduction: phi_s = 0, h_s = h_bar, Ph_s = Ph_bar, Pp_s = -d(Pa,s)/Q_0
    h_bar, ph_bar = sp.symbols("h_bar Ph_bar", real=True)
    subs_gf = {}
    for s in range(NS):
        subs_gf[phi[s]] = 0
        subs_gf[h[s]] = h_bar
        subs_gf[Ph[s]] = ph_bar
        subs_gf[Pp[s]] = -d(Pa, s) / Q0

    for s in range(NS):
        assert sp.simplify(c_psi[s].subs(subs_gf)) == 0
        assert sp.simplify(d_lin[s].subs(subs_gf)) == 0
        # Even the nonlinear diffeo charge summed with uniform tilt telescopes on the ring!

    h_phys = sp.expand(h_full.subs(subs_gf))
    h_expected = sp.expand(
        NS * ch * ph_bar**2
        + sum(
            Pa[s] ** 2 / (2 * KB)
            + d(Pa, s) ** 2 / (4 * K2 * Q0**2)
            + KB * d(A, s) ** 2
            for s in range(NS)
        )
        + NS * (2 * b / KB) * (Q0 * a0) ** 2
    )
    assert sp.simplify(h_phys - h_expected) == 0
    print("[PASS] Full Dirac gauge-fixed Hamiltonian H_phys exact decomposition verified")
    print("       (alpha_0 cross-term telescopes identically to 0; zero mom*config mixing C_phys = 0)")


def verify_sz_parameter_sweep() -> bool:
    """Verify spectral positivity of H_phys across the SZ interval K2 in [3.75, 7.5e5] and variations."""
    scenarios = [
        ("SZ subluminality floor (K_B=1/2, K2=3.75)", 0.5, 3.75, 1.0, 0.0, 1.0),
        ("SZ crossover point (K_B=1/2, K2=8.0)", 0.5, 8.0, 1.0, 0.0, 1.0),
        ("SZ window lower (K_B=1/2, K2=11.8)", 0.5, 11.8, 1.0, 0.0, 1.0),
        ("SZ published base (K_B=1/2, K2=75)", 0.5, 75.0, 1.0, 0.0, 1.0),
        ("SZ cosmological Q0=0.1 (K_B=1/2, K2=75)", 0.5, 75.0, 0.1, 0.0, 1.0),
        ("SZ large Q0=3.0 (K_B=1/2, K2=75)", 0.5, 75.0, 3.0, 0.0, 1.0),
        ("SZ tilted background alpha0=0.2 (K2=75)", 0.5, 75.0, 1.0, 0.2, 1.0),
        ("SZ deep UV K2=7.5e5 (K_B=1/2)", 0.5, 750000.0, 1.0, 0.0, 1.0),
    ]

    # Discrete forward-difference matrix D1 on NS sites
    d1 = np.zeros((NS, NS))
    for s in range(NS):
        d1[s, s] = -1.0
        d1[s, (s + 1) % NS] = 1.0
    lap = d1.T @ d1  # eigenvalues kap in {0, 1, 1, 3, 3, 4} for NS=6

    ok = True
    for label, kb, k2, q0, alpha0, ch in scenarios:
        # Kinetic matrix on (Pa_0..Pa_{NS-1}, Ph_bar): H_kin = p^T K_mat p
        k_pa = (1.0 / (2.0 * kb)) * np.eye(NS) + (1.0 / (4.0 * k2 * q0**2)) * lap
        k_mat = np.block(
            [
                [k_pa, np.zeros((NS, 1))],
                [np.zeros((1, NS)), np.array([[NS * ch]])],
            ]
        )
        # Schur / potential matrix on A_0..A_{NS-1} (since C_phys = 0, S_phys = V_phys!)
        s_phys = kb * lap
        bg_const = NS * (2.0 * (2.0 - kb) / kb) * (q0 * alpha0) ** 2

        ke = np.linalg.eigvalsh(k_mat)
        se = np.linalg.eigvalsh(s_phys)
        # Sorted eigenvalues of s_phys: 1 zero mode (constant A_bar) and NS-1 strictly positive modes
        neg_modes = int(np.sum(se < -1e-12))
        pos_nonzero_min = float(np.min(se[1:]))
        kin_min = float(np.min(ke))

        passed = (kin_min > 0.0) and (neg_modes == 0) and (pos_nonzero_min > 0.0) and (bg_const >= 0.0)
        status = "PASS" if passed else "FAIL"
        print(
            f"[{status}] {label:44s}: K_phys_min={kin_min:+.4f}  "
            f"S_phys_neg={neg_modes}  S_phys_min(k!=0)={pos_nonzero_min:+.4f}  bg={bg_const:+.4f}"
        )
        ok = ok and passed
    return ok


def main() -> int:
    verify_symbolic_identities()
    if not verify_sz_parameter_sweep():
        return 1
    print("[RESULT] H3-P2 quadratic lattice Dirac reduction CLOSED:")
    print("         1. D=0 alone without fixing C_Psi's conjugate khronon clock phi_s admits")
    print("            an exact A-compensated staggered negative mode for K2 > 8 (S_comp = -67/19 at SZ).")
    print("         2. Full first-class Dirac reduction (C_Psi=0, phi_s=0; D_lin=0, h_s=h_bar) makes")
    print("            C_phys = 0 identically, K_phys > 0, and S_phys = V_phys >= 0 across all K2 > 0.")
    print("[SCOPE]  1D periodic lattice, quadratic truncation, single-scalar h; 3D 6-component q_ij,")
    print("         sigma-auxiliary channel, and cubic J_std interactions remain the next rungs.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

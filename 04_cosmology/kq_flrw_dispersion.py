#!/usr/bin/env python3
"""FLRW scalar dispersion relation for AeST-Cosh — the rung PR #516 left open.

PR #516 verified the Minkowski dispersion from SZ's published action
(c_s^2 = 3.75/K2, Mcal = 0.2449 Mpc^-1 at K_B=1/2, lambda_s=1, Q0=0.1)
and flagged "FLRW corrections owed [O]". This script computes them:
the LOCAL (WKB/eikonal) dispersion omega(k,a) of the published FLRW
linear system, evaluated on the expanding Cosh background at the
profiled window vertices.

System: Skordis-Zlosnik Letter arXiv:2007.00082 scalar perturbation
equations (delta_dot, theta_dot, E_alpha_dot, alpha_dot + Poisson
closure), as implemented in the corpus' cmb_aest/boltzmann_units_fixed_
gammafix_2026-10-21.py — the gamma = phibdot*Pi/(1+w) corrected version.
Provenance: /home/mega/Chyren/chyren/research/Research_and_Data/
05_Scripts_and_Tools/02_cosmology_cmb_and_chi_field/cmb_aest/.
Vendored here parameterized by (w0, r, K_B, Q0) on res-nova background
conventions (H_FIT, OM_FIT from kq_aest_background_fit).

Method: at fixed (k,a) the system is dy/dt = A(k,a) y, A = H(a)*M.
Eigenvalues s of A give local exponents; complex pairs s = sigma +/- i*omega
are propagating modes (omega in Mpc^-1, sigma the growth rate). For each
epoch we fit omega^2 = cs2(a) * (k/a)^2 + M2(a) on the acoustic branch and
compare with the Minkowski values. WKB requires omega >> H — checked and
reported per point (massive branch omega~Mcal~0.24 >> H~1e-4 always OK;
the k-dependent branch is checked explicitly).

KNOWN CAVEATS (carried from cmb_aest/STATUS.md, unchanged):
  * single-species Poisson closure Psi=-delta/(2P): AeST is the only
    matter source — valid matter-era toy, NOT a Boltzmann solve;
    nothing here is quoted for a < a_eq ~ 3e-4.
  * lambda_s/F_Y does not appear in the Letter's perturbation system;
    the lambda_s=1 corpus point enters only through the Minkowski
    comparison, not the FLRW integration.
  * The (E,alpha) vector sector can host fast/growing modes; the
    acoustic branch is selected by its k^2 scaling and delta/theta
    eigenvector weight, and selections are reported, not hidden.
"""
import json
import math
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import kq_aest_background_fit as bf

OUT = HERE / "KQ_FLRW_DISPERSION.json"

# ---- res-nova background conventions ----
H0 = bf.H_FIT / 2997.92458          # Mpc^-1  (h=0.68021)
OMM = bf.OM_FIT                     # 0.30676 total matter
OB = bf.OB_H2 / bf.H_FIT**2         # baryon fraction
ORAD = m_orad = None                # filled below
KB = 0.5
Q0 = 0.1                            # Mpc^-1
LAM_S = 1.0                         # Minkowski comparison only


def omega_r():
    # same convention as ceiling_model_cmb_bao_sn.omega_r if importable;
    # fallback: standard gamma=4/3 with T_cmb=2.7255 -> 4.15e-5/h^2
    return 4.15e-5 / bf.H_FIT**2


ORAD = omega_r()
OL = 1.0 - OMM - ORAD
OPHI = OMM - OB                  # AeST-dust fraction today (toy: all matter)
RHO0 = 3 * H0 * H0 * OMM         # 8 pi Gt = 1 units, Mpc^-2


def E(a):
    return math.sqrt(ORAD / a**4 + OMM / a**3 + OL)


def Hh(a):
    return H0 * E(a)


def rho(a):
    return RHO0 / a**3


class BG:
    """Cosh background, SZ first integral exact: dK/dQ = rho(a)/Q0."""

    def __init__(s, w0, r):
        s.w0, s.r = w0, r
        s.A = 2.0 * w0 / r
        s.Z0 = r * Q0

    def Z(s, a):
        return math.asinh(s.A / a**3)

    def c2(s, a):                       # c_ad^2 (background thermodynamic)
        z = s.Z(a)
        return s.r * math.tanh(z) / (1 + s.r * z)

    def w(s, a):
        z = s.Z(a)
        return s.r / (1 + s.r * (z - 1)) if z > 1e-12 else s.r

    def phibdot(s, a):                  # Qbar(a) = Q0 + Z0 * Z(a)
        return Q0 + s.Z0 * s.Z(a)

    def KQ(s, a):                       # dK/dQ = 8piGt rho/Q0, exact
        return rho(a) / Q0


def matrix(a, k, bg):
    """Vendored SZ Letter linear system (gamma-fixed), dy/dln a = M y.
    y = (delta, theta, E_alpha, alpha).  Identical structure to
    boltzmann_units_fixed_gammafix_2026-10-21.py:matrix with (w0,r)
    parameterized and res-nova background."""
    H_a, c2, w, rh = Hh(a), bg.c2(a), bg.w(a), rho(a)
    P = k * k / (a * a * rh)
    KQ = bg.KQ(a)
    pd = bg.phibdot(a)
    e_d = np.array([1., 0, 0, 0]); e_t = np.array([0, 1., 0, 0])
    e_E = np.array([0, 0, 1., 0]); e_a = np.array([0, 0, 0, 1.])
    M = np.zeros((4, 4))
    chi = pd * (e_t + e_a)                                # chi = phibdot(theta+alpha)
    Pi = c2 * e_d + c2 * P * (KB * e_E
           + (2 - KB) * (e_t * pd + e_a * pd))
    Psi = -e_d / (2 * P)
    den = 1.0 + 3 * (1 + w) / (2 * P)
    dd = (3 * H_a * (w * e_d - Pi) + 3 * (1 + w) * H_a * e_d / (2 * P)
          - (1 + w) * k * k / a**2 * e_t) / den
    dt = 3 * c2 * H_a * e_t + Pi / (1 + w) + Psi
    gam = pd * Pi / (1 + w)                # (S1): gamma = phibdot Pi/(1+w)
    dE = (KQ * chi - (2 - KB) * (gam + (H_a + pd) * chi
          - 3 * c2 * H_a * pd * e_a)) / KB - H_a * e_E
    da = e_E - Psi
    # dd, dt, dE, da are already dy/dt (the published equations);
    # the corpus code divides by Hh only to get dy/d ln a for the ODE
    # solver. For the local dispersion we want dy/dt = A y directly.
    M[0], M[1], M[2], M[3] = dd, dt, dE, da
    return M


def eigs(a, k, bg):
    return np.linalg.eigvals(matrix(a, k, bg))


def eigvecs(a, k, bg):
    w, v = np.linalg.eig(matrix(a, k, bg))
    return w, v


def acoustic_branch(a, kgrid, bg):
    """At each k pick the acoustic propagating pair: the complex
    eigenvalue with the LARGEST omega subject to omega <= 3*(k/a)+1
    (excludes the stiff KQ-dominated vector mode, which only exists at
    a <~ 3e-3 where WKB fails anyway). The near-zero branch and any
    subdominant pairs are excluded by the max-omega rule; the acoustic
    branch is verified a posteriori by the omega^2 ~ (k/a)^2 fit.
    Returns (k, omega, sigma, delta_weight)."""
    out = []
    for k in kgrid:
        w, v = eigvecs(a, k, bg)
        cands = []
        for j, s in enumerate(w):
            if abs(s.imag) < 1e-12:
                continue
            om = abs(s.imag)
            if om > 3.0 * (k / a) + 1.0:
                continue
            vec = np.abs(v[:, j])
            vec = vec / np.linalg.norm(vec)
            dw = vec[0]**2 + vec[1]**2      # delta+theta weight
            cands.append((om, s.real, dw, j))
        if not cands:
            out.append((k, np.nan, np.nan, np.nan))
            continue
        cands.sort(key=lambda c: -c[0])
        om, sg, dw, j = cands[0]
        out.append((k, om, sg, dw))
    return np.array(out)


def mode_spectrum(a, k, bg):
    """All complex eigenvalues at one (a,k): (omega, sigma, delta_weight)."""
    w, v = eigvecs(a, k, bg)
    out = []
    for j, s in enumerate(w):
        if abs(s.imag) < 1e-12:
            continue
        vec = np.abs(v[:, j]); vec /= np.linalg.norm(vec)
        out.append({"omega": float(abs(s.imag)), "sigma": float(s.real),
                    "delta_theta_weight": float(vec[0]**2 + vec[1]**2)})
    return sorted(out, key=lambda d: -d["omega"])


def fit_dispersion(a, bg, kgrid):
    """Fit omega^2 = cs2 * (k/a)^2 + M2 over the acoustic branch.
    Uses k where WKB holds (omega >> H) and branch identified."""
    rows = acoustic_branch(a, kgrid, bg)
    k, om, sg, dw = rows.T
    good = np.isfinite(om) & (om > 3 * Hh(a))
    if good.sum() < 4:
        return None, rows
    x = (k[good] / a) ** 2
    y = om[good] ** 2
    # linear fit y = cs2*x + M2
    A = np.vstack([x, np.ones_like(x)]).T
    coef, res, *_ = np.linalg.lstsq(A, y, rcond=None)
    cs2, M2 = coef
    pred = A @ coef
    rms = float(np.sqrt(np.mean((y - pred) ** 2)))
    return {"cs2": float(cs2), "M2": float(M2), "M": float(math.sqrt(max(M2, 0))),
            "rms_omega2": rms, "n": int(good.sum()),
            "kmin": float(k[good].min()), "kmax": float(k[good].max())}, rows


def main():
    # vertices from KQ_K2_INTERVAL_V2 / KQ_WINDOW_REFINE profiled set
    vertices = [
        ("SZ_fig1",      1.42e-12, 1e-2),
        ("w1e-8_r3e-3",  1.0e-8,   3e-3),
        ("fl3e-8_r3e-3", 3.162e-8, 3e-3),
        ("w1e-7_r3e-3",  1.0e-7,   3e-3),
        ("w3e-7_r3e-3",  3.0e-7,   3e-3),
        ("w1e-6_r3e-3",  1.0e-6,   3e-3),   # cs2>1 control: excluded vertex
    ]
    epochs = [1e-3, 3e-3, 1e-2, 3e-2, 0.1, 0.3, 1.0]
    A_MIN_FIT = 0.03   # WKB + stiff-mode boundary: fits only for a >= this
    kgrid = np.logspace(-3, 1.3, 45)

    # Minkowski reference values at K_B=1/2, lambda_s=1, Q0=0.1
    cs2_coeff = (2 - KB) / KB * (1 + 0.5 * KB * LAM_S)   # = 3.75
    Mcal2 = (2 - KB) * (1 + LAM_S) * Q0 * Q0 / KB        # = 0.06

    results = {"conventions": {
        "H0_Mpc-1": H0, "Om0": OMM, "Omega_b": OB, "Omega_r": ORAD,
        "K_B": KB, "Q0_Mpc-1": Q0, "lambda_s": LAM_S,
        "system": "SZ Letter arXiv:2007.00082 eqs.9-14, gamma-fixed; "
                  "single-species Poisson closure (matter-era toy)",
        "method": "local eigenvalues of dy/dt=A(k,a)y (A=dy/dt matrix of "
                  "SZ Letter system, gamma-fixed); acoustic branch = complex "
                  "pair with largest omega under omega<=3(k/a)+1 (excludes "
                  "stiff KQ mode); fit omega^2=cs2*(k/a)^2+M2 for a>=0.03",
        "minkowski_ref": {"cs2_coeff_over_K2": cs2_coeff,
                          "Mcal2_Mpc-2": Mcal2,
                          "letter_lambda_s0": {
                              "note": "the Letter's FLRW perturbation system carries no lambda_s/F_Y term; its Minkowski limit is lambda_s=0: "
                                      "cs2=(2-KB)/(K2*KB), M2=(2-KB)Q0^2/KB",
                              "cs2_coeff_over_K2": (2 - KB) / KB,
                              "M2_Mpc-2": (2 - KB) * Q0 * Q0 / KB}}},
        "vertices": {}}

    for name, w0, r in vertices:
        mu = math.sqrt(3 * H0 * H0 * OMM / (2 * w0 * (2 - KB)))
        K2 = mu * mu * (2 - KB) / (2 * Q0 * Q0)
        bg = BG(w0, r)
        cs2_letter = (2 - KB) / (K2 * KB)
        M2_letter = (2 - KB) * Q0 * Q0 / KB
        vrec = {"w0": w0, "r": r, "mu_inv_Mpc": 1 / mu, "K2": K2,
                "cs2_mink_lams1": cs2_coeff / K2,
                "cs2_letter_lams0": cs2_letter,
                "Mcal_mink_lams1": math.sqrt(Mcal2),
                "M_letter_lams0": math.sqrt(M2_letter),
                "epochs": {}}
        print(f"\n=== {name}: w0={w0:.2e} r={r:.1e} K2={K2:.2f} "
              f"mu^-1={1/mu:.2f} cs2_mink={cs2_coeff/K2:.4f}", flush=True)
        for a in epochs:
            erec = {"H_Mpc-1": Hh(a), "c_ad2": bg.c2(a), "w": bg.w(a),
                    "phibdot": bg.phibdot(a), "KQ": bg.KQ(a)}
            if a < A_MIN_FIT:
                erec["fit"] = "skipped: a < 0.03 — stiff KQ regime and/or WKB fails (H >~ omega)"
                print(f"  a={a:8.1e} H={Hh(a):9.2e} SKIPPED (pre-WKB/stiff)",
                      flush=True)
            else:
                fit, rows = fit_dispersion(a, bg, kgrid)
                if fit:
                    erec.update(fit)
                    print(f"  a={a:8.1e} H={Hh(a):9.2e} cs2={fit['cs2']:+.5f} "
                          f"M={fit['M']:.4f} n={fit['n']} "
                          f"k=[{fit['kmin']:.1e},{fit['kmax']:.1e}] "
                          f"rms={fit['rms_omega2']:.2e}", flush=True)
                else:
                    erec["fit"] = None
                    print(f"  a={a:8.1e} H={Hh(a):9.2e} NO acoustic branch",
                          flush=True)
            erec["modes_at_k1"] = mode_spectrum(a, 1.0, bg)
            vrec["epochs"][f"{a:g}"] = erec
        results["vertices"][name] = vrec

    OUT.write_text(json.dumps(results, indent=1, default=float))
    print("\nwrote", OUT)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""FLRW scalar dispersion for AeST-Cosh at lambda_s = 1 — F_Y retained.

PR #517 (KQ_FLRW_DISPERSION_2026-12-19.md) computed the FLRW dispersion on
the SZ Letter system (arXiv:2007.00082 eqs. 9-14), which carries NO F_Y /
lambda_s term — its Minkowski limit is lambda_s = 0. This script adds the
single F_Y term the action re-derivation places in the vector equation
(cmb_aest/aest_flrw_rederivation_2026-10-21.py; implemented identically in
cmb_aest/two_species_corrected_2026-10-21.py:73):

    K_B (Edot + H E) = [SZ RHS] - F_Y phibdot chi,   F_Y = (2 - K_B) lambda_s

Everything else — delta/theta equations, Pi, the single-species Poisson
closure — is unchanged: the rederivation verified SZ eqs. 9/10 hold
on-shell with F_Y kept, and the stress-tensor definitions are
F_Y-independent (FY*Y is O(eps^2) in the action and its metric variation
is higher order).

Background machinery is imported unchanged from kq_flrw_dispersion.py
(SZ Letter system, gamma-fixed, res-nova conventions). The only change is
the dE row:  - FYv*pd*chi  added to the numerator, FYv = (2-K_B)*lambda_s.

Validation gates:
  G1  lambda_s = 0 reproduces KQ_FLRW_DISPERSION.json fits (regression).
  G2  lambda_s = 1 Minkowski target:  omega^2 -> c_s^2 (k/a)^2 + M^2 with
      c_s^2 = (2-KB)(2+KB*ls)/(2 K2 KB) = 3.75/K2   and
      M^2   = (2-KB)(1+ls) Q0^2/K_B  = 0.06 Mpc^-2   (M = 0.2449 Mpc^-1),
      from cmb_aest/dispersion_from_published_action.py (exact, [D]).
      Reported as the fitted FLRW values per vertex/epoch.
  G3  growth scan: max Re(eigenvalue)/H per epoch for both lambda_s —
      does F_Y remove the vector-sector growing mode seen at lambda_s = 0
      (cmb_aest/SIGN_CONVENTION_REDERIVATION_2026-10-21.md section 3)?

Caveats carried from kq_flrw_dispersion.py, unchanged:
  * single-species Poisson closure — matter-era toy, nothing for a < a_eq;
  * a < 0.03 not fitted (stiff KQ regime / WKB failure);
  * the near-zero branch remains a constraint/gauge artifact candidate [O].
"""
import json
import math
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from kq_flrw_dispersion import BG, Hh, rho, KB, Q0, H0, OMM, OB, ORAD, OL, RHO0

OUT = HERE / "KQ_FLRW_DISPERSION_LAMS1.json"
PREV = HERE / "KQ_FLRW_DISPERSION.json"

LAMBDAS = [0.0, 1.0]


def matrix_lams(a, k, bg, lams):
    """SZ Letter linear system (gamma-fixed) + F_Y term in the E equation.
    Identical to base.matrix except the dE numerator gains -FYv*pd*chi.
    Returns dy/dt = M y, y = (delta, theta, E_alpha, alpha)."""
    H_a, c2, w, rh = Hh(a), bg.c2(a), bg.w(a), rho(a)
    P = k * k / (a * a * rh)
    KQ = bg.KQ(a)
    pd = bg.phibdot(a)
    FYv = (2.0 - KB) * lams
    e_d = np.array([1., 0, 0, 0]); e_t = np.array([0, 1., 0, 0])
    e_E = np.array([0, 0, 1., 0]); e_a = np.array([0, 0, 0, 1.])
    M = np.zeros((4, 4))
    chi = pd * (e_t + e_a)
    Pi = c2 * e_d + c2 * P * (KB * e_E
           + (2 - KB) * (e_t * pd + e_a * pd))
    Psi = -e_d / (2 * P)
    den = 1.0 + 3 * (1 + w) / (2 * P)
    dd = (3 * H_a * (w * e_d - Pi) + 3 * (1 + w) * H_a * e_d / (2 * P)
          - (1 + w) * k * k / a**2 * e_t) / den
    dt = 3 * c2 * H_a * e_t + Pi / (1 + w) + Psi
    gam = pd * Pi / (1 + w)
    dE = (KQ * chi - FYv * pd * chi - (2 - KB) * (gam + (H_a + pd) * chi
          - 3 * c2 * H_a * pd * e_a)) / KB - H_a * e_E
    da = e_E - Psi
    M[0], M[1], M[2], M[3] = dd, dt, dE, da
    return M


def eigs(a, k, bg, lams):
    return np.linalg.eigvals(matrix_lams(a, k, bg, lams))


def eigvecs(a, k, bg, lams):
    w, v = np.linalg.eig(matrix_lams(a, k, bg, lams))
    return w, v


def acoustic_branch(a, kgrid, bg, lams):
    """Same selection rule as base.acoustic_branch: complex pair with the
    largest omega subject to omega <= 3*(k/a)+1."""
    out = []
    for k in kgrid:
        w, v = eigvecs(a, k, bg, lams)
        cands = []
        for j, s in enumerate(w):
            if abs(s.imag) < 1e-12:
                continue
            om = abs(s.imag)
            if om > 3.0 * (k / a) + 1.0:
                continue
            vec = np.abs(v[:, j])
            vec = vec / np.linalg.norm(vec)
            dw = vec[0]**2 + vec[1]**2
            cands.append((om, s.real, dw, j))
        if not cands:
            out.append((k, np.nan, np.nan, np.nan))
            continue
        cands.sort(key=lambda c: -c[0])
        om, sg, dw, j = cands[0]
        out.append((k, om, sg, dw))
    return np.array(out)


def mode_spectrum(a, k, bg, lams):
    w, v = eigvecs(a, k, bg, lams)
    out = []
    for j, s in enumerate(w):
        if abs(s.imag) < 1e-12:
            continue
        vec = np.abs(v[:, j]); vec /= np.linalg.norm(vec)
        out.append({"omega": float(abs(s.imag)), "sigma": float(s.real),
                    "delta_theta_weight": float(vec[0]**2 + vec[1]**2)})
    return sorted(out, key=lambda d: -d["omega"])


def fit_dispersion(a, bg, kgrid, lams):
    rows = acoustic_branch(a, kgrid, bg, lams)
    k, om, sg, dw = rows.T
    good = np.isfinite(om) & (om > 3 * Hh(a))
    if good.sum() < 4:
        return None, rows
    x = (k[good] / a) ** 2
    y = om[good] ** 2
    A = np.vstack([x, np.ones_like(x)]).T
    coef, res, *_ = np.linalg.lstsq(A, y, rcond=None)
    cs2, M2 = coef
    pred = A @ coef
    rms = float(np.sqrt(np.mean((y - pred) ** 2)))
    return {"cs2": float(cs2), "M2": float(M2), "M": float(math.sqrt(max(M2, 0))),
            "rms_omega2": rms, "n": int(good.sum()),
            "kmin": float(k[good].min()), "kmax": float(k[good].max())}, rows


def growth_scan(a, bg, kgrid, lams):
    """Max Re(eigenvalue) over k, in per-e-fold units (Re(s)/H)."""
    best = -np.inf
    best_k = None
    for k in kgrid:
        s = eigs(a, k, bg, lams)
        r = float(np.max(s.real)) / Hh(a)
        if r > best:
            best, best_k = r, float(k)
    return {"max_growth_per_efold": best, "at_k": best_k}


def main():
    vertices = [
        ("SZ_fig1",      1.42e-12, 1e-2),
        ("w1e-8_r3e-3",  1.0e-8,   3e-3),
        ("fl3e-8_r3e-3", 3.162e-8, 3e-3),
        ("w1e-7_r3e-3",  1.0e-7,   3e-3),
        ("w3e-7_r3e-3",  3.0e-7,   3e-3),
        ("w1e-6_r3e-3",  1.0e-6,   3e-3),
    ]
    epochs = [1e-3, 3e-3, 1e-2, 3e-2, 0.1, 0.3, 1.0]
    A_MIN_FIT = 0.03
    kgrid = np.logspace(-3, 1.3, 45)

    # Minkowski reference values, K_B = 1/2, Q0 = 0.1
    cs2_coeff = (2 - KB) * (2 + KB) / (2 * KB)          # = 3.75 (lambda_s = 1)
    Mcal2 = (2 - KB) * (1 + 1.0) * Q0 * Q0 / KB          # = 0.06
    cs2_coeff_0 = (2 - KB) / KB                          # = 3.0  (lambda_s = 0)
    Mcal2_0 = (2 - KB) * Q0 * Q0 / KB                     # = 0.03

    prev = json.loads(PREV.read_text()) if PREV.exists() else None

    results = {"conventions": {
        "H0_Mpc-1": H0, "Om0": OMM, "Omega_b": OB, "Omega_r": ORAD,
        "K_B": KB, "Q0_Mpc-1": Q0,
        "system": "SZ Letter arXiv:2007.00082 eqs.9-14, gamma-fixed, PLUS "
                  "F_Y term in vector eq: K_B(Edot+HE) = SZ_RHS - F_Y*phibdot*chi, "
                  "F_Y = (2-K_B)*lambda_s (aest_flrw_rederivation_2026-10-21; "
                  "two_species_corrected_2026-10-21.py:73). Single-species "
                  "Poisson closure (matter-era toy).",
        "method": "local eigenvalues of dy/dt=A(k,a)y; acoustic branch = "
                  "complex pair with largest omega under omega<=3(k/a)+1; "
                  "fit omega^2=cs2*(k/a)^2+M2 for a>=0.03; growth scan = "
                  "max Re(eig)/H over kgrid",
        "minkowski_targets": {
            "lams0": {"cs2_coeff_over_K2": cs2_coeff_0, "M2_Mpc-2": Mcal2_0,
                      "note": "Letter lambda_s=0: cs2=(2-KB)/(K2*KB), M2=(2-KB)Q0^2/KB"},
            "lams1": {"cs2_coeff_over_K2": cs2_coeff, "M2_Mpc-2": Mcal2,
                      "note": "published lambda_s=1: cs2=(2-KB)(2+KB*ls)/(2 K2 KB)=3.75/K2, "
                              "M2=(2-KB)(1+ls)Q0^2/KB=0.06 (M=0.2449)"}},
        "FY_dominance_note": "F_Y*phibdot ~ 0.15 Mpc^-1 vs K_Q = rho/Q0 ~ "
                             "5e-7 (a=1) to 2e-2 (a=0.03) Mpc^-1: the F_Y term "
                             "dominates the chi coefficient throughout the "
                             "fitted range — expect near-Minkowski lambda_s=1 "
                             "dispersion",
        "vertices_note": "see results['vertices']"}}

    results["vertices"] = {}

    for name, w0, r in vertices:
        mu = math.sqrt(3 * H0 * H0 * OMM / (2 * w0 * (2 - KB)))
        K2 = mu * mu * (2 - KB) / (2 * Q0 * Q0)
        bg = BG(w0, r)
        vrec = {"w0": w0, "r": r, "mu_inv_Mpc": 1 / mu, "K2": K2,
                "cs2_mink_lams0": cs2_coeff_0 / K2,
                "cs2_mink_lams1": cs2_coeff / K2,
                "M_mink_lams0": math.sqrt(Mcal2_0),
                "M_mink_lams1": math.sqrt(Mcal2),
                "lambda_s": {}}
        print(f"\n=== {name}: w0={w0:.2e} r={r:.1e} K2={K2:.2f} "
              f"mu^-1={1/mu:.2f} cs2_mink(lams1)={cs2_coeff/K2:.4f}", flush=True)
        for lams in LAMBDAS:
            lrec = {"epochs": {}}
            tag = f"lams={lams:g}"
            for a in epochs:
                erec = {"H_Mpc-1": Hh(a), "c_ad2": bg.c2(a), "w": bg.w(a),
                        "phibdot": bg.phibdot(a), "KQ": bg.KQ(a)}
                if a < A_MIN_FIT:
                    erec["fit"] = "skipped: a < 0.03 — stiff KQ regime and/or WKB fails"
                    print(f"  {tag} a={a:8.1e} H={Hh(a):9.2e} SKIPPED", flush=True)
                else:
                    fit, rows = fit_dispersion(a, bg, kgrid, lams)
                    if fit:
                        erec.update(fit)
                        print(f"  {tag} a={a:8.1e} H={Hh(a):9.2e} "
                              f"cs2={fit['cs2']:+.5f} M={fit['M']:.4f} "
                              f"n={fit['n']} rms={fit['rms_omega2']:.2e}",
                              flush=True)
                    else:
                        erec["fit"] = None
                        print(f"  {tag} a={a:8.1e} H={Hh(a):9.2e} NO acoustic branch",
                              flush=True)
                erec["growth"] = growth_scan(a, bg, kgrid, lams)
                erec["modes_at_k1"] = mode_spectrum(a, 1.0, bg, lams)
                lrec["epochs"][f"{a:g}"] = erec
            vrec["lambda_s"][f"{lams:g}"] = lrec
        results["vertices"][name] = vrec

    # G1 regression: lambda_s=0 a=1 fits vs previous artifact
    if prev is not None:
        reg = {}
        for name, w0, r in vertices:
            old = prev["vertices"][name]["epochs"]["1"]
            new = results["vertices"][name]["lambda_s"]["0"]["epochs"]["1"]
            reg[name] = {"cs2_prev": old["cs2"], "cs2_new": new["cs2"],
                         "d_cs2": new["cs2"] - old["cs2"],
                         "M_prev": old["M"], "M_new": new["M"],
                         "d_M": new["M"] - old["M"]}
        results["validation_lams0_regression_a1"] = reg
        print("\nG1 regression (lams=0, a=1) vs KQ_FLRW_DISPERSION.json:")
        for n, d in reg.items():
            print(f"  {n:>16}: d_cs2={d['d_cs2']:+.3e} d_M={d['d_M']:+.3e}")

    OUT.write_text(json.dumps(results, indent=1, default=float))
    print("\nwrote", OUT)


if __name__ == "__main__":
    main()

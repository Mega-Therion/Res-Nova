#!/usr/bin/env python3
"""First nonlinear AeST perturbation integrator: exact-in-(Q,Y) mean-field
resummation of the early chi-sector instability.  2026-12-19.

WHY THIS EXISTS
---------------
PRs #518-#523 established that the chi-sector of the corpus' linear
two-species AeST system carries a genuine transient instability that goes
nonlinear on galaxy scales (k_crit ~ 0.12-0.15 Mpc^-1). PR #527 estimated
the nonlinear vertices on linear trajectories: the K(Q) Taylor series
leads unconditionally (eps_K ~ |delta-G|; leans WORSEN — positive
feedback), while the only candidate regularizer, the MOND |Y|^{3/2}
vertex, is absent from the implemented F (F_Y = const) and, per the
corpus' own stability paper, regularizes only for k > mu = 0.245 Mpc^-1
when present. No public nonlinear AeST code exists. This is the first.

APPROXIMATION CLASS (stated exactly, not hidden)
------------------------------------------------
The exact fully-nonlinear AeST perturbation equations do not exist in the
literature. What is implemented here is the unique exact-in-(Q,Y)
mean-field extension of the VALIDATED linear system:

1. FIELD-VARIABLE FORMULATION. The system is integrated in field
   variables (vp, gam, al, E) instead of the fluid rewriting (delta,
   theta), because the fluid equations are an exact algebraic rewriting
   of the LINEAR field equations only. State: [vp, gam, al, E, dr, thr,
   Phi] with chi = vp + pd*al, theta_AeST = vp/pd (SZ definitions),
   Psi = Phi. The fluid variables delta, theta, Pi, G are diagnostics
   computed from the same algebraic definitions as the linear system.

2. EXACT-IN-Q SCALAR SECTOR. The linear scalar equation (reduced here
   from the corpus action re-derivation print of E_varphi, see
   DERIVATION below) is the linearization of the k-essence conservation
   form (1/a^3) d/dt[a^3 K_Q(Q)]. The exact-in-Q mean-field equation
   evaluates the conservation form at the instantaneous shifted argument
   Q = Qbar(a) + gam, with the background part vanishing identically
   along the background first integral:

       (1/a^3) d/dt[a^3 K_Q(Qbar+gam)] = 3 K_Q(Qbar+gam) Phidot
           + (k^2/a^2)[(2-K_B)(E - chi) + K_Q(Qbar+gam) al - F_Y^inst chi]

   Expanded for integration (KQQ = dK_Q/dQ at the same shifted argument,
   pdd = background acceleration -3H K_Q(Qbar)/K_QQ(Qbar)):

       gamdot = [RHS - 3H K_Q^inst - K_QQ^inst pdd] / K_QQ^inst

   This resums the ENTIRE K(Q) Taylor series in the scalar kinetic
   structure — the dominant vertex of PR #527 — rather than truncating
   it. It is the exact nonlinear scalar equation for a coherent
   single-mode perturbation when the only nonlinearity is the K(Q)
   argument shift; the spatial oscillation of the true delta-Q is
   replaced by the mode amplitude (mean-field).

3. EXACT-IN-Q VECTOR DRIVE. The vector equation (SZ Letter line 480,
   validated against the action with residual 0) carries the drive term
   K_Q chi and the sound-speed mixing term -3 c_ad^2 H pd al. Both
   coefficients are evaluated at the shifted argument:
   c^2_inst = K_Q(Qbar+gam) / ((Qbar+gam) K_QQ(Qbar+gam)).

4. F_Y VARIANTS (the key modeling question of PR #527). The two F_Y
   slots (scalar gradient term, vector drive correction) descend from
   the same dF/dY in the action. Three variants:
     lin    : F_Y = (2-K_B) lambda_s  — the implemented corpus model.
     interp : the published interpolation (Stability paper eq. following
              L.295): F_Ypart = (2-K_B) ls {Y - 2s sqrtY + 2s^2 ln(1 +
              sqrtY/s)}, s = (1+ls) a0, for which dF/dY reduces exactly
              to (2-K_B) ls u/(s+u), u = sqrtY — MOND cubic at small u,
              GR-linear at large u. Normalized so the large-Y limit IS
              the implemented linear coefficient (verified: small-u
              expansion gives (2-K_B) 2ls/(3(1+ls) a0) Y^{3/2}, the
              published MOND coefficient).
     cubic  : counterfactual unsuppressed MOND cubic at all Y:
              dF/dY = (2-K_B) ls u/s — the small-u form extended without
              the GR recovery. Upper bound on the Y-sector vertex.
   Mean-field Y: sqrtY = k|chi|/(a sqrt(2)) — spatial RMS of the plane
   wave gradient. The sqrt(2) is a documented order-unity uncertainty.

5. EVERYTHING ELSE LINEAR. Radiation fluid, metric momentum constraint,
   background w(a), c2(a) stay linear/background — justified by PR #527:
   all non-K/non-Y vertices are <= 1% at breakdown. Matter-sector delta^2
   terms are NOT included: the instrument answers whether the AeST
   nonlinear feedback saturates the runaway BEFORE the matter breakdown,
   not the post-breakdown fluid dynamics. Where delta ~ 1 is reached
   that caveat is flagged in output.

6. MEAN-FIELD LIMITATIONS (honest): no mode-mode coupling (single-mode
   coherence), no backreaction on the background, spatial oscillation of
   delta-Q and sqrtY replaced by amplitudes. Constraint preservation is
   NOT guaranteed in the nonlinear system — the Poisson residual is
   tracked as the approximation-quality meter.

DERIVATION OF THE SCALAR EQUATION (from corpus re-derivation print)
-------------------------------------------------------------------
aest_flrw_rederivation_2026-10-21.py prints E_varphi (residual-0
validated against SZ eqs 9/10 on-shell). Dividing by a^3 and using the
background first integral K_QQ pdd = -3H K_Q (which exactly cancels the
-K_QQ pdd Psi and -3H K_Q Psi terms), with gamma = vpdot - pd Psi,
chi = vp + pd al, E = aldot + Psi:

    K_QQ gammadot + (3H K_QQ + K_QQdot) gamma
        = 3 K_Q Phidot + (k^2/a^2)[(2-K_B)(E - chi) + K_Q al - F_Y chi]

with F_Y pieces dE_vp/dF_Y = -k^2 a chi, dE_al/dF_Y = -k^2 a pd chi
(FY_PIECES_2026-12-19.json, res-nova PR #518 / Chyren PR #429). The LHS
is the linearization of (1/a^3)d/dt[a^3 K_Q(Qbar+gam)] as verified
term-by-term in the module docstring derivation notes. The vector
equation is the corpus-validated SZ line-480 form:

    KB (Edot + H E) = K_Q chi - F_Y pd chi
                      - (2-K_B)[gam + (H+pd) chi - 3 c_ad^2 H pd al]

VALIDATION: with shifts disabled (linear limit) the integrator must
reproduce two_species_corrected_2026-10-21.py trajectories to machine
precision — see REGRESSION in the output JSON.

Conventions: res-nova vertex w0=1e-7, r=3e-3, K_B=0.5, Q0=0.1 Mpc^-1,
lambda_s=1; background patched exactly as kq_flrw_early_saturation.py.
Cosmic time equations divided by H for ln-a integration, as in the
corpus code.

Outputs: KQ_FLRW_NONLINEAR.json — regression results + per-(k,variant)
trajectories, endpoint classification, Poisson residual meter.
"""
import importlib.util
import json
import math
import sys
from pathlib import Path

import numpy as np
from scipy.integrate import solve_ivp

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import kq_flrw_dispersion as base

CMB = Path("/home/mega/Chyren/chyren/research/Research_and_Data/"
           "05_Scripts_and_Tools/02_cosmology_cmb_and_chi_field/cmb_aest")
spec = importlib.util.spec_from_file_location(
    "ts", str(CMB / "two_species_corrected_2026-10-21.py"))
ts = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ts)

OUT = HERE / "KQ_FLRW_NONLINEAR.json"

# ---- res-nova conventions (identical patching to the saturation rung) ----
H0 = base.H0
ts.W0 = 1e-7
ts.KB = base.KB
ts.Q0 = base.Q0
ts.H0 = H0
ts.OM_M = base.OMM
ts.OM_L = base.OL
ts.OM_R = base.ORAD
ts.RHO_R0 = 3 * H0 * H0 * base.ORAD
ts.RHO_M0 = 3 * H0 * H0 * base.OMM
ts.LAM_S = 1.0

KB, Q0, LS = ts.KB, ts.Q0, 1.0
W0, R_PAR = 1e-7, 3e-3
Z0 = R_PAR * Q0
A_COSH = 2 * W0 / R_PAR
RHO_M0, RHO_R0 = ts.RHO_M0, ts.RHO_R0
OMM = base.OMM
K2 = RHO_M0 / (4 * W0 * Q0**2)   # = 11.844220944538474; consistency:
# 2 K2 Z0 sinh(Z(a)) == RHO_M0/(a^3 Q0) exactly along the background
# (verified to 8 digits at a = 3e-4 .. 0.1 before writing this file).

# Milgrom constant in Mpc^-1 (same conversion as the vertex analysis)
A0 = 1.2e-10 / (299792458.0**2) * 3.085677581e22   # ~ 4.118e-5
S_Y = (1 + LS) * A0                                # interpolation scale

BGr = ts.BG(R_PAR)


def Hh(a):
    return ts.H(a)


def bgC(a):
    """background coefficient bundle at scale factor a."""
    Z = math.asinh(A_COSH / a**3)
    sh, ch = math.sinh(Z), math.cosh(Z)
    pd = Q0 + Z0 * Z
    KQ = 2 * K2 * Z0 * sh
    KQQ = 2 * K2 * ch
    H = Hh(a)
    pdd = -3 * H * KQ / KQQ          # background first integral, differential form
    return {"Z": Z, "pd": pd, "KQ": KQ, "KQQ": KQQ, "pdd": pdd,
            "H": H, "c2": BGr.c2(a), "w": BGr.w(a),
            "rm": RHO_M0 / a**3, "rr": RHO_R0 / a**4}


def K_Q(q):
    """exact Cosh first derivative at arbitrary argument q (Mpc^-1)."""
    z = (q - Q0) / Z0
    return 2 * K2 * Z0 * math.sinh(z)


def K_QQ(q):
    z = (q - Q0) / Z0
    return 2 * K2 * math.cosh(z)


def fy_inst(fy_mode, u):
    """instantaneous dF/dY coefficient. u = sqrtY mean-field amplitude."""
    if fy_mode == "lin":
        return (2 - KB) * LS
    if fy_mode == "interp":
        # exact derivative of the published interpolation bracket:
        # d/dY [Y - 2s u + 2s^2 ln(1+u/s)] = u/(s+u), u = sqrtY
        return (2 - KB) * LS * u / (S_Y + u)
    if fy_mode == "cubic":
        # counterfactual unsuppressed MOND cubic at all Y
        return (2 - KB) * LS * u / S_Y
    raise ValueError(fy_mode)


def rhs_nl(l, y, k, shift_q, fy_mode):
    """nonlinear field-variable system, cosmic-time equations / H."""
    a = math.exp(l)
    vp, gam, al, Ev, dr, thr, Phi = y
    bg = bgC(a)
    H, pd = bg["H"], bg["pd"]
    Psi = Phi

    chi = vp + pd * al
    th_aest = vp / pd

    # instantaneous coefficients
    if shift_q:
        qinst = pd + gam
        KQi, KQQi = K_Q(qinst), K_QQ(qinst)
        c2i = KQi / (qinst * KQQi)
    else:
        KQi, KQQi = bg["KQ"], bg["KQQ"]
        c2i = bg["c2"]
    u = k * abs(chi) / (a * math.sqrt(2.0)) if fy_mode != "lin" else 0.0
    FYi = fy_inst(fy_mode, u)

    # metric momentum constraint (unchanged linear form)
    Phid = -H * Psi + 0.5 * ((1 + bg["w"]) * bg["rm"] * th_aest
                             + (4 / 3) * bg["rr"] * thr)

    # scalar equation, exact-in-Q conservation form expanded:
    #   3H KQi + KQQi (pdd + gamdot) = RHS   ->   gamdot = [RHS - 3H KQi - KQQi pdd]/KQQi
    RHS = (3 * KQi * Phid
           + (k * k / (a * a)) * ((2 - KB) * (Ev - chi) + KQi * al - FYi * chi))
    dgam = (RHS - 3 * H * KQi - KQQi * bg["pdd"]) / KQQi

    # vector equation, exact-in-Q drive + mixing
    dE = ((KQi * chi - FYi * pd * chi
           - (2 - KB) * (gam + (H + pd) * chi - 3 * c2i * H * pd * al)) / KB
          - H * Ev)

    # definitional / unchanged equations
    dvp = gam + pd * Psi
    dal = Ev - Psi
    ddr = 4 * Phid - (4 / 3) * k * k * thr / (a * a)
    dthr = H * thr + dr / 4 + Psi

    return np.array([dvp, dgam, dal, dE, ddr, dthr, Phid]) / H


def ics_field(a, k):
    """adiabatic ICs from the corpus fluid form, converted to field vars."""
    y0 = ts.ics(a, BGr)
    d, th, Ev, al, dr, thr, Phi0 = y0
    bg = bgC(a)
    pd = bg["pd"]
    chi = pd * (th + al)
    G = -k * k * (KB * Ev + (2 - KB) * chi) / (a * a * bg["rm"])
    gam = pd * bg["c2"] * (d - G) / (1 + bg["w"])
    vp = pd * th
    return np.array([vp, gam, al, Ev, dr, thr, Phi0]), y0


def diagnostics(y, a, k):
    """fluid diagnostics from field state (background-coefficient defs)."""
    vp, gam, al, Ev, dr, thr, Phi = y
    bg = bgC(a)
    pd = bg["pd"]
    chi = vp + pd * al
    th = vp / pd
    G = -k * k * (KB * Ev + (2 - KB) * chi) / (a * a * bg["rm"])
    d = (1 + bg["w"]) * gam / (pd * bg["c2"]) + G
    Pi = bg["c2"] * (d - G)
    # Poisson residual (constraint meter; not enforced in nonlinear system)
    H = bg["H"]
    pois = ((k * k / (a * a)) * Phi
            + 0.5 * (bg["rm"] * d + bg["rr"] * dr)
            + 1.5 * H * ((1 + bg["w"]) * bg["rm"] * th + (4 / 3) * bg["rr"] * thr))
    return {"delta": d, "theta": th, "chi": chi, "G": G, "Pi": Pi,
            "gam_over_Z0": gam / Z0, "poisson_res": pois,
            "delta_r": dr, "Phi": Phi}


def integrate(k, a_i, a_f, shift_q, fy_mode, npts=400, rtol=1e-8):
    y0, y0_fluid = ics_field(a_i, k)
    sol = solve_ivp(rhs_nl, [math.log(a_i), math.log(a_f)], y0,
                    args=(k, shift_q, fy_mode), method="Radau",
                    rtol=rtol, atol=1e-30, dense_output=False,
                    t_eval=np.linspace(math.log(a_i), math.log(a_f), npts))
    return sol, y0_fluid


# ------------------------------------------------------- production harness
KSCAN = [0.15, 0.3, 1.0, 3.0, 10.0]     # crossing k values from the saturation rung
KCTRL = 0.1                              # control: never crosses in linear theory
FY_MODES = ["lin", "interp", "cubic"]


def run_one(k, shift_q, fy_mode, a_i=3e-4, a_f=0.3, npts=600, rtol=1e-8):
    """integrate one (k, variant); classify the endpoint."""
    sol, y0f = integrate(k, a_i, a_f, shift_q, fy_mode, npts=npts, rtol=rtol)
    n = len(sol.t)
    a_end = math.exp(sol.t[-1])
    series = []
    dmax, gmax, gmin = 0.0, -1e300, 1e300
    a_d1 = None
    sign_reversals = 0
    last_g = None
    for j in range(n):
        a = math.exp(sol.t[j])
        dg = diagnostics(sol.y[:, j], a, k)
        series.append({
            "a": a, "delta": dg["delta"], "gam_over_Z0": dg["gam_over_Z0"],
            "chi": dg["chi"], "G": dg["G"], "poisson_res": dg["poisson_res"],
            "theta": dg["theta"], "Phi": dg["Phi"],
        })
        dmax = max(dmax, abs(dg["delta"]))
        gmax = max(gmax, dg["gam_over_Z0"])
        gmin = min(gmin, dg["gam_over_Z0"])
        if a_d1 is None and abs(dg["delta"]) >= 1.0:
            a_d1 = a
        if last_g is not None and dg["gam_over_Z0"] * last_g < 0:
            sign_reversals += 1
        last_g = dg["gam_over_Z0"]
    dg_end = diagnostics(sol.y[:, -1], a_end, k)
    completed = a_end > 0.99 * a_f
    # endpoint classification
    if completed and sign_reversals >= 2 and dmax < 1e3:
        endpoint = "oscillates/saturates"
    elif completed and abs(dg_end["delta"]) < 10 * dmax and dmax < 1e6:
        endpoint = "completed-large-amplitude"
    elif completed:
        endpoint = "completed"
    elif not sol.success and abs(dg_end["gam_over_Z0"]) > 1.0:
        endpoint = "runaway-stiff-coefficients"
    elif not sol.success:
        endpoint = "integration-failed-early"
    else:
        endpoint = "incomplete"
    return {
        "k": k, "shift_q": shift_q, "fy_mode": fy_mode, "success": sol.success,
        "message": sol.message, "nfev": sol.nfev, "n_points": n,
        "a_end": a_end, "completed_to_af": completed,
        "endpoint": endpoint, "delta_max_abs": dmax,
        "gam_over_Z0_max": gmax, "gam_over_Z0_min": gmin,
        "gam_sign_reversals": sign_reversals, "a_first_delta1": a_d1,
        "end_state": {"delta": dg_end["delta"], "gam_over_Z0": dg_end["gam_over_Z0"],
                      "chi": dg_end["chi"], "poisson_res": dg_end["poisson_res"]},
        "series": series,
    }


def regression(k=1.0, a_i=3e-4, a_f=3e-3):
    """linear-limit check: shift off + fy=lin must reproduce two_species."""
    sol, y0f = integrate(k, a_i, a_f, shift_q=False, fy_mode="lin", npts=200)
    # reference: corpus linear system, same ICs
    ref = solve_ivp(ts.rhs, [math.log(a_i), math.log(a_f)], y0f,
                    args=(k, BGr), jac=ts.jac, method="Radau",
                    rtol=1e-8, atol=1e-30,
                    t_eval=sol.t)
    rows = []
    for j in range(0, len(sol.t), 20):
        a = math.exp(sol.t[j])
        dg = diagnostics(sol.y[:, j], a, k)
        dref = ref.y[0][j]
        rows.append({"a": a, "delta_field": dg["delta"], "delta_ref": dref,
                     "theta_field": dg["theta"], "theta_ref": ref.y[1][j],
                     "E_field": sol.y[3][j], "E_ref": ref.y[2][j],
                     "rel_err_delta": abs(dg["delta"] - dref) / max(abs(dref), 1e-300)})
    worst = max(r["rel_err_delta"] for r in rows[1:])
    return {"k": k, "worst_rel_err_delta": worst, "rows": rows,
            "sol_success": sol.success, "ref_success": ref.success}


def _work(task):
    k, shift_q, fy_mode = task
    try:
        r = run_one(k, shift_q, fy_mode)
    except Exception as e:
        r = {"k": k, "shift_q": shift_q, "fy_mode": fy_mode,
             "endpoint": "exception", "message": repr(e)}
    return task, r


def main():
    from multiprocessing import Pool
    results = {"conventions": {
        "vertex": "w0=1e-7 r=3e-3 KB=0.5 Q0=0.1 lambda_s=1",
        "H0": H0, "OMM": OMM, "ORAD": base.ORAD, "K2": K2, "Z0": Z0,
        "A0_invMpc": A0, "S_Y": S_Y, "a_range": [3e-4, 0.3],
        "solver": "Radau rtol=1e-8 atol=1e-30, ln-a time",
        "approximation_class": "exact-in-(Q,Y) mean-field; single-mode; "
                               "no mode coupling; no background backreaction",
    }}
    # regression first (cheap, decisive about the linear limit)
    print("regression k=1 ...", flush=True)
    reg = regression()
    print(f"  worst rel err delta (linear limit): {reg['worst_rel_err_delta']:.3e}",
          flush=True)
    results["regression"] = {kk: vv for kk, vv in reg.items() if kk != "rows"}
    results["regression"]["rows_sample"] = reg["rows"][:5]
    OUT.write_text(json.dumps(results, indent=1, default=float))

    tasks = []
    for k in KSCAN + [KCTRL]:
        for fy in FY_MODES:
            tasks.append((k, True, fy))
        tasks.append((k, False, "lin"))      # linear-limit control
    print(f"{len(tasks)} integrations on 10 workers ...", flush=True)
    results["runs"] = {}
    with Pool(10) as p:
        for task, r in p.imap_unordered(_work, tasks):
            k, sq, fy = task
            tag = f"k{k}_shift{int(sq)}_{fy}"
            results["runs"][tag] = r
            print(f"  {tag}: endpoint={r.get('endpoint')} a_end="
                  f"{r.get('a_end', float('nan')):.3e} gamZ0max="
                  f"{r.get('gam_over_Z0_max', float('nan')):.3e}", flush=True)
            OUT.write_text(json.dumps(results, indent=1, default=float))
    OUT.write_text(json.dumps(results, indent=1, default=float))
    print("written", OUT, flush=True)


if __name__ == "__main__":
    main()

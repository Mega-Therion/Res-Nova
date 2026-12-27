#!/usr/bin/env python3
"""Chi-sector saturation anatomy: WHERE and WHEN does the early-time
instability (PRs #519/#521) drive the physical two-species system
nonlinear?

PR #521 showed the transient instability survives the real system
(AeST + radiation + dynamical Phi, lambda_s=1) with ~10^25-10^26
attractor amplification at k=10. This rung answers the follow-up:
evolve the corpus' OWN adiabatic ICs (ts.ics — the slaved leading-
balance state, chi~0 at a=3e-4) through the instability and measure
which variable crosses its nonlinear threshold first, at what a,
for which k.

Because the system is linear, one integration at Phi0=-1e-5 gives all
amplification factors; absolute crossings scale with seed as
Delta ln a = ln(seed ratio)/g_eff — reported per k.

Nonlinear thresholds (estimates, documented):
  delta, delta_r, Pi_eff : |.| >= 1   (fractional density contrast)
  Phi                    : |.| >= 0.1 (metric potential; 1 = order-unity)
  theta+alpha (= chi/phib): |.| >= 0.1, 1  (fractional vector-sector perturbation;
                          chi ~ d(phib), so theta+alpha ~ O(1) is the
                          K(Q) Taylor-expansion breakdown scale)
  v/c = k*theta/a         : >= 0.1, 1  (peculiar velocity / c)
  |G|                    : >= 1       (effective source correction O(1))
  |E|/H                  : >= 1       (alpha changing O(1) per e-fold)

Also: driver diagnostics K_Q/H, k^2/(a^2 H^2), c_s^2, w at window mids —
why the instability shuts off when it does.

Spot check: for k=10, window [1e-3,3e-3] also integrate the 7x7
propagator U and compare its dominant right eigenvector with the
trajectory direction y(a_end)/|y(a_end)| (should align after one
window of dominance).

Output: KQ_FLRW_EARLY_SATURATION.json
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

OUT = HERE / "KQ_FLRW_EARLY_SATURATION.json"

# ---- res-nova conventions, same patching as kq_flrw_early_twospecies ----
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

BG = ts.BG(3e-3)
A_LO, A_HI = 3e-4, 0.3
KGRID = [0.01, 0.05, 0.1, 0.3, 1.0, 3.0, 10.0]
KCRIT_GRID = [0.1, 0.15, 0.2, 0.25, 0.3]   # bracket the delta=1 boundary
NPTS = 800
YNAMES = ["delta", "theta", "E", "alpha", "delta_r", "theta_r", "Phi"]

# threshold definitions -> (function of (y,a,k,bg), label)
def thresholds(y, a, k, bg):
    d, th, Ev, al, dr, thr, Phi = y
    Hh = ts.H(a)
    rm = ts.RHO_M0 / a**3
    c2, w = bg.c2(a), bg.w(a)
    pd = bg.pd(a)
    chi = pd * (th + al)
    G = -k * k * (ts.KB * Ev + (2 - ts.KB) * chi) / (a * a * rm)
    Pi = c2 * (d - G)
    return {
        "delta": abs(d), "delta_r": abs(dr), "Phi": abs(Phi),
        "chi_over_phib": abs(th + al),          # chi/phibdot = th+al
        "v_over_c_m": k * abs(th) / a,          # k*theta/a ~ v/c
        "v_over_c_r": k * abs(thr) / a,
        "G": abs(G), "Pi_eff": abs(Pi),
        "E_over_H": abs(Ev) / Hh,
    }

THRESH = {  # label -> [levels]
    "delta": [1.0], "delta_r": [1.0], "Phi": [0.1, 1.0],
    "chi_over_phib": [0.1, 1.0], "v_over_c_m": [0.1, 1.0],
    "v_over_c_r": [0.1, 1.0], "G": [1.0], "Pi_eff": [1.0],
    "E_over_H": [1.0],
}


def crossings(a_grid, series):
    """series: {label: array}. Return {label: {level: a_first_cross or None}}."""
    out = {}
    for lab, arr in series.items():
        out[lab] = {}
        for lev in THRESH[lab]:
            hit = None
            for i in range(1, len(a_grid)):
                if abs(arr[i]) >= lev and abs(arr[i - 1]) < lev:
                    # linear interp in ln a
                    f = (lev - abs(arr[i - 1])) / (abs(arr[i]) - abs(arr[i - 1]) + 1e-300)
                    hit = math.exp(math.log(a_grid[i - 1]) +
                                   f * (math.log(a_grid[i]) - math.log(a_grid[i - 1])))
                    break
            out[lab][f"{lev:g}"] = hit
    return out


def run_trajectory(k):
    y0 = np.array(ts.ics(A_LO, BG, Phi0=-1e-5), dtype=float)
    a_grid = np.exp(np.linspace(math.log(A_LO), math.log(A_HI), NPTS))
    sol = solve_ivp(ts.rhs, [math.log(A_LO), math.log(A_HI)], y0,
                    args=(k, BG), jac=ts.jac, method="LSODA",
                    rtol=1e-8, atol=1e-11, t_eval=np.log(a_grid),
                    dense_output=False)
    rec = {"success": bool(sol.success), "nfev": int(sol.nfev),
           "y0": {n: float(v) for n, v in zip(YNAMES, y0)}}
    if not sol.success:
        rec["message"] = sol.message
        return rec, None, None
    Y = sol.y.T  # (NPTS, 7) at t_eval points = ln(a_grid)
    # per-variable stats
    stats = {}
    for i, n in enumerate(YNAMES):
        col = np.abs(Y[:, i])
        j = int(np.argmax(col))
        stats[n] = {"max_abs": float(col[j]), "a_at_max": float(a_grid[j]),
                    "y0_abs": float(abs(y0[i])),
                    "amp_vs_y0": float(col[j] / abs(y0[i])) if y0[i] != 0 else None}
    # threshold series + crossings
    series = {lab: np.array([thresholds(Y[i], a_grid[i], k, BG)[lab]
                             for i in range(len(a_grid))])
              for lab in THRESH}
    rec["component_stats"] = stats
    # seed-independent critical amplitude: delta_max scales linearly
    # with the seed; critical |Phi0| for delta->1 is 1e-5/max|delta|
    stats["delta"]["phi_crit_for_delta1"] = (
        1e-5 / stats["delta"]["max_abs"] if stats["delta"]["max_abs"] > 0
        else None)
    rec["crossings"] = crossings(a_grid, series)
    # effective growing direction per window (trajectory-aligned)
    wins = [(3e-4, 1e-3), (1e-3, 3e-3), (3e-3, 1e-2), (1e-2, 3e-2), (3e-2, 3e-1)]
    dirs = {}
    for (a0, a1) in wins:
        i0 = int(np.searchsorted(a_grid, a0))
        i1 = int(np.searchsorted(a_grid, a1)) - 1
        if i1 <= i0:
            continue
        yend = Y[i1]
        nrm = np.linalg.norm(yend)
        dirs[f"{a0:g}-{a1:g}"] = {
            "a_end": float(a_grid[i1]),
            "weights": {n: float(abs(yend[i]) / nrm)
                        for i, n in enumerate(YNAMES)},
            "log10_maxabs": float(np.log10(max(np.max(np.abs(Y[i0:i1+1])), 1e-300)))}
    rec["window_directions"] = dirs
    # amplification of the state norm
    n0 = np.linalg.norm(y0)
    nmax = np.max(np.linalg.norm(Y, axis=1))
    rec["state_norm"] = {"y0": float(n0), "max": float(nmax),
                         "ln_amp": float(math.log(nmax / n0))}
    return rec, Y, a_grid


def eigen_spotcheck(k=10.0, a0=1e-3, a1=3e-3):
    """Dominant eigenpair of the window propagator U; compare with the
    trajectory direction at a1 from run_trajectory."""
    Z7 = np.zeros(7); I7 = np.eye(7)

    def J7(lna):
        return ts.jac(lna, Z7, k, BG)

    def rhs49(lna, y):
        return (J7(lna) @ y.reshape(7, 7)).ravel()

    def jac49(lna, y):
        return np.kron(J7(lna), I7)

    sol = solve_ivp(rhs49, [math.log(a0), math.log(a1)], I7.ravel(),
                    method="LSODA", jac=jac49, rtol=1e-8, atol=1e-10)
    U = sol.y[:, -1].reshape(7, 7)
    mu, V = np.linalg.eig(U)
    i = int(np.argmax(np.abs(mu)))
    v = V[:, i]
    # left eigenvector: eigvec of U^H for conj(mu)
    muL, W = np.linalg.eig(U.conj().T)
    j = int(np.argmin(np.abs(muL - np.conj(mu[i]))))
    w = W[:, j]
    out = {
        "k": k, "window": f"{a0:g}-{a1:g}",
        "mu": {"abs": float(abs(mu[i])),
               "g": float(math.log(abs(mu[i])) / math.log(a1 / a0)),
               "nu": float(math.atan2(mu[i].imag, mu[i].real) / math.log(a1 / a0))},
        "right_weights": {n: float(abs(v[q]) / np.linalg.norm(v))
                          for q, n in enumerate(YNAMES)},
        "left_weights": {n: float(abs(w[q]) / np.linalg.norm(w))
                         for q, n in enumerate(YNAMES)},
    }
    # excitation overlap: y0 at a0 is NOT ts.ics (that's at 3e-4); use the
    # propagated state — caller supplies it. Here we just return eigen-data.
    return out, U


def window1_overlap(k, a0=3e-4, a1=1e-3):
    """Project the physical adiabatic ICs (ts.ics at a0) onto the dominant
    left eigenvector of the FIRST window propagator U([a0,a1]).
    Returns overlap |w^H y0n| and projected amplitude |w^H y0|/|w|."""
    Z7 = np.zeros(7); I7 = np.eye(7)

    def J7(lna):
        return ts.jac(lna, Z7, k, BG)

    sol = solve_ivp(lambda l, y: (J7(l) @ y.reshape(7, 7)).ravel(),
                    [math.log(a0), math.log(a1)], I7.ravel(),
                    jac=lambda l, y: np.kron(J7(l), I7),
                    method="LSODA", rtol=1e-8, atol=1e-10)
    U = sol.y[:, -1].reshape(7, 7)
    mu, V = np.linalg.eig(U)
    i = int(np.argmax(np.abs(mu)))
    muL, W = np.linalg.eig(U.conj().T)
    j = int(np.argmin(np.abs(muL - np.conj(mu[i]))))
    w = W[:, j]
    y0 = np.array(ts.ics(a0, BG, Phi0=-1e-5), dtype=float)
    wn, y0n = w / np.linalg.norm(w), y0 / np.linalg.norm(y0)
    return {
        "k": k, "window": f"{a0:g}-{a1:g}",
        "dominant_g": float(math.log(abs(mu[i])) / math.log(a1 / a0)),
        "overlap": float(abs(np.vdot(wn, y0n))),
        "proj_amp": float(abs(np.vdot(w, y0)) / np.linalg.norm(w)),
        "y0_norm": float(np.linalg.norm(y0)),
        "left_weights": {n: float(abs(w[q]) / np.linalg.norm(w))
                         for q, n in enumerate(YNAMES)},
    }


def cdm_control(k):
    """Same ICs/trajectory on the cdm=True skeleton (E=alpha=0 enforced):
    isolates the instability to the AeST scalar/vector sector."""
    BGc = ts.BG(3e-3, cdm=True)
    y0 = np.array(ts.ics(A_LO, BGc, Phi0=-1e-5), dtype=float)
    ags = np.exp(np.linspace(math.log(A_LO), math.log(A_HI), NPTS))
    sol = solve_ivp(ts.rhs, [math.log(A_LO), math.log(A_HI)], y0,
                    args=(k, BGc), jac=ts.jac, method="LSODA",
                    rtol=1e-8, atol=1e-11, t_eval=np.log(ags))
    Y = sol.y.T
    d = np.abs(Y[:, 0])
    j = int(np.argmax(d))
    cross = None
    for i in range(1, len(ags)):
        if d[i] >= 1.0 and d[i - 1] < 1.0:
            f = (1.0 - d[i - 1]) / (d[i] - d[i - 1] + 1e-300)
            cross = float(math.exp(math.log(ags[i - 1]) +
                                   f * (math.log(ags[i]) - math.log(ags[i - 1]))))
            break
    return {"k": k, "success": bool(sol.success),
            "max_abs_delta": float(d[j]), "a_at_max": float(ags[j]),
            "delta1_crossing": cross,
            "max_abs_Phi": float(np.max(np.abs(Y[:, 6])))}


def drivers():
    """K_Q/H, k^2/(a^2H^2), c_s^2, w at window mids."""
    wins = [(3e-4, 1e-3), (1e-3, 3e-3), (3e-3, 1e-2), (1e-2, 3e-2), (3e-2, 1e-1)]
    rows = []
    for (a0, a1) in wins:
        am = math.sqrt(a0 * a1)
        Hh = ts.H(am)
        rows.append({
            "window": f"{a0:g}-{a1:g}", "a_mid": am,
            "H": Hh, "K_Q_over_H": float(BG.KQ(am) / Hh),
            "c_s2": BG.c2(am), "w": BG.w(am),
            "K_Q": BG.KQ(am),
            "k2_over_a2H2_at_k1": float(1.0 / (am * am * Hh * Hh)),
            "phibdot": BG.pd(am)})
    return rows


def main():
    results = {"conventions": {
        "system": "two_species_corrected_2026-10-21.py, globals patched "
                  "to res-nova (same as KQ_FLRW_EARLY_TWOSPECIES)",
        "vertex": f"W0={ts.W0}, r=3e-3, K_B={ts.KB}, Q0={ts.Q0}, "
                  f"lambda_s={ts.LAM_S}",
        "ICs": "ts.ics(a=3e-4, Phi0=-1e-5) — corpus slaved leading-balance "
               "adiabatic state (chi~0 at entry)",
        "integration": f"LSODA rtol 1e-8, a in [{A_LO},{A_HI}], "
                       f"{NPTS} log-spaced samples",
        "thresholds": {k: v for k, v in THRESH.items()},
        "note": "linear system — crossings scale with seed as "
                "dln a = ln(seed ratio)/g_eff"}}
    traj = {}
    for k in KGRID:
        print(f"k={k}", flush=True)
        rec, Y, a_grid = run_trajectory(k)
        traj[f"{k:g}"] = rec
        if rec.get("success"):
            # earliest crossing among all thresholds
            early = {}
            for lab, levs in rec["crossings"].items():
                for lev, a in levs.items():
                    if a is not None:
                        early.setdefault(lab, {})[lev] = a
            rec["first_nonlinear"] = min(
                (a for levs in early.values() for a in levs.values()),
                default=None)
    results["trajectories"] = traj

    # critical-wavenumber bracket: delta_max and delta=1 crossing
    kcrit = {}
    for k in KCRIT_GRID:
        print(f"kcrit k={k}", flush=True)
        rec, _, _ = run_trajectory(k)
        kcrit[f"{k:g}"] = {
            "success": rec.get("success"),
            "max_abs_delta": rec["component_stats"]["delta"]["max_abs"],
            "a_at_max": rec["component_stats"]["delta"]["a_at_max"],
            "phi_crit_for_delta1":
                rec["component_stats"]["delta"]["phi_crit_for_delta1"],
            "delta1_crossing": rec["crossings"]["delta"]["1"]}
    results["kcrit"] = kcrit

    print("eigen spot-check k=10 [1e-3,3e-3]", flush=True)
    eig, U = eigen_spotcheck()
    results["eigen_spotcheck"] = eig

    # excitation anatomy: adiabatic ICs vs window-1 dominant left eigenvector
    overlaps = {}
    for k in (1.0, 10.0):
        print(f"overlap k={k}", flush=True)
        overlaps[f"{k:g}"] = window1_overlap(k)
    results["ic_overlaps"] = overlaps

    # cdm skeleton control: instability must live in the (E,alpha) sector
    cdm = {}
    for k in (1.0, 10.0):
        print(f"cdm k={k}", flush=True)
        cdm[f"{k:g}"] = cdm_control(k)
    results["cdm_control"] = cdm

    results["drivers"] = drivers()
    OUT.write_text(json.dumps(results, indent=1, default=float))
    print("\nwrote", OUT)


if __name__ == "__main__":
    main()

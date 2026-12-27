#!/usr/bin/env python3
"""Dump the 7-dof two-species trajectory with nonlinear-vertex diagnostics.

Replicates the patching of res-nova/04_cosmology/kq_flrw_early_saturation.py
(vertex w0=1e-7, r=3e-3, K_B=0.5, Q0=0.1, lambda_s=1, res-nova background)
and records, on a log grid in a, every quantity needed to estimate where
each candidate nonlinear vertex reaches O(0.1-1) of the linear terms:

  chi   = phibdot*(theta+alpha)          [SZ chi]
  gam   = phibdot*c2*(delta-G)/(1+w)     [= delta Q = dphi_dot - phibdot Psi, the K(Q) expansion variable]
  G     = -k^2 (K_B E + (2-K_B) chi)/(a^2 rho_m)
  Pi    = c2 (delta - G)
  sqY   ~ k*|chi|/a                      [sqrt(Y) ~ physical grad chi; Y = (d_i chi)^2/a^2]
  KQQ, KQQQ, KQQQQ at background Qbar(a) [Cosh: 2K2 cosh Z, 2K2/Z0 sinh Z, 2K2/Z0^2 cosh Z]
  vertex ratios:
    R_K3   = (K_QQQ/6) gam^3 / ((K_QQ/2) gam^2) = gam*KQQQ/(3*KQQ)   [cubic vs quadratic K(Q) in L]
    R_KQ   = (K_QQ gam chi)/(K_Q chi) = gam*KQQ/K_Q                [nonlin drive vs linear drive in vector eq]
    R_Y3   = cM*sqY / ((2-KB)(1+ls))  with cM = 2 ls/(3(1+ls) a0)  [|Y|^3/2 MOND vertex vs linear Y]
    R_d2   ~ delta^2 proxy: |delta*G| vs |G| etc. (matter-sector diagnostics)
"""
import importlib.util
import json
import math
import sys
from pathlib import Path

import numpy as np
from scipy.integrate import solve_ivp

HERE = Path("/home/mega/Chyren/res-nova/04_cosmology")
sys.path.insert(0, str(HERE))
import kq_flrw_dispersion as base

CMB = Path("/home/mega/Chyren/chyren/research/Research_and_Data/"
           "05_Scripts_and_Tools/02_cosmology_cmb_and_chi_field/cmb_aest")
spec = importlib.util.spec_from_file_location(
    "ts", str(CMB / "two_species_corrected_2026-10-21.py"))
ts = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ts)

H0 = base.H0
W0, R_PAR = 1e-7, 3e-3
ts.W0 = W0
ts.KB = base.KB          # 0.5
ts.Q0 = base.Q0          # 0.1
ts.H0 = H0
ts.OM_M = base.OMM
ts.OM_L = base.OL
ts.OM_R = base.ORAD
ts.RHO_R0 = 3 * H0 * H0 * base.ORAD
ts.RHO_M0 = 3 * H0 * H0 * base.OMM
ts.LAM_S = 1.0

BG = ts.BG(R_PAR)
A_LO, A_HI = 3e-4, 0.3
NPTS = 1500

# ---- Cosh K(Q) constants at this vertex ----
KB, Q0, LS = ts.KB, ts.Q0, ts.LAM_S
mu = math.sqrt(3 * H0 * H0 * base.OMM / (2 * W0 * (2 - KB)))
K2 = mu * mu * (2 - KB) / (2 * Q0 * Q0)
Z0 = R_PAR * Q0
A_COSH = 2 * W0 / R_PAR
# MOND a0 in Mpc^-1: a0 = 1.2e-10 m/s^2 -> /c^2 -> *Mpc ; ~ H0/5.7
A0 = 1.2e-10 / (299792458.0**2) * 3.085677581e22   # Mpc^-1
cM = 2 * LS / (3 * (1 + LS) * A0)                  # |Y|^3/2 coefficient in F (times (2-KB) handled below)


def kderivs(a):
    """K_Q, K_QQ, K_QQQ, K_QQQQ of the Cosh at background Z(a)."""
    Z = math.asinh(A_COSH / a**3)
    ch, sh = math.cosh(Z), math.sinh(Z)
    KQ = 2 * K2 * Z0 * sh
    KQQ = 2 * K2 * ch
    KQQQ = 2 * K2 / Z0 * sh
    KQQQQ = 2 * K2 / Z0**2 * ch
    return Z, KQ, KQQ, KQQQ, KQQQQ


def diag(y, a, k):
    d, th, Ev, al, dr, thr, Phi = y
    Hh = ts.H(a)
    rm = ts.RHO_M0 / a**3
    rr = ts.RHO_R0 / a**4
    c2, w = BG.c2(a), BG.w(a)
    pd = BG.pd(a)
    chi = pd * (th + al)
    G = -k * k * (KB * Ev + (2 - KB) * chi) / (a * a * rm)
    Pi = c2 * (d - G)
    gam = pd * Pi / (1 + w)                    # = delta Q (linear)
    sqY = k * abs(chi) / a                     # sqrt(Y) ~ |grad chi|/a  [order-unity]
    Z, KQ, KQQ, KQQQ, KQQQQ = kderivs(a)
    # vertex ratios (nonlinear piece / linear piece, same equation)
    R_K3 = abs(KQQQ * gam**3 / 6.0) / abs(KQQ * gam**2 / 2.0) if gam else 0.0
    # vector-eq drive: linear K_Q chi vs K_QQ gam chi (from K(Q) expansion)
    R_KQ = abs(KQQ * gam) / abs(KQ) if KQ else 0.0
    # |Y|^3/2 MOND vertex vs linear (2-KB)(1+ls) Y term  [F-part only; (2-KB)Y is separate]
    R_Y3 = cM * sqY / ((2 - KB) * LS) if sqY else 0.0
    # vs the TOTAL linear Y coefficient (2-KB)(1+ls): same thing; also vs (2-KB) alone:
    R_Y3b = cM * sqY / (2 - KB) if sqY else 0.0
    return {
        "a": a, "H": Hh, "Z": Z, "KQ": KQ, "KQQ": KQQ, "KQQQ": KQQQ,
        "delta": d, "theta": th, "E": Ev, "alpha": al,
        "delta_r": dr, "theta_r": thr, "Phi": Phi,
        "chi": chi, "theta_plus_alpha": th + al, "gam": gam, "G": G, "Pi": Pi,
        "sqY": sqY, "c2": c2, "w": w, "phibdot": pd,
        "v_over_c_m": k * th / a, "v_over_c_r": k * thr / a,
        "E_over_H": abs(Ev) / Hh,
        "R_K3": R_K3, "R_KQ": R_KQ, "R_Y3": R_Y3, "R_Y3b": R_Y3b,
        "KQQ_over_H": KQQ / Hh,
    }


def run(k):
    y0 = np.array(ts.ics(A_LO, BG, Phi0=-1e-5), dtype=float)
    a_grid = np.exp(np.linspace(math.log(A_LO), math.log(A_HI), NPTS))
    sol = solve_ivp(ts.rhs, [math.log(A_LO), math.log(A_HI)], y0,
                    args=(k, BG), jac=ts.jac, method="LSODA",
                    rtol=1e-8, atol=1e-11, t_eval=np.log(a_grid))
    rows = []
    if not sol.success:
        return {"k": k, "success": False, "message": sol.message}, []
    for i, a in enumerate(a_grid):
        rows.append(diag(sol.y[:, i], a, k))
    return {"k": k, "success": True, "nfev": int(sol.nfev)}, rows


def first_cross(rows, field, levels):
    out = {}
    for lev in levels:
        hit = None
        for i in range(1, len(rows)):
            if abs(rows[i][field]) >= lev and abs(rows[i - 1][field]) < lev:
                f = (lev - abs(rows[i - 1][field])) / (
                    abs(rows[i][field]) - abs(rows[i - 1][field]) + 1e-300)
                la = math.log(rows[i - 1]["a"]) + f * (
                    math.log(rows[i]["a"]) - math.log(rows[i - 1]["a"]))
                hit = math.exp(la)
                break
        out[str(lev)] = hit
    return out


def main():
    ks = [float(x) for x in sys.argv[1:]] or [0.15, 0.3, 1.0, 3.0, 10.0]
    allout = {"conventions": {
        "vertex": f"w0={W0}, r={R_PAR}, K_B={KB}, Q0={Q0}, lambda_s={LS}",
        "K2": K2, "Z0_Mpc-1": Z0, "A_cosh": A_COSH, "mu_inv_Mpc": 1 / mu,
        "a0_Mpc-1": A0, "cM_Mpc": cM,
        "note": "gam = delta Q = dphi_dot - phibdot Psi (linear-order delta Q); "
                "sqY ~ k|chi|/a is sqrt(Y) up to O(1)"},
        "runs": {}}
    for k in ks:
        print(f"k={k}", flush=True)
        meta, rows = run(k)
        if not rows:
            allout["runs"][f"{k:g}"] = meta
            continue
        # crossing table for key diagnostics
        keys = {
            "delta": [1.0], "G": [1.0], "chi": [1e-6, 1e-5, 1e-4, 1e-3],
            "theta_plus_alpha": [1e-4, 1e-3, 1e-2, 1e-1, 1.0],
            "gam": [1e-4, 3e-4, 1e-3, 3e-3],
            "sqY": [1e-4, 3e-4, 1e-3],
            "R_K3": [0.1, 1.0], "R_KQ": [0.1, 1.0],
            "R_Y3": [0.1, 1.0], "v_over_c_m": [0.1, 1.0],
            "Phi": [0.1, 1.0], "E_over_H": [1.0],
        }
        rec = {"meta": meta,
               "crossings": {f: first_cross(rows, f, lv) for f, lv in keys.items()},
               "samples": []}
        # sparse samples for inspection
        for i in range(0, len(rows), 100):
            r = dict(rows[i])
            for kk in ("delta", "theta", "E", "alpha", "delta_r", "Phi",
                       "chi", "gam", "G", "sqY", "theta_plus_alpha",
                       "R_K3", "R_KQ", "R_Y3", "v_over_c_m", "E_over_H"):
                r[kk] = float(r[kk])
            rec["samples"].append(r)
        allout["runs"][f"{k:g}"] = rec
        print(f"  done nfev={meta.get('nfev')}", flush=True)
    out = HERE / "KQ_FLRW_EARLY_NONLINEAR_TRACK.json"
    out.write_text(json.dumps(allout, indent=1, default=float))
    print("wrote", out)


if __name__ == "__main__":
    main()

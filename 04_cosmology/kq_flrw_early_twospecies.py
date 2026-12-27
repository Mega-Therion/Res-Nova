#!/usr/bin/env python3
"""Chi-sector adjudication, leg 1: does the early-time instability / growing
mode survive the PHYSICAL two-species system (AeST matter + radiation +
dynamical Phi)?

PR #519 (KQ_FLRW_EARLY) found the single-species Poisson-closure toy has a
transient instability at a~1e-3-3e-3 (k>~0.05, up to +25/e-fold) plus a
persistent low-k growing mode. Both could be artifacts of the toy closure
(AeST = only matter source, algebraic Psi = -delta/2P, no radiation).

This rung runs the SAME finite-time-propagator method on the corpus'
two-species system — cmb_aest/two_species_corrected_2026-10-21.py — which
has radiation as a real species, both species sourcing the potentials, and
Phi evolved by the momentum constraint (no algebraic Poisson). The system
is linear (verified: jac y-independent), so the 7x7 state-transition
matrix integrates exactly as in kq_flrw_dispersion_early.py:

    dPhi/d ln a = J(k, ln a) Phi,   J = ts.jac (7x7, exact for linear rhs)

    U_j = Phi_j(a_{j+1})  ->  exponents g = ln|mu|/dln a, nu = arg(mu)/dln a

Configurations (globals patched to res-nova conventions):
  FULL   : OM_R = res-nova radiation — physical two-species
  NORAD  : OM_R -> 1e-12           — radiation decoupled (isolation test)
  (lambda_s = 1 throughout — the physical sector; FY term present in dE)

Background: ts.BG(r) with W0 = 1e-7, r = 3e-3 (the w1e-7_r3e-3 candidate
vertex). Note ts.w(a) is the EXACT cosh form vs res-nova's large-Z
asymptote — identical at a << 0.1 where z is large.

k grid focuses on the instability region: {0.01, 0.05, 0.1, 0.3, 1, 3, 10}.
Windows identical to KQ_FLRW_EARLY: [3e-4,1e-3],[1e-3,3e-3],[3e-3,1e-2],
[1e-2,3e-2],[3e-2,1e-1].

Output: KQ_FLRW_EARLY_TWOSPECIES.json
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

OUT = HERE / "KQ_FLRW_EARLY_TWOSPECIES.json"

# ---- res-nova background conventions, patched into the corpus module ----
H0 = base.H0
OMM, ORAD, OL = base.OMM, base.ORAD, base.OL
ts.W0 = 1e-7            # w0 of the candidate vertex
# ts.KB already 0.1 -> set 0.5; ts.Q0 already 0.1
ts.KB = base.KB
ts.Q0 = base.Q0
ts.H0 = H0
ts.OM_M = OMM
ts.OM_L = OL

WINDOWS = [(3e-4, 1e-3), (1e-3, 3e-3), (3e-3, 1e-2), (1e-2, 3e-2), (3e-2, 0.1)]
KGRID = [0.01, 0.05, 0.1, 0.3, 1.0, 3.0, 10.0]
R_VERTEX = 3e-3
LAM_S = 1.0
I7 = np.eye(7)
Z7 = np.zeros(7)


def make_rhs_factory(bg, om_r):
    """Patch radiation density, return nothing — globals are read live."""
    ts.OM_R = om_r
    ts.RHO_R0 = 3 * H0 * H0 * om_r
    ts.RHO_M0 = 3 * H0 * H0 * OMM


def jac7(lna, k, bg):
    return ts.jac(lna, Z7, k, bg)


def rhs49(lna, phi_flat, k, bg):
    J = jac7(lna, k, bg)
    Phi = phi_flat.reshape(7, 7)
    return (J @ Phi).ravel()


def jac49(lna, phi_flat, k, bg):
    return np.kron(jac7(lna, k, bg), I7)


def exponents(U, dln):
    mu = np.linalg.eigvals(U.astype(complex))
    out = []
    for m in mu:
        g = math.log(abs(m)) / dln if abs(m) > 0 else -np.inf
        nu = math.atan2(m.imag, m.real) / dln
        out.append({"mu_abs": float(abs(m)), "growth_per_efold": float(g),
                    "phase_per_efold": float(nu)})
    out.sort(key=lambda d: -d["growth_per_efold"])
    return out


def run_config(tag, om_r):
    make_rhs_factory(None, om_r)
    ts.LAM_S = LAM_S
    bg = ts.BG(R_VERTEX)
    rec = {"Omega_r": om_r, "k": {}}
    print(f"--- config {tag}: OM_R={om_r:.2e} ---", flush=True)
    for k in KGRID:
        krec = {"windows": {}}
        for (a0, a1) in WINDOWS:
            sol = solve_ivp(rhs49, [math.log(a0), math.log(a1)],
                            np.eye(7).ravel(), args=(k, bg), method="LSODA",
                            jac=jac49, rtol=1e-7, atol=1e-9)
            if not sol.success:
                print(f"  k={k} [{a0},{a1}] FAILED", flush=True)
                continue
            U = sol.y[:, -1].reshape(7, 7)
            krec["windows"][f"{a0:g}-{a1:g}"] = {
                "a_mid": math.sqrt(a0 * a1), "dln_a": math.log(a1 / a0),
                "exponents": exponents(U, math.log(a1 / a0)),
                "nfev": int(sol.nfev)}
        rec["k"][f"{k:g}"] = krec
        # progress: dominant growth in the worst window
        w = rec["k"][f"{k:g}"]["windows"]["0.001-0.003"]["exponents"][0]
        print(f"  k={k:5.2f}  dom[1e-3,3e-3] g={w['growth_per_efold']:+.2f} "
              f"nu={w['phase_per_efold']:+.2f}", flush=True)
    return rec


def main():
    results = {"conventions": {
        "system": "cmb_aest/two_species_corrected_2026-10-21.py — 7-var "
                  "(AeST d,th,E,al + radiation dr,thr + Phi), linear, "
                  "both species source potentials, Phi by momentum "
                  "constraint; globals patched to res-nova H0/OM/radiation",
        "vertex": f"W0={ts.W0}, r={R_VERTEX}, K_B={ts.KB}, Q0={ts.Q0}, "
                  f"lambda_s={LAM_S}",
        "method": "finite-time propagator of the 7x7 system per window "
                  "(LSODA rtol 1e-7, analytic kron jacobian); exponents "
                  "per e-fold",
        "windows": [f"{a}-{b}" for a, b in WINDOWS],
        "kgrid": KGRID}}
    results["configs"] = {}
    for tag, om_r in [("FULL", ORAD), ("NORAD", 1e-12)]:
        try:
            results["configs"][tag] = run_config(tag, om_r)
        except Exception as e:
            print(f"config {tag} FAILED: {e}", flush=True)
            results["configs"][tag] = {"error": str(e)}
        OUT.write_text(json.dumps(results, indent=1, default=float))
        print(f"checkpoint wrote {OUT}", flush=True)
    print("\nwrote", OUT)


if __name__ == "__main__":
    main()

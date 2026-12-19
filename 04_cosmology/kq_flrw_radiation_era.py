#!/usr/bin/env python3
"""Chi-sector radiation-era rung: does the early-time instability operate
BELOW matter-radiation equality?

PR #522 (KQ_FLRW_EARLY_SATURATION) found k_crit ~ 0.13 Mpc^-1 with
nonlinearity by a~0.003-0.03 for k>~0.15, but flagged the floor:
for k>~3 the onset plausibly precedes a_eq ~ 3e-4, inside the
radiation era neither previous code covered. This rung extends the
physical two-species integration (same patched
two_species_corrected_2026-10-21.py system, lambda_s=1, w1e-7_r3e-3)
from a=1e-9 through a=0.3 and resolves the LOCAL growth profile
g(a) = d ln|y| / d ln a per e-fold bin — not just window averages.

Physics note: horizon entry for mode k in radiation era is
k_phys = aH -> a_enter ~ 2.15e-6/k Mpc (H0*sqrt(OM_R) radiation
background). For k=10 that is a~2e-7 — inside the scan. Below entry
the mode is super-horizon and grows at the adiabatic rate; the
instability is a SUB-horizon phenomenon, so g(a) should show:
  super-horizon plateau -> rise at a_enter -> matter-era spike
  (a~1e-3) -> shutdown (a~0.02-0.03).

Outputs per k: component trajectories stats, delta=1 crossing,
windowed g_eff profile, horizon-entry scale.
Output: KQ_FLRW_RADIATION_ERA.json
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

OUT = HERE / "KQ_FLRW_RADIATION_ERA.json"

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
A_LO, A_HI = 1e-9, 0.3
KGRID = [0.01, 0.03, 0.1, 0.3, 1.0, 3.0, 10.0]
NPTS = 1500
YNAMES = ["delta", "theta", "E", "alpha", "delta_r", "theta_r", "Phi"]

# e-fold bins for the local growth profile
EBINS = [(1e-9, 3e-9), (3e-9, 1e-8), (1e-8, 3e-8), (3e-8, 1e-7),
         (1e-7, 3e-7), (3e-7, 1e-6), (1e-6, 3e-6), (3e-6, 1e-5),
         (1e-5, 3e-5), (3e-5, 1e-4), (1e-4, 3e-4), (3e-4, 1e-3),
         (1e-3, 3e-3), (3e-3, 1e-2), (1e-2, 3e-2), (3e-2, 3e-1)]


def horizon_entry_a(k):
    """a where k_phys = aH in pure radiation era.
    aH = H0*sqrt(ORAD)*a^-1 (Mpc^-1); setting aH = k gives a = H0*sqrt(ORAD)/k."""
    return H0 * math.sqrt(base.ORAD) / k


def run(k):
    y0 = np.array(ts.ics(A_LO, BG, Phi0=-1e-5), dtype=float)
    ags = np.exp(np.linspace(math.log(A_LO), math.log(A_HI), NPTS))
    sol = solve_ivp(ts.rhs, [math.log(A_LO), math.log(A_HI)], y0,
                    args=(k, BG), jac=ts.jac, method="LSODA",
                    rtol=1e-7, atol=1e-10, t_eval=np.log(ags))
    rec = {"success": bool(sol.success), "nfev": int(sol.nfev)}
    if not sol.success:
        rec["message"] = sol.message
        return rec
    Y = sol.y.T
    nrm = np.linalg.norm(Y, axis=1)
    # per-ebin effective growth of state norm + max|delta|
    prof = []
    for (a0, a1) in EBINS:
        i0 = int(np.searchsorted(ags, a0)); i1 = int(np.searchsorted(ags, a1)) - 1
        if i1 <= i0:
            continue
        dln = math.log(a1 / a0)
        g_n = math.log(nrm[i1] / nrm[i0]) / dln if nrm[i0] > 0 else None
        dm = np.abs(Y[:, 0])
        g_d = (math.log(dm[i1] / dm[i0]) / dln
               if dm[i0] > 0 and dm[i1] > 0 else None)
        prof.append({"window": f"{a0:g}-{a1:g}",
                     "g_state_norm": g_n,
                     "ln_amp_state": float(math.log(nrm[i1] / nrm[i0])) if nrm[i0] > 0 else None,
                     "max_abs_delta": float(dm[i0:i1 + 1].max()),
                     "g_delta_edges": g_d})
    rec["profile"] = prof
    # crossings of delta=1 anywhere in range
    d = np.abs(Y[:, 0])
    cross = None
    for i in range(1, len(ags)):
        if d[i] >= 1.0 and d[i - 1] < 1.0:
            f = (1.0 - d[i - 1]) / (d[i] - d[i - 1] + 1e-300)
            cross = float(math.exp(math.log(ags[i - 1]) +
                                   f * (math.log(ags[i]) - math.log(ags[i - 1]))))
            break
    rec["delta1_crossing"] = cross
    rec["max_abs_delta"] = float(d.max())
    rec["a_at_max_delta"] = float(ags[int(np.argmax(d))])
    # component maxima
    rec["component_max"] = {
        n: {"max_abs": float(np.abs(Y[:, i]).max()),
            "a_at_max": float(ags[int(np.argmax(np.abs(Y[:, i])))])}
        for i, n in enumerate(YNAMES)}
    return rec


def main():
    results = {"conventions": {
        "system": "two_species_corrected_2026-10-21.py, globals patched "
                  "to res-nova (same as KQ_FLRW_EARLY_SATURATION)",
        "vertex": f"W0={ts.W0}, r=3e-3, K_B={ts.KB}, Q0={ts.Q0}, "
                  f"lambda_s={ts.LAM_S}",
        "ICs": f"ts.ics(a={A_LO}, Phi0=-1e-5) — scale-free adiabatic",
        "integration": f"LSODA rtol 1e-7, a in [{A_LO},{A_HI}], "
                       f"{NPTS} log samples; g per e-fold bin",
        "caveats": ["perfect-fluid radiation: no Silk damping, no "
                    "photon-baryon acoustic physics, no decoupling",
                    "AeST background extrapolated to z~1e9 — untested "
                    "regime", "scale-free Phi0=1e-5 ICs at every a_lo"],
        "a_eq": base.ORAD / base.OMM,
        "horizon_entry_a_formula": "a_enter = H0*sqrt(ORAD)/k "
                                   "(pure-radiation estimate)"}}
    out = {}
    for k in KGRID:
        print(f"k={k}  a_enter~{horizon_entry_a(k):.2e}", flush=True)
        out[f"{k:g}"] = run(k)
        out[f"{k:g}"]["a_enter_est"] = horizon_entry_a(k)
    results["runs"] = out
    OUT.write_text(json.dumps(results, indent=1, default=float))
    print("\nwrote", OUT)


if __name__ == "__main__":
    main()

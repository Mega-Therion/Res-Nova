#!/usr/bin/env python3
"""Profiled pass for KQ_WINDOW_REFINE: chi2 profiling over (h, om, ob)
on a focused (w0, r) grid inside the joint window, merged back into
KQ_WINDOW_REFINE.json. The fixed-background surface showed every point
>= +6 chi2 because profiling is what absorbs the AeST drift -- so the
honest selection must run on PROFILED dchi2 vs profiled LCDM.

Grid: w0 in {1e-8, 3e-8, 1e-7, 3e-7} x r in {3e-4, 1e-3, 3e-3, 1e-2}
(16 profiles) + the previous best vertex (3.162e-8, 3e-3) for continuity.
Each profile: Nelder-Mead over (h, om0, ob_h2), same box and tolerances
as kq_aest_background_fit.part_a_profile.
"""
import json
import math
import sys
import time
from pathlib import Path

import numpy as np
from scipy.optimize import minimize

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import kq_aest_background_fit as bf
import kq_aest_perturbation_check as pc

JS = HERE / "KQ_WINDOW_REFINE.json"

W0_GRID = [1e-8, 3e-8, 1e-7, 3e-7]
R_GRID = [3e-4, 1e-3, 3e-3, 1e-2]
EXTRA = [(3.162277660168379e-08, 3e-3)]   # previous best vertex


def K2_of(w0):
    mu = 1.0 / bf.mu_inv_mpc(w0)
    return mu * mu * (2 - bf.KB) / (2 * bf.Q0_MPC * bf.Q0_MPC)


def main():
    t0 = time.time()
    data = json.loads(JS.read_text())
    total = bf.build_likelihoods()

    def chi_at(w0, r, p):
        h, om0, ob = p
        if not (0.6 < h < 0.75 and 0.25 < om0 < 0.36 and 0.018 < ob < 0.027):
            return 1e9
        E, _ = bf.make_E_aest(h, om0, ob, w0, r)
        return total(E, h, om0, ob)

    p0 = [bf.H_FIT, bf.OM_FIT, bf.OB_H2]
    fl = minimize(lambda p: chi_at(0.0, 1e-3, p), p0, method="Nelder-Mead",
                  options={"xatol": 1e-5, "fatol": 1e-3, "maxiter": 3000})
    chi_lcdm = fl.fun
    print(f"profiled LCDM: {chi_lcdm:.3f} h={fl.x[0]:.4f} om={fl.x[1]:.4f} "
          f"ob={fl.x[2]:.5f}", flush=True)

    profiled = []
    pts = [(w, r) for w in W0_GRID for r in R_GRID] + EXTRA
    for i, (w0, r) in enumerate(pts):
        f = minimize(lambda p: chi_at(w0, r, p), list(fl.x),
                     method="Nelder-Mead",
                     options={"xatol": 1e-5, "fatol": 1e-3, "maxiter": 3000})
        mu_inv = bf.mu_inv_mpc(w0)
        rec = {
            "w0": w0, "r": r,
            "chi2_profiled": float(f.fun),
            "dchi2_profiled_vs_lcdm": float(f.fun - chi_lcdm),
            "h": float(f.x[0]), "om0": float(f.x[1]), "ob_h2": float(f.x[2]),
            "mu_inv_Mpc": mu_inv, "K2": K2_of(w0), "Z0_Mpc-1": r * bf.Q0_MPC,
            "w_1e-4": float(pc.w_of(pc.A_EVAL, w0, r)),
            "c_ad2_1e-4": float(pc.c_ad2(pc.A_EVAL, w0, r)),
            "drift_pct": float(pc.drift_pct(w0, r)),
        }
        profiled.append(rec)
        print(f"[{i+1}/{len(pts)}] w0={w0:.2e} r={r:.1e}: "
              f"prof d={rec['dchi2_profiled_vs_lcdm']:+.3f} "
              f"mu^-1={mu_inv:.3f} K2={rec['K2']:.1f} Z0={rec['Z0_Mpc-1']:.1e} "
              f"t={time.time()-t0:.0f}s", flush=True)

    profiled.sort(key=lambda x: x["dchi2_profiled_vs_lcdm"])

    def box(rs, key):
        vals = [x[key] for x in rs]
        return {"min": float(min(vals)), "max": float(max(vals))} if vals else None

    cuts = {
        "prof_dchi2_le_2": [x for x in profiled
                            if x["dchi2_profiled_vs_lcdm"] <= 2.0],
        "prof_dchi2_le_6": [x for x in profiled
                            if x["dchi2_profiled_vs_lcdm"] <= 6.0],
        "prof_joint": [x for x in profiled
                       if x["dchi2_profiled_vs_lcdm"] <= 6.0
                       and x["w_1e-4"] <= pc.W_BOUND
                       and x["mu_inv_Mpc"] >= 0.5],
    }
    prof_summary = {}
    for cname, rs in cuts.items():
        prof_summary[cname] = {
            "n": len(rs),
            "K2_range": box(rs, "K2"), "Z0_range": box(rs, "Z0_Mpc-1"),
            "mu_inv_range": box(rs, "mu_inv_Mpc"),
            "w0_range": box(rs, "w0"), "r_range": box(rs, "r"),
            "best": min(rs, key=lambda x: x["dchi2_profiled_vs_lcdm"])
                     if rs else None,
        }
        if rs:
            b = prof_summary[cname]["best"]
            print(f"{cname}: n={len(rs)} best prof d={b['dchi2_profiled_vs_lcdm']:+.3f} "
                  f"K2={b['K2']:.1f} Z0={b['Z0_Mpc-1']:.2e} "
                  f"mu^-1={b['mu_inv_Mpc']:.3f}", flush=True)

    data["profiled_grid"] = profiled
    data["profiled_cuts_summary"] = prof_summary
    data["profiled_runtime_s"] = time.time() - t0
    JS.write_text(json.dumps(data, indent=1, default=float))
    print("wrote", JS, f"({time.time()-t0:.0f}s)", flush=True)


if __name__ == "__main__":
    main()

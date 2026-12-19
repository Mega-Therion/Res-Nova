#!/usr/bin/env python3
"""K(Q) window refinement: fine (w0, r) scan -> sharpened (K2, Z0) region.

The candidate spec (KQ_CANDIDATE_SPEC) maps (w0, r) bijectively to
(K2, Z0) at fixed (K_B, Q0, H0, Om0):
    mu   = sqrt(3 H0^2 Om0 / (2 w0 (2-KB)))     [Mpc^-1]
    K2   = mu^2 (2-KB) / (2 Q0^2)
    Z0   = r Q0                                [Mpc^-1]
so sharpening K2, Z0 IS sharpening the (w0, r) posterior. The previous
runs used a coarse grid (13x7 fixed-bg + 9 profiled points). This script
densifies the JOINT window:

  w0 in [3e-9, 1e-6]   (mu^-1 ~ 0.25 .. 4.5 Mpc at H_FIT)
  r  in [3e-4, 2e-2]

For every grid point:
  - fixed-ln2-background chi2 (same likelihoods as part_a)
  - perturbation quantities: w(1e-4), c_ad^2(1e-4), drift, k_J estimate
    (analytic, from kq_aest_perturbation_check conventions)
  - mapped (K2, Z0, mu^-1)

Joint selection:
  L1: dchi2 <= 2.0  (fixed background)
  L2: dchi2 <= 6.0
  P : w(1e-4) <= 0.02 (Kopp/Ilic) -- perturbation pass
  M : mu^-1 >= 0.5 Mpc (galaxy-safe floor from part B)
Reported: bounding boxes in (w0, r), (K2, Z0), best point per cut,
and profiled chi2 for the top candidates (Nelder-Mead over h, om, ob,
same as part_a_profile) so the fixed-background surface is calibrated
against the profiled LCDM reference.

Honesty boundary: fixed-background chi2 is NOT profiled; profiling can
only lower chi2, so fixed-bg Delta-chi2 is conservative for exclusion
but the absolute best-fit location can shift. The profiled top-candidate
block quantifies that shift. Perturbation cuts are the same
background-thermodynamic quantities as the perturbation check -- not a
full perturbation theory.
"""
import json
import math
import sys
import time
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import kq_aest_background_fit as bf
import kq_aest_perturbation_check as pc

OUT_JSON = HERE / "KQ_WINDOW_REFINE.json"
OUT_MD = HERE / "KQ_WINDOW_REFINE_2026-12-19.md"

KB = bf.KB
Q0 = bf.Q0_MPC


def K2_of(w0):
    mu = 1.0 / bf.mu_inv_mpc(w0)
    return mu * mu * (2 - KB) / (2 * Q0 * Q0)


def main():
    t0 = time.time()
    total = bf.build_likelihoods()
    E0, _ = bf.make_E_aest(bf.H_FIT, bf.OM_FIT, bf.OB_H2, 0.0, 1e-3)
    chi_ref = total(E0, bf.H_FIT, bf.OM_FIT, bf.OB_H2)
    print(f"reference LCDM(ln2 bg): chi2 = {chi_ref:.3f}", flush=True)

    w0_grid = list(np.logspace(math.log10(3e-9), math.log10(1e-6), 25))
    r_grid = list(np.logspace(math.log10(3e-4), math.log10(2e-2), 21))
    print(f"grid {len(w0_grid)}x{len(r_grid)} = {len(w0_grid)*len(r_grid)} pts",
          flush=True)

    rows = []
    for i, w0 in enumerate(w0_grid):
        for r in r_grid:
            E, _ = bf.make_E_aest(bf.H_FIT, bf.OM_FIT, bf.OB_H2, w0, r)
            chi = total(E, bf.H_FIT, bf.OM_FIT, bf.OB_H2)
            mu_inv = bf.mu_inv_mpc(w0)
            rows.append({
                "w0": float(w0), "r": float(r),
                "chi2": float(chi), "dchi2": float(chi - chi_ref),
                "mu_inv_Mpc": mu_inv,
                "K2": K2_of(w0), "Z0_Mpc-1": r * Q0,
                "w_1e-4": float(pc.w_of(pc.A_EVAL, w0, r)),
                "c_ad2_1e-4": float(pc.c_ad2(pc.A_EVAL, w0, r)),
                "drift_pct": float(pc.drift_pct(w0, r)),
                "kJ_Mpc-1_est": float(1.0 / (math.sqrt(r) * 110.0)),
            })
        print(f"w0={w0:.3e} done ({i+1}/{len(w0_grid)}) "
              f"t={time.time()-t0:.0f}s", flush=True)

    # ---- joint cuts ----
    def sel(pred):
        return [x for x in rows if pred(x)]

    cuts = {
        "L1_dchi2_le_2": sel(lambda x: x["dchi2"] <= 2.0),
        "L2_dchi2_le_6": sel(lambda x: x["dchi2"] <= 6.0),
        "P_w_pass": sel(lambda x: x["w_1e-4"] <= pc.W_BOUND),
        "M_floor_mu_inv_ge_0p5": sel(lambda x: x["mu_inv_Mpc"] >= 0.5),
        "L2_and_P_and_M": sel(lambda x: x["dchi2"] <= 6.0
                             and x["w_1e-4"] <= pc.W_BOUND
                             and x["mu_inv_Mpc"] >= 0.5),
        "L1_and_P_and_M": sel(lambda x: x["dchi2"] <= 2.0
                             and x["w_1e-4"] <= pc.W_BOUND
                             and x["mu_inv_Mpc"] >= 0.5),
    }

    def bbox(rs, key):
        if not rs:
            return None
        vals = [x[key] for x in rs]
        return {"min": float(min(vals)), "max": float(max(vals))}

    summary = {}
    for cname, rs in cuts.items():
        if not rs:
            summary[cname] = {"n": 0}
            continue
        best = min(rs, key=lambda x: x["dchi2"])
        summary[cname] = {
            "n": len(rs),
            "best": best,
            "w0_range": bbox(rs, "w0"), "r_range": bbox(rs, "r"),
            "K2_range": bbox(rs, "K2"), "Z0_range": bbox(rs, "Z0_Mpc-1"),
            "mu_inv_range": bbox(rs, "mu_inv_Mpc"),
        }
        print(f"{cname}: n={len(rs)} best dchi2={best['dchi2']:+.2f} "
              f"w0={best['w0']:.2e} r={best['r']:.1e} "
              f"K2={best['K2']:.1f} Z0={best['Z0_Mpc-1']:.2e}", flush=True)

    # ---- profile the top candidates (calibrate fixed-bg vs profiled) ----
    from scipy.optimize import minimize
    p0 = [bf.H_FIT, bf.OM_FIT, bf.OB_H2]

    def chi_at(w0, r, p):
        h, om0, ob = p
        if not (0.6 < h < 0.75 and 0.25 < om0 < 0.36 and 0.018 < ob < 0.027):
            return 1e9
        E, _ = bf.make_E_aest(h, om0, ob, w0, r)
        return total(E, h, om0, ob)

    fl = minimize(lambda p: chi_at(0.0, 1e-3, p), p0, method="Nelder-Mead",
                  options={"xatol": 1e-5, "fatol": 1e-3, "maxiter": 3000})
    chi_lcdm = fl.fun
    print(f"profiled LCDM: chi2={chi_lcdm:.3f} at h={fl.x[0]:.4f} "
          f"om={fl.x[1]:.4f} ob={fl.x[2]:.5f}", flush=True)

    # top-8 distinct (w0,r) by fixed-bg dchi2 within the joint window
    joint = sorted(cuts["L2_and_P_and_M"], key=lambda x: x["dchi2"])
    picked, seen = [], set()
    for x in joint:
        key = (round(math.log10(x["w0"]), 1), round(math.log10(x["r"]), 1))
        if key in seen:
            continue
        seen.add(key)
        picked.append(x)
        if len(picked) >= 8:
            break
    profiled = []
    for x in picked:
        f = minimize(lambda p: chi_at(x["w0"], x["r"], p), list(fl.x),
                     method="Nelder-Mead",
                     options={"xatol": 1e-5, "fatol": 1e-3, "maxiter": 3000})
        rec = dict(x)
        rec.update({"chi2_profiled": float(f.fun),
                    "dchi2_profiled_vs_lcdm": float(f.fun - chi_lcdm),
                    "h": float(f.x[0]), "om0": float(f.x[1]),
                    "ob_h2": float(f.x[2])})
        profiled.append(rec)
        print(f"profile {x['w0']:.2e},{x['r']:.1e}: "
              f"fixed d={x['dchi2']:+.2f} profiled d={rec['dchi2_profiled_vs_lcdm']:+.2f}",
              flush=True)

    out = {
        "conventions": {"K_B": KB, "Q0_Mpc-1": Q0,
                        "H0": bf.H_FIT, "Om0": bf.OM_FIT,
                        "map": "mu=sqrt(3H0^2 Om/(2 w0 (2-KB))); K2=mu^2(2-KB)/(2Q0^2); Z0=r Q0"},
        "chi2_ref_fixed_bg": chi_ref,
        "chi2_ref_profiled_lcdm": chi_lcdm,
        "profiled_lcdm_params": {"h": float(fl.x[0]), "om0": float(fl.x[1]),
                                 "ob_h2": float(fl.x[2])},
        "grid": {"w0": [float(x) for x in w0_grid],
                 "r": [float(x) for x in r_grid]},
        "rows": rows,
        "cuts_summary": summary,
        "profiled_candidates": profiled,
        "runtime_s": time.time() - t0,
    }
    OUT_JSON.write_text(json.dumps(out, indent=1, default=float))
    print("wrote", OUT_JSON, f"({time.time()-t0:.0f}s)", flush=True)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""K2 lower bound from the MPS-window mass gap.

The joint (w0, r) scan (KQ_WINDOW_REFINE) left K2 bounded but not
measured: causality c_s^2 <= 1 gives K2 >= 0.75, the galaxy floor gives
K2 <= ~300, and the background chi2 is flat in w0. This script adds the
third physical cut: the scalar perturbation's mass gap.

On the Cosh background the massive branch is omega^2 = c_s^2 k^2 + M^2
with M ~ mu = 1/mu_inv (D5 s3.4-3.5; the mu^2 Phi^2 condensate mass).
A massive scalar does not cluster on scales below its Compton wave
number: for the linear MPS window k in [0.01, 0.2] Mpc^-1 (D5's stated
window), CDM-like growth requires M >~ k_max ~ 0.2 Mpc^-1, i.e.
mu_inv <~ 5 Mpc. We evaluate the cut at M >= 0.2 (nominal) and
M >= 0.3 (conservative) across the profiled (w0, r) grid and the
extension probes, and report the implied K2 interval.

Honesty: the criterion "M above the MPS window keeps the scalar
non-clustering" is the same level of argument as D5 s3.4 -- structural,
not a fitted bound. The exact threshold depends on the MPS k-range and
the unresolved branch question (D5 s3.5 correction). Numbers are [D];
the cut placement is [O].
"""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / "KQ_WINDOW_REFINE.json"
OUT = HERE / "KQ_K2_MASSGAP_BOUND.json"

H0 = 0.68021 / 2997.92458      # Mpc^-1
OM = 0.30676
KB = 0.5
Q0 = 0.1                       # Mpc^-1

MPS_KMAX = 0.2                 # Mpc^-1, top of D5's linear MPS window


def mu_inv_mpc(w0):
    return math.sqrt(2.0 * w0 * (2 - KB) / (3 * H0 * H0 * OM))


def K2_of_w0(w0):
    mu = 1.0 / mu_inv_mpc(w0)
    return mu * mu * (2 - KB) / (2 * Q0 * Q0)


def w0_at_mu_inv(mi):
    return mi * mi * 3 * H0 * H0 * OM / (2 * (2 - KB))


def main():
    data = json.loads(SRC.read_text())

    # collect every profiled point (grid + extension probes)
    pts = []
    for p in data.get("profiled_grid", []):
        w0, r = p["w0"], p["r"]
        mi = p.get("mu_inv_Mpc") or mu_inv_mpc(w0)
        M = 1.0 / mi
        pts.append({
            "w0": w0, "r": r, "mu_inv_Mpc": mi, "M_gap_Mpc-1": M,
            "K2": K2_of_w0(w0),
            "dchi2_profiled": p.get("dchi2_profiled_vs_lcdm"),
            "w_1e-4": p.get("w_1e-4"),
            "massgap_pass_0p2": M >= MPS_KMAX,
            "massgap_pass_0p3": M >= 0.3,
        })

    # boundary K2 values
    bounds = {}
    for Mb in (0.2, 0.25, 0.3):
        mi = 1.0 / Mb
        w0 = w0_at_mu_inv(mi)
        bounds[f"M>={Mb}"] = {"mu_inv_max_Mpc": mi, "w0_max": w0,
                              "K2_min": K2_of_w0(w0)}
    # causality floor K2 >= (2-KB)/2 = 0.75 <-> c_s^2 = 1
    bounds["causality_cs2_le_1"] = {"K2_min": (2 - KB) / 2.0,
                                    "w0_max": w0_at_mu_inv(
                                        math.sqrt((2 * Q0 * Q0 * 0.75)
                                                  / (2 - KB)) * 2)}
    # NOTE: keep it simple -- recompute w0 at K2=0.75 directly below
    K2_floor = (2 - KB) / 2.0
    # K2 = mu^2 (2-KB)/(2 Q0^2) => mu^2 = 2 K2 Q0^2/(2-KB)
    mu_floor = math.sqrt(2 * K2_floor * Q0 * Q0 / (2 - KB))
    bounds["causality_cs2_le_1"] = {
        "K2_min": K2_floor, "mu_Mpc-1": mu_floor,
        "mu_inv_max_Mpc": 1.0 / mu_floor,
        "w0_max": 3 * H0 * H0 * OM / (2 * mu_floor * mu_floor * (2 - KB)),
    }
    # galaxy floor: mu_inv >= 0.5 Mpc (part B) -> w0 >= w0_at_mu_inv(0.5)
    bounds["galaxy_floor_mu_inv_ge_0p5"] = {
        "mu_inv_min_Mpc": 0.5,
        "w0_min": w0_at_mu_inv(0.5),
        "K2_max": K2_of_w0(w0_at_mu_inv(0.5)),
    }

    # joint allowed K2 interval
    k2_lo = max(bounds["M>=0.2"]["K2_min"], bounds["causality_cs2_le_1"]["K2_min"])
    k2_hi = bounds["galaxy_floor_mu_inv_ge_0p5"]["K2_max"]
    k2_lo_cons = max(bounds["M>=0.3"]["K2_min"], bounds["causality_cs2_le_1"]["K2_min"])

    out = {
        "criterion": "M_gap ~ mu = 1/mu_inv must exceed the top of the linear MPS window (0.2 Mpc^-1 nominal, 0.3 conservative) for CDM-like scalar perturbations",
        "epistemic": {"numbers": "[D]", "cut_placement": "[O]"},
        "bounds": bounds,
        "k2_interval": {
            "nominal_M0p2": [k2_lo, k2_hi],
            "conservative_M0p3": [k2_lo_cons, k2_hi],
            "preferred_interior": "K2 ~ 10-120 (mu_inv ~ 0.8-2.5 Mpc) where profiled dchi2 is best",
        },
        "points": pts,
    }
    OUT.write_text(json.dumps(out, indent=1, default=float))

    print(f"{'w0':>9} {'r':>7} {'mu_inv':>7} {'M_gap':>7} {'K2':>8} "
          f"{'dchi2':>7} {'M>=.2':>5} {'M>=.3':>5}")
    for p in sorted(pts, key=lambda x: x["w0"]):
        d = p["dchi2_profiled"]
        print(f"{p['w0']:9.2e} {p['r']:7.1e} {p['mu_inv_Mpc']:7.2f} "
              f"{p['M_gap_Mpc-1']:7.3f} {p['K2']:8.2f} "
              f"{d if d is not None else float('nan'):+7.2f} "
              f"{str(p['massgap_pass_0p2']):>5} {str(p['massgap_pass_0p3']):>5}")
    print(f"\nK2 interval nominal (M>=0.2): [{k2_lo:.2f}, {k2_hi:.1f}]")
    print(f"K2 interval conservative (M>=0.3): [{k2_lo_cons:.2f}, {k2_hi:.1f}]")
    print("wrote", OUT)


if __name__ == "__main__":
    main()

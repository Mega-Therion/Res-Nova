#!/usr/bin/env python3
"""K2 interval v2 — exact SZ (2022) Minkowski stability formulas.

CORRECTS KQ_K2_MASSGAP_BOUND (PR #515): that script identified the mass
gap as M ~ mu = 1/mu_inv. The published AeST linear-stability result
(Skordis & Zlosnik, PRD 106, 104041, 2022; arXiv:2109.13287, eqs.
22/29/30) gives, on Minkowski space:

    Mcal^2 = (2 - K_B)(1 + lambda_s) Q0^2 / K_B          [eq. 22]
    c_s^2  = (2 - K_B) / (K_2 K_B) * (1 + K_B lambda_s / 2)   [eq. 30]
    k_*^2  = (1 + lambda_s)/lambda_s * mu^2              [eq. for k*]
    omega^2 = c_s^2 k^2 + Mcal^2   (massive branch),  omega^2 = 0 (other)

Consequences at the corpus point (K_B=1/2, lambda_s=1, Q0=0.1 Mpc^-1):

1. Mcal^2 = 0.06 Mpc^-2 -> Mcal = 0.2449 Mpc^-1, INDEPENDENT of K2.
   The mass gap cannot bound K2 at all — it is a pure
   (K_B, lambda_s, Q0) quantity. PR #515's M~mu cut is retracted;
   the correct statement is that Mcal is fixed and sits just above the
   0.2 Mpc^-1 top of the linear MPS window (nominal pass, conservative
   0.3 fail — a theory-parameter fact, not a K2 discriminator).

2. c_s^2 = 3.75 / K2. Subluminality c_s^2 <= 1 requires K2 >= 3.75 —
   tighter than the FLRW-formula floor 0.75 used in PR #515. For
   c_s^2 <= 0.1 (SZ-point-like, CDM-friendly) requires K2 >= 37.5.

3. SZ's own observational argument: mu^-1 must exceed ~1 Mpc or the
   MOND regime would not occur at galaxy (kpc) scales. mu^-1 = 1 Mpc
   maps to K2 = 75 exactly — the corpus working point sits on the
   SZ edge. This tightens the upper bound from the galaxy floor's
   ~300 to ~75.

4. k_* = sqrt(2) mu for lambda_s=1: at the smallest-mu_inv vertex
   (0.8 Mpc, mu=1.26) k_* = 1.78 Mpc^-1 > 1 — SZ's "k* <~ Mpc^-1"
   comfort argument weakens at the low-mu_inv edge; reported honestly.

Stability conditions (all pass on the window): 0 < K_B < 2,
lambda_s > -1, K_2 > 0, K_QQ > 0.

Honesty: Minkowski-space formulas; FLRW corrections to Mcal and c_s^2
on the expanding Cosh background are the perturbation-sector rung still
owed [O]. The mu^-1 >~ 1 Mpc bound is SZ's order-of-magnitude argument,
not a sharp measurement.
"""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / "KQ_WINDOW_REFINE.json"
OUT = HERE / "KQ_K2_INTERVAL_V2.json"

KB = 0.5
LAMBDA_S = 1.0
Q0 = 0.1                       # Mpc^-1
H0 = 0.68021 / 2997.92458      # Mpc^-1
OM = 0.30676

M2 = (2 - KB) * (1 + LAMBDA_S) * Q0 * Q0 / KB     # Mpc^-2
MCAL = math.sqrt(M2)                              # Mpc^-1
CS2_COEFF = (2 - KB) / KB * (1 + 0.5 * KB * LAMBDA_S)  # c_s^2 = COEFF / K2


def mu_inv_mpc(w0):
    return math.sqrt(2.0 * w0 * (2 - KB) / (3 * H0 * H0 * OM))


def K2_of_w0(w0):
    mu = 1.0 / mu_inv_mpc(w0)
    return mu * mu * (2 - KB) / (2 * Q0 * Q0)


def mu_of_K2(K2):
    return math.sqrt(2 * K2 * Q0 * Q0 / (2 - KB))


def main():
    data = json.loads(SRC.read_text())

    pts = []
    for p in data.get("profiled_grid", []):
        w0, r = p["w0"], p["r"]
        mi = p.get("mu_inv_Mpc") or mu_inv_mpc(w0)
        K2 = K2_of_w0(w0)
        mu = 1.0 / mi
        pts.append({
            "w0": w0, "r": r, "mu_inv_Mpc": mi, "K2": K2,
            "mu_Mpc-1": mu,
            "c_s2_SZ": CS2_COEFF / K2,
            "kstar_Mpc-1": math.sqrt((1 + LAMBDA_S) / LAMBDA_S) * mu,
            "dchi2_profiled": p.get("dchi2_profiled_vs_lcdm"),
        })

    # K2 bounds
    k2_cs2_le1 = CS2_COEFF                     # c_s^2 <= 1
    k2_cs2_le01 = 10.0 * CS2_COEFF             # c_s^2 <= 0.1
    # SZ observational: mu^-1 >=~ 1 Mpc -> mu <= 1 -> K2 <= 75
    k2_sz_observational = K2_of_w0(
        1.0 * 3 * H0 * H0 * OM / (2 * (2 - KB)))  # w0 at mu_inv=1
    # galaxy floor (looser): mu_inv >= 0.5 -> K2 <= ~300
    k2_galaxy = K2_of_w0(0.25 * 3 * H0 * H0 * OM / (2 * (2 - KB)))

    out = {
        "formulas_source": "Skordis & Zlosnik PRD 106, 104041 (2022), arXiv:2109.13287 eqs. 22, 29, 30 — Minkowski space",
        "corpus_point": {"K_B": KB, "lambda_s": LAMBDA_S, "Q0": Q0,
                         "Mcal_Mpc-1": MCAL, "Mcal2_Mpc-2": M2,
                         "c_s2_coeff_over_K2": CS2_COEFF,
                         "note": "Mcal independent of K2; c_s^2 = 3.75/K2"},
        "bounds": {
            "c_s2_le_1": {"K2_min": k2_cs2_le1, "derivation": "sub luminality, SZ eq.30"},
            "c_s2_le_0p1": {"K2_min": k2_cs2_le01, "derivation": "CDM-friendly sound speed"},
            "SZ_mu_inv_ge_1Mpc": {"K2_max": k2_sz_observational,
                                  "derivation": "SZ observational argument: MOND regime at galaxy scales"},
            "galaxy_floor_mu_inv_ge_0p5": {"K2_max": k2_galaxy,
                                           "derivation": "r_C vs R_last, PR #514 part B (looser)"},
        },
        "k2_interval": {
            "absolute": [k2_cs2_le1, k2_sz_observational],
            "cdm_friendly": [k2_cs2_le01, k2_sz_observational],
            "note": "K2=75 (corpus working point) sits exactly at the SZ observational edge mu^-1=1 Mpc",
        },
        "retraction": "PR #515's mass-gap cut used M~mu=1/mu_inv; correct Mcal is K2-independent = 0.2449 Mpc^-1. The K2>=3 bound is retracted; replaced by c_s^2<=1 -> K2>=3.75 and SZ observational -> K2<=75.",
        "points": pts,
    }
    OUT.write_text(json.dumps(out, indent=1, default=float))

    print(f"Mcal = {MCAL:.4f} Mpc^-1 (K2-independent), c_s^2 = {CS2_COEFF:.3f}/K2")
    print(f"K2 >= {k2_cs2_le1:.2f} (cs2<=1) | K2 >= {k2_cs2_le01:.1f} (cs2<=0.1)")
    print(f"K2 <= {k2_sz_observational:.1f} (SZ mu^-1>=1Mpc) | <= {k2_galaxy:.0f} (galaxy floor)")
    print(f"\n{'w0':>9} {'mu_inv':>7} {'K2':>8} {'cs2':>8} {'k*':>7} {'dchi2':>7}")
    for p in sorted(pts, key=lambda x: x["w0"]):
        d = p["dchi2_profiled"]
        print(f"{p['w0']:9.2e} {p['mu_inv_Mpc']:7.2f} {p['K2']:8.2f} "
              f"{p['c_s2_SZ']:8.4f} {p['kstar_Mpc-1']:7.3f} "
              f"{d if d is not None else float('nan'):+7.2f}")
    print("wrote", OUT)


if __name__ == "__main__":
    main()

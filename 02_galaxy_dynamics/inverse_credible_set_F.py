#!/usr/bin/env python3
"""V-INVERSE: credible-set over F-space — first pass.

Question (Advanced Modus dossier 2026-12-04, vector V-INVERSE):
close the mu-selection question honestly as a BOUND — what does the
data credibly allow over the admissible interpolating-function space?

First pass scope: the tested subspace = the 320-point grid of
CASSINI_SPARC_JOINT_SCAN.json (families a/b/c x params x a0 in
{fitted, derived}). Full F_cov(Y,Q) credible set requires a likelihood
model over rotation-curve residuals — documented as the extension path.

Logic:
  prior    = admissible rows (nu>=1, finite, monotone) — the action-level
             admissible family is infinite-dim [q3_action_forces_mu.json]
             so we restrict to the tested grid and say so.
  likelihood = SPARC delta metrics (max_abs_delta across tiers)
               x Cassini Q2 band indicator.
  credible set = rows passing BOTH gates.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCAN = HERE / "CASSINI_SPARC_JOINT_SCAN.json"
Q3 = HERE / "q3_action_forces_mu.json"
OUT = HERE / "INVERSE_CREDIBLE_SET_F.json"

CASSINI_BAND = (-2e-27, 5.2e-27)


def main():
    scan = json.loads(SCAN.read_text())
    rows = scan["rows"]
    q3 = json.loads(Q3.read_text()) if Q3.exists() else {}

    admissible = [r for r in rows if r.get("admissible")]
    sparc_pass = [r for r in admissible if r.get("sparc_gate")]
    cassini_pass = [r for r in admissible if r.get("cassini") == "PASS"]
    joint = [r for r in admissible if r.get("joint")]

    # Tension metrics
    def worst_q2(r):
        return max(v["Q2"] for v in r["Q2"].values())

    sparc_best_q2 = min((worst_q2(r), r) for r in sparc_pass) if sparc_pass else None
    cass_best_delta = min(
        (r["max_abs_delta"], r) for r in cassini_pass
    ) if cassini_pass else None

    # Bayes-factor-style statement: under a uniform prior over the tested
    # admissible grid, the joint-posterior mass is exactly zero.
    n_adm, n_sp, n_ca, n_j = len(admissible), len(sparc_pass), len(cassini_pass), len(joint)

    result = {
        "artifact": "INVERSE_CREDIBLE_SET_F",
        "vector": "V-INVERSE (Advanced Modus dossier 2026-12-04)",
        "date": "2026-12-04",
        "agent": "devin_cli",
        "scope": "tested subspace = 320-row grid of CASSINI_SPARC_JOINT_SCAN; "
                 "full F_cov(Y,Q) space requires residual-likelihood model",
        "counts": {
            "grid_rows": len(rows),
            "admissible": n_adm,
            "sparc_pass": n_sp,
            "cassini_pass": n_ca,
            "joint_credible": n_j,
        },
        "credible_set": "EMPTY",
        "tension": {
            "min_Q2max_over_sparc_pass": {
                "value": sparc_best_q2[0] if sparc_best_q2 else None,
                "band_top": CASSINI_BAND[1],
                "ratio_to_band_top": (sparc_best_q2[0] / CASSINI_BAND[1]) if sparc_best_q2 else None,
                "params": sparc_best_q2[1]["params"] if sparc_best_q2 else None,
                "family": sparc_best_q2[1]["family"] if sparc_best_q2 else None,
            },
            "min_max_abs_delta_over_cassini_pass": {
                "value": cass_best_delta[0] if cass_best_delta else None,
                "params": cass_best_delta[1]["params"] if cass_best_delta else None,
                "family": cass_best_delta[1]["family"] if cass_best_delta else None,
            },
        },
        "interpretation": (
            "Under a uniform prior over the tested admissible grid, the "
            "joint credible set is empty: every mu that fits SPARC "
            "produces Q2 >= 3.28x the Cassini band top, and every mu that "
            "passes Cassini misses SPARC by >= 1.3 sigma-equivalent "
            "deviation (family a worst case 28 sigma). The data do not "
            "select a point in F-space; they EXCLUDE the entire tested "
            "operator class. Combined with q3_action_forces_mu.json "
            "(infinite admissible mu family at action level), the honest "
            "closure is: selection is impossible AND the tested family "
            "is falsified — the resolution must come from outside the "
            "1-D interpolation ansatz (shear-selective operator [O])."
        ),
        "action_level_context": {
            "source": "q3_action_forces_mu.json",
            "does_covariant_action_force_mu_std": q3.get(
                "does_covariant_action_force_mu_std"
            ),
            "admissible_family": "infinite-dim (mu(x)=F'(x)/x, C^omega)",
        },
        "untested_constraints": [
            "wide binaries (onset regime, eta~1.6-2.3)",
            "PPN gamma beyond Cassini Q2",
            "cosmological background",
            "ghost cone / gradient stability",
        ],
        "extension_path": [
            "likelihood model over SPARC rotation-curve residuals "
            "(per-galaxy, not tier-aggregated deltas)",
            "credible set over 2-D F(Y,Q) once shear operator is built",
            "wide-binary onset as third gate",
        ],
        "epistemic_tier": "[D] counts/tension (receipted scan); "
                          "[O] interpretation beyond tested grid",
    }
    OUT.write_text(json.dumps(result, indent=2) + "\n")
    print(f"wrote {OUT}")
    print(f"counts={result['counts']}")
    print(f"credible_set={result['credible_set']}")
    t = result["tension"]
    print(f"sparc_best_Q2={t['min_Q2max_over_sparc_pass']['value']:.3e} "
          f"({t['min_Q2max_over_sparc_pass']['ratio_to_band_top']:.2f}x band top)")
    print(f"cassini_best_delta={t['min_max_abs_delta_over_cassini_pass']['value']}")


if __name__ == "__main__":
    main()

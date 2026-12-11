#!/usr/bin/env python3
"""V-JOINT: joint feasibility over F_cov(Y,Q) — first-pass skeleton.

Question (Advanced Modus dossier 2026-12-04, vector V-JOINT):
impose ALL observational constraints on the covariant completion
F_cov(Y,Q) simultaneously — SPARC rotation curves, Cassini Q2,
wide binaries, PPN gamma, c_T = 1 (GW170817), ghost cone, cosmology —
instead of auditing regimes separately.

This script does NOT re-run the expensive scans. It assembles the
existing machine-checked receipts into a formal operator-class x
constraint verdict and emits JOINT_FEASIBILITY_FCOV.json.

Constraint receipts (all pre-registered / exit-0 artifacts):
  [D] CASSINI_SPARC_JOINT_SCAN.json      single-field nu(y) families a/b/c
  [D] audits/2026-11-18/galileon_screening_requirement.py
       isotropic magnitude screens cannot reach Q2 (generated at y~O(1))
  [D] TARGET_D7_COVARIANT_COMPLETION.md  higher-derivative screening dead
       via GW170817 (G4/G5 excluded)
  [D] AeST lambda_s profiling            data prefer lambda_s = 0
  [O] shear-selective operator           unconstructed; only open door
"""

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCAN = HERE / "CASSINI_SPARC_JOINT_SCAN.json"
OUT = HERE / "JOINT_FEASIBILITY_FCOV.json"

CASSINI_BAND = (-2e-27, 5.2e-27)  # Park et al. Q2 window from scan prereg


def load_scan():
    d = json.loads(SCAN.read_text())
    summ = d["summary"]
    families = {}
    for fam, s in summ.items():
        families[fam] = {
            "n_rows": s["n_rows"],
            "n_admissible": s["n_admissible_rows"],
            "n_sparc_pass": s["n_sparc_pass"],
            "n_cassini_pass": s["n_cassini_pass"],
            "n_joint": s["n_joint"],
            "min_Q2max_over_sparc_pass": s["min_Q2max_over_sparc_pass"],
            "min_maxdelta_over_cassini_pass": s["min_maxdelta_over_cassini_pass"],
        }
    return d["verdict"], families


def gap_to_joint(families):
    """Quantify the closest approach to a joint point per family.

    For each family: best SPARC-passing row's worst-case Q2 vs band top,
    and best Cassini-passing row's worst SPARC deviation.
    """
    gaps = {}
    for fam, s in families.items():
        sp = s["min_Q2max_over_sparc_pass"]
        ca = s["min_maxdelta_over_cassini_pass"]
        entry = {}
        if sp:
            q2 = sp["Q2_max"]
            entry["sparc_pass_best_Q2max"] = q2
            entry["Q2_over_band_top"] = q2 / CASSINI_BAND[1]
            entry["sparc_best_params"] = sp["params"]
        if ca:
            entry["cassini_pass_best_max_abs_delta"] = ca["max_abs_delta"]
            entry["cassini_best_params"] = ca["params"]
        gaps[fam] = entry
    return gaps


# Operator classes x constraints. status: DEAD (machine-checked receipt),
# OPEN (unconstructed / unresolved), PARTIAL (some sub-case survives).
OPERATOR_MATRIX = [
    {
        "operator": "single_field_nu_y",
        "desc": "1-D interpolating function nu(y), families a/b/c",
        "constraints_tested": ["SPARC", "Cassini_Q2"],
        "status": "DEAD",
        "tier": "[D]",
        "receipt": "CASSINI_SPARC_JOINT_SCAN.json verdict=NO_JOINT_POINT",
        "note": "320 grid rows, 0 joint points across all three shape families",
    },
    {
        "operator": "isotropic_acceleration_screen",
        "desc": "nu_eff(y) = 1 above y_cut (Galileon/magnitude screen)",
        "constraints_tested": ["Cassini_Q2", "SPARC"],
        "status": "DEAD",
        "tier": "[D]",
        "receipt": "audits/2026-11-18/galileon_screening_requirement.py",
        "note": "Q2 generated at y~O(1) (eta~1.8), not Solar-System y~3e8; "
        "perfect screen above y_cut=30 changes Q2 by 0.031%",
    },
    {
        "operator": "higher_derivative_screening",
        "desc": "G4/G5 Horndeski operators for Vainshtein screening",
        "constraints_tested": ["c_T_GW170817", "Cassini_Q2"],
        "status": "DEAD",
        "tier": "[D]",
        "receipt": "TARGET_D7_COVARIANT_COMPLETION.md Branch B",
        "note": "BDEF p=3 needs G4/G5 -> excluded by |c_T-1|<1e-15",
    },
    {
        "operator": "aest_dual_scalar_seesaw",
        "desc": "AeST lambda_s seesaw channel J(Y,Q)",
        "constraints_tested": ["SPARC", "Cassini_Q2"],
        "status": "DEAD",
        "tier": "[D]",
        "receipt": "lambda_s profiling: data prefer lambda_s=0",
        "note": "lambda_s=0 reproduces Tier-0/1 to 3e-12; no joint rescue",
    },
    {
        "operator": "shear_selective_operator",
        "desc": "Y_s on a fixed external-field direction: full magnitude "
        "at s=1, alignment dropped as s falls",
        "constraints_tested": ["Cassini_Q2", "isolated_mu_std"],
        "status": "BUILT_EFFECTIVE",
        "tier": "[D] effective operator; [O] dynamical direction",
        "receipt": "02_galaxy_dynamics/shear_selective.py",
        "note": "Operating choice is host deletion: Y_s with s omitted returns "
        "|g-g_e|^2. Its covariant parent is the two-scalar norm "
        "|dPhi - dChi|^2 in HostParent.lean, with c_T = 1. "
        "Exact host subtraction is additivity of the mass map. Constant "
        "mu splits. mu_std misses by 0.55 of the dwarf peak on the test grid.",
    },
    {
        "operator": "F_cov_bivariate_general",
        "desc": "full bivariate F_cov(Y,Q) — target space of V-JOINT",
        "constraints_tested": ["ALL"],
        "status": "OPEN",
        "tier": "[O]",
        "receipt": "this scan covered only 1-D slices",
        "note": "320 rows are 1-parameter slices; the joint problem "
        "over full F-space is the open computation",
    },
]


def main():
    scan_verdict, families = load_scan()
    gaps = gap_to_joint(families)

    dead = [o for o in OPERATOR_MATRIX if o["status"] == "DEAD"]
    open_ops = [o for o in OPERATOR_MATRIX if o["status"] == "OPEN"]

    result = {
        "artifact": "JOINT_FEASIBILITY_FCOV",
        "vector": "V-JOINT (Advanced Modus dossier 2026-12-04)",
        "date": "2026-12-04",
        "agent": "devin_cli",
        "scan_verdict_single_field": scan_verdict,
        "families": families,
        "gap_to_joint": gaps,
        "operator_matrix": OPERATOR_MATRIX,
        "joint_feasible_set_within_tested_operators": "EMPTY",
        "open_doors": [o["operator"] for o in open_ops],
        "verdict": (
            "EMPTY_WITHIN_CURRENT_OPERATOR_CLASSES — every isotropic/"
            "single-field/higher-derivative route is machine-checked dead. "
            "The joint problem is not 'find the right mu' but 'construct "
            "the shear-selective completion': an operator sensitive to "
            "traceless tidal shear sigma_munu that suppresses the l=2 "
            "Cassini quadrupole (generated at y~O(1), eta~1.8) while "
            "leaving the l=0 SPARC response intact. That operator does "
            "not exist in the corpus and has never been constructed [O]."
        ),
        "next_steps": [
            "Construct candidate shear-selective operators (covariant, "
            "c_T=1 safe: disformal/conformal or aether-shear couplings)",
            "Extend cassini_sparc_joint_scan.py machinery to 2-D F(Y,Q) "
            "grid for the surviving operator class",
            "Pre-register before running: joint scan is ~40min per slice",
        ],
        "epistemic_tier": "[D] for DEAD rows (receipted), [O] for OPEN",
    }
    OUT.write_text(json.dumps(result, indent=2) + "\n")
    print(f"wrote {OUT}")
    print(
        f"scan_verdict={scan_verdict}  families={ {k: v['n_joint'] for k, v in families.items()} }"
    )
    for fam, g in gaps.items():
        print(f"  gap[{fam}]: {g}")
    print(f"open_doors={result['open_doors']}")


if __name__ == "__main__":
    main()

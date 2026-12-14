#!/usr/bin/env python3
"""Build and validate the Res-Nova Domino Atlas.

The graph in this file is the curated source of truth for the 2026-12-10
dependency synthesis.  It deliberately separates proved algebra, declared
inputs, computations, empirical tests, interpretations, and open bridges.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from collections import defaultdict, deque
from pathlib import Path
from textwrap import dedent

ROOT = Path(__file__).resolve().parents[1]
OUTDIR = ROOT / "docs" / "domino_atlas"
GRAPH_PATH = OUTDIR / "domino_graph.json"
ATLAS_PATH = OUTDIR / "DOMINO_ATLAS.md"
RECEIPT_PATH = OUTDIR / "domino_receipt.json"

NODE_KINDS = {
    "substrate_formal",
    "geometry_formal",
    "law_input",
    "formal_theorem",
    "covariant_formal",
    "covariant_computation",
    "empirical",
    "observational_test",
    "cosmological_test",
    "unification_formal",
    "unification_computation",
    "open_problem",
    "interpretation",
    "target",
}
TIERS = {"P", "D", "E", "A", "O", "C", "X", "I", "MIXED"}
STATUSES = {
    "closed_math",
    "declared_input",
    "empirical_support",
    "consistency_pass",
    "mixed",
    "open",
    "falsified",
    "conditional",
    "adjacent_math",
    "target",
}
EDGE_TYPES = {
    "foundation",
    "algebraic_contact",
    "conditional_derivation",
    "construction",
    "embedding",
    "measurement",
    "empirical_test",
    "consistency_test",
    "interpretation",
    "open_bridge",
    "blocker",
    "falsifies",
    "target_requirement",
    "constraint",
    "quarantined_analogy",
}
EDGE_STATUSES = {
    "proved",
    "computed",
    "measured",
    "declared",
    "open",
    "mixed",
    "falsified",
    "interpretive",
    "conditional",
}


def n(
    id,
    label,
    kind,
    tier,
    status,
    completion,
    summary,
    evidence,
    nonclaims=None,
    verification=None,
):
    return {
        "id": id,
        "label": label,
        "kind": kind,
        "tier": tier,
        "status": status,
        "completion": completion,
        "summary": summary,
        "evidence": [{"path": p, "detail": d} for p, d in evidence],
        "nonclaims": nonclaims or [],
        "verification": verification or [],
    }


def e(source, target, type_, status, strength, note):
    return {
        "source": source,
        "target": target,
        "type": type_,
        "status": status,
        "strength": strength,
        "note": note,
    }


NODES = [
    # Substrate / First Rung
    n(
        "first_rung_finite",
        "First Rung finite core",
        "substrate_formal",
        "P",
        "closed_math",
        1.00,
        "Trit/Bit finite core: every resolution map is many-to-one, no inverse recovers the held state, and balanced gates are min/max on {-1,0,+1}.",
        [
            (
                "05_lean_formalization/FirstRungFinite.lean",
                "no_injective_resolution, no_recovery, tand_eq_min, tor_eq_max",
            )
        ],
        ["No physical realization of the trit is claimed."],
        ["cd 05_lean_formalization && lake env lean FirstRungFinite.lean"],
    ),
    n(
        "first_rung_tension",
        "Resolution tension τ(p)",
        "substrate_formal",
        "P",
        "closed_math",
        1.00,
        "Capacity split log₂3 = 1 + log₂(3/2); τ(p) is binary entropy of the resolution lean, with τ(0)=τ(1)=0 and τ(1/2)=1.",
        [
            (
                "05_lean_formalization/FirstRungTension.lean",
                "capacity_split, tension_half",
            )
        ],
        ["Real-analysis accounting only."],
    ),
    n(
        "first_rung_order",
        "Held trit stores order",
        "substrate_formal",
        "P",
        "closed_math",
        1.00,
        "At equal internal energy, the held/resolved free-energy gap is exactly kT ln2 τ(p), nonnegative and bounded by one bit.",
        [
            (
                "05_lean_formalization/FirstRungOrder.lean",
                "orderGap_eq, orderGap_nonneg, orderGap_le_bit",
            ),
            ("RULINGS.md", "R10"),
        ],
        ["Thermodynamic accounting only; no physical system is identified."],
    ),
    n(
        "balanced_arithmetic",
        "Balanced arithmetic object",
        "substrate_formal",
        "MIXED",
        "adjacent_math",
        0.85,
        "Held is the unique identity of balanced composition; bookkeeping composition is addition; the loop counter is countable. The founding identification aleph₀ = 0 is adopted [A].",
        [
            (
                "05_lean_formalization/BalancedArithmetic.lean",
                "balAdd_unique_identity, counter_countable",
            )
        ],
        ["The adopted identification is not a derivation of physics."],
    ),
    n(
        "held_resolution_odds",
        "Two directions through held",
        "substrate_formal",
        "P",
        "closed_math",
        1.00,
        "The two directions through held publish complementary bits; their leans are p and 1−p, so swapping direction inverts the odds.",
        [
            (
                "05_lean_formalization/HeldResolutionOdds.lean",
                "directions_invert_odds, directions_odds_round_trip",
            )
        ],
        ["No physical claim."],
    ),
    n(
        "held_odds_fixed_point",
        "Held odds fixed point",
        "substrate_formal",
        "P",
        "closed_math",
        1.00,
        "At p=1/2 the reciprocal odds meet at x=1, where μ_std(1)=1/√2.",
        [
            (
                "05_lean_formalization/HeldOddsFixedPoint.lean",
                "half_odds_is_one, half_odds_mu_std",
            )
        ],
        ["A fixed-point contact only; not a derivation of μ_std."],
    ),
    n(
        "held_odds_mu_std",
        "Live μ_std normalized-lean bridge",
        "substrate_formal",
        "P",
        "closed_math",
        1.00,
        "For x=odds(p), μ_std(x)=p/√(p²+(1−p)²), while μ_std(1/x)=(1−p)/√(p²+(1−p)²); the two squared direction components sum to one. The same module states the hyperbolic repackaging: the odds are the celerity coordinate and μ_std is its paired velocity.",
        [
            (
                "05_lean_formalization/HeldOddsMuStd.lean",
                "mu_std_up_odds_normalized, direction_components_square_to_one, up_odds_rapidity_log",
            )
        ],
        [
            "Exact algebra only. It does not identify a lean probability with |∇Φ|/a₀ and does not derive Postulate R.",
            "The rapidity/celerity theorem is a repackaging of the same algebra, not independent corroboration.",
        ],
        ["cd 05_lean_formalization && lake env lean HeldOddsMuStd.lean"],
    ),
    n(
        "chiral_fisher_potential",
        "Fisher curvature of the auxiliary potential",
        "substrate_formal",
        "P",
        "closed_math",
        1.00,
        "Negative binary-entropy curvature is Bernoulli Fisher information. The chiral coordinate m=2p-1 multiplies it by four, and auxPot is the unique zero-normalized potential whose slope is the Fisher-weighted quadratic lean.",
        [
            (
                "05_lean_formalization/ChiralFisherPotential.lean",
                "binEntropy_curvature_eq_neg_fisher, auxPot_unique",
            )
        ],
        [
            "Does not make Fisher-weighted response dynamically necessary and does not identify the lean with an acceleration."
        ],
        ["cd 05_lean_formalization && lake env lean ChiralFisherPotential.lean"],
    ),
    n(
        "desitter_gudermannian_scale",
        "Conditional 2π latitude scale",
        "geometry_formal",
        "P",
        "conditional",
        1.00,
        "If tanh of the rapidity is the input 1/(2π), the celerity is 1/√(4π²-1), μ_std of that celerity is 1/(2π), and the Gudermannian equates the circular latitude with arctan of the celerity.",
        [
            (
                "05_lean_formalization/DeSitterGudermannianBridge.lean",
                "sinh_artanh_two_pi_latitude, gudermannian_two_pi_latitude",
            )
        ],
        [
            "The factor 1/(2π) is an input. This does not derive a0 or identify acceleration with celerity."
        ],
        ["cd 05_lean_formalization && lake env lean DeSitterGudermannianBridge.lean"],
    ),
    n(
        "substrate_physical_identification",
        "Substrate-to-physics identification",
        "open_problem",
        "O",
        "open",
        0.08,
        "The missing dynamical identification that would say which physical degree of freedom is the held-trit lean and why its odds are the acceleration ratio.",
        [
            ("CANON.md", "R10/R11 and the two-input accounting"),
            (
                "manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.tex",
                "what comes next",
            ),
        ],
        [
            "The new normalized-lean theorem is only algebraic contact; it does not close this identification."
        ],
    ),
    # Geometric/chiral vocabulary
    n(
        "gate_holonomy",
        "Gate-holonomy susceptibility",
        "geometry_formal",
        "P",
        "adjacent_math",
        0.90,
        "The cap/gate geometry and κ susceptibility are machine-checked.",
        [
            (
                "05_lean_formalization/GateHolonomySusceptibility.lean",
                "gate/kappa susceptibility chain",
            )
        ],
        ["Does not derive the physical value θ=0.70."],
    ),
    n(
        "ceiling_separation",
        "Ceiling separation arithmetic",
        "geometry_formal",
        "P",
        "adjacent_math",
        0.95,
        "κ(7/10)=√(91/100) and κ(1/√2)=√(√2−1/2) are exactly distinct; ln2 < 7/10 < 1/√2.",
        [("05_lean_formalization/CeilingSeparation.lean", "separation_summary")],
        ["No provenance for the canonical input 7/10."],
    ),
    n(
        "drift_cone_duality",
        "Drift-cone complementary-angle duality",
        "geometry_formal",
        "P",
        "adjacent_math",
        0.80,
        "The cognitive drift reading and cap-geometric reading are the same angle measured from complementary axes; cosφ=3/10 gives the canonical chain.",
        [("05_lean_formalization/DriftConeDuality.lean", "canonical_chain")],
        ["The exactification cosφ=3/10 is a hypothesis, not a derivation."],
    ),
    n(
        "holocentricity_kernel",
        "Holocentric center-independence toy",
        "geometry_formal",
        "P",
        "adjacent_math",
        0.60,
        "In a finite toy, transitive symmetry plus invariant measurement implies the same measurement law at every center.",
        [("05_lean_formalization/Holocentricity.lean", "measure_center_independent")],
        ["Finite discrete kernel only; no continuous geometry or cosmology."],
    ),
    n(
        "chiral_band_declared",
        "Chiral band θ=0.70, κ=√0.91",
        "law_input",
        "A",
        "declared_input",
        1.00,
        "The chiral band is a ruled input: θ=0.70, κ=√(θ(2−θ))=√0.91.",
        [("RULINGS.md", "R3"), ("OPEN_PROBLEMS_AND_TESTS.md", "O8")],
        [
            "The band does not derive θ=0.70; O8 is only a consistency band under an open identification."
        ],
    ),
    # Live galaxy law and scale
    n(
        "mu_std_declared",
        "Live galaxy law μ_std",
        "law_input",
        "A",
        "declared_input",
        1.00,
        "μ_std(x)=x/√(1+x²), scored in the galaxy low-acceleration regime, is one of the theory's two irreducible inputs.",
        [("CANON.md", "theory in eleven lines, item 1"), ("RULINGS.md", "R1/R2")],
        ["Not zero-parameter; not yet selected by the covariant action."],
    ),
    n(
        "postulate_r_algebra",
        "Postulate R / celerity algebra",
        "formal_theorem",
        "P",
        "conditional",
        0.90,
        "Fisher angle = slope angle iff x=sinhψ; with F′=xμ_std this gives dF/dψ=x². C and R are the same postulate algebraically.",
        [
            (
                "05_lean_formalization/PostulateReduction.lean",
                "fisherAngle_iff_celerity, celerity_gives_postulateR",
            )
        ],
        ["The physical truth of the postulate is [O]."],
    ),
    n(
        "mustd_conditional_uniqueness",
        "Conditional μ_std uniqueness",
        "formal_theorem",
        "P",
        "conditional",
        0.95,
        "Postulate R plus normalization forces the celerity family and μ_std; F_std obeys F′=xμ_std and has positive convexity.",
        [
            (
                "05_lean_formalization/MuStdUniqueness.lean",
                "theorem_A_constitutive, theorem_A_celerity_forced",
            )
        ],
        [
            "Postulate R, the chiral coordinate, and μ′(0)=1 are inputs; not a first-principles derivation."
        ],
    ),
    n(
        "mustd_reciprocity",
        "μ_std reciprocity",
        "formal_theorem",
        "P",
        "closed_math",
        1.00,
        "For x>0, μ_std(1/x)=1/√(1+x²) and μ_std(x)²+μ_std(1/x)²=1.",
        [("05_lean_formalization/MuStdDuality.lean", "theorem_livedual")],
        ["Does not make x↦1/x a physical symmetry."],
    ),
    n(
        "temperature_ratio_algebra",
        "Unruh/de Sitter temperature ratio",
        "formal_theorem",
        "MIXED",
        "conditional",
        0.80,
        "a/√(a²+a_H²)=μ_std(a/a_H) exactly; the physical inertia/temperature reading remains open.",
        [
            (
                "05_lean_formalization/PostulateReduction.lean",
                "muStd_eq_temperature_ratio",
            )
        ],
        ["Algebra [P]; physical identification [O]."],
    ),
    n(
        "shape_selection_open",
        "What selects μ_std?",
        "open_problem",
        "O",
        "open",
        0.15,
        "The covariant action does not select μ_std; Q3 leaves an infinite admissible family. Postulate R is a selection postulate, not yet a derivation.",
        [
            (
                "audits/2026-12-01/constitutive-selection-and-scope-audit.md",
                "live covariant action does not select μ_std",
            ),
            (
                "CURRENT_STATE_READ_THIS_FIRST.md",
                "2026-12-02 constitutive-selection entry",
            ),
        ],
        [
            "Do not count Theorem A and the Fisher identity as independent corroborations."
        ],
    ),
    n(
        "a0_declared",
        "Acceleration scale a₀ as input",
        "law_input",
        "A",
        "declared_input",
        1.00,
        "a₀ is the second irreducible input; canon declares the cH₀/2π anchor while the 2π derivation remains open.",
        [("CANON.md", "item 5/item 10"), ("RULINGS.md", "R2")],
        ["Not derived from horizon thermodynamics."],
    ),
    n(
        "a0_measured",
        "SPARC a₀ measurement",
        "empirical",
        "D",
        "empirical_support",
        0.85,
        "μ_std extraction gives a₀=1.1607×10⁻¹⁰ m/s² (175 galaxies), bootstrap 95% [0.972,1.295]×10⁻¹⁰, containing both cH₀/2π and MOND's 1.2×10⁻¹⁰.",
        [
            (
                "02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json",
                "T1 baseline and bootstrap intervals",
            )
        ],
        ["A measurement with systematic scale dependence, not a derivation."],
    ),
    n(
        "scale_consistency_diagnostic",
        "a₀/H₀ scale-system diagnostic",
        "empirical",
        "D",
        "empirical_support",
        0.70,
        "On consistent distance scales the fitted a₀ and cH₀/2π agree within about 5%; the published-distance value remains scale-system dependent.",
        [
            (
                "02_galaxy_dynamics/a0_h0_scale_2026-12-03/ADDENDUM_SCALE_CONSISTENT.json",
                "post-hoc scale-consistent comparison",
            )
        ],
        ["Diagnostic, not a proof of the horizon identity."],
    ),
    n(
        "horizon_scale_open",
        "Horizon identity for a₀",
        "open_problem",
        "O",
        "open",
        0.10,
        "The derivation of a₀=cH₀/2π is open; KMS temperature matching cancels the needed 2π.",
        [
            ("OPEN_PROBLEMS_AND_TESTS.md", "O1 terminal/open status"),
            ("04_cosmology/TARGET_O1_A0_HORIZON_DERIVATION.md", "closure target"),
        ],
        ["Never cite the horizon formula as derived."],
    ),
    n(
        "a0_redshift_confounded",
        "High-redshift a₀(z)",
        "open_problem",
        "O",
        "open",
        0.25,
        "High-z values are elevated relative to z=0 but the within-survey shape does not follow a₀∝H(z); the f_DM route is itself offset at z≈0.",
        [
            ("OPEN_PROBLEMS_AND_TESTS.md", "O4"),
            ("CURRENT_STATE_READ_THIS_FIRST.md", "2026-12-03 O4 normalization entry"),
        ],
        ["Not evidence for or against horizon tracking yet."],
    ),
    # Covariant seat
    n(
        "aest_sz_embedding",
        "Skordis–Złośnik μ_std embedding",
        "covariant_formal",
        "P",
        "closed_math",
        1.00,
        "J_std(𝒴)=F_std(√𝒴) differentiates to J′=μ_std(√𝒴)/2, hence 2J′=μ_std; J′>0 for 𝒴>0.",
        [
            (
                "05_lean_formalization/SZStdEmbedding.lean",
                "hasDerivAt_Jstd, Jstd_deriv_pos",
            )
        ],
        [
            "Normalization λ_s remains an input; no field equation or solar-system claim."
        ],
    ),
    n(
        "aest_scalar_correspondence",
        "Finite scalar-channel correspondence",
        "covariant_formal",
        "P",
        "closed_math",
        0.90,
        "A finite scalar coupling keeps the total law exact within the stated bound; galaxy data fix the total law rather than λ_s.",
        [
            (
                "05_lean_formalization/AeSTTotalScalarCorrespondence.lean",
                "scalar-channel correspondence",
            ),
            ("CANON.md", "finite scalar coupling item"),
        ],
        ["λ_s is not derived."],
    ),
    n(
        "aest_endpoint_symbolic",
        "AeST endpoint Legendre/Hamiltonian verifiers",
        "covariant_computation",
        "D",
        "consistency_pass",
        0.85,
        "Recent SymPy scripts verify the auxiliary-eliminated endpoint rank, reduced ADM Legendre/Hamiltonian identities, nonlinear Legendre checks, and the zero-linear-Y quadratic scalar limit.",
        [
            (
                "scripts/verify_aest_auxiliary_elimination_endpoint.py",
                "auxiliary elimination endpoint",
            ),
            ("scripts/verify_aest_reduced_adm_endpoint.py", "reduced ADM endpoint"),
            (
                "scripts/verify_aest_live_quadratic_limit.py",
                "zero-linear-Y scalar limit",
            ),
            (
                "scripts/verify_aest_live_nonlinear_legendre.py",
                "nonlinear Legendre checks",
            ),
        ],
        [
            "Symbolic finite-dimensional verification, not a full field-theory Dirac closure or nonlinear stability proof."
        ],
        [
            "python3 scripts/verify_aest_auxiliary_elimination_endpoint.py",
            "python3 scripts/verify_aest_reduced_adm_endpoint.py",
            "python3 scripts/verify_aest_live_quadratic_limit.py",
        ],
    ),
    n(
        "tensor_speed",
        "Tensor speed c_T=c",
        "covariant_formal",
        "D",
        "conditional",
        0.70,
        "c_T=c is a structural derivation in the live minimal coupling and is essential after GW170817.",
        [
            ("TARGET_D8_TENSOR_SPEED.md", "tensor speed target"),
            ("FOR_REFEREES.md", "GW170817/disformal split audit order"),
        ],
        ["Ledger relabelled: TensorSpeed.lean is not itself the AeST proof."],
    ),
    n(
        "aqual_field_interface",
        "AQUAL weak-field interface",
        "covariant_formal",
        "MIXED",
        "conditional",
        0.55,
        "The AQUAL weak-field form and field-equation interface exist as cited/contract structure, but are not a complete derived relativistic field theory.",
        [
            ("05_lean_formalization/AQUALWeakForm.lean", "weak-form contract"),
            ("05_lean_formalization/AQUALWeakFormDraft.lean", "draft contract"),
        ],
        ["No integrability or complete action derivation claimed."],
    ),
    n(
        "nonlinear_stability_open",
        "Nonlinear covariant stability",
        "open_problem",
        "O",
        "open",
        0.15,
        "Nonlinear full-theory stability remains open despite endpoint and high-gradient checks.",
        [
            (
                "scripts/verify_aest_live_nonlinear_legendre.py",
                "scope caveat in file header",
            ),
            (
                "scripts/verify_aest_live_high_gradient_coercivity.py",
                "scope caveat in file header",
            ),
        ],
        ["Do not upgrade endpoint algebraic checks into nonlinear stability."],
    ),
    n(
        "full_dirac_algebra_open",
        "Gravity-coupled functional Dirac algebra",
        "open_problem",
        "O",
        "open",
        0.10,
        "No complete gravity-coupled functional Poisson/Dirac algebra is claimed; hypersurface deformation is inherited, not proved by finite-dimensional checkers.",
        [
            (
                "scripts/verify_aest_reduced_adm_endpoint.py",
                "scope caveat in file header",
            )
        ],
        ["Required for a complete covariant theory."],
    ),
    # Galaxy empirical sector
    n(
        "sparc_tier0",
        "SPARC Tier 0 comparison",
        "empirical",
        "D",
        "mixed",
        0.55,
        "At fixed prior means, GOD median reduced χ²=11.08 versus MOND 9.93; MOND is lower at this strict tier.",
        [("02_galaxy_dynamics/PARAMETER_LEDGER.json", "tier0_GOD/tier0_MOND")],
        ["Never claim 'beats MOND' or 'all 175 fit'."],
    ),
    n(
        "sparc_tier1",
        "SPARC Tier 1 comparison",
        "empirical",
        "D",
        "empirical_support",
        0.75,
        "Tier 1: GOD median 3.36/374 parameters, MOND 3.41/374, NFW cosmological-c 5.62/716; NFW carries 342 extra knobs.",
        [
            ("02_galaxy_dynamics/PARAMETER_LEDGER.json", "tier1 rows"),
            ("FOR_REFEREES.md", "generated referee numbers"),
        ],
        [
            "MOND uses the same μ form here; the comparison reduces largely to a₀ provenance."
        ],
    ),
    n(
        "lambda_s_profile",
        "λ_s profile on SPARC",
        "empirical",
        "D",
        "empirical_support",
        0.75,
        "One global finite λ_s does not beat λ_s=0 on held-out galaxies after M/L fitting; data fix the total law, not λ_s.",
        [
            (
                "02_galaxy_dynamics/D9_SPARC_PROFILE_2026-12-01.md",
                "D9 scalar-channel response",
            )
        ],
        ["Negative/constraint evidence, not a selection of zero."],
    ),
    n(
        "stickiness_rc100",
        "Stickiness on RC100",
        "empirical",
        "D",
        "empirical_support",
        0.60,
        "At fixed acceleration, denser galaxies get less boost at −3.2σ on RC100.",
        [
            ("CANON.md", "stickiness item"),
            (
                "manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.tex",
                "stickiness result",
            ),
        ],
        ["Sample-specific; resolved SPARC follow-up remains open."],
    ),
    n(
        "independent_replication_open",
        "Independent replication",
        "open_problem",
        "O",
        "open",
        0.05,
        "No independent external replication or peer-reviewed confirmation exists.",
        [("FOR_REFEREES.md", "recommended citation posture")],
        ["Internal reproducibility is not external replication."],
    ),
    # Local low-acceleration and external empirical constraints
    n(
        "wide_binary_disputed",
        "Wide-binary tests disputed",
        "observational_test",
        "MIXED",
        "mixed",
        0.25,
        "In the corpus's pre-registered Gaia wide-binary pipeline, the pure full-internal-boost model is excluded, while Newtonian/EFE/screening branches carry no stable verdict because a 2–5 kAU systematic dominates. External literature remains split between null and anomaly claims.",
        [
            (
                "02_galaxy_dynamics/WIDE_BINARY_FISH_2026-10-04.md",
                "pre-registered verdict and systematic caveat",
            ),
            (
                "02_galaxy_dynamics/literature_sweep_2026-10-28/REPORT.md",
                "wide-binary literature split",
            ),
        ],
        ["Not currently decision-grade evidence for or against the live theory."],
    ),
    n(
        "oort_cloud_constraint",
        "Oort-cloud/local-screening constraint",
        "observational_test",
        "MIXED",
        "mixed",
        0.20,
        "The Oort cloud is a robust failure for unscreened AQUAL, while more elaborate screened theories are not ruled out; the corpus's working screens require additional declared structure.",
        [
            (
                "02_galaxy_dynamics/literature_sweep_2026-10-28/REPORT.md",
                "Oort/cloud and screening review",
            ),
            (
                "02_galaxy_dynamics/OORT_TORQUE_2026-10-16.md",
                "corpus Oort torque record",
            ),
        ],
        [
            "Does not rule out the canonical galaxy law by itself; it constrains screening/covariant completion branches."
        ],
    ),
    n(
        "external_rar_literature",
        "External RAR literature context",
        "empirical",
        "C",
        "mixed",
        0.45,
        "Independent literature supports a strong radial-acceleration regularity while warning that SPARC's dynamical range does not uniquely determine the interpolating function.",
        [
            (
                "02_galaxy_dynamics/literature_sweep_2026-10-28/REPORT.md",
                "external literature sweep",
            )
        ],
        [
            "This is literature support for the empirical regularity, not independent replication of Res-Nova."
        ],
    ),
    # Observation tier
    n(
        "optical_map_v0",
        "Single-metric observation-tier optical map",
        "interpretation",
        "O",
        "open",
        0.35,
        "The optical map must use one shared metric because GW170817 rules out a light-only disformal effect by many orders of magnitude.",
        [
            (
                "03_observer_jwst/OPTICAL_MAP_v0_2026-11-25.md",
                "C1/C2 constraints and map",
            ),
            (
                "03_observer_jwst/OBSERVATION_TIER_DIRECTIVE_2026-11-25.md",
                "two-tier directive",
            ),
        ],
        ["Construction [O]; not empirical support for dark-matter replacement."],
    ),
    n(
        "pom1v2_lensing",
        "P-OM-1 v2 weak-lensing tests",
        "observational_test",
        "MIXED",
        "mixed",
        0.35,
        "KiDS-1000 re-test passed, but the blind KiDS-Legacy/GAMA DR4 combined endpoint failed; late types consistently pass.",
        [
            (
                "03_observer_jwst/OPTICAL_MAP_v0_2026-11-25.md",
                "P-OM-1 test history and blind endpoints",
            )
        ],
        ["Cannot count the optical map as established."],
    ),
    n(
        "clusters_d10",
        "Cluster-scale D10 tests",
        "observational_test",
        "MIXED",
        "mixed",
        0.20,
        "R500 has passes in some configurations but R200 robustly fails or remains open; multiple screening/cosh routes are falsified.",
        [
            ("TARGET_D10_CLUSTERS.md", "cluster target ledger"),
            ("CURRENT_STATE_READ_THIS_FIRST.md", "D10/X-COP entries"),
        ],
        ["No cluster-scale closure."],
    ),
    n(
        "jwst_target_inventory",
        "JWST z>10 spectroscopic target inventory",
        "observational_test",
        "D",
        "consistency_pass",
        0.60,
        "50 secure spectra / 48 unique physical galaxies across 8 fields out to z=14.4441; old CEERS anchor retired.",
        [("03_observer_jwst/JWST_ZGT10_SPEC_TARGETS_2026-11-26.md", "target list")],
        ["A target inventory is not evidence for the theory."],
    ),
    # Cosmology
    n(
        "aest_q4_branch",
        "AeST Q⁴ radiation-tracker branch",
        "covariant_computation",
        "D",
        "conditional",
        0.60,
        "The sole surviving in-seat cosmological branch is a pure quartic radiation tracker with covariant running λ_s and Q̄∝1/a.",
        [
            (
                "audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md",
                "scope and branch definition",
            )
        ],
        ["ε_Q/ΔN_eff is fixed/tuned; this is not a derived dark-radiation abundance."],
    ),
    n(
        "q4_cmb_bao_pk",
        "Q⁴ Planck+DESI+P(k) consistency pass",
        "cosmological_test",
        "D",
        "consistency_pass",
        0.65,
        "The joint fit gives Δχ²=+1.82 over 626 bins versus ΛCDM at ΔN_eff=0.270; a pass/tie, not a win, and CDM remains in the fit.",
        [
            (
                "audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md",
                "joint fit comparison table and verdict",
            )
        ],
        ["Not a replacement for ΛCDM or dark matter in the CMB."],
    ),
    n(
        "epsilon_q_open",
        "ε_Q / dark-radiation abundance input",
        "open_problem",
        "O",
        "open",
        0.25,
        "ε_Q is fixed/tuned in the fit; deriving it is an open compression target.",
        [("audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md", "fixed ΔN_eff/ε_Q settings")],
        ["Count it in parameter-ledgers before model comparison."],
    ),
    n(
        "cdm_replacement_open",
        "Dark-matter replacement in the CMB",
        "open_problem",
        "O",
        "open",
        0.10,
        "The Q⁴ fit still includes and fits ω_cdm. ITT does not yet derive an effective ρ_cdm(a,k), pressure, sound speed, and anisotropic stress.",
        [
            (
                "audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md",
                "fit variables include ω_cdm",
            )
        ],
        ["The pass is inside a CDM cosmology."],
    ),
    n(
        "primordial_inputs_open",
        "Primordial/baryon/τ inputs",
        "open_problem",
        "O",
        "open",
        0.05,
        "The theory does not yet supply the baryon budget, primordial amplitude A_s, tilt n_s, or reionization optical depth τ.",
        [
            (
                "audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md",
                "five standard varied parameters and fixed τ",
            )
        ],
        ["These are cosmological inputs for every theory until derived."],
    ),
    n(
        "flrw_scalar_decoupling",
        "Homogeneous scalar decoupling",
        "covariant_formal",
        "P",
        "closed_math",
        0.90,
        "Homogeneous FLRW scalar decoupling is machine-checked and cuts the dynamical-fluid version of the dark-energy story.",
        [
            ("CANON.md", "homogeneous scalar decoupling reference"),
            ("OPEN_PROBLEMS_AND_TESTS.md", "O3"),
        ],
        ["Does not produce ΩΛ=ln2."],
    ),
    n(
        "omega_ln2_consistency",
        "ΩΛ=ln2 consistency tests",
        "cosmological_test",
        "D",
        "consistency_pass",
        0.40,
        "ΩΛ=ln2 is consistent at about 1.2–1.4σ in CMB+BAO+SN combinations, but consistency is not a derivation and geometric probes constrain optical explanations.",
        [
            (
                "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json",
                "delta chi2 and verdicts",
            ),
            ("OPEN_PROBLEMS_AND_TESTS.md", "O3"),
        ],
        ["Do not cite ΩΛ=ln2 as a result."],
    ),
    n(
        "d5_nonlinear_bounded",
        "D5 nonlinear structure bounded consistency",
        "cosmological_test",
        "D",
        "consistency_pass",
        0.60,
        "The k0 sensitivity sweep keeps nonlinear enhancement below the 5% tension ceiling within the parameterized Vainshtein-class framework.",
        [
            (
                "04_cosmology/D5_RUN/d5_k0_sensitivity_report.json",
                "sensitivity sweep conclusions",
            )
        ],
        ["Not exact-model validation; no model-specific N-body exists."],
    ),
    n(
        "dark_energy_replacement_open",
        "Dark-energy replacement/derivation",
        "open_problem",
        "O",
        "open",
        0.10,
        "No covariant action currently produces ΩΛ=ln2 or otherwise replaces dark energy without inserting it.",
        [("OPEN_PROBLEMS_AND_TESTS.md", "O3 closure path")],
        ["Homogeneous decoupling and consistency tests do not close this."],
    ),
    # SM / unification
    n(
        "heterotic_choice",
        "Heterotic AGLP + Z₂ Wilson-line choice",
        "law_input",
        "A",
        "declared_input",
        1.00,
        "One heterotic choice — an SU(5) line bundle plus a Z₂ Wilson line — is the input seed for the SM construction.",
        [
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS.md",
                "item 1 and bottom line",
            )
        ],
        ["The choice itself is not yet derived by ITT."],
    ),
    n(
        "sm_selection_open",
        "Upstream SM/bundle selection",
        "open_problem",
        "O",
        "open",
        0.10,
        "The heterotic AGLP bundle, Z₂ Wilson line, and any relation between the SM trit geometry and the First Rung substrate remain unselected inputs or analogies rather than derived consequences.",
        [
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS.md",
                "bottom line: the choice itself is not derived",
            ),
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS_POSTULATES.md",
                "postulate A attack",
            ),
        ],
        [
            "Do not conflate the SM trit geometry with the First Rung's logical trit state."
        ],
    ),
    n(
        "sm_gauge_structure",
        "SM gauge structure",
        "unification_formal",
        "P",
        "closed_math",
        0.95,
        "The SU(5)/Z₂ commutant gives the SM gauge blocks, hypercharges, Z₆ quotient, and anomaly cancellation per generation.",
        [
            ("05_lean_formalization/SMGaugeFromSU5.lean", "SMGaugeFromSU5"),
            ("06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS.md", "item 1"),
        ],
        ["Arithmetic/structure proof, not yet a physical vacuum selection."],
    ),
    n(
        "three_families_index",
        "Three-family index arithmetic",
        "unification_formal",
        "P",
        "closed_math",
        0.95,
        "AGLP index arithmetic gives three families after the free Z₂ quotient; CP² index arithmetic has χ(O(1))=3.",
        [
            ("05_lean_formalization/AGLPIndex.lean", "AGLPIndex"),
            ("05_lean_formalization/ITTProgramLemmas.lean", "index lemmas"),
        ],
        ["HRR itself is imported mathematical background; not derived in Lean here."],
    ),
    n(
        "bundle_selection",
        "Geometric μ-symmetry bundle selection",
        "unification_computation",
        "D",
        "mixed",
        0.55,
        "Geometric μ-symmetry screens narrow the survivor class; canon records two bundles, with Bundle I carrying the exact-MSSM branch.",
        [
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS_POSTULATES.md",
                "P9 and updates",
            ),
            ("CANON.md", "SM selection item"),
        ],
        ["Within screened classes only; R-symmetry routes fail."],
    ),
    n(
        "exact_mssm_branch",
        "Bundle I exact-MSSM branch",
        "unification_computation",
        "D",
        "conditional",
        0.60,
        "Bundle I has an exact-MSSM vacuum branch with an allowed top mass term.",
        [
            ("CANON.md", "Bundle I exact-MSSM item"),
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS.md",
                "model selection/couplings",
            ),
        ],
        [
            "Top mass needs singlet-dressed operators; dressed values and matter parity not fixed."
        ],
    ),
    n(
        "bundle_vacuum_open",
        "Bundle I μ vacuum / quartic rank",
        "open_problem",
        "O",
        "open",
        0.20,
        "The μ term is reduced to the rank of one quartic form Q; μ∝⟨S45⟩ where it arises, and μ=0 exactly is phenomenologically excluded.",
        [
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS_BUNDLE1_VACUUM.md",
                "L1-L5 and quartic criterion",
            )
        ],
        ["Q ranks, spectrum, top Yukawa, and matter parity not computed."],
    ),
    n(
        "couplings_open",
        "Dressed couplings and matter parity",
        "open_problem",
        "O",
        "open",
        0.20,
        "The dressed top coupling, matter parity, Kähler metrics, and coupling values remain open.",
        [
            (
                "manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.tex",
                "what comes next",
            ),
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS.md",
                "items 6 and 9",
            ),
        ],
        [
            "α_s is standard SUSY-GUT behavior with M_S dependence, not a unique prediction yet."
        ],
    ),
    n(
        "trit_geometry_sm",
        "Three-trit manifold exact-MSSM geometry",
        "unification_computation",
        "D",
        "conditional",
        0.50,
        "The three-trit manifold (P²)³ gives three families and a smooth exact-MSSM candidate in the computational analysis.",
        [("CANON.md", "three-trit manifold item")],
        [
            "Do not conflate this trit label with the First Rung's held-trit logical state (R10 warning)."
        ],
    ),
    n(
        "koide_phase_partial",
        "Lepton Koide phase residue",
        "unification_computation",
        "MIXED",
        "mixed",
        0.35,
        "The lepton phase can be written as one CP-odd flavon phase 2/3−π, but quark-sector universality fails strongly.",
        [
            (
                "06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS_POSTULATES.md",
                "P1/P1b",
            )
        ],
        ["Lepton-only; not a universal ITT prediction."],
    ),
    # Rest energy / thermodynamic bridge
    n(
        "rest_energy_bits",
        "Rest energy from bits",
        "formal_theorem",
        "P",
        "closed_math",
        0.85,
        "½Nk_BT_Unruh = Mc² exactly in the formal equipartition chain; on the cosmic horizon the same algebra gives 2M_critc².",
        [
            (
                "05_lean_formalization/EquipartitionRestEnergy.lean",
                "EquipartitionRestEnergy",
            )
        ],
        ["Algebraic chain; physical ontology remains interpretive."],
    ),
    n(
        "unruh_reading_open",
        "Physical reading of temperature/inertia",
        "open_problem",
        "O",
        "open",
        0.20,
        "The physical reading inertia ∝ T_Minkowski/T_deSitter and what selects the chirality potential remain open.",
        [
            (
                "manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.tex",
                "what comes next item 4",
            )
        ],
        ["The temperature-ratio algebra does not close this."],
    ),
    n(
        "complete_itt_theory",
        "Complete ITT / Res-Nova theory",
        "target",
        "O",
        "target",
        0.0,
        "The target: a first-principles, covariant, empirically validated theory compressing substrate, gravity, galaxies, observation, cosmology, and particle physics.",
        [("OPEN_PROBLEMS_AND_TESTS.md", "what would actually finish the physics")],
        ["Not current reality; this node is the finish line, not a claim."],
    ),
]

EDGES = [
    # substrate chain
    e(
        "first_rung_finite",
        "first_rung_tension",
        "foundation",
        "proved",
        1.0,
        "Finite resolution loss supplies the state space for tension accounting.",
    ),
    e(
        "first_rung_tension",
        "first_rung_order",
        "foundation",
        "proved",
        1.0,
        "τ(p) is exactly the entropy factor in the order gap.",
    ),
    e(
        "first_rung_finite",
        "balanced_arithmetic",
        "foundation",
        "proved",
        1.0,
        "Balanced composition uses the same trit carrier.",
    ),
    e(
        "first_rung_order",
        "balanced_arithmetic",
        "foundation",
        "proved",
        0.9,
        "The order/tension accounting is reused as the price layer.",
    ),
    e(
        "balanced_arithmetic",
        "held_resolution_odds",
        "construction",
        "proved",
        0.9,
        "Balanced resolution directions define the complementary leans.",
    ),
    e(
        "held_resolution_odds",
        "held_odds_fixed_point",
        "conditional_derivation",
        "proved",
        1.0,
        "Odds inversion has fixed point x=1 at p=1/2.",
    ),
    e(
        "held_resolution_odds",
        "held_odds_mu_std",
        "conditional_derivation",
        "proved",
        1.0,
        "The new module rewrites the same odds through live μ_std.",
    ),
    e(
        "held_odds_fixed_point",
        "held_odds_mu_std",
        "foundation",
        "proved",
        0.8,
        "The fixed point is the p=1/2 special case of the normalized-lean identity.",
    ),
    e(
        "held_odds_mu_std",
        "mu_std_declared",
        "algebraic_contact",
        "proved",
        0.45,
        "The formulas make exact contact, but the physical identification is missing.",
    ),
    e(
        "held_odds_mu_std",
        "substrate_physical_identification",
        "open_bridge",
        "open",
        0.10,
        "Closing the hinge requires a physical variable identification, not more algebra alone.",
    ),
    e(
        "first_rung_tension",
        "chiral_fisher_potential",
        "conditional_derivation",
        "proved",
        0.70,
        "Binary-entropy curvature is Bernoulli Fisher information, then the chiral coordinate.",
    ),
    e(
        "chiral_fisher_potential",
        "mu_std_declared",
        "algebraic_contact",
        "proved",
        0.40,
        "On the live branch the stationary slope is the Fisher-weighted lean. Selection stays open.",
    ),
    e(
        "chiral_fisher_potential",
        "substrate_physical_identification",
        "open_bridge",
        "open",
        0.12,
        "Uniqueness is for a declared response principle, not a derived physical law.",
    ),
    e(
        "desitter_gudermannian_scale",
        "mu_std_declared",
        "conditional_derivation",
        "conditional",
        0.35,
        "The 2π latitude is assumed. The paired celerity and μ_std value then follow.",
    ),
    e(
        "desitter_gudermannian_scale",
        "substrate_physical_identification",
        "open_bridge",
        "open",
        0.10,
        "A horizon reading of 1/(2π) is not derived here.",
    ),
    e(
        "substrate_physical_identification",
        "shape_selection_open",
        "open_bridge",
        "open",
        0.10,
        "A substrate derivation of the celerity/rapidity postulate would constrain the shape.",
    ),
    e(
        "shape_selection_open",
        "mu_std_declared",
        "blocker",
        "open",
        0.20,
        "Until selection closes, μ_std remains an input.",
    ),
    # chiral geometry adjacent support
    e(
        "gate_holonomy",
        "ceiling_separation",
        "foundation",
        "proved",
        0.9,
        "The same κ map generates both ceiling values.",
    ),
    e(
        "ceiling_separation",
        "drift_cone_duality",
        "foundation",
        "proved",
        0.85,
        "The separation supplies the exact canonical values used in the duality.",
    ),
    e(
        "drift_cone_duality",
        "chiral_band_declared",
        "interpretation",
        "interpretive",
        0.35,
        "The same angle has two readings, but the seed remains a hypothesis.",
    ),
    e(
        "chiral_band_declared",
        "substrate_physical_identification",
        "open_bridge",
        "open",
        0.20,
        "The band may become part of the substrate ontology only after independent derivation.",
    ),
    # law formalization
    e(
        "postulate_r_algebra",
        "mustd_conditional_uniqueness",
        "conditional_derivation",
        "proved",
        0.90,
        "Postulate R plus normalization forces the celerity family and μ_std.",
    ),
    e(
        "mustd_conditional_uniqueness",
        "mu_std_declared",
        "conditional_derivation",
        "conditional",
        0.70,
        "The shape is conditionally explained but the postulate remains an input.",
    ),
    e(
        "mu_std_declared",
        "mustd_reciprocity",
        "foundation",
        "proved",
        1.0,
        "The live formula has the exact reciprocal-square duality.",
    ),
    e(
        "mu_std_declared",
        "temperature_ratio_algebra",
        "algebraic_contact",
        "proved",
        0.80,
        "The temperature ratio is algebraically identical to μ_std.",
    ),
    e(
        "temperature_ratio_algebra",
        "unruh_reading_open",
        "open_bridge",
        "open",
        0.20,
        "The physical inertia/temperature identification is not established.",
    ),
    e(
        "unruh_reading_open",
        "horizon_scale_open",
        "open_bridge",
        "open",
        0.15,
        "A physical thermal reading is part of any future scale derivation.",
    ),
    # scale
    e(
        "a0_declared",
        "a0_measured",
        "measurement",
        "measured",
        0.90,
        "SPARC measures the declared scale under μ_std.",
    ),
    e(
        "a0_measured",
        "scale_consistency_diagnostic",
        "empirical_test",
        "measured",
        0.75,
        "Distance-scale consistency reduces much of the apparent horizon gap.",
    ),
    e(
        "scale_consistency_diagnostic",
        "horizon_scale_open",
        "open_bridge",
        "open",
        0.25,
        "Numerical consistency does not derive the 2π.",
    ),
    e(
        "a0_redshift_confounded",
        "horizon_scale_open",
        "blocker",
        "open",
        0.30,
        "The redshift test is currently confounded, so it cannot close O1.",
    ),
    # covariant embedding
    e(
        "mu_std_declared",
        "aest_sz_embedding",
        "embedding",
        "proved",
        1.0,
        "J_std differentiates to the live total law.",
    ),
    e(
        "aest_sz_embedding",
        "aest_scalar_correspondence",
        "embedding",
        "proved",
        0.90,
        "The finite scalar channel preserves the same total law within the bound.",
    ),
    e(
        "aest_sz_embedding",
        "aest_endpoint_symbolic",
        "construction",
        "computed",
        0.85,
        "Endpoint verifiers use the live AeST branch.",
    ),
    e(
        "aest_scalar_correspondence",
        "aest_endpoint_symbolic",
        "construction",
        "computed",
        0.75,
        "The scalar correspondence bounds/parameters enter the endpoint branch.",
    ),
    e(
        "aest_endpoint_symbolic",
        "nonlinear_stability_open",
        "open_bridge",
        "open",
        0.20,
        "Endpoint algebra is not nonlinear stability.",
    ),
    e(
        "aest_endpoint_symbolic",
        "full_dirac_algebra_open",
        "open_bridge",
        "open",
        0.15,
        "Finite-dimensional checks do not prove the functional algebra.",
    ),
    e(
        "aest_sz_embedding",
        "tensor_speed",
        "construction",
        "conditional",
        0.70,
        "The minimal covariant seat is the structural home of c_T=c.",
    ),
    e(
        "aest_sz_embedding",
        "aqual_field_interface",
        "construction",
        "conditional",
        0.60,
        "The quasistatic reduction is the interface to galaxy dynamics.",
    ),
    # galaxy empirics
    e(
        "mu_std_declared",
        "sparc_tier0",
        "empirical_test",
        "measured",
        0.75,
        "The declared law is scored at the strict tier.",
    ),
    e(
        "a0_declared",
        "sparc_tier0",
        "empirical_test",
        "measured",
        0.75,
        "The declared scale enters the strict scoring.",
    ),
    e(
        "mu_std_declared",
        "sparc_tier1",
        "empirical_test",
        "measured",
        0.85,
        "The declared law is scored with matched nuisance parameters.",
    ),
    e(
        "a0_measured",
        "sparc_tier1",
        "measurement",
        "measured",
        0.85,
        "The measured scale is the empirical anchor.",
    ),
    e(
        "sparc_tier1",
        "lambda_s_profile",
        "empirical_test",
        "measured",
        0.75,
        "The same SPARC system tests whether finite λ_s improves held-out fits.",
    ),
    e(
        "sparc_tier1",
        "stickiness_rc100",
        "empirical_test",
        "measured",
        0.60,
        "Galaxy scaling residuals supply the stickiness diagnostic.",
    ),
    e(
        "sparc_tier1",
        "independent_replication_open",
        "open_bridge",
        "open",
        0.10,
        "Independent replication is still absent.",
    ),
    e(
        "sparc_tier0",
        "independent_replication_open",
        "open_bridge",
        "open",
        0.10,
        "Strict-tier weakness increases the need for external replication.",
    ),
    e(
        "sparc_tier1",
        "external_rar_literature",
        "consistency_test",
        "mixed",
        0.45,
        "External RAR literature contextualizes but does not replicate the Res-Nova fit.",
    ),
    e(
        "external_rar_literature",
        "independent_replication_open",
        "open_bridge",
        "open",
        0.15,
        "Independent RAR literature is not independent replication of this theory's exact pipeline and claims.",
    ),
    e(
        "aqual_field_interface",
        "wide_binary_disputed",
        "empirical_test",
        "mixed",
        0.30,
        "The weak-field law implies wide-binary behavior only after the external-field/screening branch is fixed.",
    ),
    e(
        "aqual_field_interface",
        "oort_cloud_constraint",
        "empirical_test",
        "mixed",
        0.25,
        "Unscreened AQUAL fails the Oort constraint; branch-dependent screening remains open.",
    ),
    # observation tier
    e(
        "aqual_field_interface",
        "optical_map_v0",
        "construction",
        "interpretive",
        0.40,
        "The same potential/phantom geometry is proposed to govern lensing observation.",
    ),
    e(
        "tensor_speed",
        "optical_map_v0",
        "constraint",
        "proved",
        0.90,
        "GW170817 forces a shared single metric rather than a light-only optical coupling.",
    ),
    e(
        "optical_map_v0",
        "pom1v2_lensing",
        "empirical_test",
        "mixed",
        0.40,
        "The map predicts phantom lensing; tests are mixed/failed on the blind combined endpoint.",
    ),
    e(
        "optical_map_v0",
        "clusters_d10",
        "empirical_test",
        "mixed",
        0.30,
        "Cluster-scale phantom mass must reproduce hydrostatic/lensing masses.",
    ),
    e(
        "a0_redshift_confounded",
        "jwst_target_inventory",
        "empirical_test",
        "measured",
        0.40,
        "JWST targets define the high-z test population but do not confirm a₀(z).",
    ),
    # cosmology
    e(
        "aest_sz_embedding",
        "aest_q4_branch",
        "construction",
        "computed",
        0.70,
        "The Q⁴ branch is the surviving in-seat cosmological sector.",
    ),
    e(
        "aest_q4_branch",
        "q4_cmb_bao_pk",
        "consistency_test",
        "measured",
        0.75,
        "The branch is evaluated against Planck, DESI BAO, and P(k).",
    ),
    e(
        "epsilon_q_open",
        "q4_cmb_bao_pk",
        "measurement",
        "declared",
        0.50,
        "ε_Q/ΔN_eff is fixed in the fit rather than derived.",
    ),
    e(
        "q4_cmb_bao_pk",
        "cdm_replacement_open",
        "open_bridge",
        "open",
        0.15,
        "The fit includes CDM, so replacement remains open.",
    ),
    e(
        "q4_cmb_bao_pk",
        "primordial_inputs_open",
        "open_bridge",
        "open",
        0.10,
        "Standard primordial and baryon inputs are not supplied by ITT.",
    ),
    e(
        "flrw_scalar_decoupling",
        "dark_energy_replacement_open",
        "blocker",
        "open",
        0.35,
        "The homogeneous scalar decouples, cutting the naive dynamical-fluid replacement route.",
    ),
    e(
        "omega_ln2_consistency",
        "dark_energy_replacement_open",
        "open_bridge",
        "open",
        0.25,
        "Consistency does not derive ΩΛ=ln2.",
    ),
    e(
        "aest_q4_branch",
        "d5_nonlinear_bounded",
        "consistency_test",
        "measured",
        0.60,
        "The same cosmological sector is tested in parameterized nonlinear structure.",
    ),
    e(
        "d5_nonlinear_bounded",
        "cdm_replacement_open",
        "open_bridge",
        "open",
        0.25,
        "Bounded consistency within a parameterized framework is not exact-model replacement.",
    ),
    # SM/unification
    e(
        "heterotic_choice",
        "sm_gauge_structure",
        "construction",
        "proved",
        0.95,
        "The heterotic choice yields the SM gauge structure.",
    ),
    e(
        "heterotic_choice",
        "three_families_index",
        "construction",
        "proved",
        0.95,
        "The same construction yields the three-family index arithmetic.",
    ),
    e(
        "heterotic_choice",
        "sm_selection_open",
        "open_bridge",
        "open",
        0.15,
        "The construction works after the choice; it does not explain the choice.",
    ),
    e(
        "sm_gauge_structure",
        "bundle_selection",
        "construction",
        "computed",
        0.65,
        "Model selection operates within the SM survivor class.",
    ),
    e(
        "three_families_index",
        "bundle_selection",
        "construction",
        "computed",
        0.65,
        "Family index constrains the model class.",
    ),
    e(
        "bundle_selection",
        "exact_mssm_branch",
        "construction",
        "computed",
        0.65,
        "Bundle I carries the exact-MSSM vacuum branch.",
    ),
    e(
        "exact_mssm_branch",
        "bundle_vacuum_open",
        "open_bridge",
        "open",
        0.25,
        "The μ mechanism is reduced to quartic rank computations.",
    ),
    e(
        "exact_mssm_branch",
        "couplings_open",
        "open_bridge",
        "open",
        0.20,
        "Dressed couplings and matter parity remain open.",
    ),
    e(
        "trit_geometry_sm",
        "exact_mssm_branch",
        "quarantined_analogy",
        "interpretive",
        0.25,
        "The trit geometry is part of the SM construction but must not be conflated with the First Rung trit.",
    ),
    e(
        "koide_phase_partial",
        "couplings_open",
        "open_bridge",
        "open",
        0.30,
        "The flavon phase is a residue of the coupling/flavor program.",
    ),
    # rest energy / thermodynamic contacts
    e(
        "temperature_ratio_algebra",
        "rest_energy_bits",
        "algebraic_contact",
        "proved",
        0.45,
        "Both use the Unruh/temperature algebraic chain, but their physical readings differ.",
    ),
    e(
        "rest_energy_bits",
        "unruh_reading_open",
        "open_bridge",
        "open",
        0.20,
        "The physical meaning of the Unruh chain remains interpretive.",
    ),
    # finish-line requirements
    e(
        "substrate_physical_identification",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.10,
        "Required for a first-principles substrate theory.",
    ),
    e(
        "shape_selection_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.20,
        "Required to remove μ_std as an input.",
    ),
    e(
        "horizon_scale_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.15,
        "Required to remove a₀ as an input or explain its scale.",
    ),
    e(
        "nonlinear_stability_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.20,
        "Required for a complete covariant theory.",
    ),
    e(
        "full_dirac_algebra_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.15,
        "Required for canonical completeness.",
    ),
    e(
        "independent_replication_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.10,
        "Required for external acceptance.",
    ),
    e(
        "pom1v2_lensing",
        "complete_itt_theory",
        "target_requirement",
        "mixed",
        0.35,
        "Observation tier must become predictive rather than mixed.",
    ),
    e(
        "clusters_d10",
        "complete_itt_theory",
        "target_requirement",
        "mixed",
        0.20,
        "Cluster scale must close.",
    ),
    e(
        "wide_binary_disputed",
        "complete_itt_theory",
        "target_requirement",
        "mixed",
        0.20,
        "A branch-fixed wide-binary prediction must survive methodologically clean data.",
    ),
    e(
        "oort_cloud_constraint",
        "complete_itt_theory",
        "target_requirement",
        "mixed",
        0.15,
        "The local-screening branch must not fail the Oort constraint.",
    ),
    e(
        "cdm_replacement_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.10,
        "Required for dark-matter replacement in cosmology.",
    ),
    e(
        "dark_energy_replacement_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.10,
        "Required for dark-energy replacement.",
    ),
    e(
        "primordial_inputs_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.05,
        "Required for a complete cosmology.",
    ),
    e(
        "bundle_vacuum_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.20,
        "Required for the SM vacuum/μ sector.",
    ),
    e(
        "couplings_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.20,
        "Required for predictive particle physics.",
    ),
    e(
        "sm_selection_open",
        "complete_itt_theory",
        "target_requirement",
        "open",
        0.10,
        "Required for a first-principles rather than phenomenologically selected SM sector.",
    ),
]

SPINES = [
    {
        "id": "substrate_contact_spine",
        "label": "Substrate → live-law algebraic contact spine",
        "nodes": [
            "first_rung_finite",
            "first_rung_tension",
            "first_rung_order",
            "balanced_arithmetic",
            "held_resolution_odds",
            "held_odds_mu_std",
            "mu_std_declared",
        ],
        "reading": "A real proof-carrying algebraic chain now exists, but the last edge is contact rather than physical derivation.",
    },
    {
        "id": "covariant_gravity_spine",
        "label": "Declared law → covariant gravity spine",
        "nodes": [
            "mu_std_declared",
            "aest_sz_embedding",
            "aest_scalar_correspondence",
            "aest_endpoint_symbolic",
            "nonlinear_stability_open",
        ],
        "reading": "Strongest continuous physics-mathematics run; it stops at nonlinear stability/full Dirac closure.",
    },
    {
        "id": "galaxy_empirical_spine",
        "label": "Declared law/scale → galaxy evidence spine",
        "nodes": [
            "mu_std_declared",
            "a0_declared",
            "a0_measured",
            "sparc_tier1",
            "lambda_s_profile",
            "independent_replication_open",
        ],
        "reading": "Competitive galaxy evidence with the replication door still open.",
    },
    {
        "id": "observation_spine",
        "label": "Galaxy law → observation-tier spine",
        "nodes": [
            "aqual_field_interface",
            "optical_map_v0",
            "pom1v2_lensing",
            "clusters_d10",
        ],
        "reading": "A constrained construction with mixed/failed blind tests; not yet a supporting run.",
    },
    {
        "id": "cosmology_spine",
        "label": "AeST → cosmology spine",
        "nodes": [
            "aest_sz_embedding",
            "aest_q4_branch",
            "q4_cmb_bao_pk",
            "cdm_replacement_open",
            "dark_energy_replacement_open",
        ],
        "reading": "A genuine consistency pass inside CDM cosmology, not replacement cosmology.",
    },
    {
        "id": "sm_spine",
        "label": "Heterotic choice → Standard Model spine",
        "nodes": [
            "heterotic_choice",
            "sm_gauge_structure",
            "three_families_index",
            "bundle_selection",
            "exact_mssm_branch",
            "bundle_vacuum_open",
            "couplings_open",
        ],
        "reading": "A surprisingly long structural run, ending at vacuum/coupling computations.",
    },
]

HINGES = [
    {
        "id": "H0",
        "name": "Substrate-to-physics identification",
        "status": "open",
        "severity": "critical",
        "what_would_close": "Derive or independently establish both faces of the odds/response identification: x=|∇Φ|/a₀ is the odds of a physical held-direction lean, and inertial response is that direction's normalized component (the velocity paired to the celerity).",
    },
    {
        "id": "H1",
        "name": "Constitutive selection of μ_std",
        "status": "open",
        "severity": "critical",
        "what_would_close": "A covariant action or upstream principle that selects μ_std instead of leaving an infinite admissible family.",
    },
    {
        "id": "H2",
        "name": "Scale derivation for a₀",
        "status": "open",
        "severity": "critical",
        "what_would_close": "A derivation of the 2π/horizon normalization from a stated action and equilibrium, or a decisive homogeneous a₀(z) measurement.",
    },
    {
        "id": "H3",
        "name": "Covariant nonlinear stability and functional algebra",
        "status": "open",
        "severity": "critical",
        "what_would_close": "Full gravity-coupled Dirac/Poisson algebra plus nonlinear stability beyond endpoint algebraic checks.",
    },
    {
        "id": "H4",
        "name": "Observation-tier and local low-acceleration closure",
        "status": "open",
        "severity": "high",
        "what_would_close": "Blind lensing/cluster predictions that pass without post-hoc mass-system allowances, plus branch-fixed wide-binary and Oort/local-screening predictions that survive clean data.",
    },
    {
        "id": "H5",
        "name": "Cosmological replacement",
        "status": "open",
        "severity": "critical",
        "what_would_close": "Derived effective dark matter/dark energy/primordial inputs rather than consistency inside CDM cosmology.",
    },
    {
        "id": "H6",
        "name": "SM vacuum and couplings",
        "status": "open",
        "severity": "high",
        "what_would_close": "Bundle-I quartic ranks, dressed top coupling, matter parity, and coupling values.",
    },
    {
        "id": "H6b",
        "name": "Upstream SM/bundle selection",
        "status": "open",
        "severity": "high",
        "what_would_close": "A substrate or symmetry principle that derives the heterotic bundle/Z₂ choice and clarifies whether the SM trit geometry is more than an analogy with the First Rung trit.",
    },
    {
        "id": "H7",
        "name": "Independent replication and peer review",
        "status": "open",
        "severity": "high",
        "what_would_close": "External reproduction, critique, and independent data analysis.",
    },
]

COMPLETION = {
    "full_itt_program": {
        "description": "The original first-principles unified ambition across substrate, gravity, galaxies, observation, cosmology, and particle physics.",
        "categories": [
            {
                "name": "substrate/foundational ontology",
                "weight": 15,
                "score": 0.24,
                "why": "Entropy curvature, the chiral Fisher factor, and the unique auxiliary potential are machine-checked. The physical identification is still missing.",
            },
            {
                "name": "formal galaxy-law mathematics",
                "weight": 13,
                "score": 0.66,
                "why": "Conditional uniqueness, reciprocity, Fisher-weighted auxPot, and the conditional 2π latitude scale are machine-checked. Postulate R and shape selection remain inputs.",
            },
            {
                "name": "relativistic completion/stability",
                "weight": 15,
                "score": 0.45,
                "why": "Embedding and endpoint algebra are strong; nonlinear stability and functional algebra remain open.",
            },
            {
                "name": "galaxy dynamics empirical core",
                "weight": 12,
                "score": 0.58,
                "why": "SPARC is competitive and systematic, but strict fits are weak and replication is absent.",
            },
            {
                "name": "observation/lensing/cluster/local low-acceleration",
                "weight": 10,
                "score": 0.18,
                "why": "Blind lensing combined endpoint failed; clusters, a₀(z), wide binaries, and Oort/local screening are open, mixed, or confounded.",
            },
            {
                "name": "cosmology",
                "weight": 15,
                "score": 0.28,
                "why": "Q⁴ is a real consistency pass, but still inside CDM with tuned/fixed inputs.",
            },
            {
                "name": "SM/unification",
                "weight": 15,
                "score": 0.34,
                "why": "Gauge structure/families are strong; the bundle choice, vacuum, matter parity, and couplings are open.",
            },
            {
                "name": "independent replication/peer review",
                "weight": 5,
                "score": 0.03,
                "why": "Internal reproducibility exists; external validation essentially does not.",
            },
        ],
    },
    "narrow_formal_galaxy_chain": {
        "description": "The narrower chain from substrate-contact mathematics through μ_std, AeST embedding, endpoint algebra, and galaxy scoring.",
        "categories": [
            {
                "name": "substrate algebraic contact",
                "weight": 20,
                "score": 0.32,
                "why": "Normalized-lean contact plus Fisher curvature of binary entropy. Still not a physical derivation.",
            },
            {
                "name": "conditional law mathematics",
                "weight": 30,
                "score": 0.88,
                "why": "Postulate R, uniqueness, reciprocity, the Fisher-weighted potential, and the conditional 2π scale are machine-checked.",
            },
            {
                "name": "covariant embedding",
                "weight": 20,
                "score": 0.90,
                "why": "2J′=μ_std is derived by calculus in Lean.",
            },
            {
                "name": "endpoint Hamiltonian/stability",
                "weight": 20,
                "score": 0.65,
                "why": "Recent endpoint scripts are green but carry explicit nonlinear/functional-algebra caveats.",
            },
            {
                "name": "galaxy empirical scoring",
                "weight": 10,
                "score": 0.65,
                "why": "Tier 1 is competitive; strict tier and replication remain weak.",
            },
        ],
    },
    "external_replacement_theory": {
        "description": "Externally accepted replacement for dark matter/dark energy/ΛCDM-like cosmology.",
        "categories": [
            {
                "name": "independent replication",
                "weight": 20,
                "score": 0.02,
                "why": "No external replication.",
            },
            {
                "name": "lensing/cluster/local predictive success",
                "weight": 20,
                "score": 0.08,
                "why": "Blind combined lensing failed; clusters, wide binaries, and local screening are unresolved.",
            },
            {
                "name": "cosmological replacement",
                "weight": 25,
                "score": 0.10,
                "why": "The CMB fit still contains CDM and standard primordial inputs.",
            },
            {
                "name": "peer-reviewed acceptance",
                "weight": 15,
                "score": 0.00,
                "why": "Not yet present.",
            },
            {
                "name": "theoretical closure",
                "weight": 20,
                "score": 0.15,
                "why": "Scale, shape selection, stability, and substrate identification remain open.",
            },
        ],
    },
}


def graph():
    return {
        "schema_version": "1.0",
        "name": "res_nova_domino_atlas",
        "created": "2026-12-10",
        "base_commit": "1cadf243af423f52e3be9eba65085ebe4ee4e450",
        "purpose": "Maximum load-bearing dependency synthesis, with explicit epistemic separation.",
        "nodes": NODES,
        "edges": EDGES,
        "spines": SPINES,
        "hinges": HINGES,
        "completion": COMPLETION,
    }


def validate(g, check_paths=True):
    errors = []
    ids = [x["id"] for x in g["nodes"]]
    if len(ids) != len(set(ids)):
        errors.append("duplicate node id")
    node_by_id = {x["id"]: x for x in g["nodes"]}
    for node in g["nodes"]:
        if node["kind"] not in NODE_KINDS:
            errors.append(f"{node['id']}: unknown kind {node['kind']}")
        if node["tier"] not in TIERS:
            errors.append(f"{node['id']}: unknown tier {node['tier']}")
        if node["status"] not in STATUSES:
            errors.append(f"{node['id']}: unknown status {node['status']}")
        if not 0 <= node["completion"] <= 1:
            errors.append(f"{node['id']}: completion outside [0,1]")
        if not node["evidence"]:
            errors.append(f"{node['id']}: no evidence")
        for ev in node["evidence"]:
            path = ROOT / ev["path"]
            if check_paths and not path.exists():
                errors.append(f"{node['id']}: missing evidence path {ev['path']}")
    for edge in g["edges"]:
        if edge["source"] not in node_by_id:
            errors.append(f"edge source missing: {edge['source']}")
        if edge["target"] not in node_by_id:
            errors.append(f"edge target missing: {edge['target']}")
        if edge["type"] not in EDGE_TYPES:
            errors.append(
                f"edge {edge['source']}->{edge['target']}: unknown type {edge['type']}"
            )
        if edge["status"] not in EDGE_STATUSES:
            errors.append(
                f"edge {edge['source']}->{edge['target']}: unknown status {edge['status']}"
            )
        if not 0 <= edge["strength"] <= 1:
            errors.append(
                f"edge {edge['source']}->{edge['target']}: strength outside [0,1]"
            )
    for spine in g["spines"]:
        for node_id in spine["nodes"]:
            if node_id not in node_by_id:
                errors.append(f"spine {spine['id']}: missing node {node_id}")
    for scope in g["completion"].values():
        total = sum(c["weight"] for c in scope["categories"])
        if total != 100:
            errors.append(f"completion scope weights sum to {total}, not 100")
        for c in scope["categories"]:
            if not 0 <= c["score"] <= 1:
                errors.append(f"completion category {c['name']} score outside [0,1]")

    # Directed cycles in non-target dependency structure are errors.
    adj = defaultdict(list)
    indeg = defaultdict(int)
    constructive_types = {
        "foundation",
        "algebraic_contact",
        "conditional_derivation",
        "construction",
        "embedding",
        "measurement",
        "empirical_test",
        "consistency_test",
        "constraint",
        "quarantined_analogy",
    }
    for edge in g["edges"]:
        if edge["type"] not in constructive_types:
            continue
        adj[edge["source"]].append(edge["target"])
        indeg[edge["target"]] += 1
        indeg.setdefault(edge["source"], 0)
    q = deque([x for x in indeg if indeg[x] == 0])
    seen = 0
    while q:
        cur = q.popleft()
        seen += 1
        for nxt in adj[cur]:
            indeg[nxt] -= 1
            if indeg[nxt] == 0:
                q.append(nxt)
    if seen != len(indeg):
        errors.append("dependency edges contain a directed cycle")
    return errors


def longest_proof_paths(g):
    """Return strongest bottleneck paths over proved/foundation-like edges.

    This is a diagnostic, not a truth score. Edge strength encodes how much of
    the gap the edge closes, so algebraic-contact edges score below derivation
    edges even when their algebra is proved.
    """
    ids = [x["id"] for x in g["nodes"]]
    adj = defaultdict(list)
    indeg = {x: 0 for x in ids}
    allowed = {
        "foundation",
        "algebraic_contact",
        "conditional_derivation",
        "construction",
        "embedding",
    }
    good_status = {"proved", "computed", "conditional"}
    for edge in g["edges"]:
        if edge["type"] in allowed and edge["status"] in good_status:
            adj[edge["source"]].append(edge)
            indeg[edge["target"]] += 1
    q = deque([x for x, d in indeg.items() if d == 0])
    topo = []
    indeg2 = dict(indeg)
    while q:
        cur = q.popleft()
        topo.append(cur)
        for edge in adj[cur]:
            indeg2[edge["target"]] -= 1
            if indeg2[edge["target"]] == 0:
                q.append(edge["target"])
    # Longest contiguous constructive run first; bottleneck strength is the
    # tiebreaker.  This is deliberately different from a truth score: a long
    # chain with one 0.45 contact edge is exactly the kind of object the atlas
    # is meant to expose.
    best = {x: (1.0, [x]) for x in topo}
    for cur in topo:
        cur_score, cur_path = best[cur]
        for edge in adj[cur]:
            tgt = edge["target"]
            score = min(cur_score, edge["strength"])
            cand = (score, cur_path + [tgt])
            cand_key = (len(cand[1]), score)
            best_key = (len(best[tgt][1]), best[tgt][0])
            if cand_key > best_key:
                best[tgt] = cand
    ordered = sorted(
        best.items(), key=lambda kv: (len(kv[1][1]), kv[1][0]), reverse=True
    )
    return ordered[:12]


def graph_metrics(g):
    status_counts = defaultdict(int)
    tier_counts = defaultdict(int)
    kind_counts = defaultdict(int)
    for node in g["nodes"]:
        status_counts[node["status"]] += 1
        tier_counts[node["tier"]] += 1
        kind_counts[node["kind"]] += 1
    edge_type_counts = defaultdict(int)
    edge_status_counts = defaultdict(int)
    for edge in g["edges"]:
        edge_type_counts[edge["type"]] += 1
        edge_status_counts[edge["status"]] += 1
    longest = longest_proof_paths(g)[0]
    endpoint, (score, path) = longest
    return {
        "node_status_counts": dict(sorted(status_counts.items())),
        "node_tier_counts": dict(sorted(tier_counts.items())),
        "node_kind_counts": dict(sorted(kind_counts.items())),
        "edge_type_counts": dict(sorted(edge_type_counts.items())),
        "edge_status_counts": dict(sorted(edge_status_counts.items())),
        "longest_constructive_path": {
            "endpoint": endpoint,
            "length_nodes": len(path),
            "length_edges": len(path) - 1,
            "bottleneck_strength": score,
            "path": path,
        },
    }


def completion_scores(g):
    out = {}
    for scope_name, scope in g["completion"].items():
        score = sum(c["weight"] * c["score"] for c in scope["categories"]) / 100.0
        out[scope_name] = score
    return out


def render_markdown(g, receipt):
    scores = completion_scores(g)
    node_by_id = {x["id"]: x for x in g["nodes"]}
    strongest = longest_proof_paths(g)

    def pct(x):
        return f"{100*x:.1f}%"

    lines = []
    lines.append("# Domino Atlas — maximum load-bearing Res-Nova run")
    lines.append("")
    lines.append(
        "Generated by `scripts/build_domino_atlas.py`. The graph is `docs/domino_atlas/domino_graph.json`; the validation receipt is `docs/domino_atlas/domino_receipt.json`."
    )
    lines.append("")
    lines.append("## Verdict")
    lines.append("")
    lines.append(
        "The corpus is not one continuous domino run yet. It is several strong partial runs separated by named hinges. The largest single change since the older dependency maps is that the substrate now makes **exact algebraic contact** with the live galaxy law through the held-odds normalized-lean identity — but that contact is not a physical derivation."
    )
    lines.append("")
    lines.append("### Completion estimates")
    lines.append("")
    lines.append("| Scope | Estimate | Meaning |")
    lines.append("|---|---:|---|")
    lines.append(
        f"| Narrow formal galaxy-law/AeST chain | **{pct(scores['narrow_formal_galaxy_chain'])}** | substrate-contact mathematics → conditional μ_std mathematics → AeST embedding/endpoint checks → galaxy scoring |"
    )
    lines.append(
        f"| Full ITT / Res-Nova unified program | **{pct(scores['full_itt_program'])}** | original first-principles unified ambition across substrate, gravity, observation, cosmology, and particle physics |"
    )
    lines.append(
        f"| Externally accepted replacement theory | **{pct(scores['external_replacement_theory'])}** | independent replication, predictive lensing/cluster/cosmology, peer-review acceptance |"
    )
    lines.append("")
    lines.append(
        "These are transparent weighted maturity scores, not probabilities of truth. Treat the point estimates as centers of broad bands: roughly 30–40% for the full program, 60–75% for the narrow chain, and below 10% for external replacement status. The full-program estimate remains bottlenecked by open physical identifications; the new algebraic bridge raises confidence in the formal inventory much more than it raises physical completion."
    )
    lines.append("")
    lines.append("## The best run")
    lines.append("")
    lines.append("The strongest currently defensible spine is:")
    lines.append("")
    lines.append("```text")
    lines.append("First Rung finite/tension/order")
    lines.append("  → balanced arithmetic")
    lines.append("  → held-direction complementary odds")
    lines.append("  → live μ_std normalized-lean algebra       [new exact contact]")
    lines.append(
        "  → declared μ_std input                     [physical bridge still open]"
    )
    lines.append("  → conditional Postulate-R uniqueness")
    lines.append("  → Skordis–Złośnik/AeST embedding")
    lines.append("  → endpoint Legendre/Hamiltonian checks")
    lines.append("  → nonlinear stability / full Dirac algebra [open]")
    lines.append("```")
    lines.append("")
    lines.append(
        "The first five arrows are now proof-carrying mathematics. The decisive break is the arrow from algebraic contact to physical law: nothing yet says that a resolution lean is the acceleration ratio, nor derives Postulate R from the trit substrate."
    )
    lines.append("")
    lines.append("### Minimum sufficient bridge, now explicit")
    lines.append("")
    lines.append(
        "The sharpest missing hinge exposed by the graph compresses to two faces of one geometric identification:"
    )
    lines.append("")
    lines.append("```text")
    lines.append("object face:    x := |∇Φ|/a₀  =  odds(p) := p/(1−p)")
    lines.append("response face:  inertial μ is the normalized up-direction component")
    lines.append(
        "                equivalently, μ is the velocity paired to that celerity"
    )
    lines.append("```")
    lines.append("")
    lines.append(
        "If both faces are ever derived or independently established for a physical held-direction lean `p`, the new Lean module gives the algebraic rest immediately: `x` is the celerity `sinh(arsinh x)`, the live component is `μ_std(x)=tanh(arsinh x)=p/√(p²+(1−p)²)`, and the two direction components square to one. Thus the substrate program's shortest route is not a vague search for 'emergence'; it is a search for the physical meaning and dynamical necessity of this odds/response identification. Until then, it is an open postulate candidate, not evidence."
    )
    lines.append("")
    lines.append("## Strongest bottleneck paths found by the graph")
    lines.append("")
    lines.append("| Bottleneck strength | Path |")
    lines.append("|---:|---|")
    for _endpoint, (score, path) in strongest[:8]:
        if len(path) < 2:
            continue
        lines.append(f"| {score:.2f} | `" + "` → `".join(path) + "` |")
    lines.append("")
    lines.append(
        "Edge strength is not truth; it is the fraction of the conceptual gap the edge closes. Proved algebra can therefore have strength below 1 when it is only contact rather than derivation."
    )
    lines.append("")
    lines.append("## Canonical spines")
    lines.append("")
    for spine in g["spines"]:
        lines.append(f"### {spine['label']}")
        lines.append("")
        lines.append("`" + "` → `".join(spine["nodes"]) + "`")
        lines.append("")
        lines.append(spine["reading"])
        lines.append("")
        for node_id in spine["nodes"]:
            node = node_by_id[node_id]
            lines.append(
                f"- **{node['label']}** — `{node['tier']}` / `{node['status']}`; completion {node['completion']:.2f}. {node['summary']}"
            )
        lines.append("")
    lines.append("## Critical hinges")
    lines.append("")
    lines.append("| Hinge | Severity | Status | What would close it |")
    lines.append("|---|---|---|---|")
    for h in g["hinges"]:
        lines.append(
            f"| **{h['id']} — {h['name']}** | {h['severity']} | {h['status']} | {h['what_would_close']} |"
        )
    lines.append("")
    lines.append("## Completion rubric")
    lines.append("")
    for scope_name, scope in g["completion"].items():
        lines.append(f"### {scope_name} — {pct(scores[scope_name])}")
        lines.append("")
        lines.append(scope["description"])
        lines.append("")
        lines.append("| Category | Weight | Score | Why |")
        lines.append("|---|---:|---:|---|")
        for c in scope["categories"]:
            lines.append(
                f"| {c['name']} | {c['weight']} | {c['score']:.2f} | {c['why']} |"
            )
        lines.append("")
    lines.append("## Node inventory")
    lines.append("")
    lines.append("| Node | Kind | Tier | Status | Completion |")
    lines.append("|---|---|---|---|---:|")
    for node in g["nodes"]:
        lines.append(
            f"| `{node['id']}` — {node['label']} | {node['kind']} | {node['tier']} | {node['status']} | {node['completion']:.2f} |"
        )
    lines.append("")
    lines.append("## Validation receipt")
    lines.append("")
    lines.append("```json")
    lines.append(json.dumps(receipt, indent=2, sort_keys=True))
    lines.append("```")
    lines.append("")
    return "\n".join(lines)


def sha256_bytes(data: bytes):
    return hashlib.sha256(data).hexdigest()


def build(check=False):
    g = graph()
    errors = validate(g, check_paths=True)
    scores = completion_scores(g)
    graph_text = json.dumps(g, indent=2, sort_keys=True) + "\n"
    receipt = {
        "base_commit": g["base_commit"],
        "graph_sha256": sha256_bytes(graph_text.encode()),
        "node_count": len(g["nodes"]),
        "edge_count": len(g["edges"]),
        "spine_count": len(g["spines"]),
        "hinge_count": len(g["hinges"]),
        "completion_scores": scores,
        "graph_metrics": graph_metrics(g),
        "validation_errors": errors,
        "status": "PASS" if not errors else "FAIL",
    }
    receipt_text = json.dumps(receipt, indent=2, sort_keys=True) + "\n"
    # Render after receipt exists; the atlas embeds the receipt for auditability.
    atlas_text = render_markdown(g, receipt).rstrip() + "\n"

    if check:
        ok = True
        for path, text in (
            (GRAPH_PATH, graph_text),
            (ATLAS_PATH, atlas_text),
            (RECEIPT_PATH, receipt_text),
        ):
            if not path.exists():
                print(f"FAIL: missing generated file {path}")
                ok = False
                continue
            current = path.read_text()
            if current != text:
                print(f"FAIL: generated file stale: {path}")
                ok = False
        if errors:
            ok = False
            for err in errors:
                print(f"ERROR: {err}")
        if ok:
            print(
                f"PASS — {len(g['nodes'])} nodes, {len(g['edges'])} edges, {len(g['spines'])} spines; generated atlas is current"
            )
            return 0
        return 1

    OUTDIR.mkdir(parents=True, exist_ok=True)
    GRAPH_PATH.write_text(graph_text)
    RECEIPT_PATH.write_text(receipt_text)
    ATLAS_PATH.write_text(atlas_text)
    if errors:
        for err in errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1
    print(f"WROTE {GRAPH_PATH}")
    print(f"WROTE {ATLAS_PATH}")
    print(f"WROTE {RECEIPT_PATH}")
    print(f"sha256 graph {sha256_bytes(graph_text.encode())}")
    print(
        f"PASS — {len(g['nodes'])} nodes, {len(g['edges'])} edges, {len(g['spines'])} spines"
    )
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--check",
        action="store_true",
        help="validate and compare generated files without writing",
    )
    args = ap.parse_args()
    return build(check=args.check)


if __name__ == "__main__":
    raise SystemExit(main())

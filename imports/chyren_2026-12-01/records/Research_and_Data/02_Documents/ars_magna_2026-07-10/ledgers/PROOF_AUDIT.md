# Proof Audit — What's Actually Provable

**Generated:** lean_proof_audit.py 
**Canonical Lean:** `Documentation/formal` 
**Build:** GREEN 

## Bottom line

Lean builds: True. Custom axioms: 24. Sorry in code: 1. framework 'Complete' files type-check; classical problems remain axiomatized. ChyrenLogic proves positivity/routing; YM identification is one open axiom.

## Lean scan

- Files scanned: 50
- Theorems/lemmas: 419
- Custom `axiom` declarations: 24
- `sorry` in live code: 1

## Custom axioms (all)

- `IsHermitian` — `Documentation/formal/ChyrenLogic/Basic.lean`
- `chiral_boundary_empirical_axiom` — `Documentation/formal/ChyrenLogic/Basic.lean`
- `E8_Resonance_Axiom` — `Documentation/formal/ChyrenLogic/SovereignConsistency.lean`
- `stiefel_pathConnected_aux` — `Documentation/formal/ChyrenLogic/Stiefel.lean`
- `stiefel_simply_connected_aux` — `Documentation/formal/ChyrenLogic/Stiefel.lean`
- `yang_mills_gap_equals_stiefel_gap` — `Documentation/formal/ChyrenLogic/StiefelSpectralGap.lean`
- `holonomy_convergence_axiom` — `Documentation/formal/GOD_Formalization.lean`
- `ambroseSingerTheorem` — `Documentation/formal/Q5/Bridge.lean`
- `curvature_from_commutator_zero` — `Documentation/formal/Q5/Bridge.lean`
- `curvature_from_commutator_nonzero` — `Documentation/formal/Q5/Bridge.lean`
- `Hash` — `Documentation/formal/omega-proofs/OmegaProofs/IdentityContinuity.lean`
- `hash_injective` — `Documentation/formal/omega-proofs/OmegaProofs/IdentityContinuity.lean`
- `mazur_torsion_classification` — `Documentation/formal/proofs/BSD_Complete.lean`
- `yett_bsd_winding_equivalence` — `Documentation/formal/proofs/BSD_Complete.lean`
- `navier_stokes_uniqueness_serrin` — `Documentation/formal/proofs/NavierStokes_Complete.lean`
- `leray_weak_existence_ASSUMED` — `Documentation/formal/proofs/NavierStokes_Reduced.lean`
- `yett_ns_holonomy_bound_ASSUMED` — `Documentation/formal/proofs/NavierStokes_Reduced.lean`
- `p_neq_np_ASSUMED` — `Documentation/formal/proofs/P_vs_NP_Complete.lean`
- `p_neq_np_implies_sat_not_in_p` — `Documentation/formal/proofs/P_vs_NP_Complete.lean`
- `factorization_not_in_p_security_assumption` — `Documentation/formal/proofs/P_vs_NP_Complete.lean`
- `riemann_hypothesis_ASSUMED` — `Documentation/formal/proofs/RiemannHypothesis_Complete.lean`
- `asserting` — `Documentation/formal/proofs/RiemannHypothesis_Reduced.lean`
- `yett_chiral_gate` — `Documentation/formal/proofs/RiemannHypothesis_Reduced.lean`
- `yett_chiral_gate` — `Documentation/formal/proofs/test_rh.lean`

## #print axioms (framework audit)

- 'RiemannHypothesisReduced.completed_zeta_functional_equation' depends on axioms: [propext, Classical.choice, Quot.sound]
- 'RiemannHypothesisReduced.trivial_zeros_exist' depends on axioms: [propext, Classical.choice, Quot.sound]
- 'RiemannHypothesisReduced.weak_functional_equation_is_vacuous' depends on axioms: [propext,
- 'PvsNP.sat_has_np_verifier' does not depend on any axioms
- 'HodgeConjecture.hodge_conjecture_P1_complete' does not depend on any axioms
- 'RiemannHypothesisReduced.riemann_hypothesis_proper' depends on axioms: [propext,
- 'RiemannHypothesis.riemann_architecture_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
- 'bsd_trivially_true' does not depend on any axioms
- 'bsd_hard_direction_proper' depends on axioms: [propext, yett_bsd_winding_equivalence, Quot.sound]
- 'HodgeConjecture.hodge_conjecture_proper' depends on axioms: [propext, Classical.choice, Quot.sound]
- 'NavierStokes.global_smooth_existence_proper' depends on axioms: [propext, Classical.choice, Quot.sound]
- 'PvsNP.p_vs_np_architecture_sound' depends on axioms: [propext, PvsNP.factorization_not_in_p_security_assumption]
- 'Poincare_Perelman.poincare_perelman_architecture_sound' depends on axioms: [propext]
- 'ym_mass_gap_proper' depends on axioms: [Classical.choice, yett_information_tension_gap._native.native_decide.ax_1_1]

## PROVED (Lean, no custom axioms)

- SOConnectivity path-joining bricks (core axioms only)
- yettragrammaton_g > 0, > 1.362 (norm_num)
- bridgeD_denominator_pos, chi_s_ceiling_pos
- Stiefel compactness / entry bounds (StiefelSpectralGap)
- Casimir positivity, constitutional_gap > 0.7
- sovereign_barrier_structural Δ = κ - θ = 0.2539
- ADCCL sentinels in framework files (tautologies / logic)

## ASSUMED (custom axioms — not proved)

- yang_mills_gap_equals_stiefel_gap — THE YM mass-gap identification
- stiefel_pathConnected_aux, stiefel_simply_connected_aux
- chiral_boundary_empirical_axiom, IsHermitian.eigenvalues_antitone
- E8_Resonance_Axiom (SovereignConsistency)
- riemann_hypothesis_ASSUMED / yett_chiral_gate
- p_neq_np_ASSUMED, factorization_not_in_p_security_assumption
- navier_stokes_uniqueness_serrin, leray_weak_existence_ASSUMED
- mazur_torsion_classification, yett_bsd_winding_equivalence
- Q5 Bridge: ambroseSingerTheorem, curvature_from_commutator_*

## framework 'Complete' FILES — honest meaning

- lake build passes = type-checks, NOT original problem statements discharged
- sorry count in proofs/: 0 (good hygiene)
- Target theorems rest on bucket-B axioms per _AxiomAudit.lean
- hodge_conjecture_proper: still depends on Classical.choice etc.
- ym_mass_gap_proper: depends on native_decide axiom fragment
- riemann_hypothesis_proper: depends on yett_chiral_gate
- bsd_hard_direction_proper: depends on yett_bsd_winding_equivalence

## NOT PROVABLE IN REPO (needs outside world)

- Penning δ ≈ 1.1% in real trap
- CMB peak structure from χ-field Boltzmann run
- SPARC μ_simple as fundamental law (empirical fit, not proof)
- Bridge D electron mass as nature's value (numerical output, not measurement)


---
#documentation #axioms #lean #propext #depends

/-
  Axiom-dependency audit. `#print axioms T` reveals what T truly rests on.
  - Genuinely proven  ⇒ only [propext, Classical.choice, Quot.sound] (Lean/mathlib core).
  - Has open goal     ⇒ depends on `sorryAx`.
  - Conditional/target ⇒ depends on a bucket-B axiom (e.g. yett_*_ASSUMED, *_ASSUMED).
  This file is the truth signal; it is not part of the proof corpus.
-/
import BSD_Complete
import Hodge_Complete
import NavierStokes_Complete
import P_vs_NP_Complete
import Poincare_Perelman
import RiemannHypothesis_Complete
import RiemannHypothesis_Reduced
import YangMills_Complete

-- ── Expected GENUINE (core axioms only) ──
#print axioms RiemannHypothesisReduced.completed_zeta_functional_equation
#print axioms RiemannHypothesisReduced.trivial_zeros_exist
#print axioms RiemannHypothesisReduced.weak_functional_equation_is_vacuous
#print axioms PvsNP.sat_has_np_verifier
#print axioms HodgeConjecture.hodge_conjecture_P1_complete

-- ── Target / conditional theorems (expect bucket-B axiom dependence) ──
#print axioms RiemannHypothesisReduced.sovereign_states_on_central_line
#print axioms RiemannHypothesis.riemann_architecture_sound
#print axioms bsd_trivially_true
#print axioms bsd_hard_direction_proper
#print axioms HodgeConjecture.hodge_conjecture_proper
#print axioms NavierStokes.global_smooth_existence_proper
#print axioms PvsNP.p_vs_np_architecture_sound
#print axioms Poincare_Perelman.poincare_perelman_architecture_sound
#print axioms ym_mass_gap_proper

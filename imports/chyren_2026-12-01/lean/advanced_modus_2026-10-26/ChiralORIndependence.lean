import Mathlib

/-!
# D28-Lean: the probability step of D26, as named theorems  (status: [O] pending review)

D26 argues kappa^2 = theta(2-theta) when the L/R hold events are INDEPENDENT, and
kappa^2 = theta when they are perfectly CORRELATED (vector coupling).  This file proves exactly
that probability step and nothing more.  It does NOT prove chirality; independence of the L/R
holonomies is the (irreducible) physical premise, taken here as a hypothesis `IndepSet`.
-/

namespace ChiralOR

open MeasureTheory ProbabilityTheory

variable {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]

/-- Independent events A, B of probability θ: the union (matter survives on OR) has
probability θ(2-θ) = 1-(1-θ)^2. -/
theorem or_prob_of_indep {A B : Set Ω} (_hA : MeasurableSet A) (hB : MeasurableSet B)
    (h : IndepSet A B μ) {θ : ℝ} (hA' : μ.real A = θ) (hB' : μ.real B = θ) :
    μ.real (A ∪ B) = θ * (2 - θ) := by
  have hint : μ.real (A ∩ B) = μ.real A * μ.real B := by
    have := h.measure_inter_eq_mul
    simpa [Measure.real, ← ENNReal.toReal_mul] using congrArg ENNReal.toReal this
  have hu := measureReal_union_add_inter (μ := μ) (s := A) hB
  rw [hint, hA', hB'] at hu
  linarith

omit [IsProbabilityMeasure μ] in
/-- Perfectly correlated (vector coupling: one shared holonomy, A = B): union probability is θ. -/
theorem or_prob_of_shared {A : Set Ω} {θ : ℝ} (hA' : μ.real A = θ) :
    μ.real (A ∪ A) = θ := by simpa using hA'

/-- The two couplings are separated for every non-degenerate θ. -/
theorem chiral_gt_vector {θ : ℝ} (h0 : 0 < θ) (h1 : θ < 1) : θ < θ * (2 - θ) := by
  nlinarith

/-- κ² = θ(2-θ) = 1-(1-θ)²  (the algebraic identity behind D26 step 3). -/
theorem kappa_sq_identity (θ : ℝ) : θ * (2 - θ) = 1 - (1 - θ) ^ 2 := by ring

/-- At θ = 7/10: κ² = 91/100 (chiral) versus 7/10 (vector). -/
theorem kappa_sq_at_seven_tenths : (7/10 : ℝ) * (2 - 7/10) = 91/100 := by norm_num

end ChiralOR

import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Information Tension Theory (ITT) Base Definitions & Screening Theorems (`ITT_Definitions.lean`)

Zero-axiom refactor (2026-11-24, Formality Audit `I6` closure):
Replaces the prior custom `axiom disformal_def` with a concrete algebraic definition
`disformalMetric` and an explicit-hypothesis variant so all proofs depend strictly on
Lean's standard foundations (`[propext, Classical.choice, Quot.sound]` or pure core).

Formalizes:
1. Dimensionally sound disformal metric component `g_tilde x = g x + 2 * ell^2 * grad_chi_sq x`
   (where `chi` is dimensionless so `[ell^2 * grad_chi_sq] = 1`).
2. Cassini / Solar-System Screening (`grad_chi_sq x = 0 -> g_tilde x = g x`).
3. Null / non-negative gradient shift (`grad_chi_sq x >= 0 -> g_tilde x >= g x`).
4. Scale-sign symmetry (`ell -> -ell`).

Epistemic status: `[P]` algebraic screening consequences; physical GW170817/Shapiro constraints
exclude disformal photon couplings outside single-metric sectors (`[D]/[X]` in `Res-Nova`).
Zero unfinished proof terms; zero custom axioms.
-/

namespace ITTDefinitions

/-- Concrete algebraic definition of the disformal metric component. -/
def disformalMetric {Spacetime : Type} (g grad_chi_sq : Spacetime → ℝ) (ell : ℝ) (x : Spacetime) : ℝ :=
  g x + 2 * ell ^ 2 * grad_chi_sq x

/-- Theorem 1 (Cassini / Zero-Gradient Screening):
When the scalar gradient vanishes (`grad_chi_sq x = 0`), `disformalMetric` reduces identically to `g`. -/
theorem gradient_vanishes_reduces {Spacetime : Type}
    (g grad_chi_sq : Spacetime → ℝ) (ell : ℝ) (x : Spacetime)
    (h : grad_chi_sq x = 0) :
    disformalMetric g grad_chi_sq ell x = g x := by
  unfold disformalMetric
  rw [h]
  ring

/-- Theorem 2 (Explicit-Hypothesis Screening):
Any metric function satisfying the disformal relation reduces identically to `g` where `grad_chi_sq x = 0`. -/
theorem gradient_vanishes_reduces_of_eq {Spacetime : Type}
    (g g_tilde grad_chi_sq : Spacetime → ℝ) (ell : ℝ) (x : Spacetime)
    (h_def : g_tilde x = g x + 2 * ell ^ 2 * grad_chi_sq x)
    (h_zero : grad_chi_sq x = 0) :
    g_tilde x = g x := by
  rw [h_def, h_zero]
  ring

/-- Theorem 3 (Non-Negative Disformal Shift):
For any real coupling length `ell` and non-negative gradient square `grad_chi_sq x >= 0`,
`disformalMetric g grad_chi_sq ell x >= g x`. -/
theorem disformal_ge_base {Spacetime : Type}
    (g grad_chi_sq : Spacetime → ℝ) (ell : ℝ) (x : Spacetime)
    (h_nonneg : 0 ≤ grad_chi_sq x) :
    g x ≤ disformalMetric g grad_chi_sq ell x := by
  unfold disformalMetric
  have hterm : 0 ≤ 2 * ell ^ 2 * grad_chi_sq x := by positivity
  linarith

/-- Theorem 4 (Coupling-Length Reflection Symmetry):
`disformalMetric` is invariant under `ell ↦ -ell`. -/
theorem disformal_neg_ell {Spacetime : Type}
    (g grad_chi_sq : Spacetime → ℝ) (ell : ℝ) (x : Spacetime) :
    disformalMetric g grad_chi_sq (-ell) x = disformalMetric g grad_chi_sq ell x := by
  unfold disformalMetric
  ring

#print axioms gradient_vanishes_reduces
#print axioms gradient_vanishes_reduces_of_eq
#print axioms disformal_ge_base
#print axioms disformal_neg_ell

end ITTDefinitions

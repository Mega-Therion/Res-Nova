import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# T9.3 — Time-dependent FLRW mode ODE scaffold (deeper than T8.7 pullback)

Candidate linear mode templates on the T8.1 / T8.7 kinematic scaffold:

* `k_phys(t) = k_comov / a(t)`
* `H(t) = ȧ(t) / a(t)`
* Propagating: `δ̈ + 3 H δ̇ + ω_X²(k_phys) δ = 0`
  with `ω_X² = c_s² k_phys² + M²`
* Nonpropagating: `ω_Y² = 0` ⇒ `δ̈ + 3 H δ̇ = 0`
* de Sitter marker: constant `H`, `k_phys = k_comov · expFactor`

Minkowski limit: `H = 0`, `a = 1` ⇒ `δ̈ + ω_X²(k) δ = 0`.

**Scope:** ODE **coefficient template** / residual algebra. Not a derivation
of the FLRW quadratic action or Mukhanov–Sasaki variable from the live
reduced ADM Hamiltonian. `0 sorry`. No stability / runaway verdict.
-/

noncomputable section

namespace ResNova.AeSTFLRWModeODE

/-! ## Kinematics (T8.1) -/

def kPhys (a k_comov : ℝ) : ℝ := k_comov / a

def hubble (aDot a : ℝ) : ℝ := aDot / a

def frictionCoeff (H : ℝ) : ℝ := 3 * H

theorem frictionCoeff_eq (H : ℝ) : frictionCoeff H = 3 * H := rfl

/-! ## Dispersion (T8.7 / Bridge 001I) -/

def omegaX2 (cs2Val M2Val kphys : ℝ) : ℝ :=
  cs2Val * kphys ^ 2 + M2Val

def omegaY2 : ℝ := 0

theorem omegaY2_eq : omegaY2 = 0 := rfl

/-! ## ODE residuals (pointwise coefficient algebra) -/

/-- Propagating residual: `δ̈ + 3H δ̇ + ω_X² δ`. -/
def residualX (deltaDotDot deltaDot H omega2 delta : ℝ) : ℝ :=
  deltaDotDot + frictionCoeff H * deltaDot + omega2 * delta

theorem residualX_eq_expanded
    (deltaDotDot deltaDot H omega2 delta : ℝ) :
    residualX deltaDotDot deltaDot H omega2 delta =
      deltaDotDot + 3 * H * deltaDot + omega2 * delta := by
  unfold residualX frictionCoeff
  ring

/-- Nonpropagating residual with `ω_Y = 0`: `δ̈ + 3H δ̇`. -/
def residualY (deltaDotDot deltaDot H : ℝ) : ℝ :=
  deltaDotDot + 3 * H * deltaDot

theorem residualY_eq_residualX_omega0
    (deltaDotDot deltaDot H delta : ℝ) :
    residualY deltaDotDot deltaDot H =
      residualX deltaDotDot deltaDot H 0 delta := by
  unfold residualY residualX frictionCoeff
  ring

/-! ## Minkowski limit -/

theorem residualX_minkowski
    (deltaDotDot delta omega2 : ℝ) :
    residualX deltaDotDot 0 0 omega2 delta =
      deltaDotDot + omega2 * delta := by
  unfold residualX frictionCoeff
  ring

theorem residualY_minkowski (deltaDotDot : ℝ) :
    residualY deltaDotDot 0 0 = deltaDotDot := by
  unfold residualY
  ring

/-! ## Time-dependent ω through k_phys(a(t)) -/

def omegaX2_of_a (cs2Val M2Val a k_comov : ℝ) : ℝ :=
  omegaX2 cs2Val M2Val (kPhys a k_comov)

theorem omegaX2_of_a_eq (cs2Val M2Val a k_comov : ℝ) :
    omegaX2_of_a cs2Val M2Val a k_comov =
      cs2Val * (k_comov / a) ^ 2 + M2Val := by
  unfold omegaX2_of_a omegaX2 kPhys
  ring

/-- de Sitter: `k_phys = k_comov * expFactor` with `expFactor > 0`. -/
def omegaX2_dS (cs2Val M2Val k_comov expFactor : ℝ) : ℝ :=
  omegaX2 cs2Val M2Val (k_comov * expFactor)

theorem omegaX2_dS_eq (cs2Val M2Val k_comov expFactor : ℝ) :
    omegaX2_dS cs2Val M2Val k_comov expFactor =
      cs2Val * (k_comov * expFactor) ^ 2 + M2Val := by
  unfold omegaX2_dS omegaX2
  ring

/-! ## Linearity of the residual in the mode amplitude -/

theorem residualX_linear_in_delta
    (deltaDotDot1 deltaDot1 deltaDotDot2 deltaDot2 H omega2 d1 d2 : ℝ) :
    residualX (deltaDotDot1 + deltaDotDot2) (deltaDot1 + deltaDot2) H omega2 (d1 + d2) =
      residualX deltaDotDot1 deltaDot1 H omega2 d1 +
      residualX deltaDotDot2 deltaDot2 H omega2 d2 := by
  unfold residualX frictionCoeff
  ring

/-! ## Epistemic ledger -/

def flrw_quadratic_action_derived : Prop := False
def flrw_stability_claimed : Prop := False
def flrw_instability_claimed : Prop := False
def ode_template_sealed : Prop := True

theorem no_flrw_action_derived : ¬ flrw_quadratic_action_derived :=
  fun h => nomatch h

theorem no_stability : ¬ flrw_stability_claimed :=
  fun h => nomatch h

theorem no_instability : ¬ flrw_instability_claimed :=
  fun h => nomatch h

theorem t93_ledger :
    ode_template_sealed ∧
    omegaY2 = 0 ∧
    ¬ flrw_quadratic_action_derived ∧
    ¬ flrw_stability_claimed ∧
    ¬ flrw_instability_claimed :=
  ⟨trivial, rfl, no_flrw_action_derived, no_stability, no_instability⟩

end ResNova.AeSTFLRWModeODE

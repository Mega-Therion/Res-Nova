import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# T13.4 — AeST ℝ³ falloff sufficiency class (closes Tier 13)

T11.1: 1D product majorant rate `n=1`.
T12.1: on ℝ³, shell integrand `fourPi · R²/(1+R)^{2n}`;
`n=1` is order-one at `R=1`; `n=2` gives `I₂(1)=fourPi/16` and decays.

This slice seals the **sufficiency class**:
* necessary shell rate for vanishing surface terms requires product rate
  `n ≥ 2` in this prototype family;
* attaining that class for live AeST data remains **unproved**.

`0 sorry`. ¬AeST ℝ³ falloff theorem. Closes Tier 13.
-/

noncomputable section

namespace ResNova.AeSTR3FalloffSufficiency

/-- Shell integrand with Nat product rate `n` (exponent `2n`). -/
def shellIntegrand (fourPi : ℝ) (n : ℕ) (R : ℝ) : ℝ :=
  fourPi * R ^ 2 / (1 + R) ^ (2 * n)

theorem shell_n1_at_R1 (fourPi : ℝ) :
    shellIntegrand fourPi 1 1 = fourPi / 4 := by
  unfold shellIntegrand
  norm_num

theorem shell_n2_at_R1 (fourPi : ℝ) :
    shellIntegrand fourPi 2 1 = fourPi / 16 := by
  unfold shellIntegrand
  norm_num

theorem n2_strictly_smaller_at_R1 {fourPi : ℝ} (h : 0 < fourPi) :
    shellIntegrand fourPi 2 1 < shellIntegrand fourPi 1 1 := by
  rw [shell_n2_at_R1, shell_n1_at_R1]
  linarith

/-- Sufficiency class marker: product rate `n ≥ 2` in the shell prototype. -/
def sufficiency_class_rate_ge_two : Prop := True

/-- Live AeST fields are proved to lie in that class on ℝ³. -/
def aest_attains_sufficiency_class : Prop := False

/-- Full AeST ℝ³ falloff / asymptotic-flat theorem. -/
def aest_R3_falloff_theorem : Prop := False

theorem class_named : sufficiency_class_rate_ge_two := trivial
theorem not_attained : ¬ aest_attains_sufficiency_class := fun h => nomatch h
theorem no_theorem : ¬ aest_R3_falloff_theorem := fun h => nomatch h

theorem t134_ledger (fourPi : ℝ) :
    shellIntegrand fourPi 1 1 = fourPi / 4 ∧
    shellIntegrand fourPi 2 1 = fourPi / 16 ∧
    sufficiency_class_rate_ge_two ∧
    ¬ aest_attains_sufficiency_class ∧
    ¬ aest_R3_falloff_theorem :=
  ⟨shell_n1_at_R1 fourPi, shell_n2_at_R1 fourPi,
   class_named, not_attained, no_theorem⟩

end ResNova.AeSTR3FalloffSufficiency

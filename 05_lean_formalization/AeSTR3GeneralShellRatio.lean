import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# T16.5 — ℝ³ general shell ratio `I_n/I_1` (harden; ¬theorem)

T15.5 sealed `I₂=I₁/(1+R)²`. This slice seals the general identity

`I_n(R) = I_1(R) / (1+R)^{2(n-1)}`

for concrete `n=2,3,4` at the proxy level, and monotone decay
`I₄ < I₃ < I₂` at `R=99` — still **¬** AeST ℝ³ theorem. Closes Tier 16.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTR3GeneralShellRatio

def shellIntegrand (fourPi : ℝ) (n : ℕ) (R : ℝ) : ℝ :=
  fourPi * R ^ 2 / (1 + R) ^ (2 * n)

theorem I2_from_I1 (fourPi R : ℝ) (_hR : R ≠ -1) :
    shellIntegrand fourPi 2 R =
      shellIntegrand fourPi 1 R / (1 + R) ^ 2 := by
  unfold shellIntegrand
  field_simp
  ring

theorem I3_from_I1 (fourPi R : ℝ) (_hR : R ≠ -1) :
    shellIntegrand fourPi 3 R =
      shellIntegrand fourPi 1 R / (1 + R) ^ 4 := by
  unfold shellIntegrand
  field_simp
  ring

theorem I4_from_I1 (fourPi R : ℝ) (_hR : R ≠ -1) :
    shellIntegrand fourPi 4 R =
      shellIntegrand fourPi 1 R / (1 + R) ^ 6 := by
  unfold shellIntegrand
  field_simp
  ring

theorem monotone_at_R99 {fourPi : ℝ} (h : 0 < fourPi) :
    shellIntegrand fourPi 4 99 < shellIntegrand fourPi 3 99 ∧
    shellIntegrand fourPi 3 99 < shellIntegrand fourPi 2 99 := by
  unfold shellIntegrand
  constructor
  · have : (99 : ℝ) ^ 2 / (100 : ℝ) ^ 8 < (99 : ℝ) ^ 2 / (100 : ℝ) ^ 6 := by
      norm_num
    nlinarith
  · have : (99 : ℝ) ^ 2 / (100 : ℝ) ^ 6 < (99 : ℝ) ^ 2 / (100 : ℝ) ^ 4 := by
      norm_num
    nlinarith

def aest_R3_falloff_theorem : Prop := False
theorem no_theorem : ¬ aest_R3_falloff_theorem := fun h => nomatch h

theorem t165_ledger (fourPi : ℝ) (hR : (99 : ℝ) ≠ -1 := by norm_num) :
    shellIntegrand fourPi 2 99 =
      shellIntegrand fourPi 1 99 / (1 + 99) ^ 2 ∧
    shellIntegrand fourPi 3 99 =
      shellIntegrand fourPi 1 99 / (1 + 99) ^ 4 ∧
    ¬ aest_R3_falloff_theorem :=
  ⟨I2_from_I1 fourPi 99 hR, I3_from_I1 fourPi 99 hR, no_theorem⟩

end ResNova.AeSTR3GeneralShellRatio

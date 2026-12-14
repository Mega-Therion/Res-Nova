import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# T15.5 — ℝ³ shell ratio decay (harden asymptotics; ¬theorem)

T14.5 sealed `n=1` rewrite and `I₂≪I₁` at `R=99`. This slice seals the
**exact ratio identity** on the shell family

`I₂(R) = I₁(R) / (1+R)²` (when defined),

the large-R witness `I₂/I₁ = 1/10000` at `R=99`, and `I₃ < I₂` there —
still **¬** a live AeST ℝ³ falloff theorem. Closes Tier 15.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTR3ShellRatioDecay

def shellIntegrand (fourPi : ℝ) (n : ℕ) (R : ℝ) : ℝ :=
  fourPi * R ^ 2 / (1 + R) ^ (2 * n)

theorem shell_n1 (fourPi R : ℝ) (_hR : R ≠ -1) :
    shellIntegrand fourPi 1 R = fourPi * (R / (1 + R)) ^ 2 := by
  unfold shellIntegrand
  field_simp

theorem shell_n2_factor (fourPi R : ℝ) :
    shellIntegrand fourPi 2 R = fourPi * R ^ 2 / (1 + R) ^ 4 := by
  unfold shellIntegrand
  norm_num

/-- Exact ratio: `I₂ = I₁ / (1+R)²` for `R ≠ -1`. -/
theorem shell_I2_eq_I1_over_sq (fourPi R : ℝ) (hR : R ≠ -1) :
    shellIntegrand fourPi 2 R =
      shellIntegrand fourPi 1 R / (1 + R) ^ 2 := by
  have h1 := shell_n1 fourPi R hR
  unfold shellIntegrand at *
  -- goal: fourPi * R^2 / (1+R)^4 = (fourPi * R^2 / (1+R)^2) / (1+R)^2
  field_simp [hR]
  ring

theorem ratio_at_R99 {fourPi : ℝ} (h : fourPi ≠ 0) :
    shellIntegrand fourPi 2 99 / shellIntegrand fourPi 1 99 = 1 / 10000 := by
  have hR : (99 : ℝ) ≠ -1 := by norm_num
  have hI1 : shellIntegrand fourPi 1 99 ≠ 0 := by
    unfold shellIntegrand
    -- fourPi * 99² / 100² ≠ 0 when fourPi ≠ 0
    simp [h]
    norm_num
  have hEq := shell_I2_eq_I1_over_sq fourPi 99 hR
  calc
    shellIntegrand fourPi 2 99 / shellIntegrand fourPi 1 99
        = (shellIntegrand fourPi 1 99 / (1 + (99 : ℝ)) ^ 2) /
            shellIntegrand fourPi 1 99 := by rw [hEq]
    _ = 1 / (1 + (99 : ℝ)) ^ 2 := by field_simp [hI1]
    _ = 1 / 10000 := by norm_num

theorem n3_smaller_at_R99 {fourPi : ℝ} (h : 0 < fourPi) :
    shellIntegrand fourPi 3 99 < shellIntegrand fourPi 2 99 := by
  unfold shellIntegrand
  -- fourPi * 99² / 100^6 < fourPi * 99² / 100^4
  have : (99 : ℝ) ^ 2 / (100 : ℝ) ^ 6 < (99 : ℝ) ^ 2 / (100 : ℝ) ^ 4 := by
    norm_num
  nlinarith

def aest_R3_falloff_theorem : Prop := False
theorem no_theorem : ¬ aest_R3_falloff_theorem := fun h => nomatch h

theorem t155_ledger (fourPi : ℝ) (h : fourPi ≠ 0) :
    shellIntegrand fourPi 2 99 / shellIntegrand fourPi 1 99 = 1 / 10000 ∧
    ¬ aest_R3_falloff_theorem :=
  ⟨ratio_at_R99 h, no_theorem⟩

end ResNova.AeSTR3ShellRatioDecay

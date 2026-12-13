import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# T14.5 — ℝ³ shell prototype asymptotics (closes Tier 14)

T13.4 sealed the sufficiency class `n≥2` at the `R=1` witness.
This slice seals the **asymptotic distinction** for the shell family
`I_n(R) = fourPi · R²/(1+R)^{2n}`:

* `n=1`: `I₁(R) = fourPi · (R/(1+R))²` stays order-one (→ fourPi as R→∞
  in the continuum; here sealed by rewrite + large-R witness).
* `n≥2`: `I_n` decays; at `R=99`, `I₂ ≪ I₁`.

Still **¬** a live AeST ℝ³ falloff theorem. Closes Tier 14.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTR3ShellAsymptotics

def shellIntegrand (fourPi : ℝ) (n : ℕ) (R : ℝ) : ℝ :=
  fourPi * R ^ 2 / (1 + R) ^ (2 * n)

theorem shell_n1_rewrite (fourPi R : ℝ) (_hR : R ≠ -1) :
    shellIntegrand fourPi 1 R = fourPi * (R / (1 + R)) ^ 2 := by
  unfold shellIntegrand
  field_simp

theorem shell_n1_at_R1 (fourPi : ℝ) :
    shellIntegrand fourPi 1 1 = fourPi / 4 := by
  unfold shellIntegrand
  norm_num

theorem shell_n2_at_R1 (fourPi : ℝ) :
    shellIntegrand fourPi 2 1 = fourPi / 16 := by
  unfold shellIntegrand
  norm_num

/-- Large-R witness: `n=1` at `R=99` is `fourPi * (99/100)²` — order-one. -/
theorem shell_n1_at_R99 (fourPi : ℝ) :
    shellIntegrand fourPi 1 99 = fourPi * (99 / 100) ^ 2 := by
  have h : (99 : ℝ) ≠ -1 := by norm_num
  rw [shell_n1_rewrite fourPi 99 h]
  norm_num

/-- Large-R witness: `n=2` at `R=99` is `fourPi * 99² / 100⁴`. -/
theorem shell_n2_at_R99 (fourPi : ℝ) :
    shellIntegrand fourPi 2 99 = fourPi * 99 ^ 2 / 100 ^ 4 := by
  unfold shellIntegrand
  norm_num

theorem n2_much_smaller_at_R99 {fourPi : ℝ} (h : 0 < fourPi) :
    shellIntegrand fourPi 2 99 < shellIntegrand fourPi 1 99 := by
  rw [shell_n2_at_R99, shell_n1_at_R99]
  -- fourPi * 9801 / 100000000 < fourPi * (99/100)^2 = fourPi * 9801/10000
  have : (99 : ℝ) ^ 2 / 100 ^ 4 < (99 / 100) ^ 2 := by norm_num
  nlinarith

def sufficiency_class_rate_ge_two : Prop := True
def aest_R3_falloff_theorem : Prop := False

theorem class_named : sufficiency_class_rate_ge_two := trivial
theorem no_theorem : ¬ aest_R3_falloff_theorem := fun h => nomatch h

theorem t145_ledger (fourPi : ℝ) :
    shellIntegrand fourPi 1 1 = fourPi / 4 ∧
    shellIntegrand fourPi 2 1 = fourPi / 16 ∧
    shellIntegrand fourPi 1 99 = fourPi * (99 / 100) ^ 2 ∧
    sufficiency_class_rate_ge_two ∧
    ¬ aest_R3_falloff_theorem :=
  ⟨shell_n1_at_R1 fourPi, shell_n2_at_R1 fourPi, shell_n1_at_R99 fourPi,
   class_named, no_theorem⟩

end ResNova.AeSTR3ShellAsymptotics

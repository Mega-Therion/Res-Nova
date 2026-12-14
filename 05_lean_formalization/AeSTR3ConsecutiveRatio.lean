import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# T17.5 — ℝ³ consecutive shell ratio `[D]`; closes Tier 17

`I_n / I_{n-1} = 1/(1+R)²` for concrete n=2,3 at R≠-1.
¬AeST ℝ³ theorem.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTR3ConsecutiveRatio

def shell (fourPi : ℝ) (n : ℕ) (R : ℝ) : ℝ :=
  fourPi * R ^ 2 / (1 + R) ^ (2 * n)

theorem ratio_2_1 (fourPi R : ℝ) (_hR : R ≠ -1) :
    shell fourPi 2 R = shell fourPi 1 R / (1 + R) ^ 2 := by
  unfold shell
  field_simp
  ring

theorem ratio_3_2 (fourPi R : ℝ) (_hR : R ≠ -1) :
    shell fourPi 3 R = shell fourPi 2 R / (1 + R) ^ 2 := by
  unfold shell
  field_simp
  ring

theorem ratio_at_99 (fourPi : ℝ) :
    shell fourPi 2 99 = shell fourPi 1 99 / 10000 ∧
    shell fourPi 3 99 = shell fourPi 2 99 / 10000 := by
  have h : (99 : ℝ) ≠ -1 := by norm_num
  constructor
  · have h2 := ratio_2_1 fourPi 99 h
    -- (1+99)^2 = 10000
    convert h2 using 1
    norm_num
  · have h3 := ratio_3_2 fourPi 99 h
    convert h3 using 1
    norm_num

def aest_theorem : Prop := False
theorem no_theorem : ¬ aest_theorem := fun h => nomatch h

theorem t175_ledger (fourPi : ℝ) :
    shell fourPi 2 99 = shell fourPi 1 99 / 10000 ∧
    shell fourPi 3 99 = shell fourPi 2 99 / 10000 ∧
    ¬ aest_theorem :=
  ⟨(ratio_at_99 fourPi).1, (ratio_at_99 fourPi).2, no_theorem⟩

end ResNova.AeSTR3ConsecutiveRatio

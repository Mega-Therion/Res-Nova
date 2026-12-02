import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Tactic.NormNum

/-!
# The First Rung — tension accounting

Capacity split (log₂3 = 1 + log₂(3/2)) and the resolution-tension
function τ(p) = binary entropy of the resolution lean, with its three
anchor values τ(0) = τ(1) = 0 and τ(1/2) = 1 bit.
Real-analysis identities only; no physical claim is made by this file.
-/

namespace FirstRung

/-- **Capacity accounting.** A trit's capacity (log₂3 bits) splits as one
    bit of resolvable content plus log₂(3/2) bits of held reserve. The
    reserve is exactly what resolution spends. -/
theorem capacity_split : Real.logb 2 3 = 1 + Real.logb 2 (3 / 2) := by
  have h1 : (1 : ℝ) = Real.logb 2 2 := (Real.logb_self_eq_one (by norm_num)).symm
  rw [h1, ← Real.logb_mul (by norm_num) (by norm_num),
    show (2 : ℝ) * (3 / 2) = 3 by norm_num]

/-- **Resolution tension.** A held trit leaning `p` toward one pole
    carries τ(p) bits of tension — the Shannon entropy of how it will
    resolve. Measured in bits (log base 2). -/
noncomputable def tension (p : ℝ) : ℝ :=
  -p * Real.logb 2 p - (1 - p) * Real.logb 2 (1 - p)

/-- A trit already resolved one way carries no tension. -/
theorem tension_zero : tension 0 = 0 := by
  simp [tension, Real.logb]

/-- A trit already resolved the other way carries no tension. -/
theorem tension_one : tension 1 = 0 := by
  simp [tension, Real.logb]

/-- A perfectly held trit — no lean either way — carries exactly
    one bit of tension, the maximum. -/
theorem tension_half : tension (1 / 2 : ℝ) = 1 := by
  have h : Real.logb 2 (1 / 2 : ℝ) = -1 := by
    rw [show (1 / 2 : ℝ) = 2⁻¹ by norm_num, Real.logb_inv,
      Real.logb_self_eq_one (by norm_num)]
  have h2 : (1 : ℝ) - 1 / 2 = 1 / 2 := by norm_num
  unfold tension
  rw [h2, h]
  norm_num

#print axioms capacity_split
#print axioms tension_zero
#print axioms tension_one
#print axioms tension_half

end FirstRung

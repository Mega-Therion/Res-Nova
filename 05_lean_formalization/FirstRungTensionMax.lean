import FirstRungTension
import Mathlib.Analysis.SpecialFunctions.BinaryEntropy

/-!
# The First Rung — tension bounds (companion to `FirstRungTension.lean`)

Supplies what the First Rung document states but the original file did not prove:
the resolution tension τ(p) is at most one bit, reaches one bit only at p = 1/2,
and is nonnegative on [0, 1]. Proved by identifying τ with Mathlib's binary entropy
(natural log) divided by log 2. Real-analysis identities only; no physical claim.

Claude Code CLI, 2026-12-02, review of Muse's First Rung (BLK-1768).
-/

namespace FirstRung

open Real

/-- τ is Mathlib's binary entropy measured in bits. -/
theorem tension_eq_binEntropy (p : ℝ) : tension p = binEntropy p / log 2 := by
  unfold tension binEntropy Real.logb
  rw [log_inv, log_inv]
  have h2 : log 2 ≠ 0 := by positivity
  field_simp
  ring

/-- **Maximum.** A held trit carries at most one bit of resolution tension. -/
theorem tension_le_one (p : ℝ) : tension p ≤ 1 := by
  rw [tension_eq_binEntropy, div_le_one (by positivity)]
  exact binEntropy_le_log_two

/-- The maximum is reached only by the perfectly balanced lean. -/
theorem tension_eq_one_iff (p : ℝ) : tension p = 1 ↔ p = 2⁻¹ := by
  rw [tension_eq_binEntropy, div_eq_one_iff_eq (by positivity)]
  exact binEntropy_eq_log_two

/-- Tension is nonnegative for every lean in [0, 1]. -/
theorem tension_nonneg {p : ℝ} (h0 : 0 ≤ p) (h1 : p ≤ 1) : 0 ≤ tension p := by
  rw [tension_eq_binEntropy]
  exact div_nonneg (binEntropy_nonneg h0 h1) (by positivity)

#print axioms tension_eq_binEntropy
#print axioms tension_le_one
#print axioms tension_eq_one_iff
#print axioms tension_nonneg

end FirstRung

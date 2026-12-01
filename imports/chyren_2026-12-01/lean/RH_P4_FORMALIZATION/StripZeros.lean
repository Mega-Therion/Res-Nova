import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.ZetaZeros
import Mathlib.Topology.Order.Compact

/-!
# Zeros inside a finite window of the critical strip

Mathlib's `riemannZetaZeros` is a closed discrete set, so each compact set contains
finitely many zeros. This file cuts that set down to the open critical strip and to
the closed window `0 ≤ Re ≤ 1`, `|Im| ≤ T`.

The trivial zeros `-2(n+1)` lie outside the strip. There is no zero with real part
at least `1`. This file does not count the zeros, does not sum a test function over
them, and does not place them on the critical line.
-/

open Complex Set

namespace Rebuild.StripZeros

/-- Zeros of `ζ` with real part strictly between `0` and `1`. -/
def stripZeros : Set ℂ :=
  {z | z ∈ riemannZetaZeros ∧ 0 < z.re ∧ z.re < 1}

theorem stripZeros_subset_riemannZetaZeros : stripZeros ⊆ riemannZetaZeros :=
  fun _ hz => hz.1

/-- The closed window `0 ≤ Re ≤ 1`, `-T ≤ Im ≤ T`. -/
def closedStripWindow (T : ℝ) : Set ℂ :=
  {z | 0 ≤ z.re ∧ z.re ≤ 1 ∧ -T ≤ z.im ∧ z.im ≤ T}

theorem closedStripWindow_eq (T : ℝ) :
    closedStripWindow T =
      (fun p : ℝ × ℝ => (p.1 : ℂ) + (p.2 : ℂ) * I) '' (Icc 0 1 ×ˢ Icc (-T) T) := by
  ext z
  constructor
  · intro hz
    refine ⟨(z.re, z.im), ?_, z.re_add_im⟩
    exact ⟨⟨hz.1, hz.2.1⟩, ⟨hz.2.2.1, hz.2.2.2⟩⟩
  · rintro ⟨⟨x, y⟩, ⟨⟨hx0, hx1⟩, ⟨hy0, hy1⟩⟩, rfl⟩
    have hre : ((x : ℂ) + (y : ℂ) * I).re = x := by
      simp [add_re, ofReal_re, ofReal_im, mul_re, I_re, I_im]
    have him : ((x : ℂ) + (y : ℂ) * I).im = y := by
      simp [add_im, ofReal_re, ofReal_im, mul_im, I_re, I_im]
    simp [closedStripWindow, hre, him, hx0, hx1, hy0, hy1]

theorem isCompact_closedStripWindow (T : ℝ) : IsCompact (closedStripWindow T) := by
  rw [closedStripWindow_eq]
  refine IsCompact.image (isCompact_Icc.prod isCompact_Icc) ?_
  fun_prop

/-- Each finite window contains finitely many zeros of `ζ`, trivial or not. -/
theorem finite_riemannZetaZeros_closedStripWindow (T : ℝ) :
    (closedStripWindow T ∩ riemannZetaZeros).Finite :=
  (isCompact_closedStripWindow T).inter_riemannZetaZeros_finite

/-- Each finite window contains finitely many zeros from the open strip. -/
theorem finite_stripZeros_closedStripWindow (T : ℝ) :
    (closedStripWindow T ∩ stripZeros).Finite :=
  (finite_riemannZetaZeros_closedStripWindow T).subset
    (fun _ hz => ⟨hz.1, hz.2.1⟩)

theorem not_mem_riemannZetaZeros_of_one_le_re {z : ℂ} (hz : 1 ≤ z.re) :
    z ∉ riemannZetaZeros := by
  simpa [mem_riemannZetaZeros] using riemannZeta_ne_zero_of_one_le_re hz

theorem not_mem_stripZeros_of_one_le_re {z : ℂ} (hz : 1 ≤ z.re) : z ∉ stripZeros :=
  fun h => not_mem_riemannZetaZeros_of_one_le_re hz h.1

/-- The trivial zero `-2(n+1)` is a zero of `ζ` and lies to the left of the strip. -/
theorem trivialZero_mem_riemannZetaZeros (n : ℕ) :
    (-2 * ((n : ℂ) + 1)) ∈ riemannZetaZeros := by
  simpa [mem_riemannZetaZeros] using riemannZeta_neg_two_mul_nat_add_one n

theorem trivialZero_re (n : ℕ) : (-2 * ((n : ℂ) + 1)).re = -2 * ((n : ℝ) + 1) := by
  simp [mul_re, add_re, natCast_re, one_re, neg_re]

theorem trivialZero_not_mem_stripZeros (n : ℕ) : (-2 * ((n : ℂ) + 1)) ∉ stripZeros := by
  intro h
  have hneg : (-2 * ((n : ℂ) + 1)).re < 0 := by
    rw [trivialZero_re]
    have hpos : (0 : ℝ) < 2 * ((n : ℝ) + 1) := by positivity
    linarith
  linarith [h.2.1]

end Rebuild.StripZeros

#print axioms Rebuild.StripZeros.finite_stripZeros_closedStripWindow
#print axioms Rebuild.StripZeros.not_mem_riemannZetaZeros_of_one_le_re
#print axioms Rebuild.StripZeros.trivialZero_mem_riemannZetaZeros
#print axioms Rebuild.StripZeros.trivialZero_not_mem_stripZeros

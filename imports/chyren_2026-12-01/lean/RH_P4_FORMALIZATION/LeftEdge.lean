import Mathlib.NumberTheory.LSeries.Dirichlet

/-!
# The point opposite the left edge

The vertical line `Re s = -1` is sent to the line `Re s = 2` by `s ↦ 1 - s`.
The bound already proved on `Re ≥ 2` therefore applies to `ζ′/ζ(1 - s)` at every
point of the left edge.

This file does not differentiate the functional equation, and it does not bound
`ζ′/ζ` itself on `Re = -1`.
-/

open Complex LSeries ArithmeticFunction
open scoped LSeries.notation ArithmeticFunction

namespace Rebuild.LeftEdge

theorem re_neg_one_add_mul_I (t : ℝ) : (-1 + (t : ℂ) * I).re = -1 := by
  simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, neg_re]

/-- `s ↦ 1 - s` carries `-1 + it` onto the line `Re = 2`. -/
theorem re_one_sub_leftEdge (t : ℝ) : (1 - (-1 + (t : ℂ) * I)).re = 2 := by
  have hpt : 1 - (-1 + (t : ℂ) * I) = 2 - (t : ℂ) * I := by ring
  rw [hpt]
  simp [sub_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

/-- The arithmetic factor at the reflected left edge is the right-edge constant. -/
theorem norm_logDeriv_one_sub_leftEdge (t : ℝ) :
    ‖deriv riemannZeta (1 - (-1 + (t : ℂ) * I)) /
        riemannZeta (1 - (-1 + (t : ℂ) * I))‖ ≤
      ∑' n, ‖term (↗Λ) (2 : ℂ) n‖ := by
  generalize hpt : 1 - (-1 + (t : ℂ) * I) = s
  have hre : 2 ≤ s.re := by
    rw [← hpt, re_one_sub_leftEdge]
  have hs1 : 1 < s.re := lt_of_lt_of_le (by norm_num) hre
  have h2 : 1 < (2 : ℂ).re := by norm_num
  have hSumS : Summable fun n => ‖term (↗Λ) s n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt hs1)
  have hSum2 : Summable fun n => ‖term (↗Λ) (2 : ℂ) n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt h2)
  have hEq : LSeries (↗Λ) s = -deriv riemannZeta s / riemannZeta s :=
    LSeries_vonMangoldt_eq_deriv_riemannZeta_div hs1
  have hNorm : ‖deriv riemannZeta s / riemannZeta s‖ = ‖LSeries (↗Λ) s‖ := by
    calc
      ‖deriv riemannZeta s / riemannZeta s‖ = ‖-(deriv riemannZeta s / riemannZeta s)‖ := by
        rw [norm_neg]
      _ = ‖-deriv riemannZeta s / riemannZeta s‖ := by
        congr 1
        simp [neg_div]
      _ = ‖LSeries (↗Λ) s‖ := by rw [← hEq]
  rw [hNorm]
  refine (norm_tsum_le_tsum_norm hSumS).trans ?_
  refine Summable.tsum_le_tsum (fun n => ?_) hSumS hSum2
  simpa using norm_term_le_of_re_le_re (↗Λ) (s := (2 : ℂ)) (s' := s) hre n

end Rebuild.LeftEdge

#print axioms Rebuild.LeftEdge.re_one_sub_leftEdge
#print axioms Rebuild.LeftEdge.norm_logDeriv_one_sub_leftEdge

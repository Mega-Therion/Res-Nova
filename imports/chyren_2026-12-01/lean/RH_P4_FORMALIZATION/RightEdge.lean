import Mathlib.NumberTheory.LSeries.Dirichlet

/-!
# The logarithmic derivative of `ζ` on the line `Re = 2`

For `Re s > 1`, Mathlib gives `-ζ′/ζ(s) = Σ Λ(n) n^{-s}`. On the line `Re = 2`
every term is at most the corresponding term at `s = 2`, and that comparison series
converges. The resulting bound does not depend on the height.

This is the right edge of the rectangle. It is not a bound on a horizontal segment
that crosses the critical strip.
-/

open Complex LSeries ArithmeticFunction
open scoped LSeries.notation ArithmeticFunction

namespace Rebuild.RightEdge

theorem re_two_add_mul_I (t : ℝ) : (2 + (t : ℂ) * I).re = 2 := by
  simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

/-- `‖ζ′/ζ(s)‖` for `Re s ≥ 2` is at most the convergent numerical series `Σ ‖Λ(n) n^{-2}‖`. -/
theorem norm_logDeriv_riemannZeta_le_of_two_le_re {s : ℂ} (hs : 2 ≤ s.re) :
    ‖deriv riemannZeta s / riemannZeta s‖ ≤ ∑' n, ‖term (↗Λ) (2 : ℂ) n‖ := by
  have hs1 : 1 < s.re := lt_of_lt_of_le (by norm_num) hs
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
  simpa using norm_term_le_of_re_le_re (↗Λ) (s := (2 : ℂ)) (s' := s) hs n

/-- On the line `Re = 2` the same constant bounds every height. -/
theorem norm_logDeriv_riemannZeta_two_add_mul_I_le (t : ℝ) :
    ‖deriv riemannZeta (2 + (t : ℂ) * I) / riemannZeta (2 + (t : ℂ) * I)‖ ≤
      ∑' n, ‖term (↗Λ) (2 : ℂ) n‖ :=
  norm_logDeriv_riemannZeta_le_of_two_le_re (by rw [re_two_add_mul_I])

end Rebuild.RightEdge

#print axioms Rebuild.RightEdge.norm_logDeriv_riemannZeta_le_of_two_le_re
#print axioms Rebuild.RightEdge.norm_logDeriv_riemannZeta_two_add_mul_I_le

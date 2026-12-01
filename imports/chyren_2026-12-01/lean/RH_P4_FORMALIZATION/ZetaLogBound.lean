import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.NumberTheory.LSeries.Dirichlet

/-!
# A uniform bound for `ζ′/ζ` on `Re ≥ 2`

For `Re s > 1`, Mathlib gives `-ζ′/ζ(s) = Σ Λ(n) n^{-s}`. Each term shrinks as the
real part grows, so on `Re s ≥ 2` the norm is at most the convergent numerical series
at the real point `2`. The bound does not depend on the imaginary part.

The Dirichlet series does not converge on `Re ≤ 1`, so this file does not bound
`ζ′/ζ` inside the critical strip.
-/

open Complex LSeries ArithmeticFunction
open scoped LSeries.notation

namespace Rebuild.ZetaLogBound

/-- `Σ ‖Λ(n) n^{-2}‖`, a constant majorant for `‖ζ′/ζ‖` on `Re ≥ 2`. -/
noncomputable def zetaLogDerivBound : ℝ :=
  ∑' n, ‖term (↗Λ) (2 : ℂ) n‖

theorem logDeriv_eq_neg_LSeries {s : ℂ} (hs : 1 < s.re) :
    logDeriv riemannZeta s = -LSeries (↗Λ) s := by
  rw [logDeriv_apply, LSeries_vonMangoldt_eq_deriv_riemannZeta_div hs]
  ring

theorem term_two_le {s : ℂ} (hs : (2 : ℝ) ≤ s.re) (n : ℕ) :
    ‖term (↗Λ) s n‖ ≤ ‖term (↗Λ) (2 : ℂ) n‖ :=
  norm_term_le_of_re_le_re (↗Λ) (by simpa using hs) n

/-- On `Re s ≥ 2`, `‖ζ′/ζ(s)‖` is at most the von Mangoldt series at `2`. -/
theorem norm_logDeriv_riemannZeta_of_two_le {s : ℂ} (hs : (2 : ℝ) ≤ s.re) :
    ‖logDeriv riemannZeta s‖ ≤ zetaLogDerivBound := by
  have hs1 : 1 < s.re := by linarith
  have hsum : Summable fun n => ‖term (↗Λ) (2 : ℂ) n‖ := by
    have h2 : (1 : ℝ) < (2 : ℂ).re := by simp
    simpa [LSeriesSummable, summable_norm_iff] using LSeriesSummable_vonMangoldt h2
  rw [logDeriv_eq_neg_LSeries hs1, norm_neg, LSeries]
  exact tsum_of_norm_bounded hsum.hasSum fun n => term_two_le hs n

def rightEdge (t : ℝ) : ℂ :=
  2 + (t : ℂ) * I

theorem rightEdge_re (t : ℝ) : (rightEdge t).re = 2 := by
  simp [rightEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem norm_logDeriv_rightEdge (t : ℝ) :
    ‖logDeriv riemannZeta (rightEdge t)‖ ≤ zetaLogDerivBound :=
  norm_logDeriv_riemannZeta_of_two_le (by rw [rightEdge_re])

#print axioms Rebuild.ZetaLogBound.norm_logDeriv_riemannZeta_of_two_le
#print axioms Rebuild.ZetaLogBound.norm_logDeriv_rightEdge

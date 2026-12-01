import Mathlib.Analysis.Calculus.FDeriv.Analytic
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# The rectangle with corners `-1 ± iT` and `2 ± iT`

`boundaryIntegral f T` is Mathlib's counterclockwise boundary integral of `f` around that
rectangle: bottom from left to right, right upward, top from right to left, left downward.
If `f` is complex differentiable on the closed rectangle, the integral is zero.

`ζ′/ζ` is not such a function. The pole `s = 1` and the zeros inside the rectangle are
singularities of `logDeriv ζ`, so this file does not apply the vanishing theorem to it and
does not equate the contour to a sum over zeros or to the prime side.

What is estimated: the whole right vertical side, where `‖ζ′/ζ‖` is at most the von Mangoldt
series at `2`, and the portion `σ ∈ [σ₀, 2]` of either horizontal side, for any `σ₀ > 1`.
The left vertical side and the horizontal piece `σ ∈ [-1, σ₀)` are not estimated.
-/

open Complex LSeries ArithmeticFunction intervalIntegral MeasureTheory Set
open scoped LSeries.notation ArithmeticFunction

namespace Rebuild.Rectangle

/-- Lower-left corner `-1 - iT`. -/
def lowerLeft (T : ℝ) : ℂ :=
  -1 + (-T : ℂ) * I

/-- Upper-right corner `2 + iT`. -/
def upperRight (T : ℝ) : ℂ :=
  2 + (T : ℂ) * I

@[simp] theorem lowerLeft_re (T : ℝ) : (lowerLeft T).re = -1 := by
  simp [lowerLeft, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, neg_re]

@[simp] theorem lowerLeft_im (T : ℝ) : (lowerLeft T).im = -T := by
  simp [lowerLeft, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im, neg_im]

@[simp] theorem upperRight_re (T : ℝ) : (upperRight T).re = 2 := by
  simp [upperRight, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

@[simp] theorem upperRight_im (T : ℝ) : (upperRight T).im = T := by
  simp [upperRight, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

/-- Counterclockwise boundary integral of the rectangle with those corners. -/
noncomputable def boundaryIntegral (f : ℂ → ℂ) (T : ℝ) : ℂ :=
  (∫ x : ℝ in (lowerLeft T).re..(upperRight T).re, f (x + (lowerLeft T).im * I)) -
    (∫ x : ℝ in (lowerLeft T).re..(upperRight T).re, f (x + (upperRight T).im * I)) +
    I • (∫ y : ℝ in (lowerLeft T).im..(upperRight T).im, f ((upperRight T).re + y * I)) -
    I • ∫ y : ℝ in (lowerLeft T).im..(upperRight T).im, f ((lowerLeft T).re + y * I)

theorem boundaryIntegral_sides (f : ℂ → ℂ) (T : ℝ) :
    boundaryIntegral f T =
      (∫ x : ℝ in (-1 : ℝ)..2, f (x + (-T) * I)) -
        (∫ x : ℝ in (-1 : ℝ)..2, f (x + (T : ℂ) * I)) +
        I • (∫ y : ℝ in (-T)..T, f (2 + y * I)) -
        I • ∫ y : ℝ in (-T)..T, f (-1 + y * I) := by
  simp [boundaryIntegral]

/-- A function complex differentiable on the closed rectangle has boundary integral zero. -/
theorem boundaryIntegral_eq_zero_of_differentiableOn {T : ℝ} {f : ℂ → ℂ}
    (H : DifferentiableOn ℂ f (Rectangle (lowerLeft T) (upperRight T))) :
    boundaryIntegral f T = 0 := by
  have hzero := integral_boundary_rect_eq_zero_of_differentiableOn f (lowerLeft T) (upperRight T)
    (by simpa [Rectangle] using H)
  simpa [boundaryIntegral] using hzero

/-- `‖ζ′/ζ(s)‖` for `Re s ≥ σ₀ > 1` is at most the von Mangoldt series at `σ₀`. -/
theorem norm_logDeriv_riemannZeta_le_of_re_ge {σ₀ : ℝ} (hσ : 1 < σ₀) {s : ℂ} (hs : σ₀ ≤ s.re) :
    ‖logDeriv riemannZeta s‖ ≤ ∑' n, ‖term (↗Λ) (σ₀ : ℂ) n‖ := by
  have hs1 : 1 < s.re := hσ.trans_le hs
  have hσc : 1 < (σ₀ : ℂ).re := by simpa [ofReal_re] using hσ
  have hSumS : Summable fun n => ‖term (↗Λ) s n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt hs1)
  have hSum0 : Summable fun n => ‖term (↗Λ) (σ₀ : ℂ) n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt hσc)
  have hEq : LSeries (↗Λ) s = -deriv riemannZeta s / riemannZeta s :=
    LSeries_vonMangoldt_eq_deriv_riemannZeta_div hs1
  have hNorm : ‖logDeriv riemannZeta s‖ = ‖LSeries (↗Λ) s‖ := by
    rw [logDeriv_apply]
    calc
      ‖deriv riemannZeta s / riemannZeta s‖ = ‖-(deriv riemannZeta s / riemannZeta s)‖ := by
        rw [norm_neg]
      _ = ‖-deriv riemannZeta s / riemannZeta s‖ := by
        congr 1
        simp [neg_div]
      _ = ‖LSeries (↗Λ) s‖ := by rw [← hEq]
  rw [hNorm]
  refine (norm_tsum_le_tsum_norm hSumS).trans ?_
  refine Summable.tsum_le_tsum (fun n => ?_) hSumS hSum0
  exact norm_term_le_of_re_le_re (↗Λ) (by simpa [ofReal_re] using hs) n

theorem rightEdge_re (y : ℝ) : (2 + (y : ℂ) * I).re = 2 := by
  simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem continuous_logDeriv_rightEdge :
    Continuous fun y : ℝ => logDeriv riemannZeta (2 + (y : ℂ) * I) := by
  let S : Set ℂ := {s | 2 ≤ s.re}
  have hsub : S ⊆ {1}ᶜ := by
    intro s hs hs1
    have hre : 2 ≤ s.re := by simpa [S] using hs
    have heq : s = 1 := by simpa using hs1
    rw [heq] at hre
    norm_num at hre
  have hderiv : ContinuousOn (deriv riemannZeta) S :=
    analyticOn_riemannZeta.deriv.continuousOn.mono hsub
  have hζ : ContinuousOn riemannZeta S := analyticOn_riemannZeta.continuousOn.mono hsub
  have hlog : ContinuousOn (logDeriv riemannZeta) S := by
    simpa [logDeriv] using hderiv.div hζ fun s hs =>
      riemannZeta_ne_zero_of_one_lt_re (by
        have hre : 2 ≤ s.re := by simpa [S] using hs
        linarith)
  have hpath : Continuous fun y : ℝ => (2 : ℂ) + (y : ℂ) * I := by
    fun_prop
  exact hlog.comp_continuous hpath fun y => by
    have : (2 + (y : ℂ) * I).re = 2 := rightEdge_re y
    simpa [S, this] using (le_rfl : (2 : ℝ) ≤ 2)

theorem intervalIntegrable_logDeriv_rightEdge (T : ℝ) :
    IntervalIntegrable (fun y : ℝ => logDeriv riemannZeta (2 + (y : ℂ) * I)) volume (-T) T :=
  continuous_logDeriv_rightEdge.intervalIntegrable _ _

/-- The right vertical side has length `2T` and a height-independent bound on the integrand. -/
theorem norm_rightVertical_logDeriv_le {T : ℝ} (hT : 0 ≤ T) :
    ‖I • ∫ y : ℝ in (-T)..T, logDeriv riemannZeta (2 + (y : ℂ) * I)‖ ≤
      (∑' n, ‖term (↗Λ) (2 : ℂ) n‖) * (2 * T) := by
  rw [norm_smul, norm_I, one_mul]
  let S : ℝ := ∑' n, ‖term (↗Λ) (2 : ℂ) n‖
  have hpoint : ∀ y ∈ uIoc (-T) T, ‖logDeriv riemannZeta (2 + (y : ℂ) * I)‖ ≤ S := by
    intro y _
    exact norm_logDeriv_riemannZeta_le_of_re_ge (by norm_num : (1 : ℝ) < 2)
      (by simpa [rightEdge_re] using le_rfl)
  have hbound := intervalIntegral.norm_integral_le_of_norm_le_const (C := S) hpoint
  have hlen : |T - (-T)| = 2 * T := by
    rw [sub_neg_eq_add, abs_of_nonneg (by linarith : (0 : ℝ) ≤ T + T)]
    ring
  rw [hlen] at hbound
  simpa [S, mul_comm, mul_left_comm, mul_assoc] using hbound

/-- The horizontal piece `σ ∈ [σ₀, 2]`, at either height, has length `2 - σ₀` and the series bound. -/
theorem norm_horizontalRight_logDeriv_le {σ₀ T : ℝ} (hσ : 1 < σ₀) (hσ2 : σ₀ ≤ 2) :
    ‖∫ σ : ℝ in σ₀..2, logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
      (∑' n, ‖term (↗Λ) (σ₀ : ℂ) n‖) * (2 - σ₀) := by
  let S : ℝ := ∑' n, ‖term (↗Λ) (σ₀ : ℂ) n‖
  have hpoint : ∀ σ ∈ uIoc σ₀ 2, ‖logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤ S := by
    intro σ hσI
    have hmin : min σ₀ 2 = σ₀ := min_eq_left hσ2
    have hmax : max σ₀ 2 = 2 := max_eq_right hσ2
    rw [uIoc, hmin, hmax, mem_Ioc] at hσI
    have hre : ((σ : ℂ) + (T : ℂ) * I).re = σ := by
      simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
    exact norm_logDeriv_riemannZeta_le_of_re_ge hσ (by simpa [hre] using hσI.1.le)
  have hbound := intervalIntegral.norm_integral_le_of_norm_le_const (C := S) hpoint
  have hlen : |2 - σ₀| = 2 - σ₀ := abs_of_nonneg (sub_nonneg.mpr hσ2)
  rw [hlen] at hbound
  simpa [S] using hbound

end Rebuild.Rectangle

#print axioms Rebuild.Rectangle.boundaryIntegral_sides
#print axioms Rebuild.Rectangle.boundaryIntegral_eq_zero_of_differentiableOn
#print axioms Rebuild.Rectangle.norm_rightVertical_logDeriv_le
#print axioms Rebuild.Rectangle.norm_horizontalRight_logDeriv_le


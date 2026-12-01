import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.NumberTheory.LSeries.Dirichlet

/-!
# Growth where the series converges, and the digamma shift on `Re = -1`

For every `σ₀ > 1` and every `s` with `Re s ≥ σ₀`, `‖ζ′/ζ(s)‖` is at most the
convergent numerical series `Σ ‖Λ(n) n^{-σ₀}‖`. The bound does not depend on the
imaginary part. On a horizontal segment, this covers the piece `σ ∈ [σ₀, 2]` and
makes the integral of a polynomially decaying amplitude over that piece
`O(|T| ^ (-(k + 2)))`. It does not cover `σ < σ₀`, and the amplitude is not
identified with a Fourier extension.

On `Re = -1`, off the real axis, three applications of
`digamma (s + 1) = digamma s + s⁻¹` move digamma to the line `Re = 2`. For
`|t| ≥ 1` the three correction terms each have norm at most `1`. This file does
not bound digamma on `Re = 2`, and it does not reassemble the differentiated
functional equation. A polynomial envelope for `ζ′/ζ` on the whole segment from
`-1` to `2` is still unproved.
-/

open Complex LSeries ArithmeticFunction intervalIntegral MeasureTheory Set
open scoped LSeries.notation ArithmeticFunction

namespace Rebuild.ReGtOne

/-- `‖ζ′/ζ(s)‖` for `Re s ≥ σ₀ > 1` is at most the von Mangoldt series at `σ₀`. -/
theorem norm_logDeriv_riemannZeta_le_of_re_ge {σ₀ : ℝ} (hσ : 1 < σ₀) {s : ℂ}
    (hs : σ₀ ≤ s.re) :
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

theorem horizontalPoint_re (σ T : ℝ) : ((σ : ℂ) + (T : ℂ) * I).re = σ := by
  simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

/-- On the right piece of a horizontal segment the same constant bounds every height. -/
theorem norm_logDeriv_horizontal_right {σ₀ : ℝ} (hσ : 1 < σ₀) {σ T : ℝ} (hσI : σ₀ ≤ σ) :
    ‖logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤ ∑' n, ‖term (↗Λ) (σ₀ : ℂ) n‖ :=
  norm_logDeriv_riemannZeta_le_of_re_ge hσ (by simpa [horizontalPoint_re] using hσI)

/-- The integral over `[σ₀, 2]` absorbs polynomial decay. The piece left of `σ₀` is not estimated. -/
theorem norm_rightSegment_logDeriv_integral_le {σ₀ : ℝ} (hσ : 1 < σ₀) (hσ2 : σ₀ ≤ 2)
    {T : ℝ} {k : ℕ} {K : ℝ} (hK : 0 ≤ K) {φ : ℝ → ℂ}
    (hφ : ∀ σ ∈ Icc σ₀ 2, ‖φ σ‖ ≤ K / |T| ^ (k + 2)) :
    ‖∫ σ in σ₀..2, φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
      (K / |T| ^ (k + 2) * ∑' n, ‖term (↗Λ) (σ₀ : ℂ) n‖) * (2 - σ₀) := by
  let C : ℝ := K / |T| ^ (k + 2) * ∑' n, ‖term (↗Λ) (σ₀ : ℂ) n‖
  have hCnonneg : 0 ≤ K / |T| ^ (k + 2) := div_nonneg hK (by positivity)
  have hpoint : ∀ σ ∈ uIoc σ₀ 2,
      ‖φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤ C := by
    intro σ hσI
    have hmin : min σ₀ 2 = σ₀ := min_eq_left hσ2
    have hmax : max σ₀ 2 = 2 := max_eq_right hσ2
    rw [uIoc, hmin, hmax, mem_Ioc] at hσI
    have hmem : σ ∈ Icc σ₀ 2 := ⟨hσI.1.le, hσI.2⟩
    exact (norm_mul_le _ _).trans <|
      mul_le_mul (hφ σ hmem) (norm_logDeriv_horizontal_right hσ hmem.1) (norm_nonneg _) hCnonneg
  have hbound := intervalIntegral.norm_integral_le_of_norm_le_const (C := C) hpoint
  rwa [abs_of_nonneg (sub_nonneg.mpr hσ2)] at hbound

theorem im_neg_one_add_I (t : ℝ) : (-1 + (t : ℂ) * I).im = t := by
  simp [add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem im_mul_I (t : ℝ) : ((t : ℂ) * I).im = t := by
  simp [mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem im_one_add_I (t : ℝ) : (1 + (t : ℂ) * I).im = t := by
  simp [add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem ne_neg_nat_of_im_ne_zero {s : ℂ} (hs : s.im ≠ 0) (m : ℕ) : s ≠ -(m : ℂ) := by
  intro h
  apply hs
  rw [h]
  simp

/-- Three recurrences carry digamma from `Re = -1` to `Re = 2`. -/
theorem digamma_neg_one_add_I {t : ℝ} (ht : t ≠ 0) :
    digamma (-1 + (t : ℂ) * I) =
      digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹ -
        (-1 + (t : ℂ) * I)⁻¹ := by
  have him : (-1 + (t : ℂ) * I).im ≠ 0 := by simpa [im_neg_one_add_I] using ht
  have him0 : ((t : ℂ) * I).im ≠ 0 := by simpa [im_mul_I] using ht
  have him1 : (1 + (t : ℂ) * I).im ≠ 0 := by simpa [im_one_add_I] using ht
  have h0 := digamma_apply_add_one (-1 + (t : ℂ) * I) (ne_neg_nat_of_im_ne_zero him)
  have h1 := digamma_apply_add_one ((t : ℂ) * I) (ne_neg_nat_of_im_ne_zero him0)
  have h2 := digamma_apply_add_one (1 + (t : ℂ) * I) (ne_neg_nat_of_im_ne_zero him1)
  have hs0 : (-1 + (t : ℂ) * I) + 1 = (t : ℂ) * I := by ring
  have hs1 : ((t : ℂ) * I) + 1 = 1 + (t : ℂ) * I := by ring
  have hs2 : (1 + (t : ℂ) * I) + 1 = 2 + (t : ℂ) * I := by ring
  rw [hs0] at h0
  rw [hs1] at h1
  rw [hs2] at h2
  have e0 : digamma (-1 + (t : ℂ) * I) =
      digamma ((t : ℂ) * I) - (-1 + (t : ℂ) * I)⁻¹ :=
    eq_sub_of_add_eq h0.symm
  have e1 : digamma ((t : ℂ) * I) =
      digamma (1 + (t : ℂ) * I) - ((t : ℂ) * I)⁻¹ :=
    eq_sub_of_add_eq h1.symm
  have e2 : digamma (1 + (t : ℂ) * I) =
      digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ :=
    eq_sub_of_add_eq h2.symm
  rw [e0, e1, e2]

theorem norm_inv_le_one {z : ℂ} (hz : 1 ≤ ‖z‖) : ‖z⁻¹‖ ≤ 1 := by
  simpa using inv_le_one_of_one_le₀ hz

/-- For `|t| ≥ 1`, digamma on `Re = -1` exceeds digamma on `Re = 2` by at most `3`. -/
theorem norm_digamma_neg_one_add_I_le {t : ℝ} (ht : 1 ≤ |t|) :
    ‖digamma (-1 + (t : ℂ) * I)‖ ≤ ‖digamma (2 + (t : ℂ) * I)‖ + 3 := by
  have ht0 : t ≠ 0 := by
    rintro rfl
    norm_num at ht
  rw [digamma_neg_one_add_I ht0]
  have hre1 : (1 + (t : ℂ) * I).re = 1 := by
    simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  have hreL : (-1 + (t : ℂ) * I).re = -1 := by
    simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  have h1 : 1 ≤ ‖1 + (t : ℂ) * I‖ := by
    calc
      (1 : ℝ) = |(1 + (t : ℂ) * I).re| := by simp [hre1]
      _ ≤ ‖1 + (t : ℂ) * I‖ := abs_re_le_norm _
  have hL : 1 ≤ ‖-1 + (t : ℂ) * I‖ := by
    calc
      (1 : ℝ) = |(-1 + (t : ℂ) * I).re| := by simp [hreL]
      _ ≤ ‖-1 + (t : ℂ) * I‖ := abs_re_le_norm _
  have hI : 1 ≤ ‖(t : ℂ) * I‖ := by
    calc
      (1 : ℝ) ≤ |t| := ht
      _ = |((t : ℂ) * I).im| := by rw [im_mul_I]
      _ ≤ ‖(t : ℂ) * I‖ := abs_im_le_norm _
  have hsub1 : ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹‖ ≤
      ‖digamma (2 + (t : ℂ) * I)‖ + ‖(1 + (t : ℂ) * I)⁻¹‖ := norm_sub_le _ _
  have hsub2 : ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹‖ ≤
      ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹‖ + ‖((t : ℂ) * I)⁻¹‖ :=
    norm_sub_le _ _
  have hsub3 :
      ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹ -
          (-1 + (t : ℂ) * I)⁻¹‖ ≤
        ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹‖ +
          ‖(-1 + (t : ℂ) * I)⁻¹‖ := norm_sub_le _ _
  have hInv1 : ‖(1 + (t : ℂ) * I)⁻¹‖ ≤ 1 := norm_inv_le_one h1
  have hInvI : ‖((t : ℂ) * I)⁻¹‖ ≤ 1 := norm_inv_le_one hI
  have hInvL : ‖(-1 + (t : ℂ) * I)⁻¹‖ ≤ 1 := norm_inv_le_one hL
  linarith

end Rebuild.ReGtOne

#print axioms Rebuild.ReGtOne.norm_logDeriv_riemannZeta_le_of_re_ge
#print axioms Rebuild.ReGtOne.norm_logDeriv_horizontal_right
#print axioms Rebuild.ReGtOne.norm_rightSegment_logDeriv_integral_le
#print axioms Rebuild.ReGtOne.digamma_neg_one_add_I
#print axioms Rebuild.ReGtOne.norm_digamma_neg_one_add_I_le

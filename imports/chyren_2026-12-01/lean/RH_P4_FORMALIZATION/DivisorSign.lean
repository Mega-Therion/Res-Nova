import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.Convolution
import Mathlib.Analysis.Fourier.Convolution
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic

/-!
# Sign of the divisor sum of `fourierHat`

If `h = g ⋆ g̃` and the cutoff contains the support of `h`, then `fourierHat h R ξ`
equals `|𝓕 g|²` at the rescaled frequency. On a finite window whose points all
have real part `1/2`, the divisor sum of that transform, counted with
multiplicities, has nonnegative real part.

The points are an arbitrary finset. This file does not say they are zeros of `ζ`,
does not mention a prime-side weight, and does not assume an explicit formula.
-/

open Convolution Filter MeasureTheory FourierTransform ComplexConjugate Real intervalIntegral
open scoped BigOperators

namespace Rebuild.DivisorSign

noncomputable def fourierIntegrand (h : ℝ → ℝ) (ξ x : ℝ) : ℂ :=
  (h x : ℂ) * Complex.exp (↑(ξ * x) * Complex.I)

noncomputable def fourierHat (h : ℝ → ℝ) (R ξ : ℝ) : ℂ :=
  ∫ x in (-R)..R, fourierIntegrand h ξ x

def reflected (g : ℝ → ℝ) : ℝ → ℝ :=
  fun x => g (-x)

noncomputable def admissibleH (g : ℝ → ℝ) : ℝ → ℝ :=
  g ⋆ reflected g

theorem admissibleH_apply (g : ℝ → ℝ) (x : ℝ) :
    admissibleH g x = ∫ t, g t * g (t - x) := by
  simp [admissibleH, convolution_lsmul, reflected, smul_eq_mul, sub_eq_add_neg]

theorem hasCompactSupport_reflected {g : ℝ → ℝ} (h : HasCompactSupport g) :
    HasCompactSupport (reflected g) := by
  have hg : reflected g = g ∘ Neg.neg := by
    funext x
    rfl
  rw [hg]
  exact h.comp_isClosedEmbedding (Homeomorph.neg ℝ).isClosedEmbedding

theorem continuous_reflected {g : ℝ → ℝ} (hc : Continuous g) : Continuous (reflected g) :=
  hc.comp continuous_neg

theorem continuous_admissibleH {g : ℝ → ℝ} (hc : Continuous g) (hs : HasCompactSupport g) :
    Continuous (admissibleH g) :=
  (hasCompactSupport_reflected hs).continuous_convolution_right (ContinuousLinearMap.lsmul ℝ ℝ)
    hc.locallyIntegrable (continuous_reflected hc)

theorem hasCompactSupport_admissibleH {g : ℝ → ℝ} (hs : HasCompactSupport g) :
    HasCompactSupport (admissibleH g) :=
  hs.convolution (ContinuousLinearMap.lsmul ℝ ℝ) (hasCompactSupport_reflected hs)

noncomputable def complexLift (g : ℝ → ℝ) : ℝ → ℂ :=
  fun x => (g x : ℂ)

theorem continuous_complexLift {g : ℝ → ℝ} (hc : Continuous g) : Continuous (complexLift g) :=
  Complex.continuous_ofReal.comp hc

theorem fourier_complexLift_reflected (g : ℝ → ℝ) (ξ : ℝ) :
    𝓕 (complexLift (reflected g)) ξ = 𝓕 (complexLift g) (-ξ) := by
  have hfun : complexLift (reflected g) = fun x => complexLift g (-x) := by
    funext x
    simp [complexLift, reflected]
  rw [hfun]
  have hinv : 𝓕⁻ (complexLift g) = 𝓕 (fun x => complexLift g (-x)) :=
    fourierInv_eq_fourier_comp_neg (complexLift g)
  rw [← fourierInv_eq_fourier_neg (complexLift g) ξ]
  exact (congrFun hinv ξ).symm

theorem fourier_complexLift_conj (g : ℝ → ℝ) (ξ : ℝ) :
    conj (𝓕 (complexLift g) ξ) = 𝓕 (complexLift g) (-ξ) := by
  rw [fourier_real_eq_integral_exp_smul, fourier_real_eq_integral_exp_smul, ← integral_conj]
  refine integral_congr_ae <| Filter.Eventually.of_forall fun v => ?_
  simp only [complexLift, smul_eq_mul, map_mul, Complex.conj_ofReal]
  congr 1
  rw [← Complex.exp_conj]
  apply congrArg Complex.exp
  have hθ : ((-2 : ℝ) * π * v * -ξ) = -((-2) * π * v * ξ) := by ring
  rw [hθ, Complex.ofReal_neg, map_mul, Complex.conj_ofReal, Complex.conj_I]
  simp [mul_neg]

theorem fourier_admissibleH_eq_normSq {g : ℝ → ℝ} (hc : Continuous g) (hs : HasCompactSupport g)
    (ξ : ℝ) :
    𝓕 (complexLift (admissibleH g)) ξ =
      (Complex.normSq (𝓕 (complexLift g) ξ) : ℂ) := by
  have hpt : complexLift (admissibleH g) =
      complexLift g ⋆[ContinuousLinearMap.mul ℂ ℂ] complexLift (reflected g) := by
    funext x
    unfold complexLift
    rw [admissibleH_apply, convolution_mul]
    simp only [reflected, sub_eq_add_neg]
    rw [← integral_complex_ofReal]
    refine integral_congr_ae <| Filter.Eventually.of_forall fun t => ?_
    dsimp
    rw [← Complex.ofReal_mul]
    congr 1
    ring_nf
  rw [hpt]
  have hg : Integrable (complexLift g) :=
    (hc.integrable_of_hasCompactSupport hs).ofReal
  have hgr : Integrable (complexLift (reflected g)) :=
    ((continuous_reflected hc).integrable_of_hasCompactSupport
      (hasCompactSupport_reflected hs)).ofReal
  rw [fourier_mul_convolution_eq hg hgr (continuous_complexLift hc)
    ((continuous_complexLift (continuous_reflected hc))) ξ,
    fourier_complexLift_reflected, ← fourier_complexLift_conj]
  simpa using Complex.mul_conj (𝓕 (complexLift g) ξ)

theorem fourierHat_eq_fourier {h : ℝ → ℝ} {R : ℝ} (hR : 0 ≤ R)
    (hsup : tsupport h ⊆ Set.Icc (-R) R) (ξ : ℝ) :
    fourierHat h R ξ = 𝓕 (complexLift h) (-ξ / (2 * π)) := by
  have hzero : ∀ x, x ∉ Set.Icc (-R) R → fourierIntegrand h ξ x = 0 := by
    intro x hx
    have hx0 : h x = 0 := by
      by_contra hne
      have hxsup : x ∈ Function.support h := by
        simpa [Function.mem_support] using hne
      exact hx (hsup (subset_tsupport h hxsup))
    simp [fourierIntegrand, hx0]
  have hAe : ∀ᵐ x, x ∉ Set.Ioc (-R) R → fourierIntegrand h ξ x = 0 := by
    rw [ae_iff]
    refine measure_mono_null ?_ (by simp : volume ({-R} : Set ℝ) = 0)
    intro x hx
    simp only [Set.mem_setOf, Classical.not_imp] at hx
    obtain ⟨hxIoc, hnz⟩ := hx
    have hxIcc : x ∈ Set.Icc (-R) R := by
      by_contra hxout
      exact hnz (hzero x hxout)
    rcases hxIcc with ⟨hxl, hxr⟩
    have hnot : -R < x → R < x := by
      simpa [Set.mem_Ioc] using hxIoc
    have hxeq : x = -R := by
      have hle : x ≤ -R := by
        by_contra hlt
        exact absurd hxr (not_le.mpr (hnot (lt_of_not_ge hlt)))
      exact le_antisymm hle hxl
    simpa [Set.mem_singleton_iff] using hxeq
  have hle : -R ≤ R := by linarith
  rw [fourierHat, integral_of_le hle, setIntegral_eq_integral_of_ae_compl_eq_zero hAe,
    fourier_real_eq_integral_exp_smul]
  refine integral_congr_ae <| Filter.Eventually.of_forall fun v => ?_
  simp only [fourierIntegrand, complexLift, smul_eq_mul]
  have hθ : (-2 * π * v * (-ξ / (2 * π)) : ℝ) = ξ * v := by
    field_simp
  rw [hθ, mul_comm]

theorem fourierHat_admissible_eq_normSq {g : ℝ → ℝ} (hc : Continuous g)
    (hs : HasCompactSupport g) {R : ℝ} (hR : 0 ≤ R)
    (hsup : tsupport (admissibleH g) ⊆ Set.Icc (-R) R) (ξ : ℝ) :
    fourierHat (admissibleH g) R ξ =
      (Complex.normSq (𝓕 (complexLift g) (-ξ / (2 * π))) : ℂ) := by
  rw [fourierHat_eq_fourier hR hsup, fourier_admissibleH_eq_normSq hc hs]

theorem re_fourierHat_admissible_nonneg {g : ℝ → ℝ} (hc : Continuous g)
    (hs : HasCompactSupport g) {R : ℝ} (hR : 0 ≤ R)
    (hsup : tsupport (admissibleH g) ⊆ Set.Icc (-R) R) (ξ : ℝ) :
    0 ≤ (fourierHat (admissibleH g) R ξ).re := by
  rw [fourierHat_admissible_eq_normSq hc hs hR hsup, Complex.ofReal_re]
  exact Complex.normSq_nonneg _

noncomputable def divisorSideSum (φ : ℂ → ℂ) (zeros : Finset ℂ) (order : ℂ → ℕ) : ℂ :=
  ∑ ρ ∈ zeros, (order ρ : ℂ) * φ ρ

/-- On `Re = 1/2` the amplitude is `fourierHat` at the ordinate. Off that line this
definition is `0`; it is not an off-line test function. -/
noncomputable def lineHat (h : ℝ → ℝ) (R : ℝ) (ρ : ℂ) : ℂ :=
  if ρ.re = 1 / 2 then fourierHat h R ρ.im else 0

theorem re_finset_sum (s : Finset ℂ) (f : ℂ → ℂ) :
    (∑ ρ ∈ s, f ρ).re = ∑ ρ ∈ s, (f ρ).re := by
  induction s using Finset.induction with
  | empty => simp
  | insert a s ha ih => simp [Finset.sum_insert ha, Complex.add_re, ih]

/-- Every point of the window has real part `1/2`, and `h = g ⋆ g̃` is cut off
past its support. The divisor sum of `fourierHat h` is then a nonnegative real. -/
theorem divisorSideSum_fourierHat_nonneg {g : ℝ → ℝ} (hc : Continuous g)
    (hs : HasCompactSupport g) {R : ℝ} (hR : 0 ≤ R)
    (hsup : tsupport (admissibleH g) ⊆ Set.Icc (-R) R)
    (zeros : Finset ℂ) (order : ℂ → ℕ) (hhalf : ∀ ρ ∈ zeros, ρ.re = 1 / 2) :
    0 ≤ (divisorSideSum (lineHat (admissibleH g) R) zeros order).re := by
  rw [divisorSideSum, re_finset_sum]
  refine Finset.sum_nonneg ?_
  intro ρ hρ
  have hre : ρ.re = 1 / 2 := hhalf ρ hρ
  rw [lineHat, if_pos hre, fourierHat_admissible_eq_normSq hc hs hR hsup]
  rw [show ((order ρ : ℂ) *
        (Complex.normSq (𝓕 (complexLift g) (-ρ.im / (2 * π))) : ℂ)) =
      (((order ρ : ℝ) * Complex.normSq (𝓕 (complexLift g) (-ρ.im / (2 * π))) : ℝ) : ℂ) by
    simp [Complex.ofReal_mul, Complex.ofReal_natCast]]
  rw [Complex.ofReal_re]
  exact mul_nonneg (Nat.cast_nonneg _) (Complex.normSq_nonneg _)

end Rebuild.DivisorSign

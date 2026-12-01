import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Topology.Sets.Compacts

/-!
# Four sides of the rectangle at a finite good height

On `Re = 2` the integral of `Φ · (-ζ′/ζ)` is the sum of every von Mangoldt term
`Λ(n) n^{-(2+it)}`, and that sum is the limit of the partial sums. The weight is
`n^{-2}`. On `Re = -1`, `ζ′/ζ` splits into the reflected series at height `-t`
plus `archimedeanSummand`. The two horizontal integrals are an explicit remainder.
This file does not prove that the remainder tends to `0`, does not replace
`n^{-2}` by `n^{-1/2}`, and does not prove the Riemann hypothesis.
-/

open Complex intervalIntegral LSeries ArithmeticFunction MeasureTheory Metric Set Filter
  TopologicalSpace
open scoped Interval Topology LSeries.notation

namespace Rebuild.FiniteHeight

def rightEdge (t : ℝ) : ℂ := 2 + (t : ℂ) * I

def leftEdge (t : ℝ) : ℂ := -1 + (t : ℂ) * I

def horizontalPoint (σ T : ℝ) : ℂ := (σ : ℂ) + (T : ℂ) * I

theorem rightEdge_re (t : ℝ) : (rightEdge t).re = 2 := by
  simp [rightEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem leftEdge_re (t : ℝ) : (leftEdge t).re = -1 := by
  simp [leftEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, neg_re]

theorem one_lt_rightEdge_re (t : ℝ) : 1 < (rightEdge t).re := by
  rw [rightEdge_re]; norm_num

theorem reflected_eq_right (t : ℝ) : 1 - leftEdge t = rightEdge (-t) := by
  unfold leftEdge rightEdge
  rw [ofReal_neg, neg_mul]
  ring

/-- `T` is good when `σ ∈ [-1, 2]` at height `T` misses `s = 1` and the zeros of `ζ`. -/
def GoodHeight (T : ℝ) : Prop :=
  ∀ σ ∈ Icc (-1 : ℝ) 2, riemannZeta (horizontalPoint σ T) ≠ 0 ∧ horizontalPoint σ T ≠ 1

/-! ## The left split, copied in place -/

theorem one_sub_leftEdge_re (t : ℝ) : (1 - leftEdge t).re = 2 := by
  rw [reflected_eq_right, rightEdge_re]

theorem leftEdge_ne_zero (t : ℝ) : leftEdge t ≠ 0 := by
  intro h
  have := congr_arg re h
  rw [leftEdge_re] at this
  norm_num at this

theorem leftEdge_ne_one (t : ℝ) : leftEdge t ≠ 1 := by
  intro h
  have := congr_arg re h
  rw [leftEdge_re] at this
  norm_num at this

theorem one_sub_leftEdge_ne_zero (t : ℝ) : 1 - leftEdge t ≠ 0 := by
  intro h
  have := congr_arg re h
  rw [one_sub_leftEdge_re] at this
  norm_num at this

theorem one_sub_leftEdge_ne_one (t : ℝ) : 1 - leftEdge t ≠ 1 := by
  intro h
  have := congr_arg re h
  rw [one_sub_leftEdge_re] at this
  norm_num at this

theorem gammaR_ne_zero_left (t : ℝ) : Gammaℝ (leftEdge t) ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  have hre : (leftEdge t).re = -((2 : ℝ) * n) := by
    rw [hn]
    simp [neg_re, mul_re, re_ofNat, natCast_re, natCast_im]
  rw [leftEdge_re] at hre
  exfalso
  have hmul : (2 : ℝ) * n = 1 := by linarith
  have heq : (2 : ℕ) * n = 1 := by
    exact_mod_cast (show ((2 * n : ℕ) : ℝ) = 1 by rw [Nat.cast_mul]; simpa using hmul)
  omega

theorem gammaR_ne_zero_reflected (t : ℝ) : Gammaℝ (1 - leftEdge t) ≠ 0 :=
  Gammaℝ_ne_zero_of_re_pos (by rw [one_sub_leftEdge_re]; norm_num)

theorem completed_eq_zeta_mul_gammaR {s : ℂ} (hs0 : s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    completedRiemannZeta s = riemannZeta s * Gammaℝ s := by
  rw [riemannZeta_def_of_ne_zero hs0, div_mul_cancel₀ _ hΓ]

theorem completed_ne_zero_reflected (t : ℝ) : completedRiemannZeta (1 - leftEdge t) ≠ 0 := by
  have hζ : riemannZeta (1 - leftEdge t) ≠ 0 :=
    riemannZeta_ne_zero_of_one_le_re (by rw [one_sub_leftEdge_re]; norm_num)
  rw [completed_eq_zeta_mul_gammaR (one_sub_leftEdge_ne_zero t) (gammaR_ne_zero_reflected t)]
  exact mul_ne_zero hζ (gammaR_ne_zero_reflected t)

theorem completed_ne_zero_left (t : ℝ) : completedRiemannZeta (leftEdge t) ≠ 0 := by
  rw [← completedRiemannZeta_one_sub (leftEdge t)]
  exact completed_ne_zero_reflected t

theorem riemannZeta_left_ne_zero (t : ℝ) : riemannZeta (leftEdge t) ≠ 0 := by
  intro hζ
  have hΛ : completedRiemannZeta (leftEdge t) = 0 := by
    rw [completed_eq_zeta_mul_gammaR (leftEdge_ne_zero t) (gammaR_ne_zero_left t), hζ, zero_mul]
  exact completed_ne_zero_left t hΛ

theorem gamma_half_ne_zero {s : ℂ} (hΓ : Gammaℝ s ≠ 0) : Gamma (s / 2) ≠ 0 := by
  rw [Gammaℝ_def] at hΓ
  exact (mul_ne_zero_iff.mp hΓ).2

theorem s_div_two_ne_neg_nat {s : ℂ} (hΓ : Gammaℝ s ≠ 0) (m : ℕ) : s / 2 ≠ -(m : ℂ) := by
  intro hm
  apply hΓ
  rw [Gammaℝ_def, hm, Complex.Gamma_neg_nat_eq_zero, mul_zero]

theorem differentiableAt_Gammaℝ {s : ℂ} (hΓ : Gammaℝ s ≠ 0) : DifferentiableAt ℂ Gammaℝ s := by
  have hπ : (Real.pi : ℂ) ≠ 0 := ofReal_ne_zero.mpr Real.pi_ne_zero
  have hf : HasDerivAt (fun z : ℂ => -z / 2) ((-1 : ℂ) / 2) s :=
    (hasDerivAt_id s).neg.div_const 2
  have hdπ : DifferentiableAt ℂ (fun z : ℂ => (Real.pi : ℂ) ^ (-z / 2)) s :=
    (hf.const_cpow (Or.inl hπ)).differentiableAt
  have hdG : DifferentiableAt ℂ (fun z : ℂ => Gamma (z / 2)) s :=
    (differentiableAt_Gamma (s / 2) (s_div_two_ne_neg_nat hΓ)).comp s
      (differentiableAt_id.div_const 2)
  unfold Gammaℝ
  exact hdπ.mul hdG

theorem logDeriv_completed_split {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΛ : completedRiemannZeta s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    logDeriv completedRiemannZeta s = logDeriv riemannZeta s + logDeriv Gammaℝ s := by
  have hquot : (fun z => completedRiemannZeta z / Gammaℝ z) =ᶠ[𝓝 s] riemannZeta := by
    filter_upwards [isOpen_ne.mem_nhds hs0] with z hz
    exact (riemannZeta_def_of_ne_zero hz).symm
  have hder := hquot.deriv_eq
  have hval : completedRiemannZeta s / Gammaℝ s = riemannZeta s :=
    (riemannZeta_def_of_ne_zero hs0).symm
  have hsame : logDeriv (fun z => completedRiemannZeta z / Gammaℝ z) s = logDeriv riemannZeta s := by
    rw [logDeriv_apply, logDeriv_apply, hder, hval]
  have hsub : logDeriv (fun z => completedRiemannZeta z / Gammaℝ z) s =
      logDeriv completedRiemannZeta s - logDeriv Gammaℝ s :=
    logDeriv_div s hΛ hΓ (differentiableAt_completedZeta hs0 hs1) (differentiableAt_Gammaℝ hΓ)
  have hdiff : logDeriv riemannZeta s =
      logDeriv completedRiemannZeta s - logDeriv Gammaℝ s := hsame.symm.trans hsub
  exact (sub_eq_iff_eq_add.mp hdiff.symm)

theorem logDeriv_completed_reflect (t : ℝ) :
    logDeriv completedRiemannZeta (leftEdge t) =
      -logDeriv completedRiemannZeta (1 - leftEdge t) := by
  set s := leftEdge t
  have hfe : (fun z => completedRiemannZeta (1 - z)) =ᶠ[nhds s] completedRiemannZeta :=
    Eventually.of_forall fun z => completedRiemannZeta_one_sub z
  have hderivEq : deriv (fun z => completedRiemannZeta (1 - z)) s =
      deriv completedRiemannZeta s := hfe.deriv_eq
  have hfunLin : (fun z : ℂ => 1 - z) = (fun _ : ℂ => (1 : ℂ)) - _root_.id := by
    ext z; simp
  have hlin : HasDerivAt (fun z : ℂ => 1 - z) (-1) s := by
    rw [hfunLin, show (-1 : ℂ) = 0 - 1 by ring]
    exact (hasDerivAt_const s (1 : ℂ)).sub (hasDerivAt_id s)
  have hcomp : deriv (completedRiemannZeta ∘ fun z : ℂ => 1 - z) s =
      deriv completedRiemannZeta (1 - s) * deriv (fun z : ℂ => 1 - z) s :=
    deriv_comp s (differentiableAt_completedZeta (one_sub_leftEdge_ne_zero t)
      (one_sub_leftEdge_ne_one t)) hlin.differentiableAt
  have hfun : (fun z => completedRiemannZeta (1 - z)) =
      completedRiemannZeta ∘ fun z : ℂ => 1 - z := rfl
  have hneg : deriv completedRiemannZeta s = -deriv completedRiemannZeta (1 - s) := by
    rw [← hderivEq, hfun, hcomp, hlin.deriv]
    ring
  have hsame : completedRiemannZeta s = completedRiemannZeta (1 - s) :=
    (completedRiemannZeta_one_sub s).symm
  rw [logDeriv_apply, logDeriv_apply, hneg, hsame, neg_div]

/-- Archimedean summand on `Re = -1`. -/
noncomputable def archimedeanSummand (t : ℝ) : ℂ :=
  -logDeriv Gammaℝ (leftEdge t) - logDeriv Gammaℝ (1 - leftEdge t)

theorem logDeriv_riemannZeta_left (t : ℝ) :
    logDeriv riemannZeta (leftEdge t) =
      -logDeriv riemannZeta (1 - leftEdge t) + archimedeanSummand t := by
  have hsplitL := logDeriv_completed_split (leftEdge_ne_zero t) (leftEdge_ne_one t)
    (completed_ne_zero_left t) (gammaR_ne_zero_left t)
  have hsplitR := logDeriv_completed_split (one_sub_leftEdge_ne_zero t) (one_sub_leftEdge_ne_one t)
    (completed_ne_zero_reflected t) (gammaR_ne_zero_reflected t)
  have href := logDeriv_completed_reflect t
  rw [hsplitL, hsplitR] at href
  unfold archimedeanSummand
  calc
    logDeriv riemannZeta (leftEdge t) =
        logDeriv riemannZeta (leftEdge t) + logDeriv Gammaℝ (leftEdge t) -
          logDeriv Gammaℝ (leftEdge t) := by ring
    _ = -(logDeriv riemannZeta (1 - leftEdge t) + logDeriv Gammaℝ (1 - leftEdge t)) -
          logDeriv Gammaℝ (leftEdge t) := by rw [href]
    _ = -logDeriv riemannZeta (1 - leftEdge t) - logDeriv Gammaℝ (1 - leftEdge t) -
          logDeriv Gammaℝ (leftEdge t) := by ring
    _ = -logDeriv riemannZeta (1 - leftEdge t) +
          (-logDeriv Gammaℝ (leftEdge t) - logDeriv Gammaℝ (1 - leftEdge t)) := by ring

/-! ## The full Dirichlet series on `Re = 2` -/

theorem neg_logDeriv_eq_LSeries (t : ℝ) :
    -logDeriv riemannZeta (rightEdge t) = LSeries (↗Λ) (rightEdge t) := by
  rw [logDeriv_apply, neg_div']
  exact (LSeries_vonMangoldt_eq_deriv_riemannZeta_div (one_lt_rightEdge_re t)).symm

theorem continuous_rightEdge : Continuous rightEdge := by
  unfold rightEdge
  fun_prop

theorem continuous_leftEdge : Continuous leftEdge := by
  unfold leftEdge
  fun_prop

theorem continuous_term_right (n : ℕ) :
    Continuous fun t : ℝ => LSeries.term (↗Λ) (rightEdge t) n := by
  rcases eq_or_ne n 0 with rfl | hn
  · simpa [term_zero] using continuous_const
  · have hnC : (n : ℂ) ≠ 0 := by exact_mod_cast hn
    have hpow : Continuous fun t : ℝ => (n : ℂ) ^ (rightEdge t) :=
      continuous_rightEdge.const_cpow (Or.inl hnC)
    have hterm : (fun t => LSeries.term (↗Λ) (rightEdge t) n) =
        fun t => (↗Λ) n * ((n : ℂ) ^ (rightEdge t))⁻¹ := by
      ext t
      rw [term_of_ne_zero hn, div_eq_mul_inv]
    rw [hterm]
    exact continuous_const.mul (hpow.inv₀ fun t => cpow_ne_zero_iff.mpr (Or.inl hnC))

theorem rightTerm_cont (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (n : ℕ) :
    Continuous fun t : ℝ => Φ (rightEdge t) * LSeries.term (↗Λ) (rightEdge t) n :=
  (hΦ.comp continuous_rightEdge).mul (continuous_term_right n)

theorem reflectedTerm_cont (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (n : ℕ) :
    Continuous fun t : ℝ => Φ (leftEdge t) * LSeries.term (↗Λ) (rightEdge (-t)) n := by
  have hneg : Continuous fun t : ℝ => rightEdge (-t) := continuous_rightEdge.comp continuous_neg
  have hterm : Continuous fun t : ℝ => LSeries.term (↗Λ) (rightEdge (-t)) n := by
    rcases eq_or_ne n 0 with rfl | hn
    · simpa [term_zero] using continuous_const
    · have hnC : (n : ℂ) ≠ 0 := by exact_mod_cast hn
      have hpow : Continuous fun t : ℝ => (n : ℂ) ^ (rightEdge (-t)) :=
        hneg.const_cpow (Or.inl hnC)
      have hterm : (fun t => LSeries.term (↗Λ) (rightEdge (-t)) n) =
          fun t => (↗Λ) n * ((n : ℂ) ^ (rightEdge (-t)))⁻¹ := by
        ext t
        rw [term_of_ne_zero hn, div_eq_mul_inv]
      rw [hterm]
      exact continuous_const.mul (hpow.inv₀ fun t => cpow_ne_zero_iff.mpr (Or.inl hnC))
  exact (hΦ.comp continuous_leftEdge).mul hterm

noncomputable def rightTermMap (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (n : ℕ) : C(ℝ, ℂ) :=
  ⟨fun t => Φ (rightEdge t) * LSeries.term (↗Λ) (rightEdge t) n, rightTerm_cont Φ hΦ n⟩

noncomputable def reflectedTermMap (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (n : ℕ) : C(ℝ, ℂ) :=
  ⟨fun t => Φ (leftEdge t) * LSeries.term (↗Λ) (rightEdge (-t)) n, reflectedTerm_cont Φ hΦ n⟩

noncomputable def ampRight (Φ : ℂ → ℂ) (hΦ : Continuous Φ) : C(ℝ, ℂ) :=
  ⟨fun t => Φ (rightEdge t), hΦ.comp continuous_rightEdge⟩

noncomputable def ampLeft (Φ : ℂ → ℂ) (hΦ : Continuous Φ) : C(ℝ, ℂ) :=
  ⟨fun t => Φ (leftEdge t), hΦ.comp continuous_leftEdge⟩

private def window (A B : ℝ) : Compacts ℝ := ⟨uIcc A B, isCompact_uIcc⟩

theorem norm_term_right_eq_two (t : ℝ) (n : ℕ) :
    ‖LSeries.term (↗Λ) (rightEdge t) n‖ = ‖LSeries.term (↗Λ) (2 : ℂ) n‖ := by
  rw [norm_term_eq, norm_term_eq, rightEdge_re]
  simp

theorem rightTerm_restrict_le (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) (n : ℕ) :
    ‖(rightTermMap Φ hΦ n).restrict (window A B)‖ ≤
      ‖(ampRight Φ hΦ).restrict (window A B)‖ * ‖LSeries.term (↗Λ) (2 : ℂ) n‖ := by
  have hC : 0 ≤ ‖(ampRight Φ hΦ).restrict (window A B)‖ * ‖LSeries.term (↗Λ) (2 : ℂ) n‖ :=
    mul_nonneg (norm_nonneg _) (norm_nonneg _)
  rw [ContinuousMap.norm_le _ hC]
  intro x
  rw [ContinuousMap.restrict_apply]
  have hφ : ‖Φ (rightEdge x.1)‖ ≤ ‖(ampRight Φ hΦ).restrict (window A B)‖ := by
    simpa [ampRight, ContinuousMap.restrict_apply] using
      ContinuousMap.norm_coe_le_norm ((ampRight Φ hΦ).restrict (window A B)) x
  have hterm := norm_term_right_eq_two x.1 n
  calc
    ‖Φ (rightEdge x.1) * LSeries.term (↗Λ) (rightEdge x.1) n‖
        = ‖Φ (rightEdge x.1)‖ * ‖LSeries.term (↗Λ) (rightEdge x.1) n‖ := norm_mul _ _
    _ ≤ ‖(ampRight Φ hΦ).restrict (window A B)‖ * ‖LSeries.term (↗Λ) (2 : ℂ) n‖ := by
      rw [hterm]
      exact mul_le_mul_of_nonneg_right hφ (norm_nonneg _)

theorem reflectedTerm_restrict_le (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) (n : ℕ) :
    ‖(reflectedTermMap Φ hΦ n).restrict (window A B)‖ ≤
      ‖(ampLeft Φ hΦ).restrict (window A B)‖ * ‖LSeries.term (↗Λ) (2 : ℂ) n‖ := by
  have hC : 0 ≤ ‖(ampLeft Φ hΦ).restrict (window A B)‖ * ‖LSeries.term (↗Λ) (2 : ℂ) n‖ :=
    mul_nonneg (norm_nonneg _) (norm_nonneg _)
  rw [ContinuousMap.norm_le _ hC]
  intro x
  rw [ContinuousMap.restrict_apply]
  have hφ : ‖Φ (leftEdge x.1)‖ ≤ ‖(ampLeft Φ hΦ).restrict (window A B)‖ := by
    simpa [ampLeft, ContinuousMap.restrict_apply] using
      ContinuousMap.norm_coe_le_norm ((ampLeft Φ hΦ).restrict (window A B)) x
  calc
    ‖Φ (leftEdge x.1) * LSeries.term (↗Λ) (rightEdge (-x.1)) n‖
        = ‖Φ (leftEdge x.1)‖ * ‖LSeries.term (↗Λ) (rightEdge (-x.1)) n‖ := norm_mul _ _
    _ ≤ ‖(ampLeft Φ hΦ).restrict (window A B)‖ * ‖LSeries.term (↗Λ) (2 : ℂ) n‖ := by
      rw [norm_term_right_eq_two (-x.1) n]
      exact mul_le_mul_of_nonneg_right hφ (norm_nonneg _)

theorem summable_term_two : Summable fun n => ‖LSeries.term (↗Λ) (2 : ℂ) n‖ :=
  summable_norm_iff.mpr <| LSeriesSummable_vonMangoldt (by norm_num : 1 < (2 : ℂ).re)

theorem summable_rightTerm (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    Summable fun n => ‖(rightTermMap Φ hΦ n).restrict (window A B)‖ := by
  refine Summable.of_nonneg_of_le (fun _ => norm_nonneg _) (rightTerm_restrict_le Φ hΦ A B)
    (summable_term_two.mul_left _)

theorem summable_reflectedTerm (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    Summable fun n => ‖(reflectedTermMap Φ hΦ n).restrict (window A B)‖ := by
  refine Summable.of_nonneg_of_le (fun _ => norm_nonneg _) (reflectedTerm_restrict_le Φ hΦ A B)
    (summable_term_two.mul_left _)

noncomputable def rightVertical (Φ : ℂ → ℂ) (A B : ℝ) : ℂ :=
  ∫ t in A..B, Φ (rightEdge t) * -logDeriv riemannZeta (rightEdge t)

noncomputable def dirichletRight (Φ : ℂ → ℂ) (A B : ℝ) : ℂ :=
  ∑' n, ∫ t in A..B, Φ (rightEdge t) * LSeries.term (↗Λ) (rightEdge t) n

/-- The partial sums of the Dirichlet terms pass to the limit under the integral. -/
theorem rightVertical_hasSum (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    HasSum (fun n => ∫ t in A..B, Φ (rightEdge t) * LSeries.term (↗Λ) (rightEdge t) n)
      (rightVertical Φ A B) := by
  have hhas := hasSum_intervalIntegral_of_summable_norm (summable_rightTerm Φ hΦ A B)
  simp only [rightTermMap, ContinuousMap.coe_mk] at hhas
  have hpoint : ∀ t, Φ (rightEdge t) * -logDeriv riemannZeta (rightEdge t) =
      ∑' n, Φ (rightEdge t) * LSeries.term (↗Λ) (rightEdge t) n := by
    intro t
    haveI : Summable fun n => LSeries.term (↗Λ) (rightEdge t) n :=
      LSeriesSummable_vonMangoldt (one_lt_rightEdge_re t)
    rw [neg_logDeriv_eq_LSeries, LSeries, ← tsum_mul_left]
  have hint : rightVertical Φ A B =
      ∫ t in A..B, ∑' n, Φ (rightEdge t) * LSeries.term (↗Λ) (rightEdge t) n := by
    rw [rightVertical]
    exact intervalIntegral.integral_congr fun t _ => hpoint t
  rw [hint]
  exact hhas

theorem rightVertical_eq_dirichlet (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    rightVertical Φ A B = dirichletRight Φ A B :=
  (rightVertical_hasSum Φ hΦ A B).tsum_eq.symm

noncomputable def leftVertical (Φ : ℂ → ℂ) (A B : ℝ) : ℂ :=
  ∫ t in A..B, Φ (leftEdge t) * logDeriv riemannZeta (leftEdge t)

noncomputable def dirichletReflected (Φ : ℂ → ℂ) (A B : ℝ) : ℂ :=
  ∑' n, ∫ t in A..B, Φ (leftEdge t) * LSeries.term (↗Λ) (rightEdge (-t)) n

noncomputable def archimedeanIntegral (Φ : ℂ → ℂ) (A B : ℝ) : ℂ :=
  ∫ t in A..B, Φ (leftEdge t) * archimedeanSummand t

theorem reflected_neg_logDeriv (t : ℝ) :
    -logDeriv riemannZeta (1 - leftEdge t) = LSeries (↗Λ) (rightEdge (-t)) := by
  rw [reflected_eq_right]
  exact neg_logDeriv_eq_LSeries (-t)

theorem reflected_hasSum (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    HasSum (fun n => ∫ t in A..B, Φ (leftEdge t) * LSeries.term (↗Λ) (rightEdge (-t)) n)
      (∫ t in A..B, Φ (leftEdge t) * -logDeriv riemannZeta (1 - leftEdge t)) := by
  have hhas := hasSum_intervalIntegral_of_summable_norm (summable_reflectedTerm Φ hΦ A B)
  simp only [reflectedTermMap, ContinuousMap.coe_mk] at hhas
  have hpoint : ∀ t, Φ (leftEdge t) * -logDeriv riemannZeta (1 - leftEdge t) =
      ∑' n, Φ (leftEdge t) * LSeries.term (↗Λ) (rightEdge (-t)) n := by
    intro t
    haveI : Summable fun n => LSeries.term (↗Λ) (rightEdge (-t)) n :=
      LSeriesSummable_vonMangoldt (one_lt_rightEdge_re (-t))
    rw [reflected_neg_logDeriv, LSeries, ← tsum_mul_left]
  rw [intervalIntegral.integral_congr fun t _ => hpoint t]
  exact hhas

theorem continuous_logDeriv_right :
    Continuous fun t : ℝ => logDeriv riemannZeta (rightEdge t) := by
  refine continuous_iff_continuousAt.mpr fun t => ?_
  have hs : rightEdge t ≠ 1 := by
    intro h
    have := congr_arg re h
    rw [rightEdge_re] at this
    norm_num at this
  have hζ : riemannZeta (rightEdge t) ≠ 0 :=
    riemannZeta_ne_zero_of_one_le_re (by rw [rightEdge_re]; norm_num)
  have hA : AnalyticAt ℂ riemannZeta (rightEdge t) :=
    differentiableOn_riemannZeta.analyticOnNhd isOpen_compl_singleton _
      (by simpa [Set.mem_compl_iff, Set.mem_singleton_iff] using hs)
  have hlog : ContinuousAt (fun s => deriv riemannZeta s / riemannZeta s) (rightEdge t) :=
    (hA.deriv.div hA hζ).continuousAt
  have hcomp : ContinuousAt
      ((fun s => deriv riemannZeta s / riemannZeta s) ∘ rightEdge) t :=
    ContinuousAt.comp hlog continuous_rightEdge.continuousAt
  simpa [logDeriv_apply, Function.comp] using hcomp

theorem dist_leftEdge_gammaZero (t : ℝ) (n : ℕ) :
    1 ≤ dist (leftEdge t) (-(2 * (n : ℂ))) := by
  rw [dist_eq_norm]
  refine le_trans ?_ (abs_re_le_norm _)
  have hre : (leftEdge t - (-(2 * (n : ℂ)))).re = -1 + 2 * (n : ℝ) := by
    simp [leftEdge, neg_re, mul_re, re_ofNat, natCast_re, natCast_im, ofReal_re,
      ofReal_im, I_re, I_im]
  rw [hre]
  have habs : |(-1 : ℝ) + 2 * (n : ℝ)| = |2 * (n : ℝ) - 1| := by ring_nf
  rw [habs]
  cases n with
  | zero => simp
  | succ k =>
    have hpos : (1 : ℝ) ≤ 2 * ((k.succ : ℕ) : ℝ) - 1 := by
      have hk : (1 : ℝ) ≤ (k.succ : ℕ) := by exact_mod_cast Nat.succ_pos k
      nlinarith
    exact hpos.trans (le_abs_self _)

theorem continuousAt_logDeriv_Gammaℝ_left (t : ℝ) :
    ContinuousAt (logDeriv Gammaℝ) (leftEdge t) := by
  have hdiff : DifferentiableOn ℂ Gammaℝ (ball (leftEdge t) (1 / 2)) := by
    intro z hz
    refine (differentiableAt_Gammaℝ ?_).differentiableWithinAt
    intro h0
    obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp h0
    rw [hn] at hz
    have hclose : dist (leftEdge t) (-(2 * (n : ℂ))) < 1 / 2 := by
      simpa [Metric.mem_ball, dist_comm] using hz
    have hfar : 1 ≤ dist (leftEdge t) (-(2 * (n : ℂ))) := dist_leftEdge_gammaZero t n
    linarith
  have hA : AnalyticAt ℂ Gammaℝ (leftEdge t) :=
    (hdiff.analyticOnNhd isOpen_ball) _ (Metric.mem_ball_self (by norm_num))
  simpa [logDeriv_apply] using
    (hA.deriv.div hA (gammaR_ne_zero_left t)).continuousAt

theorem continuousAt_logDeriv_Gammaℝ_reflected (t : ℝ) :
    ContinuousAt (logDeriv Gammaℝ) (1 - leftEdge t) := by
  have hdiff : DifferentiableOn ℂ Gammaℝ (ball (1 - leftEdge t) 1) := by
    intro z hz
    refine (differentiableAt_Gammaℝ ?_).differentiableWithinAt
    apply Gammaℝ_ne_zero_of_re_pos
    have hdist : dist z (1 - leftEdge t) < 1 := by simpa [Metric.mem_ball] using hz
    have habs : |z.re - (1 - leftEdge t).re| ≤ dist z (1 - leftEdge t) := by
      rw [dist_eq_norm, ← sub_re]
      exact abs_re_le_norm _
    rw [one_sub_leftEdge_re] at habs
    have hlt : |z.re - 2| < 1 := lt_of_le_of_lt habs hdist
    rw [abs_lt] at hlt
    linarith
  have hA : AnalyticAt ℂ Gammaℝ (1 - leftEdge t) :=
    (hdiff.analyticOnNhd isOpen_ball) _ (Metric.mem_ball_self (by norm_num))
  simpa [logDeriv_apply] using
    (hA.deriv.div hA (gammaR_ne_zero_reflected t)).continuousAt

theorem continuous_archimedeanSummand : Continuous archimedeanSummand := by
  have hL : Continuous fun t : ℝ => logDeriv Gammaℝ (leftEdge t) :=
    continuous_iff_continuousAt.mpr fun t =>
      (continuousAt_logDeriv_Gammaℝ_left t).comp continuous_leftEdge.continuousAt
  have hR : Continuous fun t : ℝ => logDeriv Gammaℝ (1 - leftEdge t) :=
    continuous_iff_continuousAt.mpr fun t => by
      have hpath : ContinuousAt (fun s : ℝ => 1 - leftEdge s) t :=
        (continuous_const.sub continuous_leftEdge).continuousAt
      exact ContinuousAt.comp (continuousAt_logDeriv_Gammaℝ_reflected t) hpath
  exact hL.neg.sub hR

theorem leftVertical_eq (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    leftVertical Φ A B = dirichletReflected Φ A B + archimedeanIntegral Φ A B := by
  have hpt : ∀ t, Φ (leftEdge t) * logDeriv riemannZeta (leftEdge t) =
      Φ (leftEdge t) * -logDeriv riemannZeta (1 - leftEdge t) +
        Φ (leftEdge t) * archimedeanSummand t := by
    intro t
    rw [logDeriv_riemannZeta_left]
    ring
  have hrefl : IntervalIntegrable
      (fun t => Φ (leftEdge t) * -logDeriv riemannZeta (1 - leftEdge t)) volume A B := by
    have hpath : (fun t => Φ (leftEdge t) * -logDeriv riemannZeta (1 - leftEdge t)) =
        fun t => Φ (leftEdge t) * -logDeriv riemannZeta (rightEdge (-t)) := by
      ext t
      rw [reflected_eq_right]
    rw [hpath]
    exact ((hΦ.comp continuous_leftEdge).mul
      ((continuous_logDeriv_right.comp continuous_neg).neg)).intervalIntegrable A B
  have harch : IntervalIntegrable
      (fun t => Φ (leftEdge t) * archimedeanSummand t) volume A B :=
    ((hΦ.comp continuous_leftEdge).mul continuous_archimedeanSummand).intervalIntegrable A B
  rw [leftVertical, intervalIntegral.integral_congr (fun t _ => hpt t),
    intervalIntegral.integral_add hrefl harch, archimedeanIntegral]
  have hsum := (reflected_hasSum Φ hΦ A B).tsum_eq
  rw [← hsum]
  rfl

/-- The two horizontal integrals. They stay in the identity. No rate is claimed. -/
noncomputable def horizontalRemainder (Φ : ℂ → ℂ) (A B : ℝ) : ℂ :=
  (∫ σ in (-1)..2, Φ (horizontalPoint σ B) * logDeriv riemannZeta (horizontalPoint σ B)) -
    ∫ σ in (-1)..2, Φ (horizontalPoint σ A) * logDeriv riemannZeta (horizontalPoint σ A)

theorem continuousOn_logDeriv_horizontal {T : ℝ} (hT : GoodHeight T) :
    ContinuousOn (fun σ : ℝ => logDeriv riemannZeta (horizontalPoint σ T)) (Icc (-1) 2) := by
  intro σ hσ
  have hne1 : horizontalPoint σ T ≠ 1 := (hT σ hσ).2
  have hζ : riemannZeta (horizontalPoint σ T) ≠ 0 := (hT σ hσ).1
  have hA : AnalyticAt ℂ riemannZeta (horizontalPoint σ T) :=
    differentiableOn_riemannZeta.analyticOnNhd isOpen_compl_singleton _
      (by simpa [Set.mem_compl_iff, Set.mem_singleton_iff] using hne1)
  have hpath : ContinuousAt (fun σ : ℝ => horizontalPoint σ T) σ := by
    unfold horizontalPoint
    fun_prop
  have hlog : ContinuousAt (fun s => deriv riemannZeta s / riemannZeta s)
      (horizontalPoint σ T) := (hA.deriv.div hA hζ).continuousAt
  have hcomp : ContinuousAt
      ((fun s => deriv riemannZeta s / riemannZeta s) ∘ fun τ : ℝ => horizontalPoint τ T) σ :=
    ContinuousAt.comp hlog hpath
  simpa [logDeriv_apply, Function.comp] using hcomp.continuousWithinAt

theorem horizontal_top_integrable (Φ : ℂ → ℂ) (hΦ : Continuous Φ) {B : ℝ} (hB : GoodHeight B) :
    IntervalIntegrable (fun σ : ℝ =>
      Φ (horizontalPoint σ B) * logDeriv riemannZeta (horizontalPoint σ B)) volume (-1) 2 := by
  refine ContinuousOn.intervalIntegrable_of_Icc (by norm_num : (-1 : ℝ) ≤ 2) ?_
  exact (hΦ.comp_continuousOn
      ((continuous_ofReal.add (continuous_const.mul continuous_const)).continuousOn)).mul
    (continuousOn_logDeriv_horizontal hB)

theorem horizontal_bottom_integrable (Φ : ℂ → ℂ) (hΦ : Continuous Φ) {A : ℝ} (hA : GoodHeight A) :
    IntervalIntegrable (fun σ : ℝ =>
      Φ (horizontalPoint σ A) * logDeriv riemannZeta (horizontalPoint σ A)) volume (-1) 2 := by
  refine ContinuousOn.intervalIntegrable_of_Icc (by norm_num : (-1 : ℝ) ≤ 2) ?_
  exact (hΦ.comp_continuousOn
      ((continuous_ofReal.add (continuous_const.mul continuous_const)).continuousOn)).mul
    (continuousOn_logDeriv_horizontal hA)

/-- At heights `A` and `B`, the vertical sides are the summed Dirichlet series and the
archimedean summand. `horizontalRemainder` is the pair of horizontal integrals. -/
theorem rectangleSides (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    (rightVertical Φ A B = dirichletRight Φ A B) ∧
      (leftVertical Φ A B = dirichletReflected Φ A B + archimedeanIntegral Φ A B) ∧
      (horizontalRemainder Φ A B =
        (∫ σ in (-1)..2, Φ (horizontalPoint σ B) * logDeriv riemannZeta (horizontalPoint σ B)) -
          ∫ σ in (-1)..2, Φ (horizontalPoint σ A) * logDeriv riemannZeta (horizontalPoint σ A)) := by
  refine ⟨rightVertical_eq_dirichlet Φ hΦ A B, leftVertical_eq Φ hΦ A B, ?_⟩
  rfl

/-- Counterclockwise contour of `Φ · ζ′/ζ` on the rectangle with corners
`-1 + A i` and `2 + B i`. The bottom is traversed left to right, the top
right to left, the right side upward, and the left side downward.
`horizontalRemainder` stays in the formula. This integrand is `ζ′/ζ`. -/
theorem finiteHeight_contour (Φ : ℂ → ℂ) (hΦ : Continuous Φ) (A B : ℝ) :
    ((∫ σ in (-1)..2, Φ (horizontalPoint σ A) * logDeriv riemannZeta (horizontalPoint σ A)) -
        ∫ σ in (-1)..2, Φ (horizontalPoint σ B) * logDeriv riemannZeta (horizontalPoint σ B)) +
      I * (∫ t in A..B, Φ (rightEdge t) * logDeriv riemannZeta (rightEdge t)) -
      I * (∫ t in A..B, Φ (leftEdge t) * logDeriv riemannZeta (leftEdge t)) =
      -horizontalRemainder Φ A B - I * rightVertical Φ A B - I * leftVertical Φ A B ∧
    rightVertical Φ A B = dirichletRight Φ A B ∧
    leftVertical Φ A B = dirichletReflected Φ A B + archimedeanIntegral Φ A B := by
  refine ⟨?_, rightVertical_eq_dirichlet Φ hΦ A B, leftVertical_eq Φ hΦ A B⟩
  have hright :
      (∫ t in A..B, Φ (rightEdge t) * logDeriv riemannZeta (rightEdge t)) =
        -rightVertical Φ A B := by
    have hfun : (fun t => Φ (rightEdge t) * logDeriv riemannZeta (rightEdge t)) =
        fun t => -(Φ (rightEdge t) * -logDeriv riemannZeta (rightEdge t)) := by
      ext t
      ring
    rw [hfun, intervalIntegral.integral_neg]
    rfl
  have hhor :
      (∫ σ in (-1)..2, Φ (horizontalPoint σ A) * logDeriv riemannZeta (horizontalPoint σ A)) -
        ∫ σ in (-1)..2, Φ (horizontalPoint σ B) * logDeriv riemannZeta (horizontalPoint σ B) =
        -horizontalRemainder Φ A B := by
    rw [horizontalRemainder]
    ring
  rw [hright, hhor, mul_neg, leftVertical, ← sub_eq_add_neg]

end Rebuild.FiniteHeight


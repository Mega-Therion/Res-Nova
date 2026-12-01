import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.FDeriv.Analytic
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Data.Real.Sqrt
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# Vertical tails of `φ · ζ′/ζ`

On `Re = 2`, `‖ζ′/ζ‖` is at most the von Mangoldt series at `2`. On `Re = -1`,
for `|t| ≥ 1`, a linear bound `A + B √(1+t²)` is taken as a hypothesis. That
hypothesis is `DigammaReTwo.norm_logDeriv_riemannZeta_leftEdge_le`, fed the
differentiated functional equation from `FunctionalLogDeriv.lean`.

If `‖φ(t)‖ ≤ K / (1+|t|)³`, both vertical integrals over `[T, S]` and
`[-S, -T]` are `O(1/T)` for `1 ≤ T ≤ S`. The tails tend to `0` as `T → ∞`.

`φ` is an arbitrary continuous function with that decay. It is not a Fourier
extension. These tails are not the prime side, and they are not a residue sum.
-/

open Complex LSeries ArithmeticFunction intervalIntegral MeasureTheory Set
open scoped LSeries.notation ArithmeticFunction

namespace Rebuild.VerticalTails

/-- `‖ζ′/ζ(s)‖` for `Re s ≥ 2` is at most the von Mangoldt series at `2`. -/
theorem norm_logDeriv_riemannZeta_le_of_re_ge_two {s : ℂ} (hs : 2 ≤ s.re) :
    ‖logDeriv riemannZeta s‖ ≤ ∑' n, ‖term (↗Λ) (2 : ℂ) n‖ := by
  have hs1 : 1 < s.re := by linarith
  have h2 : 1 < (2 : ℂ).re := by simp
  have hSumS : Summable fun n => ‖term (↗Λ) s n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt hs1)
  have hSum0 : Summable fun n => ‖term (↗Λ) (2 : ℂ) n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt h2)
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
    simp [S, rightEdge_re y]

private lemma hasDerivAt_neg_inv_one_add {t : ℝ} (ht : 0 ≤ t) :
    HasDerivAt (fun u : ℝ => -(1 + u)⁻¹) (1 / (1 + t) ^ 2) t := by
  have hlin : HasDerivAt (fun u : ℝ => 1 + u) (1 : ℝ) t :=
    (hasDerivAt_id t).const_add 1
  have hne : 1 + t ≠ 0 := by linarith
  have hinv : HasDerivAt (fun u : ℝ => (1 + u)⁻¹) (-(1 : ℝ) / (1 + t) ^ 2) t :=
    hlin.inv hne
  have hneg : HasDerivAt (fun u : ℝ => -(1 + u)⁻¹) (-(-(1 : ℝ) / (1 + t) ^ 2)) t :=
    hinv.neg
  simpa [neg_neg, neg_div, one_div] using hneg

private lemma integral_one_div_sq_one_add {T S : ℝ} (hT : 0 ≤ T) (hS : T ≤ S) :
    ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 = 1 / (1 + T) - 1 / (1 + S) := by
  have hcont : ContinuousOn (fun t : ℝ => -(1 + t)⁻¹) (Icc T S) := by
    refine ContinuousOn.neg ?_
    refine ContinuousOn.inv₀ (by fun_prop) ?_
    intro t ht
    exact (by linarith [ht.1, hT] : (0 : ℝ) < 1 + t).ne'
  have hderiv : ∀ t ∈ Ioo T S, HasDerivAt (fun u => -(1 + u)⁻¹) (1 / (1 + t) ^ 2) t := by
    intro t ht
    exact hasDerivAt_neg_inv_one_add (by linarith [ht.1])
  have hint : IntervalIntegrable (fun t : ℝ => (1 : ℝ) / (1 + t) ^ 2) volume T S := by
    refine ContinuousOn.intervalIntegrable_of_Icc hS ?_
    refine ContinuousOn.div continuousOn_const ?_ ?_
    · fun_prop
    · intro t ht
      exact (pow_ne_zero 2 (by linarith [ht.1, hT] : (0 : ℝ) < 1 + t).ne')
  rw [integral_eq_sub_of_hasDerivAt_of_le hS hcont hderiv hint]
  ring

private lemma integral_one_div_sq_one_add_le {T S : ℝ} (hT : 0 ≤ T) (hS : T ≤ S) :
    ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 ≤ 1 / (1 + T) := by
  rw [integral_one_div_sq_one_add hT hS]
  have hnonneg : 0 ≤ 1 / (1 + S) :=
    div_nonneg (by norm_num) (by linarith : (0 : ℝ) ≤ 1 + S)
  linarith

private lemma integral_one_div_sq_one_sub {T S : ℝ} (hT : 0 ≤ T) (hS : T ≤ S) :
    ∫ t in (-S)..(-T), (1 : ℝ) / (1 - t) ^ 2 = 1 / (1 + T) - 1 / (1 + S) := by
  have hcomp := integral_comp_neg (f := fun u : ℝ => (1 : ℝ) / (1 + u) ^ 2) (a := -S) (b := -T)
  have hrewrite : (∫ t in (-S)..(-T), (1 : ℝ) / (1 - t) ^ 2) =
      ∫ t in (-S)..(-T), (1 : ℝ) / (1 + -t) ^ 2 := by
    simp [sub_eq_add_neg]
  rw [hrewrite, hcomp]
  simpa [neg_neg] using integral_one_div_sq_one_add hT hS

private lemma cube_le_sq {c t : ℝ} (hc : 0 ≤ c) (ht : 0 ≤ t) :
    c / (1 + t) ^ 3 ≤ c / (1 + t) ^ 2 := by
  have hbase : (1 : ℝ) ≤ 1 + t := by linarith
  have hpow : (1 + t) ^ 2 ≤ (1 + t) ^ 3 := by
    simpa [pow_succ, pow_two, mul_assoc, one_mul] using
      mul_le_mul_of_nonneg_left hbase (sq_nonneg (1 + t))
  exact div_le_div_of_nonneg_left hc (by positivity) hpow

private lemma sqrt_one_add_sq_le {t : ℝ} (ht : 0 ≤ t) :
    Real.sqrt (1 + t ^ 2) ≤ 1 + t := by
  have hsq : 1 + t ^ 2 ≤ (1 + t) ^ 2 := by
    have : (0 : ℝ) ≤ 2 * t := by linarith
    linarith
  have hsqrt := Real.sqrt_le_sqrt hsq
  rwa [Real.sqrt_sq (by linarith : (0 : ℝ) ≤ 1 + t)] at hsqrt

private lemma linear_over_cube {A B t : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) (ht : 0 ≤ t) :
    (A + B * Real.sqrt (1 + t ^ 2)) / (1 + t) ^ 3 ≤ (A + B) / (1 + t) ^ 2 := by
  have hsqrt := sqrt_one_add_sq_le ht
  have hnum : A + B * Real.sqrt (1 + t ^ 2) ≤ A + B * (1 + t) := by
    gcongr
  have hden : 0 ≤ (1 + t) ^ 3 := by positivity
  have hstep : (A + B * Real.sqrt (1 + t ^ 2)) / (1 + t) ^ 3 ≤
      (A + B * (1 + t)) / (1 + t) ^ 3 := by
    exact div_le_div_of_nonneg_right hnum hden
  have hsplit : (A + B * (1 + t)) / (1 + t) ^ 3 = A / (1 + t) ^ 3 + B / (1 + t) ^ 2 := by
    field_simp
  have hA' : A / (1 + t) ^ 3 ≤ A / (1 + t) ^ 2 := cube_le_sq hA ht
  calc
    (A + B * Real.sqrt (1 + t ^ 2)) / (1 + t) ^ 3 ≤
        (A + B * (1 + t)) / (1 + t) ^ 3 := hstep
    _ = A / (1 + t) ^ 3 + B / (1 + t) ^ 2 := hsplit
    _ ≤ A / (1 + t) ^ 2 + B / (1 + t) ^ 2 := by linarith
    _ = (A + B) / (1 + t) ^ 2 := by
      field_simp

private lemma exists_cutoff {M ε : ℝ} (hM : 0 ≤ M) (hε : 0 < ε) :
    ∃ T₀ : ℝ, 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ T → M / (1 + T) < ε := by
  refine ⟨max (1 : ℝ) (M / ε), le_max_left _ _, ?_⟩
  intro T hT
  have hle : M / ε ≤ T := le_trans (le_max_right _ _) hT
  have hlt : M / ε < 1 + T := by
    have hltT : T < T + 1 := lt_add_one T
    rw [add_comm] at hltT
    exact lt_of_le_of_lt hle hltT
  have hT1 : (1 : ℝ) ≤ T := le_trans (le_max_left _ _) hT
  have hpos : (0 : ℝ) < 1 + T := by linarith
  have hmul : M < ε * (1 + T) := by
    rw [mul_comm]
    exact (div_lt_iff₀ hε).mp hlt
  exact (div_lt_iff₀ hpos).mpr hmul

private lemma seriesAtTwo_nonneg : 0 ≤ ∑' n, ‖term (↗Λ) (2 : ℂ) n‖ :=
  tsum_nonneg fun _ => norm_nonneg _

/-- Positive tail on `Re = 2`. The bound is uniform in the upper limit. -/
theorem norm_right_tail_nonneg {K : ℝ} (hK : 0 ≤ K) {φ : ℝ → ℂ} (hφc : Continuous φ)
    (hφ : ∀ t : ℝ, ‖φ t‖ ≤ K / (1 + |t|) ^ 3) {T S : ℝ} (hT : 1 ≤ T) (hS : T ≤ S) :
    ‖∫ t in T..S, φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)‖ ≤
      (∑' n, ‖term (↗Λ) (2 : ℂ) n‖) * K / (1 + T) := by
  let C : ℝ := ∑' n, ‖term (↗Λ) (2 : ℂ) n‖
  have hC : 0 ≤ C := seriesAtTwo_nonneg
  let f : ℝ → ℂ := fun t => φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)
  let g : ℝ → ℝ := fun t => C * K / (1 + t) ^ 2
  have hf : IntervalIntegrable f volume T S :=
    (hφc.mul continuous_logDeriv_rightEdge).intervalIntegrable _ _
  have hg : IntervalIntegrable g volume T S := by
    refine ContinuousOn.intervalIntegrable_of_Icc hS ?_
    refine ContinuousOn.div (continuousOn_const.mul continuousOn_const) ?_ ?_
    · fun_prop
    · intro t ht
      exact (pow_ne_zero 2 (by linarith [ht.1, hT] : (0 : ℝ) < 1 + t).ne')
  have hpoint : ∀ t ∈ Icc T S, ‖f t‖ ≤ g t := by
    intro t ht
    have ht0 : 0 ≤ t := by linarith [ht.1, hT]
    have hL := norm_logDeriv_riemannZeta_le_of_re_ge_two (by rw [rightEdge_re t])
    have hφt : ‖φ t‖ ≤ K / (1 + t) ^ 3 := by simpa [abs_of_nonneg ht0] using hφ t
    have hcube : (K / (1 + t) ^ 3) * C ≤ C * K / (1 + t) ^ 2 := by
      have hck := cube_le_sq (mul_nonneg hC hK) ht0
      calc
        (K / (1 + t) ^ 3) * C = C * K / (1 + t) ^ 3 := by ring
        _ ≤ C * K / (1 + t) ^ 2 := hck
    calc
      ‖f t‖ ≤ ‖φ t‖ * ‖logDeriv riemannZeta (2 + (t : ℂ) * I)‖ := by
        dsimp [f]
        exact norm_mul_le _ _
      _ ≤ (K / (1 + t) ^ 3) * C :=
        mul_le_mul hφt hL (norm_nonneg _) (by positivity)
      _ ≤ g t := by simpa [g] using hcube
  have h1 : ‖∫ t in T..S, f t‖ ≤ ∫ t in T..S, ‖f t‖ :=
    norm_integral_le_integral_norm hS
  have h2 : ∫ t in T..S, ‖f t‖ ≤ ∫ t in T..S, g t :=
    integral_mono_on hS hf.norm hg hpoint
  have hscale : ∫ t in T..S, g t = C * K * ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 := by
    simp only [g, div_eq_mul_inv]
    rw [intervalIntegral.integral_const_mul]
    ring_nf
  have hint : ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 ≤ 1 / (1 + T) :=
    integral_one_div_sq_one_add_le (by linarith) hS
  calc
    ‖∫ t in T..S, φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)‖ = ‖∫ t in T..S, f t‖ := rfl
    _ ≤ ∫ t in T..S, g t := h1.trans h2
    _ = C * K * ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 := hscale
    _ ≤ C * K * (1 / (1 + T)) :=
      mul_le_mul_of_nonneg_left hint (mul_nonneg hC hK)
    _ = C * K / (1 + T) := by ring

/-- Negative tail on `Re = 2`. -/
theorem norm_right_tail_nonpos {K : ℝ} (hK : 0 ≤ K) {φ : ℝ → ℂ} (hφc : Continuous φ)
    (hφ : ∀ t : ℝ, ‖φ t‖ ≤ K / (1 + |t|) ^ 3) {T S : ℝ} (hT : 1 ≤ T) (hS : T ≤ S) :
    ‖∫ t in (-S)..(-T), φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)‖ ≤
      (∑' n, ‖term (↗Λ) (2 : ℂ) n‖) * K / (1 + T) := by
  let C : ℝ := ∑' n, ‖term (↗Λ) (2 : ℂ) n‖
  have hC : 0 ≤ C := seriesAtTwo_nonneg
  let f : ℝ → ℂ := fun t => φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)
  let g : ℝ → ℝ := fun t => C * K / (1 - t) ^ 2
  have hord : -S ≤ -T := by linarith
  have hf : IntervalIntegrable f volume (-S) (-T) :=
    (hφc.mul continuous_logDeriv_rightEdge).intervalIntegrable _ _
  have hg : IntervalIntegrable g volume (-S) (-T) := by
    refine ContinuousOn.intervalIntegrable_of_Icc hord ?_
    refine ContinuousOn.div (continuousOn_const.mul continuousOn_const) ?_ ?_
    · fun_prop
    · intro t ht
      have hpos : (0 : ℝ) < 1 - t := by linarith [ht.2, hT]
      exact (pow_ne_zero 2 hpos.ne')
  have hpoint : ∀ t ∈ Icc (-S) (-T), ‖f t‖ ≤ g t := by
    intro t ht
    have ht0 : t ≤ 0 := by linarith [ht.2, hT]
    have habs : |t| = -t := abs_of_nonpos ht0
    have hu : 0 ≤ -t := by linarith
    have hL := norm_logDeriv_riemannZeta_le_of_re_ge_two (by rw [rightEdge_re t])
    have hφt : ‖φ t‖ ≤ K / (1 - t) ^ 3 := by
      simpa [habs, sub_eq_add_neg] using hφ t
    have hcube : (K / (1 - t) ^ 3) * C ≤ C * K / (1 - t) ^ 2 := by
      have hck := cube_le_sq (mul_nonneg hC hK) hu
      have hden : 1 + -t = 1 - t := by ring
      calc
        (K / (1 - t) ^ 3) * C = C * K / (1 + -t) ^ 3 := by rw [hden]; ring
        _ ≤ C * K / (1 + -t) ^ 2 := hck
        _ = C * K / (1 - t) ^ 2 := by rw [hden]
    calc
      ‖f t‖ ≤ ‖φ t‖ * ‖logDeriv riemannZeta (2 + (t : ℂ) * I)‖ := by
        dsimp [f]
        exact norm_mul_le _ _
      _ ≤ (K / (1 - t) ^ 3) * C :=
        mul_le_mul hφt hL (norm_nonneg _)
          (div_nonneg hK (pow_nonneg (by linarith [ht.2, hT] : (0 : ℝ) ≤ 1 - t) _))
      _ ≤ g t := by simpa [g] using hcube
  have h1 : ‖∫ t in (-S)..(-T), f t‖ ≤ ∫ t in (-S)..(-T), ‖f t‖ :=
    norm_integral_le_integral_norm hord
  have h2 : ∫ t in (-S)..(-T), ‖f t‖ ≤ ∫ t in (-S)..(-T), g t :=
    integral_mono_on hord hf.norm hg hpoint
  have hscale : ∫ t in (-S)..(-T), g t =
      C * K * ∫ t in (-S)..(-T), (1 : ℝ) / (1 - t) ^ 2 := by
    simp only [g, div_eq_mul_inv]
    rw [intervalIntegral.integral_const_mul]
    ring_nf
  have hint := integral_one_div_sq_one_sub (by linarith) hS
  calc
    ‖∫ t in (-S)..(-T), φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)‖ =
        ‖∫ t in (-S)..(-T), f t‖ := rfl
    _ ≤ ∫ t in (-S)..(-T), g t := h1.trans h2
    _ = C * K * ∫ t in (-S)..(-T), (1 : ℝ) / (1 - t) ^ 2 := hscale
    _ = C * K * (1 / (1 + T) - 1 / (1 + S)) := by rw [hint]
    _ ≤ C * K * (1 / (1 + T)) := by
      refine mul_le_mul_of_nonneg_left ?_ (mul_nonneg hC hK)
      have hdrop : 0 ≤ 1 / (1 + S) :=
        div_nonneg (by norm_num) (by linarith : (0 : ℝ) ≤ 1 + S)
      linarith
    _ = C * K / (1 + T) := by ring

/-- Both tails on `Re = 2` are smaller than any `ε > 0` past some cutoff. -/
theorem exists_right_vertical_tail {K : ℝ} (hK : 0 ≤ K) {φ : ℝ → ℂ} (hφc : Continuous φ)
    (hφ : ∀ t : ℝ, ‖φ t‖ ≤ K / (1 + |t|) ^ 3) {ε : ℝ} (hε : 0 < ε) :
    ∃ T₀ : ℝ, 1 ≤ T₀ ∧ ∀ T S : ℝ, T₀ ≤ T → T ≤ S →
      ‖∫ t in T..S, φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)‖ < ε ∧
      ‖∫ t in (-S)..(-T), φ t * logDeriv riemannZeta (2 + (t : ℂ) * I)‖ < ε := by
  let M : ℝ := (∑' n, ‖term (↗Λ) (2 : ℂ) n‖) * K
  have hM : 0 ≤ M := mul_nonneg seriesAtTwo_nonneg hK
  obtain ⟨T₀, hT₀, hcut⟩ := exists_cutoff hM hε
  refine ⟨T₀, hT₀, ?_⟩
  intro T S hT hS
  have hT1 : 1 ≤ T := hT₀.trans hT
  have hpos := norm_right_tail_nonneg hK hφc hφ hT1 hS
  have hneg := norm_right_tail_nonpos hK hφc hφ hT1 hS
  have hsmall : M / (1 + T) < ε := hcut T hT
  refine ⟨?_, ?_⟩
  · exact lt_of_le_of_lt (by simpa [M, mul_comm, mul_left_comm, mul_assoc] using hpos) hsmall
  · exact lt_of_le_of_lt (by simpa [M, mul_comm, mul_left_comm, mul_assoc] using hneg) hsmall

/-- Positive tail on `Re = -1`, for `|t| ≥ 1`.
`hL` is the linear bound from `DigammaReTwo.norm_logDeriv_riemannZeta_leftEdge_le`.
`hLc` is continuity of `ζ′/ζ` on that ray. The line `Re = -1` misses the pole and
the trivial zeros; this file does not re-prove that. -/
theorem norm_left_tail_nonneg {A B K : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) (hK : 0 ≤ K)
    {φ : ℝ → ℂ} (hφc : Continuous φ)
    (hφ : ∀ t : ℝ, ‖φ t‖ ≤ K / (1 + |t|) ^ 3)
    (hL : ∀ t : ℝ, 1 ≤ |t| →
      ‖logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ ≤ A + B * Real.sqrt (1 + t ^ 2))
    (hLc : ContinuousOn (fun t : ℝ => logDeriv riemannZeta (-1 + (t : ℂ) * I)) {t | 1 ≤ |t|})
    {T S : ℝ} (hT : 1 ≤ T) (hS : T ≤ S) :
    ‖∫ t in T..S, φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ ≤
      K * (A + B) / (1 + T) := by
  let f : ℝ → ℂ := fun t => φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)
  let g : ℝ → ℝ := fun t => K * (A + B) / (1 + t) ^ 2
  have hsub : Icc T S ⊆ {t | 1 ≤ |t|} := by
    intro t ht
    have ht0 : 0 ≤ t := by linarith [ht.1, hT]
    have : 1 ≤ t := hT.trans ht.1
    simpa [Set.mem_setOf_eq, abs_of_nonneg ht0] using this
  have hf : IntervalIntegrable f volume T S := by
    refine ContinuousOn.intervalIntegrable_of_Icc hS ?_
    exact (hφc.continuousOn.mono (subset_univ _)).mul (hLc.mono hsub)
  have hg : IntervalIntegrable g volume T S := by
    refine ContinuousOn.intervalIntegrable_of_Icc hS ?_
    refine ContinuousOn.div (continuousOn_const.mul continuousOn_const) ?_ ?_
    · fun_prop
    · intro t ht
      exact (pow_ne_zero 2 (by linarith [ht.1, hT] : (0 : ℝ) < 1 + t).ne')
  have hpoint : ∀ t ∈ Icc T S, ‖f t‖ ≤ g t := by
    intro t ht
    have ht0 : 0 ≤ t := by linarith [ht.1, hT]
    have ht1 : 1 ≤ |t| := by simpa [abs_of_nonneg ht0] using hT.trans ht.1
    have hφt : ‖φ t‖ ≤ K / (1 + t) ^ 3 := by simpa [abs_of_nonneg ht0] using hφ t
    have hcmp := linear_over_cube hA hB ht0
    calc
      ‖f t‖ ≤ ‖φ t‖ * ‖logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ := by
        dsimp [f]
        exact norm_mul_le _ _
      _ ≤ (K / (1 + t) ^ 3) * (A + B * Real.sqrt (1 + t ^ 2)) :=
        mul_le_mul hφt (hL t ht1) (norm_nonneg _) (by positivity)
      _ = K * ((A + B * Real.sqrt (1 + t ^ 2)) / (1 + t) ^ 3) := by ring
      _ ≤ K * ((A + B) / (1 + t) ^ 2) :=
        mul_le_mul_of_nonneg_left hcmp hK
      _ = g t := by simp [g, mul_div]
  have h1 : ‖∫ t in T..S, f t‖ ≤ ∫ t in T..S, ‖f t‖ :=
    norm_integral_le_integral_norm hS
  have h2 : ∫ t in T..S, ‖f t‖ ≤ ∫ t in T..S, g t :=
    integral_mono_on hS hf.norm hg hpoint
  have hscale : ∫ t in T..S, g t =
      K * (A + B) * ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 := by
    simp only [g, div_eq_mul_inv]
    rw [intervalIntegral.integral_const_mul]
    simp only [one_mul]
  have hint : ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 ≤ 1 / (1 + T) :=
    integral_one_div_sq_one_add_le (by linarith) hS
  calc
    ‖∫ t in T..S, φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ = ‖∫ t in T..S, f t‖ := rfl
    _ ≤ ∫ t in T..S, g t := h1.trans h2
    _ = K * (A + B) * ∫ t in T..S, (1 : ℝ) / (1 + t) ^ 2 := hscale
    _ ≤ K * (A + B) * (1 / (1 + T)) :=
      mul_le_mul_of_nonneg_left hint (mul_nonneg hK (add_nonneg hA hB))
    _ = K * (A + B) / (1 + T) := by ring

/-- Negative tail on `Re = -1`. -/
theorem norm_left_tail_nonpos {A B K : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) (hK : 0 ≤ K)
    {φ : ℝ → ℂ} (hφc : Continuous φ)
    (hφ : ∀ t : ℝ, ‖φ t‖ ≤ K / (1 + |t|) ^ 3)
    (hL : ∀ t : ℝ, 1 ≤ |t| →
      ‖logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ ≤ A + B * Real.sqrt (1 + t ^ 2))
    (hLc : ContinuousOn (fun t : ℝ => logDeriv riemannZeta (-1 + (t : ℂ) * I)) {t | 1 ≤ |t|})
    {T S : ℝ} (hT : 1 ≤ T) (hS : T ≤ S) :
    ‖∫ t in (-S)..(-T), φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ ≤
      K * (A + B) / (1 + T) := by
  let f : ℝ → ℂ := fun t => φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)
  let g : ℝ → ℝ := fun t => K * (A + B) / (1 - t) ^ 2
  have hord : -S ≤ -T := by linarith
  have hsub : Icc (-S) (-T) ⊆ {t | 1 ≤ |t|} := by
    intro t ht
    have ht0 : t ≤ 0 := by linarith [ht.2, hT]
    have : 1 ≤ -t := hT.trans (by linarith [ht.2])
    simpa [Set.mem_setOf_eq, abs_of_nonpos ht0] using this
  have hf : IntervalIntegrable f volume (-S) (-T) := by
    refine ContinuousOn.intervalIntegrable_of_Icc hord ?_
    exact (hφc.continuousOn.mono (subset_univ _)).mul (hLc.mono hsub)
  have hg : IntervalIntegrable g volume (-S) (-T) := by
    refine ContinuousOn.intervalIntegrable_of_Icc hord ?_
    refine ContinuousOn.div (continuousOn_const.mul continuousOn_const) ?_ ?_
    · fun_prop
    · intro t ht
      have hpos : (0 : ℝ) < 1 - t := by linarith [ht.2, hT]
      exact (pow_ne_zero 2 hpos.ne')
  have hpoint : ∀ t ∈ Icc (-S) (-T), ‖f t‖ ≤ g t := by
    intro t ht
    have ht0 : t ≤ 0 := by linarith [ht.2, hT]
    have habs : |t| = -t := abs_of_nonpos ht0
    have hu : 0 ≤ -t := by linarith
    have ht1 : 1 ≤ |t| := hT.trans (by simpa [habs] using (by linarith [ht.2] : T ≤ -t))
    have hφt : ‖φ t‖ ≤ K / (1 - t) ^ 3 := by
      simpa [habs, sub_eq_add_neg] using hφ t
    have hsq : 1 + t ^ 2 = 1 + (-t) ^ 2 := by ring
    have hL' : ‖logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ ≤
        A + B * Real.sqrt (1 + (-t) ^ 2) := by
      simpa [hsq] using hL t ht1
    have hcmp := linear_over_cube hA hB hu
    have hden : 1 + -t = 1 - t := by ring
    calc
      ‖f t‖ ≤ ‖φ t‖ * ‖logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ := by
        dsimp [f]
        exact norm_mul_le _ _
      _ ≤ (K / (1 - t) ^ 3) * (A + B * Real.sqrt (1 + (-t) ^ 2)) :=
        mul_le_mul hφt hL' (norm_nonneg _)
          (div_nonneg hK (pow_nonneg (by linarith [ht.2, hT] : (0 : ℝ) ≤ 1 - t) _))
      _ = K * ((A + B * Real.sqrt (1 + (-t) ^ 2)) / (1 + -t) ^ 3) := by rw [hden]; ring
      _ ≤ K * ((A + B) / (1 + -t) ^ 2) :=
        mul_le_mul_of_nonneg_left hcmp hK
      _ = g t := by rw [hden]; simp [g, mul_div]
  have h1 : ‖∫ t in (-S)..(-T), f t‖ ≤ ∫ t in (-S)..(-T), ‖f t‖ :=
    norm_integral_le_integral_norm hord
  have h2 : ∫ t in (-S)..(-T), ‖f t‖ ≤ ∫ t in (-S)..(-T), g t :=
    integral_mono_on hord hf.norm hg hpoint
  have hscale : ∫ t in (-S)..(-T), g t =
      K * (A + B) * ∫ t in (-S)..(-T), (1 : ℝ) / (1 - t) ^ 2 := by
    simp only [g, div_eq_mul_inv]
    rw [intervalIntegral.integral_const_mul]
    ring_nf
  have hint := integral_one_div_sq_one_sub (by linarith) hS
  calc
    ‖∫ t in (-S)..(-T), φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ =
        ‖∫ t in (-S)..(-T), f t‖ := rfl
    _ ≤ ∫ t in (-S)..(-T), g t := h1.trans h2
    _ = K * (A + B) * ∫ t in (-S)..(-T), (1 : ℝ) / (1 - t) ^ 2 := hscale
    _ = K * (A + B) * (1 / (1 + T) - 1 / (1 + S)) := by rw [hint]
    _ ≤ K * (A + B) * (1 / (1 + T)) := by
      refine mul_le_mul_of_nonneg_left ?_ (mul_nonneg hK (add_nonneg hA hB))
      have hdrop : 0 ≤ 1 / (1 + S) :=
        div_nonneg (by norm_num) (by linarith : (0 : ℝ) ≤ 1 + S)
      linarith
    _ = K * (A + B) / (1 + T) := by ring

/-- Both tails on `Re = -1` are smaller than any `ε > 0` past some cutoff. -/
theorem exists_left_vertical_tail {A B K : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) (hK : 0 ≤ K)
    {φ : ℝ → ℂ} (hφc : Continuous φ)
    (hφ : ∀ t : ℝ, ‖φ t‖ ≤ K / (1 + |t|) ^ 3)
    (hL : ∀ t : ℝ, 1 ≤ |t| →
      ‖logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ ≤ A + B * Real.sqrt (1 + t ^ 2))
    (hLc : ContinuousOn (fun t : ℝ => logDeriv riemannZeta (-1 + (t : ℂ) * I)) {t | 1 ≤ |t|})
    {ε : ℝ} (hε : 0 < ε) :
    ∃ T₀ : ℝ, 1 ≤ T₀ ∧ ∀ T S : ℝ, T₀ ≤ T → T ≤ S →
      ‖∫ t in T..S, φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ < ε ∧
      ‖∫ t in (-S)..(-T), φ t * logDeriv riemannZeta (-1 + (t : ℂ) * I)‖ < ε := by
  let M : ℝ := K * (A + B)
  have hM : 0 ≤ M := mul_nonneg hK (add_nonneg hA hB)
  obtain ⟨T₀, hT₀, hcut⟩ := exists_cutoff hM hε
  refine ⟨T₀, hT₀, ?_⟩
  intro T S hT hS
  have hT1 : 1 ≤ T := hT₀.trans hT
  have hpos := norm_left_tail_nonneg hA hB hK hφc hφ hL hLc hT1 hS
  have hneg := norm_left_tail_nonpos hA hB hK hφc hφ hL hLc hT1 hS
  have hsmall : M / (1 + T) < ε := hcut T hT
  refine ⟨lt_of_le_of_lt hpos hsmall, lt_of_le_of_lt hneg hsmall⟩

end Rebuild.VerticalTails

#print axioms Rebuild.VerticalTails.norm_right_tail_nonneg
#print axioms Rebuild.VerticalTails.norm_right_tail_nonpos
#print axioms Rebuild.VerticalTails.exists_right_vertical_tail
#print axioms Rebuild.VerticalTails.norm_left_tail_nonneg
#print axioms Rebuild.VerticalTails.norm_left_tail_nonpos
#print axioms Rebuild.VerticalTails.exists_left_vertical_tail

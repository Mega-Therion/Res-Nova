import Mathlib.Analysis.Calculus.FDeriv.Analytic
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SumIntegralComparisons
import Mathlib.Data.Real.Sqrt
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# Horizontal rate to the left of the critical strip

For `0 < η ≤ 1` and `|t| ≥ 1`, every point `s = σ + it` with `σ ∈ [-1, -η]`
reflects to real part at least `1 + η`. Mathlib's functional equation,
differentiated off the real axis, writes

`ζ′/ζ(s) = -ζ′/ζ(1 - s) + log(2π) - ψ(s) + (π/2) tan(π s / 2)`.

The reflected term is at most the von Mangoldt series at `1 + η`. The tangent
is at most `coth(π/2)`, uniformly in `σ`. Three recurrences move digamma to
real part at least `2`, where

`‖ψ(w)‖ ≤ |γ| + ‖w - 1‖ π²/6`

is taken as a hypothesis. That hypothesis is
`DigammaReTwo.norm_digamma_le_of_re_gt_one`. Sibling files cannot import it.

The resulting bound is linear in `|t|`. An amplitude with
`‖φ(σ)‖ ≤ K / (1 + |t|)³` therefore makes the integral over `σ ∈ [-1, -η]`
smaller than any `ε > 0` for large `|t|`. The rate proved here is `O(1/|t|²)`.

The segment `σ ∈ [σ₀, 2]` for `σ₀ > 1` is already `O(|T|^{-(k+2)})` in `ReGtOne`.

A fixed `η` leaves a permanent gap. The von Mangoldt series at `1 + η` is at most
`6 / η²`. Taking `η(T) = (1 + |T|)^{-1/2}` keeps that series linear in `|T|`, so
cube decay still leaves `O(1/|T|²)` on the growing segment `[-1, -η(T)]` and on
the right segment `[1 + η(T), 2]`. The open interval between those cutoffs still
contains the critical strip.

This does not bound `σ ∈ (0, 1)`. It does not use a good-height maximum as a
rate. `φ` is not a Fourier transform. The integral is not the prime side, and
it is not a proof of the Riemann hypothesis.
-/

open Complex Filter Metric LSeries ArithmeticFunction intervalIntegral MeasureTheory Set
open scoped Real Topology LSeries.notation ArithmeticFunction

namespace Rebuild.LeftHorizontal

theorem point_re (σ t : ℝ) : ((σ : ℂ) + (t : ℂ) * I).re = σ := by
  simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem point_im (σ t : ℝ) : ((σ : ℂ) + (t : ℂ) * I).im = t := by
  simp [add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem ne_neg_nat_of_im_ne_zero {s : ℂ} (hs : s.im ≠ 0) (m : ℕ) : s ≠ -(m : ℂ) := by
  intro h
  apply hs
  rw [h]
  simp

theorem ne_one_of_im_ne_zero {s : ℂ} (hs : s.im ≠ 0) : s ≠ 1 := by
  intro h
  apply hs
  rw [h]
  simp

/-- A ball of radius `|Im s| / 2` stays off the real axis, hence off the poles. -/
theorem im_ne_zero_of_mem_ball {s : ℂ} (him : s.im ≠ 0) {z : ℂ}
    (hz : z ∈ ball s (|s.im| / 2)) : z.im ≠ 0 := by
  have hdist : ‖z - s‖ < |s.im| / 2 := by simpa [dist_eq_norm] using hz
  have himle : |(z - s).im| ≤ ‖z - s‖ := abs_im_le_norm _
  have hsub : (z - s).im = z.im - s.im := by simp
  have habs : |z.im - s.im| < |s.im| / 2 := by
    rw [← hsub]
    exact himle.trans_lt hdist
  intro hz0
  rw [hz0, zero_sub] at habs
  have : |s.im| < |s.im| / 2 := by simpa using habs
  linarith [abs_pos.mpr him]

theorem ball_avoids_poles {s : ℂ} (him : s.im ≠ 0) {z : ℂ}
    (hz : z ∈ ball s (|s.im| / 2)) : (∀ n : ℕ, z ≠ -(n : ℂ)) ∧ z ≠ 1 := by
  have hz0 := im_ne_zero_of_mem_ball him hz
  exact ⟨fun n hn => ne_neg_nat_of_im_ne_zero hz0 n hn, ne_one_of_im_ne_zero hz0⟩

theorem two_mul_pi_ne_zero : ofReal (2 * π) ≠ 0 :=
  ofReal_ne_zero.mpr Real.two_pi_pos.ne'

theorem cpow_two_pi (z : ℂ) : ((2 * π) ^ (-z) : ℂ) = ofReal (2 * π) ^ (-z) := by
  push_cast
  rfl

theorem cpow_two_pi_ne_zero (z : ℂ) : ofReal (2 * π) ^ (-z) ≠ 0 := by
  rw [cpow_ne_zero_iff]
  exact Or.inl two_mul_pi_ne_zero

noncomputable def feFactor (s : ℂ) : ℂ :=
  2 * ofReal (2 * π) ^ (-s) * Gamma s * cos (π * s / 2)

theorem feFactor_eq (s : ℂ) :
    feFactor s = 2 * (2 * π) ^ (-s) * Gamma s * cos (π * s / 2) := by
  simp only [feFactor, cpow_two_pi]

theorem cos_halfPi_ne_zero_of_im_ne_zero {s : ℂ} (him : s.im ≠ 0) :
    cos (π * s / 2) ≠ 0 := by
  intro h
  obtain ⟨k, hk⟩ := Complex.cos_eq_zero_iff.mp h
  have hπ : (π : ℂ) ≠ 0 := ofReal_ne_zero.mpr Real.pi_ne_zero
  have h2 : (2 : ℂ) ≠ 0 := two_ne_zero
  have hmul : π * s = ((2 * k + 1 : ℤ) : ℂ) * π := by
    have := congr_arg (fun z : ℂ => z * 2) hk
    simpa [mul_assoc, div_mul_cancel₀ _ h2] using this
  have hs : s = ((2 * k + 1 : ℤ) : ℂ) :=
    mul_left_cancel₀ hπ (hmul.trans (mul_comm _ _))
  exact him (by simp [hs])

theorem feFactor_ne_zero_of_im_ne_zero {s : ℂ} (him : s.im ≠ 0) : feFactor s ≠ 0 := by
  refine mul_ne_zero (mul_ne_zero (mul_ne_zero two_ne_zero (cpow_two_pi_ne_zero s)) ?_) ?_
  · exact Gamma_ne_zero (ne_neg_nat_of_im_ne_zero him)
  · exact cos_halfPi_ne_zero_of_im_ne_zero him

theorem feFactor_eventuallyEq {s : ℂ} (him : s.im ≠ 0) :
    (fun z => riemannZeta (1 - z)) =ᶠ[nhds s] fun z => feFactor z * riemannZeta z := by
  have hpos : 0 < |s.im| / 2 := by positivity
  refine eventually_of_mem (ball_mem_nhds s hpos) ?_
  intro z hz
  rcases ball_avoids_poles him hz with ⟨hneg, h1⟩
  simpa [feFactor_eq] using riemannZeta_one_sub hneg h1

theorem logDeriv_cpow_neg (z : ℂ) :
    logDeriv (fun w => ofReal (2 * π) ^ (-w)) z = -log (ofReal (2 * π)) := by
  rw [logDeriv_apply]
  have hpow : ofReal (2 * π) ^ (-z) ≠ 0 := cpow_two_pi_ne_zero z
  have hderiv :=
    ((hasDerivAt_neg' z).const_cpow (c := ofReal (2 * π)) (Or.inl two_mul_pi_ne_zero)).deriv
  rw [hderiv, mul_assoc, mul_div_cancel_left₀ _ hpow, mul_neg_one]

theorem logDeriv_feCos (z : ℂ) :
    logDeriv (fun w => cos (π * w / 2)) z = -(π / 2) * tan (π * z / 2) := by
  have hcomp := logDeriv_comp (f := cos) (g := fun w : ℂ => π * w / 2) (x := z)
    (by fun_prop) (by fun_prop)
  simp only [Function.comp_def] at hcomp
  rw [hcomp, Complex.logDeriv_cos, Pi.neg_apply]
  have hderiv : deriv (fun w : ℂ => (π : ℂ) * w / 2) z = (π : ℂ) / 2 := by
    have hd := (((hasDerivAt_id z).const_mul (π : ℂ)).div_const (2 : ℂ)).deriv
    simp only [_root_.id] at hd
    rw [hd]
    ring
  rw [hderiv]
  ring

theorem differentiableAt_feFactor {s : ℂ} (him : s.im ≠ 0) :
    DifferentiableAt ℂ feFactor s := by
  have hΓ : DifferentiableAt ℂ Gamma s :=
    differentiableAt_Gamma _ (ne_neg_nat_of_im_ne_zero him)
  have hpow : DifferentiableAt ℂ (fun w : ℂ => ofReal (2 * π) ^ (-w)) s :=
    (hasDerivAt_neg' _).differentiableAt.const_cpow (Or.inl two_mul_pi_ne_zero)
  have hcos : DifferentiableAt ℂ (fun w : ℂ => cos (π * w / 2)) s := by fun_prop
  have hfun : feFactor = fun w => 2 * ofReal (2 * π) ^ (-w) * Gamma w * cos (π * w / 2) := rfl
  rw [hfun]
  exact (((differentiableAt_const _).mul hpow).mul hΓ).mul hcos

theorem logDeriv_feFactor {s : ℂ} (him : s.im ≠ 0) :
    logDeriv feFactor s =
      -log (ofReal (2 * π)) + digamma s - (π / 2) * tan (π * s / 2) := by
  have h2 : (2 : ℂ) ≠ 0 := two_ne_zero
  have hpow : ofReal (2 * π) ^ (-s) ≠ 0 := cpow_two_pi_ne_zero s
  have hΓ : Gamma s ≠ 0 := Gamma_ne_zero (ne_neg_nat_of_im_ne_zero him)
  have hcos : cos (π * s / 2) ≠ 0 := cos_halfPi_ne_zero_of_im_ne_zero him
  have hdpow : DifferentiableAt ℂ (fun w : ℂ => ofReal (2 * π) ^ (-w)) s :=
    (hasDerivAt_neg' s).differentiableAt.const_cpow (Or.inl two_mul_pi_ne_zero)
  have hdΓ : DifferentiableAt ℂ Gamma s := differentiableAt_Gamma _ (ne_neg_nat_of_im_ne_zero him)
  have hdcos : DifferentiableAt ℂ (fun w : ℂ => cos (π * w / 2)) s := by fun_prop
  have hA : logDeriv (fun w => 2 * ofReal (2 * π) ^ (-w)) s = -log (ofReal (2 * π)) := by
    rw [logDeriv_const_mul s (2 : ℂ) h2, logDeriv_cpow_neg]
  have hdf : DifferentiableAt ℂ (fun w => 2 * ofReal (2 * π) ^ (-w)) s := by
    simpa using ((differentiableAt_const (2 : ℂ)).mul hdpow)
  have hAB : logDeriv (fun w => 2 * ofReal (2 * π) ^ (-w) * Gamma w) s =
      -log (ofReal (2 * π)) + digamma s := by
    have hfirst : 2 * ofReal (2 * π) ^ (-s) ≠ 0 := mul_ne_zero h2 hpow
    rw [logDeriv_mul (f := fun w => 2 * ofReal (2 * π) ^ (-w)) (g := Gamma) s hfirst hΓ hdf hdΓ,
      hA, ← digamma_def]
  have hdfg : DifferentiableAt ℂ (fun w => 2 * ofReal (2 * π) ^ (-w) * Gamma w) s := by
    simpa using (hdf.mul hdΓ)
  have hthree :
      logDeriv (fun w => 2 * ofReal (2 * π) ^ (-w) * Gamma w * cos (π * w / 2)) s =
        -log (ofReal (2 * π)) + digamma s + (-(π / 2) * tan (π * s / 2)) := by
    have hfirst : 2 * ofReal (2 * π) ^ (-s) * Gamma s ≠ 0 := mul_ne_zero (mul_ne_zero h2 hpow) hΓ
    rw [logDeriv_mul (f := fun w => 2 * ofReal (2 * π) ^ (-w) * Gamma w)
        (g := fun w => cos (π * w / 2)) s hfirst hcos hdfg hdcos, hAB, logDeriv_feCos]
  have hfun : feFactor = fun w => 2 * ofReal (2 * π) ^ (-w) * Gamma w * cos (π * w / 2) := rfl
  rw [hfun, hthree]
  ring

/-- Off the real axis, and where `ζ(s) ≠ 0`, the differentiated functional equation splits
`ζ′/ζ`. -/
theorem logDeriv_riemannZeta_of_im_ne_zero {s : ℂ} (him : s.im ≠ 0) (hz : riemannZeta s ≠ 0) :
    logDeriv riemannZeta s =
      -logDeriv riemannZeta (1 - s) + log (ofReal (2 * π)) - digamma s +
        (π / 2) * tan (π * s / 2) := by
  have h1s : 1 - s ≠ 1 := by
    intro h
    apply him
    have hs0 : s = 0 := by
      simpa using congrArg (fun z : ℂ => (1 : ℂ) - z) h
    simp [hs0]
  have hval : riemannZeta (1 - s) = feFactor s * riemannZeta s := by
    simpa [feFactor_eq] using
      riemannZeta_one_sub (ne_neg_nat_of_im_ne_zero him) (ne_one_of_im_ne_zero him)
  have hderivEq : deriv (fun z => riemannZeta (1 - z)) s =
      deriv (fun z => feFactor z * riemannZeta z) s :=
    (feFactor_eventuallyEq him).deriv_eq
  have hshift : logDeriv (fun z => riemannZeta (1 - z)) s =
      -logDeriv riemannZeta (1 - s) := by
    rw [logDeriv_apply]
    have hlin : DifferentiableAt ℂ (fun z : ℂ => 1 - z) s := by fun_prop
    have hd : deriv (fun z : ℂ => 1 - z) s = -1 := by
      have hsub := ((hasDerivAt_const s (1 : ℂ)).sub (hasDerivAt_id s)).deriv
      have hfun : (fun z : ℂ => 1 - z) = (fun _ : ℂ => (1 : ℂ)) - _root_.id := by
        ext z
        simp [_root_.id]
      rw [hfun, hsub, zero_sub]
    have hcompFun : (fun z => riemannZeta (1 - z)) = riemannZeta ∘ (fun z : ℂ => 1 - z) := by
      ext z
      rfl
    have hcomp := deriv_comp (h₂ := riemannZeta) (h := fun z : ℂ => 1 - z) s
      (differentiableAt_riemannZeta h1s) hlin
    rw [hcompFun, hcomp, hd, mul_neg_one, neg_div, logDeriv_apply]
  have hprod : logDeriv (fun z => feFactor z * riemannZeta z) s =
      logDeriv feFactor s + logDeriv riemannZeta s :=
    logDeriv_mul s (feFactor_ne_zero_of_im_ne_zero him) hz (differentiableAt_feFactor him)
      (differentiableAt_riemannZeta (ne_one_of_im_ne_zero him))
  have hlogEq : logDeriv (fun z => riemannZeta (1 - z)) s =
      logDeriv (fun z => feFactor z * riemannZeta z) s := by
    simp only [logDeriv_apply, hderivEq, hval]
  have hsum : -logDeriv riemannZeta (1 - s) =
      logDeriv feFactor s + logDeriv riemannZeta s := by
    rw [← hshift, hlogEq, hprod]
  rw [logDeriv_feFactor him] at hsum
  have hsolve : logDeriv riemannZeta s =
      -logDeriv riemannZeta (1 - s) -
        (-log (ofReal (2 * π)) + digamma s - (π / 2) * tan (π * s / 2)) := by
    rw [eq_sub_iff_add_eq, add_comm]
    exact hsum.symm
  rw [hsolve]
  ring

/-- On `σ ∈ [-1, -η]`, off the real axis, `ζ` has no zero: the reflection has real part `> 1`. -/
theorem riemannZeta_ne_zero_leftHalf {η σ t : ℝ} (hη : 0 < η) (hσlo : -1 ≤ σ) (hσhi : σ ≤ -η)
    (ht : t ≠ 0) : riemannZeta ((σ : ℂ) + (t : ℂ) * I) ≠ 0 := by
  intro hz
  set s := (σ : ℂ) + (t : ℂ) * I
  have him : s.im ≠ 0 := by
    simp only [s, point_im]
    exact ht
  have hfe := riemannZeta_one_sub (ne_neg_nat_of_im_ne_zero him) (ne_one_of_im_ne_zero him)
  rw [hz, mul_zero] at hfe
  have hre : 1 < (1 - s).re := by
    rw [sub_re, one_re, point_re]
    linarith
  exact riemannZeta_ne_zero_of_one_lt_re hre hfe

/-- `‖ζ′/ζ‖` for real part at least `1 + η` is the von Mangoldt series there. -/
theorem norm_logDeriv_riemannZeta_le_of_re_ge {η : ℝ} (hη : 0 < η) {s : ℂ}
    (hs : 1 + η ≤ s.re) :
    ‖logDeriv riemannZeta s‖ ≤ ∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ := by
  have hs1 : 1 < s.re := by linarith
  have hσc : 1 < ((1 + η : ℝ) : ℂ).re := by simpa [ofReal_re] using (show 1 < 1 + η by linarith)
  have hSumS : Summable fun n => ‖term (↗Λ) s n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt hs1)
  have hSum0 : Summable fun n => ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ :=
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

private lemma norm_sq_sin_add_I (x y : ℝ) :
    ‖sin ((x : ℂ) + (y : ℂ) * I)‖ ^ 2 = Real.sin x ^ 2 + Real.sinh y ^ 2 := by
  rw [sin_add_mul_I, ← ofReal_sin, ← ofReal_cos, ← ofReal_cosh, ← ofReal_sinh, ← ofReal_mul,
    ← ofReal_mul]
  rw [norm_add_mul_I (Real.sin x * Real.cosh y) (Real.cos x * Real.sinh y)]
  rw [Real.sq_sqrt (add_nonneg (sq_nonneg _) (sq_nonneg _))]
  calc
    (Real.sin x * Real.cosh y) ^ 2 + (Real.cos x * Real.sinh y) ^ 2
        = Real.sin x ^ 2 * Real.cosh y ^ 2 + Real.cos x ^ 2 * Real.sinh y ^ 2 := by ring
    _ = Real.sin x ^ 2 * (Real.sinh y ^ 2 + 1) + Real.cos x ^ 2 * Real.sinh y ^ 2 := by
          rw [Real.cosh_sq]
    _ = Real.sin x ^ 2 + (Real.sin x ^ 2 + Real.cos x ^ 2) * Real.sinh y ^ 2 := by ring
    _ = Real.sin x ^ 2 + Real.sinh y ^ 2 := by rw [Real.sin_sq_add_cos_sq x]; ring

private lemma norm_sq_cos_add_I (x y : ℝ) :
    ‖cos ((x : ℂ) + (y : ℂ) * I)‖ ^ 2 = Real.cos x ^ 2 + Real.sinh y ^ 2 := by
  rw [cos_add_mul_I, ← ofReal_sin, ← ofReal_cos, ← ofReal_cosh, ← ofReal_sinh, ← ofReal_mul,
    ← ofReal_mul]
  have hsub : ((Real.cos x * Real.cosh y : ℝ) : ℂ) -
      ((Real.sin x * Real.sinh y : ℝ) : ℂ) * I =
      ((Real.cos x * Real.cosh y : ℝ) : ℂ) + ((-(Real.sin x * Real.sinh y) : ℝ) : ℂ) * I := by
    simp [sub_eq_add_neg]
  rw [hsub, norm_add_mul_I (Real.cos x * Real.cosh y) (-(Real.sin x * Real.sinh y))]
  rw [Real.sq_sqrt (add_nonneg (sq_nonneg _) (sq_nonneg _)), neg_sq]
  calc
    (Real.cos x * Real.cosh y) ^ 2 + (Real.sin x * Real.sinh y) ^ 2
        = Real.cos x ^ 2 * Real.cosh y ^ 2 + Real.sin x ^ 2 * Real.sinh y ^ 2 := by ring
    _ = Real.cos x ^ 2 * (Real.sinh y ^ 2 + 1) + Real.sin x ^ 2 * Real.sinh y ^ 2 := by
          rw [Real.cosh_sq]
    _ = Real.cos x ^ 2 + (Real.sin x ^ 2 + Real.cos x ^ 2) * Real.sinh y ^ 2 := by ring
    _ = Real.cos x ^ 2 + Real.sinh y ^ 2 := by rw [Real.sin_sq_add_cos_sq x]; ring

private lemma coth_antitone {a b : ℝ} (hb : 0 < b) (hab : b ≤ a) :
    Real.cosh a / Real.sinh a ≤ Real.cosh b / Real.sinh b := by
  have ha : 0 < a := hb.trans_le hab
  have hsa : 0 < Real.sinh a := Real.sinh_pos_iff.mpr ha
  have hsb : 0 < Real.sinh b := Real.sinh_pos_iff.mpr hb
  rw [div_le_div_iff₀ hsa hsb]
  have hs : 0 ≤ Real.sinh a * Real.cosh b - Real.cosh a * Real.sinh b := by
    rw [← Real.sinh_sub]
    exact Real.sinh_nonneg_iff.mpr (sub_nonneg.mpr hab)
  linarith

/-- For `|t| ≥ 1` the cosine factor contributes a constant, uniformly in the real part. -/
theorem norm_trigTerm_le {σ t : ℝ} (ht : 1 ≤ |t|) :
    ‖(π / 2) * tan (π * ((σ : ℂ) + (t : ℂ) * I) / 2)‖ ≤
      (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
  have ht0 : t ≠ 0 := by
    rintro rfl
    norm_num at ht
  set s := (σ : ℂ) + (t : ℂ) * I
  have him : s.im ≠ 0 := by
    simp only [s, point_im]
    exact ht0
  have hcos : cos (π * s / 2) ≠ 0 := cos_halfPi_ne_zero_of_im_ne_zero him
  have hz : π * s / 2 = ((π * σ / 2 : ℝ) : ℂ) + ((π * t / 2 : ℝ) : ℂ) * I := by
    simp only [s]
    push_cast
    ring
  set x : ℝ := π * σ / 2
  set y : ℝ := π * t / 2
  have hsin := norm_sq_sin_add_I x y
  have hcosSq := norm_sq_cos_add_I x y
  have htan : ‖tan (π * s / 2)‖ ^ 2 =
      ‖sin ((x : ℂ) + (y : ℂ) * I)‖ ^ 2 / ‖cos ((x : ℂ) + (y : ℂ) * I)‖ ^ 2 := by
    rw [hz, tan_eq_sin_div_cos, norm_div, div_pow]
  have hy0 : y ≠ 0 := by
    dsimp [y]
    exact div_ne_zero (mul_ne_zero Real.pi_ne_zero ht0) two_ne_zero
  have hsinh_ne : Real.sinh y ≠ 0 := (Real.sinh_eq_zero.not).mpr hy0
  have hsinh_sq_pos : 0 < Real.sinh y ^ 2 := sq_pos_of_ne_zero hsinh_ne
  have hratio : ‖tan (π * s / 2)‖ ^ 2 ≤ (Real.cosh |y| / Real.sinh |y|) ^ 2 := by
    rw [htan, hsin, hcosSq]
    have hnum_le : Real.sin x ^ 2 + Real.sinh y ^ 2 ≤ Real.cosh y ^ 2 := by
      rw [Real.cosh_sq]
      have hsin : Real.sin x ^ 2 ≤ 1 := by
        nlinarith [Real.sin_sq_add_cos_sq x, sq_nonneg (Real.cos x)]
      linarith
    have hden_ge : Real.sinh y ^ 2 ≤ Real.cos x ^ 2 + Real.sinh y ^ 2 := by
      linarith [sq_nonneg (Real.cos x)]
    have hnum_nn : 0 ≤ Real.sin x ^ 2 + Real.sinh y ^ 2 := by positivity
    have hstep1 :
        (Real.sin x ^ 2 + Real.sinh y ^ 2) / (Real.cos x ^ 2 + Real.sinh y ^ 2) ≤
          (Real.sin x ^ 2 + Real.sinh y ^ 2) / Real.sinh y ^ 2 :=
      div_le_div_of_nonneg_left hnum_nn hsinh_sq_pos hden_ge
    have hstep2 :
        (Real.sin x ^ 2 + Real.sinh y ^ 2) / Real.sinh y ^ 2 ≤
          Real.cosh y ^ 2 / Real.sinh y ^ 2 :=
      div_le_div_of_nonneg_right hnum_le (sq_nonneg _)
    have hid :
        Real.cosh y ^ 2 / Real.sinh y ^ 2 = (Real.cosh |y| / Real.sinh |y|) ^ 2 := by
      conv_rhs => rw [← Real.abs_sinh, div_pow, Real.cosh_abs, sq_abs]
    exact (hstep1.trans hstep2).trans_eq hid
  have hcoth_nonneg : 0 ≤ Real.cosh |y| / Real.sinh |y| :=
    div_nonneg (Real.cosh_pos _).le (Real.sinh_nonneg_iff.mpr (abs_nonneg y))
  have htan_le : ‖tan (π * s / 2)‖ ≤ Real.cosh |y| / Real.sinh |y| := by
    have habs := abs_le_of_sq_le_sq hratio hcoth_nonneg
    rwa [abs_of_nonneg (norm_nonneg _)] at habs
  have habs_y : π / 2 ≤ |y| := by
    dsimp [y]
    calc
      π / 2 = π * 1 / 2 := by ring
      _ ≤ π * |t| / 2 := by gcongr
      _ = |π * t / 2| := by
          rw [abs_div, abs_mul, abs_of_pos Real.pi_pos, abs_of_pos (two_pos : (0 : ℝ) < 2)]
  have hcoth_le : Real.cosh |y| / Real.sinh |y| ≤ Real.cosh (π / 2) / Real.sinh (π / 2) :=
    coth_antitone (div_pos Real.pi_pos two_pos) habs_y
  have hπ : 0 < π / 2 := div_pos Real.pi_pos two_pos
  have hcoe : (π : ℂ) / 2 = ↑(π / 2) := by
    rw [← ofReal_ofNat 2, ← ofReal_div]
  calc
    ‖(π / 2) * tan (π * s / 2)‖ = (π / 2) * ‖tan (π * s / 2)‖ := by
      rw [hcoe, norm_mul, norm_real, Real.norm_eq_abs, abs_of_pos hπ]
    _ ≤ (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
      gcongr
      exact htan_le.trans hcoth_le

private lemma norm_inv_le_one {z : ℂ} (hz : 1 ≤ ‖z‖) : ‖z⁻¹‖ ≤ 1 := by
  simpa using inv_le_one_of_one_le₀ hz

/-- Three recurrences move digamma from real part at least `-1` up to real part at least `2`. -/
theorem digamma_shift_three {s : ℂ} (him : s.im ≠ 0) :
    digamma s = digamma (s + 3) - (s + 2)⁻¹ - (s + 1)⁻¹ - s⁻¹ := by
  have him1 : (s + 1).im ≠ 0 := by simpa using him
  have him2 : (s + 2).im ≠ 0 := by simpa using him
  have h0 := digamma_apply_add_one s (ne_neg_nat_of_im_ne_zero him)
  have h1 := digamma_apply_add_one (s + 1) (ne_neg_nat_of_im_ne_zero him1)
  have h2 := digamma_apply_add_one (s + 2) (ne_neg_nat_of_im_ne_zero him2)
  have hs1 : (s + 1) + 1 = s + 2 := by ring
  have hs2 : (s + 2) + 1 = s + 3 := by ring
  rw [hs1] at h1
  rw [hs2] at h2
  have e0 : digamma s = digamma (s + 1) - s⁻¹ := eq_sub_of_add_eq h0.symm
  have e1 : digamma (s + 1) = digamma (s + 2) - (s + 1)⁻¹ := eq_sub_of_add_eq h1.symm
  have e2 : digamma (s + 2) = digamma (s + 3) - (s + 2)⁻¹ := eq_sub_of_add_eq h2.symm
  rw [e0, e1, e2]

theorem norm_digamma_shift_three_le {s : ℂ} (him : s.im ≠ 0) (habsim : 1 ≤ |s.im|) :
    ‖digamma s‖ ≤ ‖digamma (s + 3)‖ + 3 := by
  rw [digamma_shift_three him]
  have hbase (k : ℕ) : 1 ≤ ‖s + k‖ := by
    calc
      (1 : ℝ) ≤ |s.im| := habsim
      _ = |(s + k).im| := by simp
      _ ≤ ‖s + k‖ := abs_im_le_norm _
  have hk0 : 1 ≤ ‖s‖ := by simpa using hbase 0
  have hk1 : 1 ≤ ‖s + 1‖ := by simpa using hbase 1
  have hk2 : 1 ≤ ‖s + 2‖ := by simpa using hbase 2
  have hsub1 : ‖digamma (s + 3) - (s + 2)⁻¹‖ ≤ ‖digamma (s + 3)‖ + ‖(s + 2)⁻¹‖ :=
    norm_sub_le _ _
  have hsub2 : ‖digamma (s + 3) - (s + 2)⁻¹ - (s + 1)⁻¹‖ ≤
      ‖digamma (s + 3) - (s + 2)⁻¹‖ + ‖(s + 1)⁻¹‖ := norm_sub_le _ _
  have hsub3 : ‖digamma (s + 3) - (s + 2)⁻¹ - (s + 1)⁻¹ - s⁻¹‖ ≤
      ‖digamma (s + 3) - (s + 2)⁻¹ - (s + 1)⁻¹‖ + ‖s⁻¹‖ := norm_sub_le _ _
  have i0 : ‖s⁻¹‖ ≤ 1 := norm_inv_le_one hk0
  have i1 : ‖(s + 1)⁻¹‖ ≤ 1 := norm_inv_le_one hk1
  have i2 : ‖(s + 2)⁻¹‖ ≤ 1 := norm_inv_le_one hk2
  linarith

/-- Linear bound on `σ ∈ [-1, -η]`. The digamma series bound is the stated hypothesis. -/
theorem norm_logDeriv_riemannZeta_of_re_le_neg {η σ t : ℝ} (hη : 0 < η) (hη1 : η ≤ 1)
    (hσlo : -1 ≤ σ) (hσhi : σ ≤ -η) (ht : 1 ≤ |t|)
    (hψ : ∀ w : ℂ, 1 < w.re →
      ‖digamma w‖ ≤ |Real.eulerMascheroniConstant| + ‖w - 1‖ * (Real.pi ^ 2 / 6)) :
    ‖logDeriv riemannZeta ((σ : ℂ) + (t : ℂ) * I)‖ ≤
      (∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
        |Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * (2 + |t|) + 3 +
        (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
  set s := (σ : ℂ) + (t : ℂ) * I
  have ht0 : t ≠ 0 := by
    rintro rfl
    norm_num at ht
  have him : s.im ≠ 0 := by
    simp only [s, point_im]
    exact ht0
  have hz := riemannZeta_ne_zero_leftHalf hη hσlo hσhi ht0
  rw [logDeriv_riemannZeta_of_im_ne_zero him hz]
  have hrefl : ‖logDeriv riemannZeta (1 - s)‖ ≤ ∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ := by
    refine norm_logDeriv_riemannZeta_le_of_re_ge hη ?_
    have hre : (1 - s).re = 1 - σ := by simp [s, sub_re, one_re, point_re]
    linarith
  have hψs : ‖digamma (s + 3)‖ ≤
      |Real.eulerMascheroniConstant| + ‖(s + 3) - 1‖ * (Real.pi ^ 2 / 6) := by
    refine hψ (s + 3) ?_
    have hre : (s + 3).re = σ + 3 := by simp [s, add_re, point_re]
    linarith
  have hshift : ‖digamma s‖ ≤ ‖digamma (s + 3)‖ + 3 :=
    norm_digamma_shift_three_le him (by
      have himt : s.im = t := by simp [s, point_im]
      simpa [himt] using ht)
  have hdist : ‖(s + 3) - 1‖ ≤ 2 + |t| := by
    have hs2 : (s + 3) - 1 = s + 2 := by ring
    rw [hs2]
    calc
      ‖s + 2‖ ≤ |(s + 2).re| + |(s + 2).im| := norm_le_abs_re_add_abs_im _
      _ = |σ + 2| + |t| := by simp [s, point_re, point_im, add_re, add_im]
      _ ≤ 2 + |t| := by
        have hnonneg : 0 ≤ σ + 2 := by linarith
        rw [abs_of_nonneg hnonneg]
        linarith
  have hdig : ‖digamma s‖ ≤
      |Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * (2 + |t|) + 3 := by
    have hmul : ‖(s + 3) - 1‖ * (Real.pi ^ 2 / 6) ≤ (2 + |t|) * (Real.pi ^ 2 / 6) :=
      mul_le_mul_of_nonneg_right hdist (by positivity)
    linarith
  have htrig := norm_trigTerm_le (σ := σ) (t := t) ht
  have hN1 : ‖-logDeriv riemannZeta (1 - s) + log (ofReal (2 * π))‖ ≤
      ‖logDeriv riemannZeta (1 - s)‖ + ‖log (ofReal (2 * π))‖ := by
    simpa [norm_neg] using
      norm_add_le (-logDeriv riemannZeta (1 - s)) (log (ofReal (2 * π)))
  have hN2 : ‖-logDeriv riemannZeta (1 - s) + log (ofReal (2 * π)) - digamma s‖ ≤
      ‖-logDeriv riemannZeta (1 - s) + log (ofReal (2 * π))‖ + ‖digamma s‖ :=
    norm_sub_le _ _
  have hN3 :
      ‖-logDeriv riemannZeta (1 - s) + log (ofReal (2 * π)) - digamma s +
          (π / 2) * tan (π * s / 2)‖ ≤
        ‖-logDeriv riemannZeta (1 - s) + log (ofReal (2 * π)) - digamma s‖ +
          ‖(π / 2) * tan (π * s / 2)‖ :=
    norm_add_le _ _
  linarith [hN1, hN2, hN3, hrefl, hdig, htrig]

/-- `ζ′/ζ` is continuous on `σ ∈ [-1, -η]` at a fixed height `|T| ≥ 1`. -/
theorem continuousOn_logDeriv_leftHalf {η : ℝ} (hη : 0 < η) {T : ℝ} (hT : 1 ≤ |T|) :
    ContinuousOn (fun σ : ℝ => logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I))
      (Icc (-1) (-η)) := by
  let S : Set ℂ := {z | z ≠ 1 ∧ riemannZeta z ≠ 0}
  have hsub : S ⊆ {1}ᶜ := by
    intro z hz
    simp only [S, mem_setOf_eq, mem_compl_iff, mem_singleton_iff] at hz ⊢
    exact hz.1
  have hderiv : ContinuousOn (deriv riemannZeta) S :=
    analyticOn_riemannZeta.deriv.continuousOn.mono hsub
  have hζ : ContinuousOn riemannZeta S :=
    analyticOn_riemannZeta.continuousOn.mono hsub
  have hlog : ContinuousOn (logDeriv riemannZeta) S := by
    simpa [logDeriv] using hderiv.div hζ fun z hz => by
      simp only [S, mem_setOf_eq] at hz
      exact hz.2
  have hpath : ContinuousOn (fun σ : ℝ => (σ : ℂ) + (T : ℂ) * I) (Icc (-1) (-η)) := by
    fun_prop
  refine hlog.comp' hpath ?_
  intro σ hσ
  simp only [S, mem_setOf_eq]
  refine ⟨?_, riemannZeta_ne_zero_leftHalf hη hσ.1 hσ.2 ?_⟩
  · intro h1
    have hT0 : T = 0 := by
      have him0 := congrArg Complex.im h1
      rw [point_im] at him0
      simpa using him0
    norm_num [hT0] at hT
  · rintro rfl
    norm_num at hT

/-- The horizontal integral on `[-1, -η]` is `O(1/|T|²)` once digamma's series bound is supplied. -/
theorem norm_leftHorizontal_integral_le {η : ℝ} (hη : 0 < η) (hη1 : η ≤ 1) {T : ℝ}
    (hT : 1 ≤ |T|) {K : ℝ} (hK : 0 ≤ K) {φ : ℝ → ℂ}
    (hφc : ContinuousOn φ (Icc (-1) (-η)))
    (hφ : ∀ σ ∈ Icc (-1) (-η), ‖φ σ‖ ≤ K / (1 + |T|) ^ 3)
    (hψ : ∀ w : ℂ, 1 < w.re →
      ‖digamma w‖ ≤ |Real.eulerMascheroniConstant| + ‖w - 1‖ * (Real.pi ^ 2 / 6)) :
    ‖∫ σ in (-1)..(-η), φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
      (1 - η) * K *
        ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
          |Real.eulerMascheroniConstant| + 3 +
          (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) +
          (Real.pi ^ 2 / 6) * (2 + |T|)) / (1 + |T|) ^ 3 := by
  let A : ℝ := (∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
    |Real.eulerMascheroniConstant| + 3 + (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2))
  let B : ℝ := Real.pi ^ 2 / 6
  have hord : (-1 : ℝ) ≤ -η := by linarith
  have hlen : -η - (-1) = 1 - η := by ring
  let C : ℝ := K / (1 + |T|) ^ 3 * (A + B * (2 + |T|))
  have hKden : 0 ≤ K / (1 + |T|) ^ 3 := div_nonneg hK (by positivity)
  have hpoint : ∀ σ ∈ Icc (-1) (-η),
      ‖φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤ C := by
    intro σ hσ
    have hL := norm_logDeriv_riemannZeta_of_re_le_neg hη hη1 hσ.1 hσ.2 hT hψ
    refine (norm_mul_le _ _).trans <|
      mul_le_mul (hφ σ hσ) ?_ (norm_nonneg _) hKden
    refine le_trans hL ?_
    simp only [A, B]
    linarith
  let f : ℝ → ℂ := fun σ => φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)
  have hf : IntervalIntegrable f volume (-1) (-η) := by
    refine ContinuousOn.intervalIntegrable_of_Icc hord ?_
    simpa [f] using hφc.mul (continuousOn_logDeriv_leftHalf hη hT)
  have hg : IntervalIntegrable (fun _ : ℝ => C) volume (-1) (-η) :=
    _root_.intervalIntegrable_const
  have h1 : ‖∫ σ in (-1)..(-η), f σ‖ ≤ ∫ σ in (-1)..(-η), ‖f σ‖ :=
    norm_integral_le_integral_norm hord
  have h2 : ∫ σ in (-1)..(-η), ‖f σ‖ ≤ ∫ σ in (-1)..(-η), C :=
    integral_mono_on hord hf.norm hg fun σ hσ => by simpa [f] using hpoint σ hσ
  have hconst : ∫ σ in (-1)..(-η), C = C * (1 - η) := by
    rw [intervalIntegral.integral_const, hlen, smul_eq_mul]
    ring
  have hbound : ‖∫ σ in (-1)..(-η), f σ‖ ≤ C * (1 - η) :=
    h1.trans (h2.trans_eq hconst)
  have hC : C * (1 - η) =
      (1 - η) * K * (A + B * (2 + |T|)) / (1 + |T|) ^ 3 := by
    simp only [C]
    ring
  rw [hC] at hbound
  simpa only [A, B, f] using hbound

/-- Past a cutoff the reflected horizontal integral is smaller than any positive `ε`. -/
theorem exists_leftHorizontal_tail {η : ℝ} (hη : 0 < η) (hη1 : η ≤ 1) {K : ℝ} (hK : 0 ≤ K)
    (hψ : ∀ w : ℂ, 1 < w.re →
      ‖digamma w‖ ≤ |Real.eulerMascheroniConstant| + ‖w - 1‖ * (Real.pi ^ 2 / 6))
    {ε : ℝ} (hε : 0 < ε) :
    ∃ T₀ : ℝ, 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ |T| → ∀ φ : ℝ → ℂ,
      ContinuousOn φ (Icc (-1) (-η)) →
      (∀ σ ∈ Icc (-1) (-η), ‖φ σ‖ ≤ K / (1 + |T|) ^ 3) →
      ‖∫ σ in (-1)..(-η), φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ < ε := by
  let A : ℝ := (∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
    |Real.eulerMascheroniConstant| + 3 + (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2))
  let B : ℝ := Real.pi ^ 2 / 6
  let M : ℝ := (1 - η) * K * (A + 2 * B)
  have hM : 0 ≤ M := by
    have hA : 0 ≤ A := by
      have hseries : 0 ≤ ∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ :=
        tsum_nonneg fun _ => norm_nonneg _
      have htrig : 0 ≤ (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
        have hπ : 0 ≤ π / 2 := div_nonneg Real.pi_pos.le two_pos.le
        have hsinh : 0 < Real.sinh (π / 2) := Real.sinh_pos_iff.mpr (div_pos Real.pi_pos two_pos)
        exact mul_nonneg hπ (div_nonneg (Real.cosh_pos _).le hsinh.le)
      simp only [A]
      linarith [hseries, norm_nonneg (log (ofReal (2 * π))), abs_nonneg Real.eulerMascheroniConstant,
        htrig]
    have hB : 0 ≤ B := by simp only [B]; positivity
    have hlen : 0 ≤ 1 - η := by linarith
    exact mul_nonneg (mul_nonneg hlen hK) (add_nonneg hA (mul_nonneg (by norm_num) hB))
  refine ⟨max 1 (Real.sqrt (M / ε)), le_max_left _ _, ?_⟩
  intro T hTabs φ hφc hφ
  have hT1 : 1 ≤ |T| := le_trans (le_max_left _ _) hTabs
  have hmain := norm_leftHorizontal_integral_le hη hη1 hT1 hK hφc hφ hψ
  have hloose : (1 - η) * K *
      ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
        |Real.eulerMascheroniConstant| + 3 +
        (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) +
        (Real.pi ^ 2 / 6) * (2 + |T|)) / (1 + |T|) ^ 3 ≤ M / (1 + |T|) ^ 2 := by
    have hr : (1 : ℝ) ≤ 1 + |T| := by linarith [abs_nonneg T]
    have hlin : (2 + |T|) / (1 + |T|) ≤ 2 := by
      rw [div_le_iff₀ (by linarith : (0 : ℝ) < 1 + |T|)]
      linarith
    have hpiece : A + B * (2 + |T|) ≤ (A + 2 * B) * (1 + |T|) := by
      have hBnn : 0 ≤ B := by simp only [B]; positivity
      have hscale : B * (2 + |T|) ≤ 2 * B * (1 + |T|) := by
        have hpos : 0 < 1 + |T| := by linarith
        rw [div_le_iff₀ hpos] at hlin
        nlinarith [hBnn]
      have hA : A ≤ A * (1 + |T|) := by
        have hA0 : 0 ≤ A := by
          have hseries : 0 ≤ ∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ :=
            tsum_nonneg fun _ => norm_nonneg _
          have htrig : 0 ≤ (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
            have hπ : 0 ≤ π / 2 := div_nonneg Real.pi_pos.le two_pos.le
            have hsinh : 0 < Real.sinh (π / 2) :=
              Real.sinh_pos_iff.mpr (div_pos Real.pi_pos two_pos)
            exact mul_nonneg hπ (div_nonneg (Real.cosh_pos _).le hsinh.le)
          simp only [A]
          linarith [hseries, norm_nonneg (log (ofReal (2 * π))),
            abs_nonneg Real.eulerMascheroniConstant, htrig]
        nlinarith [hr, hA0]
      nlinarith
    have hdiv : (A + B * (2 + |T|)) / (1 + |T|) ^ 3 ≤ (A + 2 * B) / (1 + |T|) ^ 2 := by
      have hpos3 : 0 < (1 + |T|) ^ 3 := by positivity
      have hpos2 : 0 < (1 + |T|) ^ 2 := by positivity
      rw [div_le_div_iff₀ hpos3 hpos2]
      have hpow : (1 + |T|) ^ 3 = (1 + |T|) * (1 + |T|) ^ 2 := by ring
      rw [hpow]
      calc
        (A + B * (2 + |T|)) * (1 + |T|) ^ 2
            ≤ ((A + 2 * B) * (1 + |T|)) * (1 + |T|) ^ 2 :=
              mul_le_mul_of_nonneg_right hpiece hpos2.le
        _ = (A + 2 * B) * ((1 + |T|) * (1 + |T|) ^ 2) := by ring
    have hform :
        (∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
          |Real.eulerMascheroniConstant| + 3 +
          (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) +
          (Real.pi ^ 2 / 6) * (2 + |T|) = A + B * (2 + |T|) := by
      simp only [A, B]
    have hcoeff : 0 ≤ (1 - η) * K := mul_nonneg (by linarith) hK
    have hmul := mul_le_mul_of_nonneg_left hdiv hcoeff
    have hleft :
        (1 - η) * K * ((A + B * (2 + |T|)) / (1 + |T|) ^ 3) =
          (1 - η) * K * (A + B * (2 + |T|)) / (1 + |T|) ^ 3 := by ring
    have hright :
        (1 - η) * K * ((A + 2 * B) / (1 + |T|) ^ 2) = M / (1 + |T|) ^ 2 := by
      simp only [M]
      ring
    rw [hform, ← hleft, ← hright]
    exact hmul
  have hcut : M / (1 + |T|) ^ 2 < ε := by
    have hsqrt : Real.sqrt (M / ε) ≤ |T| := le_trans (le_max_right _ _) hTabs
    have hsq : M / ε ≤ |T| ^ 2 := by
      have hnn : 0 ≤ M / ε := div_nonneg hM hε.le
      rw [← Real.sq_sqrt hnn, pow_two, pow_two]
      exact mul_le_mul hsqrt hsqrt (Real.sqrt_nonneg _) (abs_nonneg _)
    have hden : 0 < (1 + |T|) ^ 2 := by positivity
    have hstrict : |T| ^ 2 < (1 + |T|) ^ 2 := by
      have hlt : |T| < 1 + |T| := by linarith
      have hnn : 0 ≤ |T| := abs_nonneg _
      exact pow_lt_pow_left₀ hlt hnn (by decide : (2 : ℕ) ≠ 0)
    have hcmp : M / (1 + |T|) ^ 2 < M / |T| ^ 2 ∨ M = 0 := by
      by_cases hMz : M = 0
      · exact Or.inr hMz
      · left
        have hMpos : 0 < M := lt_of_le_of_ne hM (Ne.symm hMz)
        have hTpos : 0 < |T| ^ 2 := by
          have : 0 < |T| := by linarith
          positivity
        exact div_lt_div_of_pos_left hMpos hTpos hstrict
    rcases hcmp with hlt | hMz
    · have hTε : M / |T| ^ 2 ≤ ε := by
        have hTpos : 0 < |T| ^ 2 := by positivity
        rw [div_le_iff₀ hε] at hsq
        rw [div_le_iff₀ hTpos]
        linarith
      exact hlt.trans_le hTε
    · simp [hMz, hε]
  exact lt_of_le_of_lt (hmain.trans hloose) hcut

/-- Height-dependent cutoff. For `|T| ≥ 1` it lies in `(0, 1]`. -/
noncomputable def shrinkingCutoff (T : ℝ) : ℝ :=
  (1 + |T|) ^ (-(1 / 2 : ℝ))

theorem shrinkingCutoff_pos {T : ℝ} : 0 < shrinkingCutoff T := by
  unfold shrinkingCutoff
  exact Real.rpow_pos_of_pos (by linarith [abs_nonneg T]) _

theorem shrinkingCutoff_le_one {T : ℝ} (hT : 1 ≤ |T|) : shrinkingCutoff T ≤ 1 := by
  unfold shrinkingCutoff
  have hbase : (1 : ℝ) ≤ 1 + |T| := by linarith [abs_nonneg T]
  have hpow : (1 + |T|) ^ (-(1 / 2 : ℝ)) ≤ (1 + |T|) ^ (0 : ℝ) :=
    Real.rpow_le_rpow_of_exponent_le hbase (by norm_num)
  simpa [Real.rpow_zero] using hpow

theorem shrinkingCutoff_sq {T : ℝ} (hT : 1 ≤ |T|) :
    shrinkingCutoff T ^ 2 = 1 / (1 + |T|) := by
  have hpos : (0 : ℝ) < 1 + |T| := by linarith [abs_nonneg T]
  unfold shrinkingCutoff
  rw [pow_two, ← Real.rpow_add hpos]
  have hsum : -(1 / 2 : ℝ) + -(1 / 2 : ℝ) = -1 := by ring
  rw [hsum, Real.rpow_neg hpos.le, Real.rpow_one]
  exact inv_eq_one_div _

/-- `∑ Λ(n) n^{-(1+η)} ≤ 6/η²` for `0 < η ≤ 1`, by comparing with an integral. -/
theorem norm_vonMangoldtSeries_le {η : ℝ} (hη : 0 < η) (hη1 : η ≤ 1) :
    ∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ ≤ 6 / η ^ 2 := by
  have hp : 1 < 1 + η / 2 := by linarith
  have hseries : ∑' n : ℕ, (n : ℝ) ^ (-(1 + η / 2)) ≤ 1 + 2 / η := by
    have hp' : (1 : ℝ) < 1 + η / 2 := hp
    have htwo : ∑ i ∈ Finset.range 2, (i : ℝ) ^ (-(1 + η / 2)) = 1 := by
      rw [Finset.sum_range_succ, Finset.sum_range_one, Nat.cast_zero, Nat.cast_one]
      rw [Real.zero_rpow (by linarith : (-(1 + η / 2) : ℝ) ≠ 0), Real.one_rpow]
      norm_num
    refine Real.tsum_le_of_sum_range_le (fun n => Real.rpow_nonneg (Nat.cast_nonneg n) _) ?_
    intro N
    by_cases hN : N < 2
    · have hsub : Finset.range N ⊆ Finset.range 2 := Finset.range_subset_range.mpr (by omega)
      have hle : ∑ i ∈ Finset.range N, (i : ℝ) ^ (-(1 + η / 2)) ≤
          ∑ i ∈ Finset.range 2, (i : ℝ) ^ (-(1 + η / 2)) :=
        Finset.sum_le_sum_of_subset_of_nonneg hsub fun _ _ _ =>
          Real.rpow_nonneg (Nat.cast_nonneg _) _
      have hpos : 0 ≤ 2 / η := by positivity
      linarith
    · push Not at hN
      have hN2 : 2 ≤ N := hN
      have hsplit := Finset.sum_range_add (fun i : ℕ => (i : ℝ) ^ (-(1 + η / 2))) 2 (N - 2)
      have hNeq : 2 + (N - 2) = N := Nat.add_sub_of_le hN2
      rw [hNeq] at hsplit
      have hNat : 1 ≤ N - 1 := by omega
      have hMpos : (1 : ℝ) ≤ ((N - 1 : ℕ) : ℝ) := by exact_mod_cast hNat
      have htail : ∑ i ∈ Finset.range (N - 2), ((2 + i : ℕ) : ℝ) ^ (-(1 + η / 2)) ≤
          ∫ x in (1 : ℝ)..((N - 1 : ℕ) : ℝ), x ^ (-(1 + η / 2)) := by
        have hre : ∑ i ∈ Finset.range (N - 2), ((2 + i : ℕ) : ℝ) ^ (-(1 + η / 2)) =
            ∑ i ∈ Finset.Ico 1 (N - 1), ((i + 1 : ℕ) : ℝ) ^ (-(1 + η / 2)) := by
          refine Finset.sum_bij' (fun i _ => i + 1) (fun j _ => j - 1)
            (fun i hi => ?_) (fun j hj => ?_) (fun i hi => ?_) (fun j hj => ?_) (fun i hi => ?_)
          · simp only [Finset.mem_range] at hi
            simp only [Finset.mem_Ico]
            omega
          · simp only [Finset.mem_Ico] at hj
            simp only [Finset.mem_range]
            omega
          · dsimp
          · simp only [Finset.mem_Ico] at hj
            dsimp
            exact Nat.sub_add_cancel hj.1
          · have hidx : 2 + i = (i + 1) + 1 := by omega
            simp [hidx]
        rw [hre]
        have hanti : AntitoneOn (fun x : ℝ => x ^ (-(1 + η / 2)))
            (Set.Icc ((1 : ℕ) : ℝ) (((N - 1) : ℕ) : ℝ)) := by
          refine (Real.antitoneOn_rpow_Ioi_of_exponent_nonpos
            (by linarith : -(1 + η / 2) ≤ 0)).mono ?_
          intro x hx
          have hx1 : (1 : ℝ) ≤ x := by
            have h1 : ((1 : ℕ) : ℝ) ≤ x := hx.1
            simpa [Nat.cast_one] using h1
          exact lt_of_lt_of_le zero_lt_one hx1
        simpa [Nat.cast_one] using hanti.sum_le_integral_Ico hNat
      have hint : ∫ x in (1 : ℝ)..((N - 1 : ℕ) : ℝ), x ^ (-(1 + η / 2)) ≤ 2 / η := by
        have hzero : (0 : ℝ) ∉ Set.uIcc (1 : ℝ) ((N - 1 : ℕ) : ℝ) := by
          rw [uIcc_of_le hMpos]
          intro h0
          exact not_le_of_gt zero_lt_one (mem_Icc.mp h0).1
        have hrne : -(1 + η / 2) ≠ -1 := ne_of_lt (by linarith)
        rw [integral_rpow (Or.inr ⟨hrne, hzero⟩)]
        have hone : (1 : ℝ) ^ (-(1 + η / 2) + 1) = 1 := Real.one_rpow _
        rw [hone]
        have hexp : -(1 + η / 2) + 1 = -(η / 2) := by ring
        rw [hexp]
        have hpow : 0 ≤ ((N - 1 : ℕ) : ℝ) ^ (-(η / 2)) :=
          Real.rpow_nonneg (Nat.cast_nonneg _) _
        have hη2 : 0 < η / 2 := by linarith
        have hneg : (2 / η) * (-(η / 2)) = -1 := by
          rw [mul_neg]
          congr 1
          simp only [div_eq_mul_inv]
          rw [mul_assoc, ← mul_assoc η⁻¹ η, inv_mul_cancel₀ hη.ne', one_mul]
          exact mul_inv_cancel₀ two_ne_zero
        rw [div_le_iff_of_neg (neg_lt_zero.mpr hη2), hneg]
        linarith [hpow]
      rw [hsplit, htwo]
      have hsumle : (1 : ℝ) + ∑ i ∈ Finset.range (N - 2), ((2 + i : ℕ) : ℝ) ^ (-(1 + η / 2)) ≤
          1 + 2 / η := by
        linarith
      exact hsumle.trans (by linarith : 1 + 2 / η ≤ 1 + 2 / η)
  have hcoeff : 0 ≤ 2 / η := by positivity
  have hcmp : ∀ n : ℕ, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ ≤
      (2 / η) * (n : ℝ) ^ (-(1 + η / 2)) := by
    intro n
    rcases eq_or_ne n 0 with rfl | hn
    · rw [LSeries.term_zero, norm_zero, Nat.cast_zero]
      rw [Real.zero_rpow (by linarith : (-(1 + η / 2) : ℝ) ≠ 0)]
      positivity
    · rw [norm_term_eq, if_neg hn]
      simp only [norm_real, Real.norm_eq_abs, abs_of_nonneg (vonMangoldt_nonneg (n := n)),
        ofReal_re]
      have hlog : Λ n ≤ (2 / η) * (n : ℝ) ^ (η / 2) := by
        have hε : 0 < η / 2 := by linarith
        have hraw : Λ n ≤ Real.log (n : ℝ) := vonMangoldt_le_log (n := n)
        have hpow : Real.log (n : ℝ) ≤ (n : ℝ) ^ (η / 2) / (η / 2) :=
          Real.log_le_rpow_div (Nat.cast_nonneg n) hε
        have hdiv : (n : ℝ) ^ (η / 2) / (η / 2) = (2 / η) * (n : ℝ) ^ (η / 2) := by
          field_simp
        exact hraw.trans (hpow.trans_eq hdiv)
      have hnpos : 0 < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero hn)
      calc
        Λ n / (n : ℝ) ^ (1 + η) ≤
            ((2 / η) * (n : ℝ) ^ (η / 2)) / (n : ℝ) ^ (1 + η) := by
          gcongr
        _ = (2 / η) * (n : ℝ) ^ (η / 2 - (1 + η)) := by
          rw [mul_div_assoc, ← Real.rpow_sub hnpos]
        _ = (2 / η) * (n : ℝ) ^ (-(1 + η / 2)) := by
          have hexp : η / 2 - (1 + η) = -(1 + η / 2) := by ring
          rw [hexp]
  have hLeft : Summable fun n => ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ := by
    have hσ : 1 < ((1 + η : ℝ) : ℂ).re := by simpa [ofReal_re] using (show 1 < 1 + η by linarith)
    exact summable_norm_iff.mpr (LSeriesSummable_vonMangoldt hσ)
  have hRight : Summable fun n : ℕ => (2 / η) * (n : ℝ) ^ (-(1 + η / 2)) := by
    exact (Real.summable_nat_rpow.mpr (by linarith : -(1 + η / 2) < -1)).mul_left _
  have htsum := Summable.tsum_le_tsum hcmp hLeft hRight
  have hfactor : ∑' n : ℕ, (2 / η) * (n : ℝ) ^ (-(1 + η / 2)) =
      (2 / η) * ∑' n : ℕ, (n : ℝ) ^ (-(1 + η / 2)) := by
    simpa using (Real.summable_nat_rpow.mpr (by linarith : -(1 + η / 2) < -1)).tsum_mul_left
      (2 / η)
  have hmul : (2 / η) * ∑' n : ℕ, (n : ℝ) ^ (-(1 + η / 2)) ≤ (2 / η) * (1 + 2 / η) :=
    mul_le_mul_of_nonneg_left hseries hcoeff
  have hsix : (2 / η) * (1 + 2 / η) ≤ 6 / η ^ 2 := by
    have hηpos : 0 < η := hη
    field_simp
    nlinarith
  linarith

/-- On `[-1, -(1+|T|)^{-1/2}]` the reflected integral is still `O(1/|T|²)`. -/
theorem norm_leftHorizontal_shrinking_le {T : ℝ} (hT : 1 ≤ |T|) {K : ℝ} (hK : 0 ≤ K)
    {φ : ℝ → ℂ} (hφc : ContinuousOn φ (Icc (-1) (-shrinkingCutoff T)))
    (hφ : ∀ σ ∈ Icc (-1) (-shrinkingCutoff T), ‖φ σ‖ ≤ K / (1 + |T|) ^ 3)
    (hψ : ∀ w : ℂ, 1 < w.re →
      ‖digamma w‖ ≤ |Real.eulerMascheroniConstant| + ‖w - 1‖ * (Real.pi ^ 2 / 6)) :
    ‖∫ σ in (-1)..(-shrinkingCutoff T),
        φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
      K * (6 + ‖log (ofReal (2 * π))‖ + |Real.eulerMascheroniConstant| + 3 +
        (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) + Real.pi ^ 2 / 3) /
        (1 + |T|) ^ 2 := by
  let η : ℝ := shrinkingCutoff T
  have hη : 0 < η := shrinkingCutoff_pos
  have hη1 : η ≤ 1 := shrinkingCutoff_le_one hT
  have hsq := shrinkingCutoff_sq hT
  have hmain := norm_leftHorizontal_integral_le (η := η) hη hη1 hT hK hφc hφ hψ
  have hS := norm_vonMangoldtSeries_le hη hη1
  let A : ℝ := ‖log (ofReal (2 * π))‖ + |Real.eulerMascheroniConstant| + 3 +
    (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2))
  let B : ℝ := Real.pi ^ 2 / 6
  have hA : 0 ≤ A := by
    have htrig : 0 ≤ (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
      have hπ : 0 ≤ π / 2 := div_nonneg Real.pi_pos.le two_pos.le
      have hsinh : 0 < Real.sinh (π / 2) := Real.sinh_pos_iff.mpr (div_pos Real.pi_pos two_pos)
      exact mul_nonneg hπ (div_nonneg (Real.cosh_pos _).le hsinh.le)
    simp only [A]
    linarith [norm_nonneg (log (ofReal (2 * π))), abs_nonneg Real.eulerMascheroniConstant, htrig]
  have hB : 0 ≤ B := by simp only [B]; positivity
  have hlen : 0 ≤ 1 - η := by linarith
  have hloose : (1 - η) * K *
      ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 ≤
      K * (6 + A + 2 * B) / (1 + |T|) ^ 2 := by
    have hS' : ∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ ≤ 6 * (1 + |T|) := by
      have hηsq : η ^ 2 = 1 / (1 + |T|) := hsq
      have hinv : 1 / η ^ 2 = 1 + |T| := by
        rw [hηsq]
        field_simp
      have hsix : 6 / η ^ 2 = 6 * (1 + |T|) := by
        calc
          6 / η ^ 2 = 6 * (1 / η ^ 2) := by ring
          _ = 6 * (1 + |T|) := by rw [hinv]
      linarith
    have hr : (1 : ℝ) ≤ 1 + |T| := by linarith [abs_nonneg T]
    have hpiece : 6 * (1 + |T|) + A + B * (2 + |T|) ≤ (6 + A + 2 * B) * (1 + |T|) := by
      have hlin : B * (2 + |T|) ≤ 2 * B * (1 + |T|) := by nlinarith [hB]
      have hA' : A ≤ A * (1 + |T|) := by nlinarith [hA, hr]
      nlinarith
    have hcoeff : 0 ≤ (1 - η) * K := mul_nonneg hlen hK
    have hdrop : (1 - η) * K * (6 * (1 + |T|) + A + B * (2 + |T|)) ≤
        K * (6 * (1 + |T|) + A + B * (2 + |T|)) := by
      have hinner : 0 ≤ 6 * (1 + |T|) + A + B * (2 + |T|) := by nlinarith [hA, hB]
      exact mul_le_mul_of_nonneg_right (by nlinarith [hK, hlen] : (1 - η) * K ≤ K) hinner
    have hscale : K * (6 * (1 + |T|) + A + B * (2 + |T|)) ≤
        K * (6 + A + 2 * B) * (1 + |T|) := by
      have := mul_le_mul_of_nonneg_left hpiece hK
      linarith
    have hden : 0 < (1 + |T|) ^ 3 := by positivity
    have hden2 : 0 < (1 + |T|) ^ 2 := by positivity
    have hdiv : K * (6 + A + 2 * B) * (1 + |T|) / (1 + |T|) ^ 3 =
        K * (6 + A + 2 * B) / (1 + |T|) ^ 2 := by
      have hpow : (1 + |T|) ^ 3 = (1 + |T|) * (1 + |T|) ^ 2 := by ring
      rw [hpow]
      field_simp
    have hstep1 : (1 - η) * K *
        ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 ≤
        (1 - η) * K * (6 * (1 + |T|) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 := by
      have hnum : (∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|) ≤
          6 * (1 + |T|) + A + B * (2 + |T|) := by linarith
      have hnonneg : 0 ≤ (1 - η) * K / (1 + |T|) ^ 3 := div_nonneg hcoeff hden.le
      have hmul := mul_le_mul_of_nonneg_left hnum hnonneg
      have hassoc : (1 - η) * K / (1 + |T|) ^ 3 *
          ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|)) =
          (1 - η) * K *
            ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 := by
        ring
      have hassoc2 : (1 - η) * K / (1 + |T|) ^ 3 * (6 * (1 + |T|) + A + B * (2 + |T|)) =
          (1 - η) * K * (6 * (1 + |T|) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 := by
        ring
      calc
        (1 - η) * K *
            ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|)) / (1 + |T|) ^ 3
            = (1 - η) * K / (1 + |T|) ^ 3 *
              ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|)) := by
          rw [hassoc]
        _ ≤ (1 - η) * K / (1 + |T|) ^ 3 * (6 * (1 + |T|) + A + B * (2 + |T|)) := hmul
        _ = (1 - η) * K * (6 * (1 + |T|) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 := by
          rw [hassoc2]
    have hstep2 : (1 - η) * K * (6 * (1 + |T|) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 ≤
        K * (6 + A + 2 * B) * (1 + |T|) / (1 + |T|) ^ 3 := by
      rw [div_le_div_iff_of_pos_right hden]
      linarith
    have hstep3 : K * (6 + A + 2 * B) * (1 + |T|) / (1 + |T|) ^ 3 =
        K * (6 + A + 2 * B) / (1 + |T|) ^ 2 := by
      have hpow : (1 + |T|) ^ 3 = (1 + |T|) * (1 + |T|) ^ 2 := by ring
      rw [hpow]
      field_simp
    exact hstep1.trans (hstep2.trans_eq hstep3)
  -- Discharge the integral bound. `hmain` is the fixed-cutoff estimate.
  have hmain' : ‖∫ σ in (-1)..(-η), φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
      (1 - η) * K *
        ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
          |Real.eulerMascheroniConstant| + 3 +
          (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) +
          B * (2 + |T|)) / (1 + |T|) ^ 3 := by
    simpa only [B, η] using hmain
  have hgoal : ‖∫ σ in (-1)..(-η), φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
      K * (6 + A + 2 * B) / (1 + |T|) ^ 2 := by
    have hsame : (1 - η) * K *
        ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
          |Real.eulerMascheroniConstant| + 3 +
          (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) + B * (2 + |T|)) /
        (1 + |T|) ^ 3 =
        (1 - η) * K *
          ((∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖) + A + B * (2 + |T|)) / (1 + |T|) ^ 3 := by
      simp only [A]
      ring
    exact (hmain'.trans_eq hsame).trans hloose
  have hflat : K * (6 + A + 2 * B) / (1 + |T|) ^ 2 =
      K * (6 + ‖log (ofReal (2 * π))‖ + |Real.eulerMascheroniConstant| + 3 +
        (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) + Real.pi ^ 2 / 3) /
        (1 + |T|) ^ 2 := by
    simp only [A, B]
    have : 2 * (Real.pi ^ 2 / 6) = Real.pi ^ 2 / 3 := by ring
    rw [this]
    ring
  simpa only [η] using hgoal.trans_eq hflat

/-- For large `|T|`, the integral on `[-1, -(1+|T|)^{-1/2}]` is smaller than `ε`. -/
theorem exists_leftHorizontal_shrinking_tail {K : ℝ} (hK : 0 ≤ K)
    (hψ : ∀ w : ℂ, 1 < w.re →
      ‖digamma w‖ ≤ |Real.eulerMascheroniConstant| + ‖w - 1‖ * (Real.pi ^ 2 / 6))
    {ε : ℝ} (hε : 0 < ε) :
    ∃ T₀ : ℝ, 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ |T| → ∀ φ : ℝ → ℂ,
      ContinuousOn φ (Icc (-1) (-shrinkingCutoff T)) →
      (∀ σ ∈ Icc (-1) (-shrinkingCutoff T), ‖φ σ‖ ≤ K / (1 + |T|) ^ 3) →
      ‖∫ σ in (-1)..(-shrinkingCutoff T),
          φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ < ε := by
  let A : ℝ := ‖log (ofReal (2 * π))‖ + |Real.eulerMascheroniConstant| + 3 +
    (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2))
  let M : ℝ := K * (6 + A + Real.pi ^ 2 / 3)
  have hM : 0 ≤ M := by
    have hA : 0 ≤ A := by
      have htrig : 0 ≤ (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
        have hπ : 0 ≤ π / 2 := div_nonneg Real.pi_pos.le two_pos.le
        have hsinh : 0 < Real.sinh (π / 2) := Real.sinh_pos_iff.mpr (div_pos Real.pi_pos two_pos)
        exact mul_nonneg hπ (div_nonneg (Real.cosh_pos _).le hsinh.le)
      simp only [A]
      linarith [norm_nonneg (log (ofReal (2 * π))), abs_nonneg Real.eulerMascheroniConstant, htrig]
    have hconst : 0 ≤ 6 + A + Real.pi ^ 2 / 3 := by
      have : 0 ≤ Real.pi ^ 2 / 3 := by positivity
      linarith [hA, this]
    exact mul_nonneg hK hconst
  refine ⟨max 1 (Real.sqrt (M / ε)), le_max_left _ _, ?_⟩
  intro T hTabs φ hφc hφ
  have hT1 : 1 ≤ |T| := le_trans (le_max_left _ _) hTabs
  have hmain := norm_leftHorizontal_shrinking_le hT1 hK hφc hφ hψ
  have hloose : K * (6 + ‖log (ofReal (2 * π))‖ + |Real.eulerMascheroniConstant| + 3 +
      (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) + Real.pi ^ 2 / 3) / (1 + |T|) ^ 2 =
      M / (1 + |T|) ^ 2 := by
    simp only [M, A]
    ring
  rw [hloose] at hmain
  have hcut : M / (1 + |T|) ^ 2 < ε := by
    by_cases hMz : M = 0
    · simp [hMz, hε]
    · have hMpos : 0 < M := lt_of_le_of_ne hM (Ne.symm hMz)
      have hsqrt : Real.sqrt (M / ε) ≤ |T| := le_trans (le_max_right _ _) hTabs
      have hsq : M / ε ≤ |T| ^ 2 := by
        have hnn : 0 ≤ M / ε := div_nonneg hM hε.le
        rw [← Real.sq_sqrt hnn, pow_two, pow_two]
        exact mul_le_mul hsqrt hsqrt (Real.sqrt_nonneg _) (abs_nonneg _)
      have hTε : M / |T| ^ 2 ≤ ε := by
        have hTpos : 0 < |T| ^ 2 := by positivity
        rw [div_le_iff₀ hε] at hsq
        rw [div_le_iff₀ hTpos]
        linarith
      have hstrict : M / (1 + |T|) ^ 2 < M / |T| ^ 2 := by
        have hlt : |T| ^ 2 < (1 + |T|) ^ 2 := by
          have h1 : |T| < 1 + |T| := by linarith
          exact pow_lt_pow_left₀ h1 (abs_nonneg _) (by decide : (2 : ℕ) ≠ 0)
        have hTpos : 0 < |T| ^ 2 := by positivity
        exact div_lt_div_of_pos_left hMpos hTpos hlt
      exact hstrict.trans_le hTε
  exact lt_of_le_of_lt hmain hcut

/-- On `[1 + (1+|T|)^{-1/2}, 2]` the series bound is still `O(1/|T|²)`. -/
theorem norm_rightHorizontal_shrinking_le {T : ℝ} (hT : 1 ≤ |T|) {K : ℝ} (hK : 0 ≤ K)
    {φ : ℝ → ℂ}
    (hφ : ∀ σ ∈ Icc (1 + shrinkingCutoff T) 2, ‖φ σ‖ ≤ K / (1 + |T|) ^ 3) :
    ‖∫ σ in (1 + shrinkingCutoff T)..2,
        φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
      6 * K / (1 + |T|) ^ 2 := by
  let η : ℝ := shrinkingCutoff T
  have hη : 0 < η := shrinkingCutoff_pos
  have hη1 : η ≤ 1 := shrinkingCutoff_le_one hT
  have hσ2 : 1 + η ≤ 2 := by linarith
  have hsq := shrinkingCutoff_sq hT
  have hS := norm_vonMangoldtSeries_le hη hη1
  let C : ℝ := K / (1 + |T|) ^ 3 * (6 / η ^ 2)
  have hC : 0 ≤ C := by
    have hden : 0 ≤ K / (1 + |T|) ^ 3 := div_nonneg hK (by positivity)
    have hseries : 0 ≤ 6 / η ^ 2 := div_nonneg (by norm_num) (by positivity)
    exact mul_nonneg hden hseries
  have hpoint : ∀ σ ∈ uIoc (1 + η) 2,
      ‖φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤ C := by
    intro σ hσI
    have hmin : min (1 + η) 2 = 1 + η := min_eq_left hσ2
    have hmax : max (1 + η) 2 = 2 := max_eq_right hσ2
    rw [uIoc, hmin, hmax, mem_Ioc] at hσI
    have hmem : σ ∈ Icc (1 + η) 2 := ⟨hσI.1.le, hσI.2⟩
    have hL : ‖logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤
        ∑' n, ‖term (↗Λ) ((1 + η : ℝ) : ℂ) n‖ :=
      norm_logDeriv_riemannZeta_le_of_re_ge hη (by simpa [point_re] using hmem.1)
    have hφσ := hφ σ hmem
    refine (norm_mul_le _ _).trans ?_
    have hden : 0 ≤ K / (1 + |T|) ^ 3 := div_nonneg hK (by positivity)
    have hseries : ‖logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ ≤ 6 / η ^ 2 := hL.trans hS
    exact mul_le_mul hφσ hseries (norm_nonneg _) hden
  have hbound := intervalIntegral.norm_integral_le_of_norm_le_const (C := C) hpoint
  have hlen : |2 - (1 + η)| = 1 - η := by
    have hnn : 0 ≤ 1 - η := by linarith
    rw [show 2 - (1 + η) = 1 - η by ring, abs_of_nonneg hnn]
  rw [hlen] at hbound
  have hCeq : C * (1 - η) ≤ 6 * K / (1 + |T|) ^ 2 := by
    have hηsq : 6 / η ^ 2 = 6 * (1 + |T|) := by
      have hinv : 1 / η ^ 2 = 1 + |T| := by
        rw [hsq]
        field_simp
      calc
        6 / η ^ 2 = 6 * (1 / η ^ 2) := by ring
        _ = 6 * (1 + |T|) := by rw [hinv]
    have hdrop : C * (1 - η) ≤ C := by
      have hle : 1 - η ≤ 1 := by linarith
      exact (mul_le_mul_of_nonneg_left hle hC).trans_eq (mul_one C)
    have hC' : C = 6 * K * (1 + |T|) / (1 + |T|) ^ 3 := by
      simp only [C, hηsq]
      ring
    have hsim : 6 * K * (1 + |T|) / (1 + |T|) ^ 3 = 6 * K / (1 + |T|) ^ 2 := by
      have hpow : (1 + |T|) ^ 3 = (1 + |T|) * (1 + |T|) ^ 2 := by ring
      rw [hpow]
      field_simp
    calc
      C * (1 - η) ≤ C := hdrop
      _ = 6 * K * (1 + |T|) / (1 + |T|) ^ 3 := hC'
      _ = 6 * K / (1 + |T|) ^ 2 := hsim
  exact hbound.trans hCeq

/-- For large `|T|`, the integral on `[1 + (1+|T|)^{-1/2}, 2]` is smaller than `ε`. -/
theorem exists_rightHorizontal_shrinking_tail {K : ℝ} (hK : 0 ≤ K) {ε : ℝ} (hε : 0 < ε) :
    ∃ T₀ : ℝ, 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ |T| → ∀ φ : ℝ → ℂ,
      (∀ σ ∈ Icc (1 + shrinkingCutoff T) 2, ‖φ σ‖ ≤ K / (1 + |T|) ^ 3) →
      ‖∫ σ in (1 + shrinkingCutoff T)..2,
          φ σ * logDeriv riemannZeta ((σ : ℂ) + (T : ℂ) * I)‖ < ε := by
  let M : ℝ := 6 * K
  have hM : 0 ≤ M := by simp only [M]; positivity
  refine ⟨max 1 (Real.sqrt (M / ε)), le_max_left _ _, ?_⟩
  intro T hTabs φ hφ
  have hT1 : 1 ≤ |T| := le_trans (le_max_left _ _) hTabs
  have hmain := norm_rightHorizontal_shrinking_le hT1 hK hφ
  have hloose : 6 * K / (1 + |T|) ^ 2 = M / (1 + |T|) ^ 2 := by simp only [M]
  rw [hloose] at hmain
  have hcut : M / (1 + |T|) ^ 2 < ε := by
    by_cases hMz : M = 0
    · simp [hMz, hε]
    · have hMpos : 0 < M := lt_of_le_of_ne hM (Ne.symm hMz)
      have hsqrt : Real.sqrt (M / ε) ≤ |T| := le_trans (le_max_right _ _) hTabs
      have hsq : M / ε ≤ |T| ^ 2 := by
        have hnn : 0 ≤ M / ε := div_nonneg hM hε.le
        rw [← Real.sq_sqrt hnn, pow_two, pow_two]
        exact mul_le_mul hsqrt hsqrt (Real.sqrt_nonneg _) (abs_nonneg _)
      have hTε : M / |T| ^ 2 ≤ ε := by
        have hTpos : 0 < |T| ^ 2 := by positivity
        rw [div_le_iff₀ hε] at hsq
        rw [div_le_iff₀ hTpos]
        linarith
      have hstrict : M / (1 + |T|) ^ 2 < M / |T| ^ 2 := by
        have hlt : |T| ^ 2 < (1 + |T|) ^ 2 := by
          have h1 : |T| < 1 + |T| := by linarith
          exact pow_lt_pow_left₀ h1 (abs_nonneg _) (by decide : (2 : ℕ) ≠ 0)
        have hTpos : 0 < |T| ^ 2 := by positivity
        exact div_lt_div_of_pos_left hMpos hTpos hlt
      exact hstrict.trans_le hTε
  exact lt_of_le_of_lt hmain hcut

end Rebuild.LeftHorizontal

#print axioms Rebuild.LeftHorizontal.continuousOn_logDeriv_leftHalf
#print axioms Rebuild.LeftHorizontal.logDeriv_riemannZeta_of_im_ne_zero
#print axioms Rebuild.LeftHorizontal.riemannZeta_ne_zero_leftHalf
#print axioms Rebuild.LeftHorizontal.norm_logDeriv_riemannZeta_of_re_le_neg
#print axioms Rebuild.LeftHorizontal.norm_leftHorizontal_integral_le
#print axioms Rebuild.LeftHorizontal.exists_leftHorizontal_tail
#print axioms Rebuild.LeftHorizontal.shrinkingCutoff_pos
#print axioms Rebuild.LeftHorizontal.shrinkingCutoff_le_one
#print axioms Rebuild.LeftHorizontal.shrinkingCutoff_sq
#print axioms Rebuild.LeftHorizontal.norm_vonMangoldtSeries_le
#print axioms Rebuild.LeftHorizontal.norm_leftHorizontal_shrinking_le
#print axioms Rebuild.LeftHorizontal.exists_leftHorizontal_shrinking_tail
#print axioms Rebuild.LeftHorizontal.norm_rightHorizontal_shrinking_le
#print axioms Rebuild.LeftHorizontal.exists_rightHorizontal_shrinking_tail

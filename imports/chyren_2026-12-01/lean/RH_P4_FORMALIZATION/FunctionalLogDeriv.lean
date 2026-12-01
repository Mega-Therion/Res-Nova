import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# Logarithmic derivative of the functional equation on `Re = -1`

Mathlib's functional equation is

`ζ(1 - s) = 2 (2π)^{-s} Γ(s) cos(π s / 2) ζ(s)`,

away from `s = 1` and the nonpositive integers. For `t ≠ 0` the point `-1 + it` is such a
point, and a ball around it misses the real axis. Differentiating there gives

`ζ′/ζ(-1 + it) = -ζ′/ζ(2 - it) + log(2π) - ψ(-1 + it) + (π/2) tan(π(-1 + it)/2)`.

The reflected term is the logarithmic derivative on the line `Re = 2`. The tangent factor
equals `I * cosh(π t / 2) / sinh(π t / 2)`, so for `|t| ≥ 1` its multiple by `π/2` is at most
`(π/2) cosh(π/2) / sinh(π/2)`. This file does not estimate the digamma term, and it does not
bound `ζ′/ζ` on the left edge by the von Mangoldt series alone.
-/

open Complex Filter Metric
open scoped Real Topology

namespace Rebuild.FunctionalLogDeriv

/-- The left vertical line `Re = -1`. -/
def leftEdge (t : ℝ) : ℂ :=
  -1 + (t : ℂ) * I

theorem leftEdge_re (t : ℝ) : (leftEdge t).re = -1 := by
  simp [leftEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, neg_re]

theorem leftEdge_im (t : ℝ) : (leftEdge t).im = t := by
  simp [leftEdge, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im, neg_im]

theorem leftEdge_ne_one {t : ℝ} (ht : t ≠ 0) : leftEdge t ≠ 1 := by
  intro h
  have him : (leftEdge t).im = (1 : ℂ).im := congr_arg im h
  simp [leftEdge_im, ht] at him

theorem leftEdge_ne_negNat {t : ℝ} (ht : t ≠ 0) (n : ℕ) : leftEdge t ≠ -(n : ℂ) := by
  intro h
  have him : (leftEdge t).im = (-(n : ℂ)).im := congr_arg im h
  simp [leftEdge_im, ht] at him

theorem one_sub_leftEdge (t : ℝ) : 1 - leftEdge t = 2 - (t : ℂ) * I := by
  simp only [leftEdge]
  ring

theorem one_sub_leftEdge_ne_one (t : ℝ) : 1 - leftEdge t ≠ 1 := by
  intro h
  have hre := congr_arg re h
  rw [one_sub_leftEdge] at hre
  simp [sub_re, mul_re, I_re, I_im, ofReal_re, ofReal_im] at hre

theorem im_ne_zero_of_mem_ball {t : ℝ} (ht : t ≠ 0) {z : ℂ}
    (hz : z ∈ ball (leftEdge t) (|t| / 2)) : z.im ≠ 0 := by
  have hdist : ‖z - leftEdge t‖ < |t| / 2 := by
    simpa [dist_eq_norm] using hz
  have him : |(z - leftEdge t).im| ≤ ‖z - leftEdge t‖ := abs_im_le_norm _
  have hsub : (z - leftEdge t).im = z.im - t := by
    simp [leftEdge_im]
  have habs : |z.im - t| < |t| / 2 := by
    rw [← hsub]
    exact him.trans_lt hdist
  intro hz0
  rw [hz0, zero_sub] at habs
  have : |t| < |t| / 2 := by simpa using habs
  linarith [abs_pos.mpr ht]

theorem ball_avoids_poles {t : ℝ} (ht : t ≠ 0) {z : ℂ}
    (hz : z ∈ ball (leftEdge t) (|t| / 2)) : (∀ n : ℕ, z ≠ -(n : ℂ)) ∧ z ≠ 1 := by
  have him := im_ne_zero_of_mem_ball ht hz
  refine ⟨fun n hn => ?_, fun hn => ?_⟩
  · have : z.im = 0 := by simpa using congr_arg im hn
    exact him this
  · have : z.im = 0 := by simpa using congr_arg im hn
    exact him this

/-- The coefficient in Mathlib's functional equation. -/
noncomputable def feFactor (s : ℂ) : ℂ :=
  2 * ofReal (2 * π) ^ (-s) * Gamma s * cos (π * s / 2)

theorem two_mul_pi_ne_zero : ofReal (2 * π) ≠ 0 :=
  ofReal_ne_zero.mpr Real.two_pi_pos.ne'

theorem cpow_two_pi (z : ℂ) : ((2 * π) ^ (-z) : ℂ) = ofReal (2 * π) ^ (-z) := by
  push_cast
  rfl

theorem cpow_leftEdge_ne_zero (z : ℂ) : ofReal (2 * π) ^ (-z) ≠ 0 := by
  rw [cpow_ne_zero_iff]
  exact Or.inl two_mul_pi_ne_zero

theorem feFactor_eq (s : ℂ) :
    feFactor s = 2 * (2 * π) ^ (-s) * Gamma s * cos (π * s / 2) := by
  simp only [feFactor, cpow_two_pi]

theorem feFactor_eventuallyEq (t : ℝ) (ht : t ≠ 0) :
    (fun z => riemannZeta (1 - z)) =ᶠ[nhds (leftEdge t)] fun z => feFactor z * riemannZeta z := by
  have hpos : 0 < |t| / 2 := by positivity
  refine eventually_of_mem (ball_mem_nhds _ hpos) ?_
  intro z hz
  rcases ball_avoids_poles ht hz with ⟨hneg, h1⟩
  simpa [feFactor_eq] using riemannZeta_one_sub hneg h1

theorem halfPi_leftEdge (t : ℝ) :
    π * leftEdge t / 2 = ((-(π / 2) : ℝ) : ℂ) + ((π * t / 2 : ℝ) : ℂ) * I := by
  simp only [leftEdge]
  ring_nf
  push_cast
  ring

theorem cos_leftEdge (t : ℝ) :
    cos (π * leftEdge t / 2) = I * (Real.sinh (π * t / 2) : ℂ) := by
  rw [halfPi_leftEdge, cos_add_mul_I]
  rw [← ofReal_cos, ← ofReal_sin, ← ofReal_cosh, ← ofReal_sinh]
  rw [Real.cos_neg, Real.sin_neg, Real.cos_pi_div_two, Real.sin_pi_div_two]
  simp only [ofReal_zero, ofReal_neg, ofReal_one, zero_mul]
  ring

theorem sin_leftEdge (t : ℝ) :
    sin (π * leftEdge t / 2) = -((Real.cosh (π * t / 2) : ℂ)) := by
  rw [halfPi_leftEdge, sin_add_mul_I]
  rw [← ofReal_sin, ← ofReal_cos, ← ofReal_cosh, ← ofReal_sinh]
  rw [Real.sin_neg, Real.cos_neg, Real.sin_pi_div_two, Real.cos_pi_div_two]
  simp only [ofReal_neg, ofReal_one, ofReal_zero, zero_mul, add_zero, neg_one_mul]

theorem cos_leftEdge_ne_zero {t : ℝ} (ht : t ≠ 0) : cos (π * leftEdge t / 2) ≠ 0 := by
  rw [cos_leftEdge]
  have hy : Real.sinh (π * t / 2) ≠ 0 :=
    (Real.sinh_eq_zero.not).mpr (div_ne_zero (mul_ne_zero Real.pi_ne_zero ht) two_ne_zero)
  exact mul_ne_zero I_ne_zero (ofReal_ne_zero.mpr hy)

/-- On `Re = -1`, off the real axis, the cosine factor is a hyperbolic cotangent. -/
theorem tan_leftEdge {t : ℝ} (ht : t ≠ 0) :
    tan (π * leftEdge t / 2) =
      I * ((Real.cosh (π * t / 2) : ℂ) / (Real.sinh (π * t / 2) : ℂ)) := by
  rw [tan_eq_sin_div_cos, sin_leftEdge, cos_leftEdge]
  have hs : (Real.sinh (π * t / 2) : ℂ) ≠ 0 := by
    rw [ofReal_ne_zero]
    exact (Real.sinh_eq_zero.not).mpr
      (div_ne_zero (mul_ne_zero Real.pi_ne_zero ht) two_ne_zero)
  field_simp [hs, I_ne_zero]
  rw [I_sq, mul_neg_one]

theorem Gamma_leftEdge_ne_zero {t : ℝ} (ht : t ≠ 0) : Gamma (leftEdge t) ≠ 0 :=
  Gamma_ne_zero (leftEdge_ne_negNat ht)

theorem riemannZeta_leftEdge_ne_zero {t : ℝ} (ht : t ≠ 0) : riemannZeta (leftEdge t) ≠ 0 := by
  intro hz
  have hfe := riemannZeta_one_sub (leftEdge_ne_negNat ht) (leftEdge_ne_one ht)
  rw [hz, mul_zero] at hfe
  have hre : (1 : ℝ) ≤ (1 - leftEdge t).re := by
    rw [one_sub_leftEdge]
    simp [sub_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  exact riemannZeta_ne_zero_of_one_le_re hre hfe

theorem logDeriv_cpow_neg (z : ℂ) :
    logDeriv (fun w => ofReal (2 * π) ^ (-w)) z = -log (ofReal (2 * π)) := by
  rw [logDeriv_apply]
  have hc : ofReal (2 * π) ≠ 0 := two_mul_pi_ne_zero
  have hpow : ofReal (2 * π) ^ (-z) ≠ 0 := cpow_leftEdge_ne_zero z
  have hderiv :=
    ((hasDerivAt_neg' z).const_cpow (c := ofReal (2 * π)) (Or.inl hc)).deriv
  -- `(c^(-z) * log c * -1) / c^(-z) = -log c`
  rw [hderiv, mul_assoc, mul_div_cancel_left₀ _ hpow, mul_neg_one]

theorem logDeriv_feCos (z : ℂ) :
    logDeriv (fun w => cos (π * w / 2)) z = -(π / 2) * tan (π * z / 2) := by
  have hcomp := logDeriv_comp (f := cos) (g := fun w : ℂ => π * w / 2) (x := z)
    (by fun_prop) (by fun_prop)
  simp only [Function.comp_def] at hcomp
  rw [hcomp, Complex.logDeriv_cos, Pi.neg_apply]
  have hderiv : deriv (fun w : ℂ => (π : ℂ) * w / 2) z = (π : ℂ) / 2 := by
    have hd := (((hasDerivAt_id z).const_mul (π : ℂ)).div_const (2 : ℂ)).deriv
    simp only [id] at hd
    rw [hd]
    ring
  rw [hderiv]
  ring

theorem differentiableAt_feFactor {t : ℝ} (ht : t ≠ 0) :
    DifferentiableAt ℂ feFactor (leftEdge t) := by
  have hΓ : DifferentiableAt ℂ Gamma (leftEdge t) :=
    differentiableAt_Gamma _ (leftEdge_ne_negNat ht)
  have hpow : DifferentiableAt ℂ (fun w : ℂ => ofReal (2 * π) ^ (-w)) (leftEdge t) :=
    (hasDerivAt_neg' _).differentiableAt.const_cpow (Or.inl two_mul_pi_ne_zero)
  have hcos : DifferentiableAt ℂ (fun w : ℂ => cos (π * w / 2)) (leftEdge t) := by
    fun_prop
  have hfun : feFactor = fun w => 2 * ofReal (2 * π) ^ (-w) * Gamma w * cos (π * w / 2) := rfl
  rw [hfun]
  exact (((differentiableAt_const _).mul hpow).mul hΓ).mul hcos

theorem logDeriv_feFactor {t : ℝ} (ht : t ≠ 0) :
    logDeriv feFactor (leftEdge t) =
      -log (ofReal (2 * π)) + digamma (leftEdge t) - (π / 2) * tan (π * leftEdge t / 2) := by
  set s := leftEdge t
  have h2 : (2 : ℂ) ≠ 0 := two_ne_zero
  have hpow : ofReal (2 * π) ^ (-s) ≠ 0 := cpow_leftEdge_ne_zero s
  have hΓ : Gamma s ≠ 0 := Gamma_leftEdge_ne_zero ht
  have hcos : cos (π * s / 2) ≠ 0 := cos_leftEdge_ne_zero ht
  have hdpow : DifferentiableAt ℂ (fun w : ℂ => ofReal (2 * π) ^ (-w)) s :=
    (hasDerivAt_neg' s).differentiableAt.const_cpow (Or.inl two_mul_pi_ne_zero)
  have hdΓ : DifferentiableAt ℂ Gamma s := differentiableAt_Gamma _ (leftEdge_ne_negNat ht)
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

/-- On `Re = -1`, off the real axis, `ζ′/ζ` splits into the reflected term, `log(2π)`,
digamma, and the tangent coming from the cosine factor. -/
theorem logDeriv_riemannZeta_leftEdge {t : ℝ} (ht : t ≠ 0) :
    logDeriv riemannZeta (leftEdge t) =
      -logDeriv riemannZeta (1 - leftEdge t) + log (ofReal (2 * π)) - digamma (leftEdge t) +
        (π / 2) * tan (π * leftEdge t / 2) := by
  set s := leftEdge t
  have hval : riemannZeta (1 - s) = feFactor s * riemannZeta s := by
    simpa [feFactor_eq] using
      riemannZeta_one_sub (leftEdge_ne_negNat ht) (leftEdge_ne_one ht)
  have hderivEq : deriv (fun z => riemannZeta (1 - z)) s =
      deriv (fun z => feFactor z * riemannZeta z) s :=
    (feFactor_eventuallyEq t ht).deriv_eq
  have hshift : logDeriv (fun z => riemannZeta (1 - z)) s =
      -logDeriv riemannZeta (1 - s) := by
    rw [logDeriv_apply]
    have hlin : DifferentiableAt ℂ (fun z : ℂ => 1 - z) s := by fun_prop
    have hd : deriv (fun z : ℂ => 1 - z) s = -1 := by
      have hsub := ((hasDerivAt_const s (1 : ℂ)).sub (hasDerivAt_id s)).deriv
      have hfun : (fun z : ℂ => 1 - z) = (fun _ : ℂ => (1 : ℂ)) - id := by
        ext z
        simp
      rw [hfun, hsub, zero_sub]
    have hcompFun : (fun z => riemannZeta (1 - z)) = riemannZeta ∘ (fun z : ℂ => 1 - z) := by
      ext z
      rfl
    have hcomp := deriv_comp (h₂ := riemannZeta) (h := fun z : ℂ => 1 - z) s
      (differentiableAt_riemannZeta (one_sub_leftEdge_ne_one t)) hlin
    rw [hcompFun, hcomp, hd, mul_neg_one, neg_div, logDeriv_apply]
  have hfac0 : feFactor s ≠ 0 := by
    unfold feFactor
    exact mul_ne_zero (mul_ne_zero (mul_ne_zero two_ne_zero (cpow_leftEdge_ne_zero s))
      (Gamma_leftEdge_ne_zero ht)) (cos_leftEdge_ne_zero ht)
  have hprod : logDeriv (fun z => feFactor z * riemannZeta z) s =
      logDeriv feFactor s + logDeriv riemannZeta s :=
    logDeriv_mul s hfac0 (riemannZeta_leftEdge_ne_zero ht) (differentiableAt_feFactor ht)
      (differentiableAt_riemannZeta (leftEdge_ne_one ht))
  have hlogEq : logDeriv (fun z => riemannZeta (1 - z)) s =
      logDeriv (fun z => feFactor z * riemannZeta z) s := by
    simp only [logDeriv_apply, hderivEq, hval]
  have hsum : -logDeriv riemannZeta (1 - s) =
      logDeriv feFactor s + logDeriv riemannZeta s := by
    rw [← hshift, hlogEq, hprod]
  rw [logDeriv_feFactor ht] at hsum
  have hsolve : logDeriv riemannZeta s =
      -logDeriv riemannZeta (1 - s) -
        (-log (ofReal (2 * π)) + digamma s - (π / 2) * tan (π * s / 2)) := by
    rw [eq_sub_iff_add_eq, add_comm]
    exact hsum.symm
  rw [hsolve]
  ring

/-- `|cosh / sinh|` decreases as the positive argument grows. -/
theorem cosh_div_sinh_antitoneOn {a b : ℝ} (hb : 0 < b) (hab : b ≤ a) :
    Real.cosh a / Real.sinh a ≤ Real.cosh b / Real.sinh b := by
  have ha : 0 < a := hb.trans_le hab
  have hsa : 0 < Real.sinh a := Real.sinh_pos_iff.mpr ha
  have hsb : 0 < Real.sinh b := Real.sinh_pos_iff.mpr hb
  rw [div_le_div_iff₀ hsa hsb]
  have hs : 0 ≤ Real.sinh a * Real.cosh b - Real.cosh a * Real.sinh b := by
    rw [← Real.sinh_sub]
    exact Real.sinh_nonneg_iff.mpr (sub_nonneg.mpr hab)
  linarith

theorem abs_cosh_div_sinh (x : ℝ) :
    |Real.cosh x / Real.sinh x| = Real.cosh |x| / Real.sinh |x| := by
  rw [abs_div, abs_of_pos (Real.cosh_pos x), Real.abs_sinh, ← Real.cosh_abs]

theorem norm_tan_leftEdge {t : ℝ} (ht : t ≠ 0) :
    ‖tan (π * leftEdge t / 2)‖ = |Real.cosh (π * t / 2) / Real.sinh (π * t / 2)| := by
  rw [tan_leftEdge ht, norm_mul, norm_I, one_mul, norm_div, norm_real, norm_real,
    Real.norm_eq_abs, Real.norm_eq_abs, abs_div]

/-- For `|t| ≥ 1` the trigonometric term in the differentiated functional equation is bounded. -/
theorem norm_trigTerm_leftEdge {t : ℝ} (ht : 1 ≤ |t|) :
    ‖(π / 2) * tan (π * leftEdge t / 2)‖ ≤
      (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
  have ht0 : t ≠ 0 := by
    rintro rfl
    norm_num [abs_zero] at ht
  have hπ : 0 < π / 2 := div_pos Real.pi_pos two_pos
  have hcoe : (π : ℂ) / 2 = ↑(π / 2) := by
    rw [← ofReal_ofNat 2, ← ofReal_div]
  rw [hcoe, norm_mul, norm_real, Real.norm_eq_abs, abs_of_pos hπ]
  refine mul_le_mul_of_nonneg_left ?_ hπ.le
  rw [norm_tan_leftEdge ht0, abs_cosh_div_sinh]
  have hord : π / 2 ≤ |π * t / 2| := by
    calc
      π / 2 = π * 1 / 2 := by ring
      _ ≤ π * |t| / 2 := by gcongr
      _ = |π * t / 2| := by
        rw [abs_div, abs_mul, abs_of_pos Real.pi_pos, abs_of_pos (two_pos : (0 : ℝ) < 2)]
  exact cosh_div_sinh_antitoneOn hπ hord

end Rebuild.FunctionalLogDeriv

#print axioms Rebuild.FunctionalLogDeriv.logDeriv_riemannZeta_leftEdge
#print axioms Rebuild.FunctionalLogDeriv.tan_leftEdge
#print axioms Rebuild.FunctionalLogDeriv.norm_trigTerm_leftEdge
#print axioms Rebuild.FunctionalLogDeriv.riemannZeta_leftEdge_ne_zero

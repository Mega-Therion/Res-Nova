import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# The left vertical line `Re = -1`, split by the completed functional equation

Mathlib's completed zeta satisfies `Λ(1 - s) = Λ(s)`. Differentiating on the line
`s = -1 + it` gives

`Λ′/Λ(-1 + it) = -Λ′/Λ(2 - it)`.

Off the poles of `Gammaℝ`, `Λ′/Λ = ζ′/ζ + Gammaℝ′/Gammaℝ`, and

`Gammaℝ′/Gammaℝ(s) = -(log π)/2 + ψ(s/2)/2`.

The arithmetic piece on the left is therefore the reflected logarithmic derivative on
`Re = 2`, and the rest is the archimedean summand

`log π - ψ(s/2)/2 - ψ((1 - s)/2)/2`.

That is a sum of two digammas, at `-1/2 + it/2` and at `1 - it/2`. The archimedean
density in the explicit formula is the real part of one digamma at `1/4 + it/2`.
This file does not equate those normalizations, does not sum zeros, and does not
prove the Riemann hypothesis.
-/

open Complex Filter intervalIntegral
open scoped Interval Topology

namespace Rebuild.LeftVerticalTerm

/-- The left vertical line `Re = -1`. -/
def leftEdge (t : ℝ) : ℂ :=
  -1 + (t : ℂ) * I

theorem leftEdge_re (t : ℝ) : (leftEdge t).re = -1 := by
  simp [leftEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, neg_re]

theorem one_sub_leftEdge (t : ℝ) : 1 - leftEdge t = 2 - (t : ℂ) * I := by
  simp only [leftEdge]
  ring

theorem one_sub_leftEdge_re (t : ℝ) : (1 - leftEdge t).re = 2 := by
  rw [one_sub_leftEdge]
  simp [sub_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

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

/-- `Gammaℝ` has no zero on `Re = -1`: its zeros are the nonpositive even integers. -/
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

/-- `Λ` does not vanish on the reflected line `Re = 2`. -/
theorem completed_ne_zero_reflected (t : ℝ) : completedRiemannZeta (1 - leftEdge t) ≠ 0 := by
  have hs0 := one_sub_leftEdge_ne_zero t
  have hΓ := gammaR_ne_zero_reflected t
  have hζ : riemannZeta (1 - leftEdge t) ≠ 0 :=
    riemannZeta_ne_zero_of_one_le_re (by rw [one_sub_leftEdge_re]; norm_num)
  rw [completed_eq_zeta_mul_gammaR hs0 hΓ]
  exact mul_ne_zero hζ hΓ

theorem completed_ne_zero_left (t : ℝ) : completedRiemannZeta (leftEdge t) ≠ 0 := by
  rw [← completedRiemannZeta_one_sub (leftEdge t)]
  exact completed_ne_zero_reflected t

/-- The line `Re = -1` is free of zeros of `ζ`, including the point `-1`. -/
theorem riemannZeta_left_ne_zero (t : ℝ) : riemannZeta (leftEdge t) ≠ 0 := by
  intro hζ
  have hΛ : completedRiemannZeta (leftEdge t) = 0 := by
    rw [completed_eq_zeta_mul_gammaR (leftEdge_ne_zero t) (gammaR_ne_zero_left t), hζ, zero_mul]
  exact completed_ne_zero_left t hΛ

theorem riemannZeta_neg_one_ne_zero : riemannZeta (-1) ≠ 0 := by
  simpa [leftEdge] using riemannZeta_left_ne_zero 0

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

theorem logDeriv_piPow {s : ℂ} :
    logDeriv (fun z : ℂ => (Real.pi : ℂ) ^ (-z / 2)) s = -Complex.log (Real.pi : ℂ) / 2 := by
  have hπ : (Real.pi : ℂ) ≠ 0 := ofReal_ne_zero.mpr Real.pi_ne_zero
  have hf : HasDerivAt (fun z : ℂ => -z / 2) ((-1 : ℂ) / 2) s :=
    (hasDerivAt_id s).neg.div_const 2
  have hpow : HasDerivAt (fun z : ℂ => (Real.pi : ℂ) ^ (-z / 2))
      ((Real.pi : ℂ) ^ (-s / 2) * Complex.log (Real.pi : ℂ) * ((-1 : ℂ) / 2)) s :=
    hf.const_cpow (Or.inl hπ)
  rw [logDeriv_apply, hpow.deriv]
  have hne : (Real.pi : ℂ) ^ (-s / 2) ≠ 0 := cpow_ne_zero_iff.mpr (Or.inl hπ)
  rw [mul_assoc, mul_div_cancel_left₀ _ hne]
  ring

theorem logDeriv_gamma_half {s : ℂ} (hΓ : Gammaℝ s ≠ 0) :
    logDeriv (fun z : ℂ => Gamma (z / 2)) s = digamma (s / 2) / 2 := by
  have hhalf : ∀ m : ℕ, s / 2 ≠ -(m : ℂ) := s_div_two_ne_neg_nat hΓ
  have hG : Gamma (s / 2) ≠ 0 := gamma_half_ne_zero hΓ
  have hdiv : deriv (fun z : ℂ => z / 2) s = 1 / 2 :=
    ((hasDerivAt_id s).div_const (2 : ℂ)).deriv
  rw [logDeriv_apply, digamma_def, logDeriv_apply]
  have hcomp : deriv (Gamma ∘ fun z : ℂ => z / 2) s =
      deriv Gamma (s / 2) * deriv (fun z : ℂ => z / 2) s :=
    deriv_comp s (differentiableAt_Gamma (s / 2) hhalf) (differentiableAt_id.div_const 2)
  rw [show deriv (fun z : ℂ => Gamma (z / 2)) s =
      deriv (Gamma ∘ fun z : ℂ => z / 2) s by rfl, hcomp, hdiv]
  field_simp [hG]

theorem logDeriv_Gammaℝ {s : ℂ} (hΓ : Gammaℝ s ≠ 0) :
    logDeriv Gammaℝ s = -Complex.log (Real.pi : ℂ) / 2 + digamma (s / 2) / 2 := by
  have hπ : (Real.pi : ℂ) ≠ 0 := ofReal_ne_zero.mpr Real.pi_ne_zero
  have hπne : (Real.pi : ℂ) ^ (-s / 2) ≠ 0 := cpow_ne_zero_iff.mpr (Or.inl hπ)
  have hGne : Gamma (s / 2) ≠ 0 := gamma_half_ne_zero hΓ
  have hf : HasDerivAt (fun z : ℂ => -z / 2) ((-1 : ℂ) / 2) s :=
    (hasDerivAt_id s).neg.div_const 2
  have hdπ : DifferentiableAt ℂ (fun z : ℂ => (Real.pi : ℂ) ^ (-z / 2)) s :=
    (hf.const_cpow (Or.inl hπ)).differentiableAt
  have hdG : DifferentiableAt ℂ (fun z : ℂ => Gamma (z / 2)) s :=
    (differentiableAt_Gamma (s / 2) (s_div_two_ne_neg_nat hΓ)).comp s
      (differentiableAt_id.div_const 2)
  unfold Gammaℝ
  rw [logDeriv_mul s hπne hGne hdπ hdG, logDeriv_piPow, logDeriv_gamma_half hΓ]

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

/-- Differentiation of `Λ(1 - s) = Λ(s)` on this line. -/
theorem logDeriv_completed_reflect (t : ℝ) :
    logDeriv completedRiemannZeta (leftEdge t) =
      -logDeriv completedRiemannZeta (1 - leftEdge t) := by
  set s := leftEdge t
  have hfe : (fun z => completedRiemannZeta (1 - z)) =ᶠ[nhds s] completedRiemannZeta :=
    Eventually.of_forall fun z => completedRiemannZeta_one_sub z
  have hderivEq : deriv (fun z => completedRiemannZeta (1 - z)) s =
      deriv completedRiemannZeta s := hfe.deriv_eq
  have hfunLin : (fun z : ℂ => 1 - z) = (fun _ : ℂ => (1 : ℂ)) - id := by
    ext z
    simp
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

/-- Archimedean summand on `Re = -1`: the two `Gammaℝ` logarithmic derivatives. -/
noncomputable def archimedeanSummand (t : ℝ) : ℂ :=
  -logDeriv Gammaℝ (leftEdge t) - logDeriv Gammaℝ (1 - leftEdge t)

/-- `ζ′/ζ` on `Re = -1` is the reflected value on `Re = 2`, plus the archimedean summand. -/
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

/-- The same summand, written with digamma at `s/2` and at `(1 - s)/2`. -/
theorem archimedeanSummand_eq (t : ℝ) :
    archimedeanSummand t =
      Complex.log (Real.pi : ℂ) - digamma (leftEdge t / 2) / 2 -
        digamma ((1 - leftEdge t) / 2) / 2 := by
  unfold archimedeanSummand
  rw [logDeriv_Gammaℝ (gammaR_ne_zero_left t), logDeriv_Gammaℝ (gammaR_ne_zero_reflected t)]
  ring

/-- The reflected point is the line `Re = 2` at height `-t`. -/
theorem reflected_eq_neg_height (t : ℝ) : 1 - leftEdge t = 2 + (-(t : ℂ)) * I := by
  rw [one_sub_leftEdge, sub_eq_add_neg, neg_mul]

/-- An interval integral of `φ · ζ′/ζ` on `Re = -1` splits into the reflected term and
the archimedean summand. Both hypotheses hold automatically when `φ` makes the
integrands interval-integrable; otherwise the integral is not given the junk value of
a sum of non-integrable pieces. -/
theorem intervalIntegral_left {φ : ℝ → ℂ} {a b : ℝ}
    (hRefl : IntervalIntegrable (fun t => φ t * -logDeriv riemannZeta (1 - leftEdge t))
      MeasureTheory.volume a b)
    (hArch : IntervalIntegrable (fun t => φ t * archimedeanSummand t) MeasureTheory.volume a b) :
    ∫ t in a..b, φ t * logDeriv riemannZeta (leftEdge t) =
      (∫ t in a..b, φ t * -logDeriv riemannZeta (1 - leftEdge t)) +
        ∫ t in a..b, φ t * archimedeanSummand t := by
  have hpt : ∀ t : ℝ, φ t * logDeriv riemannZeta (leftEdge t) =
      φ t * -logDeriv riemannZeta (1 - leftEdge t) + φ t * archimedeanSummand t := by
    intro t
    rw [logDeriv_riemannZeta_left]
    ring
  rw [intervalIntegral.integral_congr (fun t _ => hpt t)]
  exact intervalIntegral.integral_add hRefl hArch

end Rebuild.LeftVerticalTerm

#print axioms Rebuild.LeftVerticalTerm.gammaR_ne_zero_left
#print axioms Rebuild.LeftVerticalTerm.riemannZeta_left_ne_zero
#print axioms Rebuild.LeftVerticalTerm.riemannZeta_neg_one_ne_zero
#print axioms Rebuild.LeftVerticalTerm.logDeriv_completed_reflect
#print axioms Rebuild.LeftVerticalTerm.logDeriv_riemannZeta_left
#print axioms Rebuild.LeftVerticalTerm.archimedeanSummand_eq
#print axioms Rebuild.LeftVerticalTerm.intervalIntegral_left

import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

/-!
# Digamma reflection

Differentiating `Γ(z) Γ(1 - z) = π / sin(π z)` gives

`ψ(1 - z) - ψ(z) = π cot(π z)`

off the poles. The archimedean summand on `Re = -1` is a pair of digammas, and this is the
reflection identity for that pair. It does not bound `ζ′/ζ` for `0 < Re < 1`, and it does not
prove the Riemann hypothesis.
-/

open Complex

namespace Rebuild.DigammaReflect

theorem logDeriv_Gamma_one_sub {z : ℂ} (hΓ : Gamma (1 - z) ≠ 0) :
    logDeriv (fun w : ℂ => Gamma (1 - w)) z = -digamma (1 - z) := by
  have hpole : ∀ m : ℕ, 1 - z ≠ -(m : ℂ) := by
    intro m hm
    apply hΓ
    rw [hm, Complex.Gamma_neg_nat_eq_zero]
  have hlin : HasDerivAt (fun w : ℂ => 1 - w) (-1) z := by
    have hfun : (fun w : ℂ => 1 - w) = (fun _ : ℂ => (1 : ℂ)) - _root_.id := by
      ext w
      simp
    rw [hfun, show (-1 : ℂ) = 0 - 1 by ring]
    exact (hasDerivAt_const z (1 : ℂ)).sub (hasDerivAt_id z)
  rw [logDeriv_apply, digamma_def, logDeriv_apply]
  have hcomp : deriv (Gamma ∘ fun w : ℂ => 1 - w) z =
      deriv Gamma (1 - z) * deriv (fun w : ℂ => 1 - w) z :=
    deriv_comp z (differentiableAt_Gamma (1 - z) hpole) hlin.differentiableAt
  rw [show deriv (fun w : ℂ => Gamma (1 - w)) z =
      deriv (Gamma ∘ fun w : ℂ => 1 - w) z by rfl, hcomp, hlin.deriv]
  field_simp [hΓ]

theorem logDeriv_sin_pi {z : ℂ} (hs : sin ((Real.pi : ℂ) * z) ≠ 0) :
    logDeriv (fun w : ℂ => sin ((Real.pi : ℂ) * w)) z =
      (Real.pi : ℂ) * cot ((Real.pi : ℂ) * z) := by
  have hlin : HasDerivAt (fun w : ℂ => (Real.pi : ℂ) * w) (Real.pi : ℂ) z := by
    simpa using (hasDerivAt_id z).const_mul (Real.pi : ℂ)
  rw [logDeriv_apply]
  have hcomp : deriv (Complex.sin ∘ fun w : ℂ => (Real.pi : ℂ) * w) z =
      deriv Complex.sin ((Real.pi : ℂ) * z) * deriv (fun w : ℂ => (Real.pi : ℂ) * w) z :=
    deriv_comp z differentiableAt_sin hlin.differentiableAt
  rw [show deriv (fun w : ℂ => sin ((Real.pi : ℂ) * w)) z =
      deriv (Complex.sin ∘ fun w : ℂ => (Real.pi : ℂ) * w) z by rfl, hcomp, hlin.deriv,
    Complex.deriv_sin, Complex.cot]
  field_simp [hs]

/-- `ψ(1 - z) - ψ(z) = π cot(π z)`, off the poles of either factor. -/
theorem digamma_one_sub {z : ℂ}
    (hz : Gamma z ≠ 0) (hz1 : Gamma (1 - z) ≠ 0) (hs : sin ((Real.pi : ℂ) * z) ≠ 0) :
    digamma (1 - z) - digamma z = (Real.pi : ℂ) * cot ((Real.pi : ℂ) * z) := by
  have hfun : (fun w : ℂ => Gamma w * Gamma (1 - w)) =
      fun w => (Real.pi : ℂ) / sin ((Real.pi : ℂ) * w) := by
    ext w
    exact Gamma_mul_Gamma_one_sub w
  have hpole : ∀ m : ℕ, z ≠ -(m : ℂ) := by
    intro m hm
    apply hz
    rw [hm, Complex.Gamma_neg_nat_eq_zero]
  have hpole1 : ∀ m : ℕ, 1 - z ≠ -(m : ℂ) := by
    intro m hm
    apply hz1
    rw [hm, Complex.Gamma_neg_nat_eq_zero]
  have hdG : DifferentiableAt ℂ Gamma z := differentiableAt_Gamma z hpole
  have hdG1 : DifferentiableAt ℂ (fun w : ℂ => Gamma (1 - w)) z := by
    have hlin : HasDerivAt (fun w : ℂ => 1 - w) (-1) z := by
      have hfun' : (fun w : ℂ => 1 - w) = (fun _ : ℂ => (1 : ℂ)) - _root_.id := by
        ext w; simp
      rw [hfun', show (-1 : ℂ) = 0 - 1 by ring]
      exact (hasDerivAt_const z (1 : ℂ)).sub (hasDerivAt_id z)
    exact (differentiableAt_Gamma (1 - z) hpole1).comp z hlin.differentiableAt
  have hleft : logDeriv (fun w : ℂ => Gamma w * Gamma (1 - w)) z =
      digamma z - digamma (1 - z) := by
    rw [logDeriv_mul z hz hz1 hdG hdG1, logDeriv_Gamma_one_sub hz1, digamma_def]
    ring
  have hπ : (Real.pi : ℂ) ≠ 0 := ofReal_ne_zero.mpr Real.pi_ne_zero
  have hdπ : DifferentiableAt ℂ (fun _ : ℂ => (Real.pi : ℂ)) z := differentiableAt_const _
  have hds : DifferentiableAt ℂ (fun w : ℂ => sin ((Real.pi : ℂ) * w)) z := by
    have hlin : HasDerivAt (fun w : ℂ => (Real.pi : ℂ) * w) (Real.pi : ℂ) z := by
      simpa using (hasDerivAt_id z).const_mul (Real.pi : ℂ)
    exact differentiableAt_sin.comp z hlin.differentiableAt
  have hconst : logDeriv (fun _ : ℂ => (Real.pi : ℂ)) z = 0 := by
    simp [logDeriv_const]
  have hright : logDeriv (fun w : ℂ => (Real.pi : ℂ) / sin ((Real.pi : ℂ) * w)) z =
      -((Real.pi : ℂ) * cot ((Real.pi : ℂ) * z)) := by
    rw [logDeriv_div z hπ hs hdπ hds, hconst, logDeriv_sin_pi hs]
    ring
  have hsame : digamma z - digamma (1 - z) = -((Real.pi : ℂ) * cot ((Real.pi : ℂ) * z)) := by
    rw [← hleft, hfun, hright]
  rw [← neg_sub]
  simpa using congrArg Neg.neg hsame

#print axioms Rebuild.DigammaReflect.digamma_one_sub

end Rebuild.DigammaReflect

import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Pow.Complex
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# The entire function with the non-trivial zeros

`completedRiemannZeta₀` is entire, but it differs from `Λ` by `1/s + 1/(1-s)`, so its zeros
are not the zeros of `ζ`. The function

`ξ(s) = s (s - 1) Λ₀(s) + 1`

is entire, equals `s (s - 1) Λ(s)` off `{0, 1}`, and takes the value `1` at both `0` and `1`.
Off the poles of `Gammaℝ` and off `{0, 1}`,

`ξ′/ξ(s) = 1/s + 1/(s-1) + ζ′/ζ(s) - (log π)/2 + ψ(s/2)/2`.

A zero of `ζ` at such a point is a zero of `ξ`, and conversely. This file does not integrate
`ξ′/ξ`, does not sum those zeros, and does not prove the Riemann hypothesis.
-/

open Complex Filter
open scoped Topology

namespace Rebuild.EntireXi

/-- `ξ(s) = s(s-1)Λ₀(s) + 1`. -/
noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem riemannXi_zero : riemannXi 0 = 1 := by
  simp [riemannXi]

theorem riemannXi_one : riemannXi 1 = 1 := by
  simp [riemannXi]

/-- Off `{0, 1}`, `ξ(s) = s(s-1)Λ(s)`. -/
theorem riemannXi_eq_mul_completed {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1) :
    riemannXi s = s * (s - 1) * completedRiemannZeta s := by
  rw [riemannXi, completedRiemannZeta_eq]
  have hs1' : s - 1 ≠ 0 := sub_ne_zero.mpr hs1
  have hA : s * (s - 1) * (1 / s) = s - 1 := by
    calc
      s * (s - 1) * (1 / s) = (s * (1 / s)) * (s - 1) := by ring
      _ = (s * s⁻¹) * (s - 1) := by rw [one_div]
      _ = 1 * (s - 1) := by rw [mul_inv_cancel₀ hs0]
      _ = s - 1 := by ring
  have hB : s * (s - 1) * (1 / (1 - s)) = -s := by
    calc
      s * (s - 1) * (1 / (1 - s)) = s * ((s - 1) / (1 - s)) := by ring
      _ = s * ((s - 1) / -(s - 1)) := by
        congr 1
        rw [show (1 - s : ℂ) = -(s - 1) by ring]
      _ = s * -((s - 1) / (s - 1)) := by rw [div_neg]
      _ = s * -1 := by rw [div_self hs1']
      _ = -s := by ring
  have hdist :
      s * (s - 1) * (completedRiemannZeta₀ s - 1 / s - 1 / (1 - s)) =
        s * (s - 1) * completedRiemannZeta₀ s -
          s * (s - 1) * (1 / s) -
          s * (s - 1) * (1 / (1 - s)) := by ring
  rw [hdist, hA, hB]
  ring

theorem riemannXi_eventually_eq_mul {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1) :
    riemannXi =ᶠ[𝓝 s] fun z => z * (z - 1) * completedRiemannZeta z := by
  filter_upwards [isOpen_ne.mem_nhds hs0, isOpen_ne.mem_nhds hs1] with z hz0 hz1
  exact riemannXi_eq_mul_completed hz0 hz1

theorem riemannXi_ne_zero_of_completed {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΛ : completedRiemannZeta s ≠ 0) : riemannXi s ≠ 0 := by
  rw [riemannXi_eq_mul_completed hs0 hs1]
  exact mul_ne_zero (mul_ne_zero hs0 (sub_ne_zero.mpr hs1)) hΛ

/-- Where `Λ(s) ≠ 0` and `s ∉ {0, 1}`, `ξ′/ξ = 1/s + 1/(s-1) + Λ′/Λ`. -/
theorem logDeriv_riemannXi {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΛ : completedRiemannZeta s ≠ 0) :
    logDeriv riemannXi s =
      1 / s + 1 / (s - 1) + logDeriv completedRiemannZeta s := by
  have hval := riemannXi_eq_mul_completed hs0 hs1
  have hder := (riemannXi_eventually_eq_mul hs0 hs1).deriv_eq
  rw [logDeriv_apply, hder, hval]
  have hpoly : s * (s - 1) ≠ 0 := mul_ne_zero hs0 (sub_ne_zero.mpr hs1)
  have hdpoly : DifferentiableAt ℂ (fun z : ℂ => z * (z - 1)) s :=
    differentiableAt_id.mul (differentiableAt_id.sub_const 1)
  have hdΛ : DifferentiableAt ℂ completedRiemannZeta s :=
    differentiableAt_completedZeta hs0 hs1
  rw [show deriv (fun z => z * (z - 1) * completedRiemannZeta z) s /
        (s * (s - 1) * completedRiemannZeta s) =
        logDeriv (fun z => (z * (z - 1)) * completedRiemannZeta z) s by rfl]
  rw [logDeriv_mul s hpoly hΛ hdpoly hdΛ]
  have hid : logDeriv (fun z : ℂ => z) s = 1 / s := by
    simpa using logDeriv_id' (x := s)
  have hshift : logDeriv (fun z : ℂ => z - 1) s = 1 / (s - 1) := by
    rw [logDeriv_apply]
    have hd : deriv (fun z : ℂ => z - 1) s = 1 :=
      ((hasDerivAt_id s).sub_const (1 : ℂ)).deriv
    rw [hd]
  have hsplit : logDeriv (fun z : ℂ => z * (z - 1)) s =
      logDeriv (fun z : ℂ => z) s + logDeriv (fun z : ℂ => z - 1) s :=
    logDeriv_mul s hs0 (sub_ne_zero.mpr hs1) differentiableAt_id
      (differentiableAt_id.sub_const 1)
  rw [hsplit, hid, hshift]

/-- `Gammaℝ s ≠ 0` forces `Γ(s/2) ≠ 0`, hence `s/2` is not a non-positive integer. -/
theorem gamma_half_ne_zero {s : ℂ} (hΓ : Gammaℝ s ≠ 0) : Gamma (s / 2) ≠ 0 := by
  rw [Gammaℝ_def] at hΓ
  exact (mul_ne_zero_iff.mp hΓ).2

theorem s_div_two_ne_neg_nat {s : ℂ} (hΓ : Gammaℝ s ≠ 0) (m : ℕ) : s / 2 ≠ -(m : ℂ) := by
  intro hm
  apply hΓ
  rw [Gammaℝ_def, hm, Complex.Gamma_neg_nat_eq_zero, mul_zero]

theorem differentiableAt_Gammaℝ {s : ℂ} (hΓ : Gammaℝ s ≠ 0) :
    DifferentiableAt ℂ Gammaℝ s := by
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

/-- `π^{-s/2}` contributes `-(log π)/2`. -/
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

/-- The chain rule turns `Γ(s/2)` into `ψ(s/2) / 2`. -/
theorem logDeriv_gamma_half {s : ℂ} (hΓ : Gammaℝ s ≠ 0) :
    logDeriv (fun z : ℂ => Gamma (z / 2)) s = digamma (s / 2) / 2 := by
  have hhalf : ∀ m : ℕ, s / 2 ≠ -(m : ℂ) := s_div_two_ne_neg_nat hΓ
  have hG : Gamma (s / 2) ≠ 0 := gamma_half_ne_zero hΓ
  have hdiv : deriv (fun z : ℂ => z / 2) s = 1 / 2 :=
    ((hasDerivAt_id s).div_const (2 : ℂ)).deriv
  rw [logDeriv_apply, digamma_def, logDeriv_apply]
  have hcomp : deriv (Gamma ∘ fun z : ℂ => z / 2) s =
      deriv Gamma (s / 2) * deriv (fun z : ℂ => z / 2) s :=
    deriv_comp s (differentiableAt_Gamma (s / 2) hhalf)
      (differentiableAt_id.div_const 2)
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

theorem completed_eq_zeta_mul_gammaR {s : ℂ} (hs0 : s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    completedRiemannZeta s = riemannZeta s * Gammaℝ s := by
  rw [riemannZeta_def_of_ne_zero hs0, div_mul_cancel₀ _ hΓ]

/-- `Λ′/Λ = ζ′/ζ + Gammaℝ′/Gammaℝ` off `{0, 1}` and the poles of `Gammaℝ`. -/
theorem logDeriv_completed_eq {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΛ : completedRiemannZeta s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    logDeriv completedRiemannZeta s =
      logDeriv riemannZeta s + logDeriv Gammaℝ s := by
  have hquot : (fun z => completedRiemannZeta z / Gammaℝ z) =ᶠ[𝓝 s] riemannZeta := by
    filter_upwards [isOpen_ne.mem_nhds hs0] with z hz
    exact (riemannZeta_def_of_ne_zero hz).symm
  have hder := hquot.deriv_eq
  have hval : completedRiemannZeta s / Gammaℝ s = riemannZeta s :=
    (riemannZeta_def_of_ne_zero hs0).symm
  have hsame : logDeriv (fun z => completedRiemannZeta z / Gammaℝ z) s =
      logDeriv riemannZeta s := by
    rw [logDeriv_apply, logDeriv_apply, hder, hval]
  have hsub : logDeriv (fun z => completedRiemannZeta z / Gammaℝ z) s =
      logDeriv completedRiemannZeta s - logDeriv Gammaℝ s :=
    logDeriv_div s hΛ hΓ (differentiableAt_completedZeta hs0 hs1)
      (differentiableAt_Gammaℝ hΓ)
  have hdiff : logDeriv riemannZeta s =
      logDeriv completedRiemannZeta s - logDeriv Gammaℝ s := hsame.symm.trans hsub
  exact (sub_eq_iff_eq_add.mp hdiff.symm)

theorem logDeriv_riemannXi_expand {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΛ : completedRiemannZeta s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    logDeriv riemannXi s =
      1 / s + 1 / (s - 1) + logDeriv riemannZeta s -
        Complex.log (Real.pi : ℂ) / 2 + digamma (s / 2) / 2 := by
  rw [logDeriv_riemannXi hs0 hs1 hΛ, logDeriv_completed_eq hs0 hs1 hΛ hΓ,
    logDeriv_Gammaℝ hΓ]
  ring

theorem riemannXi_eq_zero_of_riemannZeta {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΓ : Gammaℝ s ≠ 0) (hζ : riemannZeta s = 0) : riemannXi s = 0 := by
  rw [riemannXi_eq_mul_completed hs0 hs1, completed_eq_zeta_mul_gammaR hs0 hΓ, hζ]
  ring

theorem riemannZeta_eq_zero_of_riemannXi {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΓ : Gammaℝ s ≠ 0) (hξ : riemannXi s = 0) : riemannZeta s = 0 := by
  rw [riemannXi_eq_mul_completed hs0 hs1, completed_eq_zeta_mul_gammaR hs0 hΓ] at hξ
  have hprod : (s * (s - 1)) * (riemannZeta s * Gammaℝ s) = 0 := by
    simpa [mul_assoc] using hξ
  rcases mul_eq_zero.mp hprod with hpoly | hfac
  · exact absurd hpoly (mul_ne_zero hs0 (sub_ne_zero.mpr hs1))
  · rcases mul_eq_zero.mp hfac with hζ | hG
    · exact hζ
    · exact absurd hG hΓ

end Rebuild.EntireXi

#print axioms Rebuild.EntireXi.differentiable_riemannXi
#print axioms Rebuild.EntireXi.riemannXi_eq_mul_completed
#print axioms Rebuild.EntireXi.logDeriv_riemannXi
#print axioms Rebuild.EntireXi.logDeriv_Gammaℝ
#print axioms Rebuild.EntireXi.logDeriv_completed_eq
#print axioms Rebuild.EntireXi.logDeriv_riemannXi_expand
#print axioms Rebuild.EntireXi.riemannXi_eq_zero_of_riemannZeta
#print axioms Rebuild.EntireXi.riemannZeta_eq_zero_of_riemannXi

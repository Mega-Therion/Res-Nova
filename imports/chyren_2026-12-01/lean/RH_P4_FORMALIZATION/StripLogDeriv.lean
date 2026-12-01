import Mathlib.Analysis.Analytic.Basic
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Topology.Order.Compact

/-!
# A finite bound for `ξ′/ξ` across one good height

At a height `T` where `σ ∈ [-1, 2]` misses the pole and the zeros of `ζ`, the same
segment misses the zeros of `ξ`. The logarithmic derivative is continuous on that
compact segment, so its norm attains a finite maximum.

The maximum depends on `T`. It is not uniform in the height, it is not a decay
rate, and it does not prove the Riemann hypothesis.
-/

open Complex Set

namespace Rebuild.StripLogDeriv

noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem analyticOnNhd_riemannXi (s : Set ℂ) : AnalyticOnNhd ℂ riemannXi s :=
  fun z _ => differentiable_riemannXi.analyticAt z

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
        s * (s - 1) * completedRiemannZeta₀ s - s * (s - 1) * (1 / s) -
          s * (s - 1) * (1 / (1 - s)) := by ring
  rw [hdist, hA, hB]
  ring

theorem completed_eq_zeta_mul_gammaR {s : ℂ} (hs0 : s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    completedRiemannZeta s = riemannZeta s * Gammaℝ s := by
  rw [riemannZeta_def_of_ne_zero hs0, div_mul_cancel₀ _ hΓ]

theorem riemannXi_eq_zero_iff_zeta {z : ℂ} (hz0 : z ≠ 0) (hz1 : z ≠ 1) (hΓ : Gammaℝ z ≠ 0) :
    riemannXi z = 0 ↔ riemannZeta z = 0 := by
  constructor
  · intro hξ
    rw [riemannXi_eq_mul_completed hz0 hz1, completed_eq_zeta_mul_gammaR hz0 hΓ] at hξ
    have hprod : (z * (z - 1)) * (riemannZeta z * Gammaℝ z) = 0 := by simpa [mul_assoc] using hξ
    rcases mul_eq_zero.mp hprod with hpoly | hfac
    · exact absurd hpoly (mul_ne_zero hz0 (sub_ne_zero.mpr hz1))
    · rcases mul_eq_zero.mp hfac with hζ | hG
      · exact hζ
      · exact absurd hG hΓ
  · intro hζ
    rw [riemannXi_eq_mul_completed hz0 hz1, completed_eq_zeta_mul_gammaR hz0 hΓ, hζ]
    ring

def horizontalPoint (σ T : ℝ) : ℂ :=
  (σ : ℂ) + (T : ℂ) * I

def GoodHeight (T : ℝ) : Prop :=
  ∀ σ ∈ Icc (-1 : ℝ) 2, riemannZeta (horizontalPoint σ T) ≠ 0 ∧ horizontalPoint σ T ≠ 1

theorem goodHeight_ne_zero {T : ℝ} (hT : GoodHeight T) : T ≠ 0 := by
  intro h0
  have h := hT 1 (by simp [mem_Icc])
  simp [horizontalPoint, h0] at h

theorem gammaR_ne_zero_of_im {s : ℂ} (him : s.im ≠ 0) : Gammaℝ s ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  apply him
  rw [hn]
  simp

theorem riemannXi_ne_zero_of_goodHeight {σ T : ℝ} (hT : GoodHeight T) (hσ : σ ∈ Icc (-1 : ℝ) 2) :
    riemannXi (horizontalPoint σ T) ≠ 0 := by
  have hT0 : T ≠ 0 := goodHeight_ne_zero hT
  set s := horizontalPoint σ T
  have him : s.im = T := by simp [s, horizontalPoint, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]
  have hre : s.re = σ := by simp [s, horizontalPoint, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  have hs1 : s ≠ 1 := (hT σ hσ).2
  have hs0 : s ≠ 0 := by
    intro h0
    have : s.im = 0 := by rw [h0]; simp
    exact hT0 (him.symm.trans this)
  have hΓ : Gammaℝ s ≠ 0 := gammaR_ne_zero_of_im (him.trans_ne hT0)
  exact (riemannXi_eq_zero_iff_zeta hs0 hs1 hΓ).not.mpr (hT σ hσ).1

/-- On one good height, `‖ξ′/ξ‖` attains a finite maximum on `σ ∈ [-1, 2]`. -/
theorem exists_bound_logDeriv_riemannXi_goodHeight {T : ℝ} (hT : GoodHeight T) :
    ∃ M : ℝ, 0 ≤ M ∧ ∀ σ ∈ Icc (-1 : ℝ) 2,
      ‖logDeriv riemannXi (horizontalPoint σ T)‖ ≤ M := by
  let seg : ℝ → ℂ := fun σ => horizontalPoint σ T
  let S : Set ℂ := {s | riemannXi s ≠ 0}
  have hderiv : ContinuousOn (deriv riemannXi) univ :=
    (analyticOnNhd_riemannXi univ).deriv.continuousOn
  have hξ : ContinuousOn riemannXi univ := differentiable_riemannXi.continuous.continuousOn
  have hlog : ContinuousOn (logDeriv riemannXi) S := by
    simpa [logDeriv] using
      (hderiv.mono (subset_univ S)).div (hξ.mono (subset_univ S)) fun s hs => hs
  have hmap : MapsTo seg (Icc (-1 : ℝ) 2) S := fun σ hσ =>
    riemannXi_ne_zero_of_goodHeight hT hσ
  have hseg : Continuous seg := by
    unfold seg horizontalPoint
    fun_prop
  have hcont : ContinuousOn (fun σ => logDeriv riemannXi (seg σ)) (Icc (-1 : ℝ) 2) :=
    hlog.comp hseg.continuousOn hmap
  have hnorm : ContinuousOn (fun σ => ‖logDeriv riemannXi (seg σ)‖) (Icc (-1 : ℝ) 2) :=
    continuous_norm.comp_continuousOn hcont
  have hne : (Icc (-1 : ℝ) 2).Nonempty := nonempty_Icc.mpr (by norm_num)
  obtain ⟨σ₀, _, hmax⟩ := isCompact_Icc.exists_isMaxOn hne hnorm
  refine ⟨‖logDeriv riemannXi (seg σ₀)‖, norm_nonneg _, ?_⟩
  intro σ hσ
  exact (isMaxOn_iff.mp hmax) σ hσ

#print axioms Rebuild.StripLogDeriv.exists_bound_logDeriv_riemannXi_goodHeight

end Rebuild.StripLogDeriv

import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.NumberTheory.LSeries.HurwitzZetaValues
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Topology.MetricSpace.ProperSpace
import Mathlib.Topology.Order.Compact

/-!
# Reflection of the disk majorant across `s ↦ 1 - s`

`ξ` is entire and satisfies `ξ(1 - s) = ξ(s)`. The closed disk of radius `1`
about `2 + iT` therefore reflects to a bound on the horizontal segment
`σ ∈ [-1, 0]` at height `T`, with the majorant evaluated at height `-T`.
The same disk already bounds `σ ∈ [1, 2]` at height `T`.

The open interval `(0, 1)` is not reached. This file does not bound `ξ′/ξ`
on that interval, does not integrate a test function, and does not mention `W`.
-/

open Complex Metric

namespace Rebuild.XiReflection

noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem continuous_riemannXi : Continuous riemannXi :=
  differentiable_riemannXi.continuous

/-- `ξ(1 - s) = ξ(s)`. -/
theorem riemannXi_one_sub (s : ℂ) : riemannXi (1 - s) = riemannXi s := by
  unfold riemannXi
  rw [completedRiemannZeta₀_one_sub s]
  have hpoly : (1 - s) * (1 - s - 1) = s * (s - 1) := by ring
  rw [hpoly]

noncomputable def diskCenter (T : ℝ) : ℂ :=
  2 + (T : ℂ) * I

noncomputable def xiNormOnDisk (T : ℝ) : Set ℝ :=
  (fun s => ‖riemannXi s‖) '' closedBall (diskCenter T) 1

noncomputable def xiDiskBound (T : ℝ) : ℝ :=
  sSup (xiNormOnDisk T)

theorem bddAbove_xiNormOnDisk (T : ℝ) : BddAbove (xiNormOnDisk T) := by
  refine (isCompact_closedBall (diskCenter T) 1).bddAbove_image ?_
  exact (continuous_norm.comp continuous_riemannXi).continuousOn

theorem norm_riemannXi_le_xiDiskBound {T : ℝ} {s : ℂ} (hs : ‖s - diskCenter T‖ ≤ 1) :
    ‖riemannXi s‖ ≤ xiDiskBound T := by
  rw [← mem_closedBall_iff_norm] at hs
  exact le_csSup (bddAbove_xiNormOnDisk T) ⟨s, hs, rfl⟩

/-- Point at real part `σ` and height `T`. -/
noncomputable def horizontalPoint (σ T : ℝ) : ℂ :=
  (σ : ℂ) + (T : ℂ) * I

theorem horizontalPoint_re (σ T : ℝ) : (horizontalPoint σ T).re = σ := by
  simp [horizontalPoint, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem one_sub_horizontalPoint (σ T : ℝ) :
    1 - horizontalPoint σ T = horizontalPoint (1 - σ) (-T) := by
  simp [horizontalPoint]
  ring

/-- On `σ ∈ [1, 2]` the point lies in the disk of radius `1` about `2 + iT`. -/
theorem right_reached_in_disk {σ T : ℝ} (hσ : 1 ≤ σ) (hσ2 : σ ≤ 2) :
    ‖horizontalPoint σ T - diskCenter T‖ ≤ 1 := by
  have hsub : horizontalPoint σ T - diskCenter T = ((σ - 2 : ℝ) : ℂ) := by
    simp [horizontalPoint, diskCenter]
  rw [hsub, norm_real, Real.norm_eq_abs, abs_of_nonpos (by linarith)]
  linarith

/-- On `σ ∈ [-1, 0]` the reflected point lies in the disk about `2 - iT`. -/
theorem left_reached_in_reflected_disk {σ T : ℝ} (hσ : -1 ≤ σ) (hσ0 : σ ≤ 0) :
    ‖horizontalPoint (1 - σ) (-T) - diskCenter (-T)‖ ≤ 1 := by
  have h1 : 1 ≤ 1 - σ := by linarith
  have h2 : 1 - σ ≤ 2 := by linarith
  simpa [horizontalPoint, diskCenter] using right_reached_in_disk (T := -T) h1 h2

theorem norm_riemannXi_horizontal_right {σ T : ℝ} (hσ : 1 ≤ σ) (hσ2 : σ ≤ 2) :
    ‖riemannXi (horizontalPoint σ T)‖ ≤ xiDiskBound T :=
  norm_riemannXi_le_xiDiskBound (right_reached_in_disk hσ hσ2)

theorem norm_riemannXi_horizontal_left {σ T : ℝ} (hσ : -1 ≤ σ) (hσ0 : σ ≤ 0) :
    ‖riemannXi (horizontalPoint σ T)‖ ≤ xiDiskBound (-T) := by
  rw [← riemannXi_one_sub, one_sub_horizontalPoint]
  exact norm_riemannXi_le_xiDiskBound (left_reached_in_reflected_disk hσ hσ0)

/-- Differentiating `ξ(1 - s) = ξ(s)` gives `ξ′/ξ(1 - s) = -ξ′/ξ(s)` off the zeros. -/
theorem logDeriv_riemannXi_one_sub {s : ℂ} (hs : riemannXi s ≠ 0) :
    logDeriv riemannXi (1 - s) = -logDeriv riemannXi s := by
  have hfun : (fun z => riemannXi (1 - z)) = riemannXi := by
    ext z
    exact riemannXi_one_sub z
  have hd : deriv (fun z => riemannXi (1 - z)) s = deriv riemannXi s := by
    rw [hfun]
  have hcomp : deriv (riemannXi ∘ fun z : ℂ => 1 - z) s =
      deriv riemannXi (1 - s) * deriv (fun z : ℂ => 1 - z) s := by
    apply deriv_comp
    · exact differentiable_riemannXi.differentiableAt
    · exact (differentiableAt_id.const_sub 1)
  have hsub : deriv (fun z : ℂ => 1 - z) s = -1 := by
    have : (fun z : ℂ => 1 - z) = (fun _ => (1 : ℂ)) - id := by
      ext z
      simp
    rw [this]
    simp [((hasDerivAt_const s (1 : ℂ)).sub (hasDerivAt_id s)).deriv]
  have hchain : deriv riemannXi s = deriv riemannXi (1 - s) * (-1) := by
    have hid : (fun z => riemannXi (1 - z)) = riemannXi ∘ fun z : ℂ => 1 - z := rfl
    rw [← hd, hid, hcomp, hsub]
  rw [logDeriv_apply, logDeriv_apply, riemannXi_one_sub s, hchain]
  field_simp [hs]

/-- At height `0`, `ξ(2) = π/3`, so the reflected value `ξ(-1)` is the same. -/
theorem riemannXi_two : riemannXi 2 = (Real.pi : ℂ) / 3 := by
  have hsub : completedRiemannZeta₀ 2 - 1 / (2 : ℂ) - 1 / (1 - 2) = completedRiemannZeta 2 :=
    (completedRiemannZeta_eq (2 : ℂ)).symm
  have h0 : completedRiemannZeta₀ 2 =
      completedRiemannZeta 2 + 1 / (1 - 2) + 1 / (2 : ℂ) :=
    eq_add_of_sub_eq (eq_add_of_sub_eq hsub)
  have hmul : riemannXi 2 = (2 : ℂ) * completedRiemannZeta 2 := by
    calc
      riemannXi 2 = (2 : ℂ) * (2 - 1) * completedRiemannZeta₀ 2 + 1 := by
        simp [riemannXi]
      _ = (2 : ℂ) * completedRiemannZeta₀ 2 + 1 := by ring
      _ = (2 : ℂ) * (completedRiemannZeta 2 + 1 / (1 - 2) + 1 / (2 : ℂ)) + 1 := by
        rw [h0]
      _ = (2 : ℂ) * completedRiemannZeta 2 := by
        have hden : (1 - 2 : ℂ) = -1 := by ring
        rw [hden]
        field_simp
        ring
  have hsum : completedRiemannZeta 2 =
      (Real.pi : ℂ) ^ (-(2 : ℂ) / 2) * Gamma ((2 : ℂ) / 2) *
        ∑' n : ℕ, 1 / (n : ℂ) ^ (2 : ℂ) :=
    completedZeta_eq_tsum_of_one_lt_re (by norm_num : (1 : ℝ) < (2 : ℂ).re)
  have hhalf : (2 : ℂ) / 2 = 1 := by ring
  have hneg : -(2 : ℂ) / 2 = -1 := by ring
  have hΓ : Gamma ((2 : ℂ) / 2) = 1 := by rw [hhalf, Gamma_one]
  have hπ : (Real.pi : ℂ) ^ (-(2 : ℂ) / 2) = (Real.pi : ℂ)⁻¹ := by
    rw [hneg, cpow_neg_one]
  have hζsum : (∑' n : ℕ, 1 / (n : ℂ) ^ (2 : ℂ)) = riemannZeta 2 :=
    (zeta_eq_tsum_one_div_nat_cpow (by norm_num : (1 : ℝ) < (2 : ℂ).re)).symm
  have hζ : riemannZeta 2 = (Real.pi : ℂ) ^ 2 / 6 := riemannZeta_two
  rw [hmul, hsum, hΓ, hπ, hζsum, hζ, pow_two]
  field_simp
  ring

theorem riemannXi_neg_one : riemannXi (-1) = (Real.pi : ℂ) / 3 := by
  have h : riemannXi (1 - 2) = riemannXi 2 := riemannXi_one_sub 2
  have hpt : (1 - 2 : ℂ) = -1 := by ring
  rw [hpt] at h
  rw [h, riemannXi_two]

#print axioms Rebuild.XiReflection.riemannXi_one_sub
#print axioms Rebuild.XiReflection.norm_riemannXi_horizontal_right
#print axioms Rebuild.XiReflection.norm_riemannXi_horizontal_left
#print axioms Rebuild.XiReflection.logDeriv_riemannXi_one_sub
#print axioms Rebuild.XiReflection.riemannXi_neg_one

end Rebuild.XiReflection

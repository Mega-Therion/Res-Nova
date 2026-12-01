import Mathlib.Analysis.Complex.BorelCaratheodory
import Mathlib.Analysis.Complex.JensenFormula
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Topology.MetricSpace.ProperSpace
import Mathlib.Topology.Order.Compact

/-!
# Translated Borel–Carathéodory, and one disk of radius `1/2` about `3/2 + iT`

`Complex.borelCaratheodory` is stated for `ball 0 R`. The translate
`f(w) = F(w + c)` moves the conclusion to a ball about `c`. That translation
is proved before any zero count.

The closed disk of radius `1/2` about `3/2 + iT` sits inside the closed disk
of radius `1` about `2 + iT`, where `‖ξ‖` is at most `xiDiskBound T`. Jensen's
`sum_divisor_le` turns that circle bound into a bound on the sum of the orders
of `ξ` inside the concentric disk of radius `1/4`. The center has real part
`3/2 < 2`. A bound on the number of zeros is not a bound on `‖ξ′/ξ‖`.

This file does not mention `W` and does not enter `Re < 1`.
-/

open Complex Metric MeromorphicOn Set

namespace Rebuild.BorelStep

noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem continuous_riemannXi : Continuous riemannXi :=
  differentiable_riemannXi.continuous

theorem analyticOnNhd_riemannXi (s : Set ℂ) : AnalyticOnNhd ℂ riemannXi s :=
  fun z _ => differentiable_riemannXi.analyticAt z

noncomputable def diskCenter (T : ℝ) : ℂ :=
  2 + (T : ℂ) * I

theorem diskCenter_re (T : ℝ) : (diskCenter T).re = 2 := by
  simp [diskCenter, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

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

/-- `f(w) = F(w + c)` carries Borel–Carathéodory from `ball 0 R` to `ball c R`. -/
theorem borelCaratheodory_translate {F : ℂ → ℂ} {c z : ℂ} {M R : ℝ}
    (hM : 0 < M) (hR : 0 < R)
    (hf : DifferentiableOn ℂ F (ball c R))
    (hRe : MapsTo F (ball c R) {w | w.re ≤ M})
    (hz : z ∈ ball c R) :
    ‖F z‖ ≤ 2 * M * ‖z - c‖ / (R - ‖z - c‖) +
      ‖F c‖ * (R + ‖z - c‖) / (R - ‖z - c‖) := by
  let f : ℂ → ℂ := fun w => F (w + c)
  have hmap : MapsTo (fun w : ℂ => w + c) (ball 0 R) (ball c R) := by
    intro w hw
    rw [mem_ball_iff_norm] at hw ⊢
    simpa [dist_eq_norm] using hw
  have hdf : DifferentiableOn ℂ f (ball 0 R) := by
    refine DifferentiableOn.comp hf ?_ hmap
    exact differentiableOn_id.add (differentiableOn_const c)
  have hRe' : MapsTo f (ball 0 R) {w | w.re ≤ M} := by
    intro w hw
    exact hRe (hmap hw)
  have hz0 : z - c ∈ ball 0 R := by
    rw [mem_ball_iff_norm] at hz ⊢
    simpa [dist_eq_norm] using hz
  have hbc := borelCaratheodory (f := f) hM hdf hRe' hR hz0
  simpa [f, sub_add_cancel] using hbc

/-- Center one step toward the strip. Its real part is `3/2`. -/
noncomputable def stepCenter (T : ℝ) : ℂ :=
  (3 / 2 : ℂ) + (T : ℂ) * I

theorem stepCenter_re (T : ℝ) : (stepCenter T).re = 3 / 2 := by
  simp [stepCenter, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem dist_stepCenter_diskCenter (T : ℝ) : ‖stepCenter T - diskCenter T‖ = 1 / 2 := by
  have hsub : stepCenter T - diskCenter T = -(1 / 2 : ℂ) := by
    simp [stepCenter, diskCenter]
    ring
  rw [hsub, norm_neg]
  norm_num

theorem closedBall_step_subset (T : ℝ) :
    closedBall (stepCenter T) (1 / 2) ⊆ closedBall (diskCenter T) 1 := by
  intro z hz
  rw [mem_closedBall_iff_norm] at hz ⊢
  have hsplit : z - diskCenter T = (z - stepCenter T) + (stepCenter T - diskCenter T) := by
    ring
  rw [hsplit]
  calc
    ‖(z - stepCenter T) + (stepCenter T - diskCenter T)‖ ≤
        ‖z - stepCenter T‖ + ‖stepCenter T - diskCenter T‖ := norm_add_le _ _
    _ ≤ 1 / 2 + ‖stepCenter T - diskCenter T‖ := by gcongr
    _ = 1 / 2 + 1 / 2 := by rw [dist_stepCenter_diskCenter]
    _ = 1 := by norm_num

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

theorem stepCenter_re_gt_one (T : ℝ) : 1 < (stepCenter T).re := by
  rw [stepCenter_re]
  norm_num

theorem riemannXi_stepCenter_ne_zero (T : ℝ) : riemannXi (stepCenter T) ≠ 0 := by
  have hs0 : stepCenter T ≠ 0 := by
    intro h
    have := stepCenter_re_gt_one T
    rw [h, zero_re] at this
    linarith
  have hs1 : stepCenter T ≠ 1 := by
    intro h
    have := stepCenter_re T
    rw [h, one_re] at this
    norm_num at this
  rw [riemannXi_eq_mul_completed hs0 hs1]
  have hre : 1 < (stepCenter T).re := stepCenter_re_gt_one T
  have hζ : riemannZeta (stepCenter T) ≠ 0 :=
    riemannZeta_ne_zero_of_one_le_re hre.le
  have hΓ : Gammaℝ (stepCenter T) ≠ 0 :=
    Gammaℝ_ne_zero_of_re_pos (by linarith [hre])
  have hΛ : completedRiemannZeta (stepCenter T) ≠ 0 := by
    rw [riemannZeta_def_of_ne_zero hs0] at hζ
    exact div_ne_zero_iff.mp hζ |>.1
  exact mul_ne_zero (mul_ne_zero hs0 (sub_ne_zero.mpr hs1)) hΛ

/-- `max 1 (xiDiskBound T)`, so Jensen's hypothesis `1 ≤ M` holds. -/
noncomputable def stepMajorant (T : ℝ) : ℝ :=
  max 1 (xiDiskBound T)

theorem one_le_stepMajorant (T : ℝ) : 1 ≤ stepMajorant T :=
  le_max_left _ _

theorem norm_riemannXi_le_stepMajorant_on_sphere {T : ℝ} {z : ℂ}
    (hz : z ∈ sphere (stepCenter T) |1 / 2|) :
    ‖riemannXi z‖ ≤ stepMajorant T := by
  have hz' : ‖z - stepCenter T‖ ≤ 1 / 2 := by
    rw [mem_sphere_iff_norm] at hz
    rw [hz, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
  have hmem : z ∈ closedBall (diskCenter T) 1 :=
    closedBall_step_subset T (by rwa [mem_closedBall_iff_norm])
  rw [mem_closedBall_iff_norm] at hmem
  exact (norm_riemannXi_le_xiDiskBound hmem).trans (le_max_right _ _)

/-- The sum of the orders of `ξ` in the disk of radius `1/4` about `3/2 + iT`. -/
theorem sum_divisor_step (T : ℝ) :
    ∑ᶠ u, divisor riemannXi (closedBall (stepCenter T) |(1 / 4 : ℝ)|) u ≤
      Real.log (stepMajorant T / ‖riemannXi (stepCenter T)‖) / Real.log 2 := by
  have hR : |(1 / 2 : ℝ)| = 1 / 2 := abs_of_pos (by norm_num)
  have hcount := AnalyticOnNhd.sum_divisor_le (f := riemannXi)
      (c := stepCenter T) (r := (1 / 4 : ℝ)) (R := (1 / 2 : ℝ))
      (M := stepMajorant T)
      (r_pos := by norm_num)
      (r_lt_R := by norm_num)
      (hM := one_le_stepMajorant T)
      (h₁f := analyticOnNhd_riemannXi _)
      (h₂f := riemannXi_stepCenter_ne_zero T)
      (f_bound := by
        intro z hz
        simpa [hR] using norm_riemannXi_le_stepMajorant_on_sphere hz)
  have hlog : (2⁻¹ * (4 : ℝ)) = 2 := by norm_num
  simpa [hlog] using hcount

#print axioms Rebuild.BorelStep.borelCaratheodory_translate
#print axioms Rebuild.BorelStep.closedBall_step_subset
#print axioms Rebuild.BorelStep.riemannXi_stepCenter_ne_zero
#print axioms Rebuild.BorelStep.sum_divisor_step

end Rebuild.BorelStep

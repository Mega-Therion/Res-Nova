import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Topology.MetricSpace.ProperSpace
import Mathlib.Topology.Order.Compact

/-!
# A finite majorant for `ξ` on `σ ∈ [0, 1]`

The closed disk of radius `1` about `2 + iT` reaches only `σ ≥ 1`. The closed
disk of radius `2` about the same center reaches `σ = 0`. On that disk `ξ` is
continuous, so its norm has a finite supremum `xiWideBound T`. Every point
`σ + iT` with `σ ∈ [0, 2]` lies in the disk, and therefore

`‖ξ(σ + iT)‖ ≤ xiWideBound T`.

This is a bound at one height. It is not a decay rate in `T`, it does not send
a horizontal integral to `0`, and it does not prove the Riemann hypothesis.
-/

open Complex Metric

namespace Rebuild.StripBound

noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem continuous_riemannXi : Continuous riemannXi :=
  differentiable_riemannXi.continuous

noncomputable def diskCenter (T : ℝ) : ℂ :=
  2 + (T : ℂ) * I

noncomputable def xiNormOnWideDisk (T : ℝ) : Set ℝ :=
  (fun s => ‖riemannXi s‖) '' closedBall (diskCenter T) 2

noncomputable def xiWideBound (T : ℝ) : ℝ :=
  sSup (xiNormOnWideDisk T)

theorem bddAbove_xiNormOnWideDisk (T : ℝ) : BddAbove (xiNormOnWideDisk T) := by
  refine (isCompact_closedBall (diskCenter T) 2).bddAbove_image ?_
  exact (continuous_norm.comp continuous_riemannXi).continuousOn

theorem norm_riemannXi_le_xiWideBound {T : ℝ} {s : ℂ} (hs : ‖s - diskCenter T‖ ≤ 2) :
    ‖riemannXi s‖ ≤ xiWideBound T := by
  rw [← mem_closedBall_iff_norm] at hs
  exact le_csSup (bddAbove_xiNormOnWideDisk T) ⟨s, hs, rfl⟩

noncomputable def horizontalPoint (σ T : ℝ) : ℂ :=
  (σ : ℂ) + (T : ℂ) * I

/-- On `σ ∈ [0, 2]` the point lies in the disk of radius `2` about `2 + iT`. -/
theorem strip_reached_in_wide_disk {σ T : ℝ} (hσ : 0 ≤ σ) (hσ2 : σ ≤ 2) :
    ‖horizontalPoint σ T - diskCenter T‖ ≤ 2 := by
  have hsub : horizontalPoint σ T - diskCenter T = ((σ - 2 : ℝ) : ℂ) := by
    simp [horizontalPoint, diskCenter]
  rw [hsub, norm_real, Real.norm_eq_abs, abs_of_nonpos (by linarith)]
  linarith

/-- `‖ξ(σ + iT)‖` for real part in `[0, 1]`, and on the rest of `[0, 2]`. -/
theorem norm_riemannXi_horizontal_strip {σ T : ℝ} (hσ : 0 ≤ σ) (hσ2 : σ ≤ 2) :
    ‖riemannXi (horizontalPoint σ T)‖ ≤ xiWideBound T :=
  norm_riemannXi_le_xiWideBound (strip_reached_in_wide_disk hσ hσ2)

theorem norm_riemannXi_horizontal_interior {σ T : ℝ} (hσ : 0 ≤ σ) (hσ1 : σ ≤ 1) :
    ‖riemannXi (horizontalPoint σ T)‖ ≤ xiWideBound T :=
  norm_riemannXi_horizontal_strip hσ (hσ1.trans (by norm_num))

#print axioms Rebuild.StripBound.norm_riemannXi_le_xiWideBound
#print axioms Rebuild.StripBound.norm_riemannXi_horizontal_interior

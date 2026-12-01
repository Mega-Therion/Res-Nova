import Mathlib.Analysis.Complex.Basic
import Mathlib.Topology.MetricSpace.Basic

/-!
# The open strip is outside both majorant disks

The disk of radius `1` about `2 + iT` meets `Re ≤ 1` only at `1 + iT`.
Its reflection across `s ↦ 1 - s` is the disk of radius `1` about `-1 + iT`,
which meets `Re ≥ 0` only at `iT`. For `σ ∈ (0, 1)` the point `σ + iT` lies
outside both closed disks, at distance `2 - σ > 1` and `σ + 1 > 1`.

No closed disk centered in the open strip is contained in their union, so
neither Jensen nor the translated Borel–Carathéodory lemma can be fed by these
two disks at such a center. The missing inequality is a bound on `‖ξ‖` along a
circle that meets `Re ∈ (0, 1)`. This file does not invent that bound and does
not state a decay rate.
-/

open Complex Metric

namespace Rebuild.StripGap

noncomputable def horizontalPoint (σ T : ℝ) : ℂ :=
  (σ : ℂ) + (T : ℂ) * I

/-- Center of the `Re ≥ 1` majorant disk. -/
noncomputable def rightCenter (T : ℝ) : ℂ :=
  2 + (T : ℂ) * I

/-- Center of the reflected disk, the image of `rightCenter (-T)`. -/
noncomputable def leftCenter (T : ℝ) : ℂ :=
  -1 + (T : ℂ) * I

theorem dist_right (σ T : ℝ) :
    ‖horizontalPoint σ T - rightCenter T‖ = |σ - 2| := by
  have hsub : horizontalPoint σ T - rightCenter T = ((σ - 2 : ℝ) : ℂ) := by
    simp [horizontalPoint, rightCenter]
  rw [hsub, norm_real, Real.norm_eq_abs]

theorem dist_left (σ T : ℝ) :
    ‖horizontalPoint σ T - leftCenter T‖ = |σ + 1| := by
  have hsub : horizontalPoint σ T - leftCenter T = ((σ + 1 : ℝ) : ℂ) := by
    simp [horizontalPoint, leftCenter]
  rw [hsub, norm_real, Real.norm_eq_abs]

theorem open_strip_outside_right {σ T : ℝ} (hσ0 : 0 < σ) (hσ1 : σ < 1) :
    1 < ‖horizontalPoint σ T - rightCenter T‖ := by
  rw [dist_right]
  have hnonpos : σ - 2 ≤ 0 := by linarith
  rw [abs_of_nonpos hnonpos]
  linarith

theorem open_strip_outside_left {σ T : ℝ} (hσ0 : 0 < σ) (hσ1 : σ < 1) :
    1 < ‖horizontalPoint σ T - leftCenter T‖ := by
  rw [dist_left]
  have habs : |σ + 1| = σ + 1 := abs_of_nonneg (by linarith)
  linarith

/-- A center in the open strip is not in either closed majorant disk. -/
theorem open_strip_not_mem_majorant {σ T : ℝ} (hσ0 : 0 < σ) (hσ1 : σ < 1) :
    horizontalPoint σ T ∉ closedBall (rightCenter T) 1 ∧
      horizontalPoint σ T ∉ closedBall (leftCenter T) 1 := by
  constructor
  · intro h
    rw [mem_closedBall_iff_norm] at h
    exact (not_lt.mpr h) (open_strip_outside_right hσ0 hσ1)
  · intro h
    rw [mem_closedBall_iff_norm] at h
    exact (not_lt.mpr h) (open_strip_outside_left hσ0 hσ1)

/-- No closed disk about that center sits inside the union of the two majorant disks. -/
theorem no_closedBall_subset_majorant {σ T r : ℝ} (hσ0 : 0 < σ) (hσ1 : σ < 1) (hr : 0 < r) :
    ¬ closedBall (horizontalPoint σ T) r ⊆
        closedBall (rightCenter T) 1 ∪ closedBall (leftCenter T) 1 := by
  intro hsub
  have hmem : horizontalPoint σ T ∈ closedBall (horizontalPoint σ T) r :=
    mem_closedBall_self hr.le
  have hunion := hsub hmem
  have hout := open_strip_not_mem_majorant (T := T) hσ0 hσ1
  cases hunion with
  | inl h => exact hout.1 h
  | inr h => exact hout.2 h

#print axioms Rebuild.StripGap.open_strip_outside_right
#print axioms Rebuild.StripGap.open_strip_outside_left
#print axioms Rebuild.StripGap.open_strip_not_mem_majorant
#print axioms Rebuild.StripGap.no_closedBall_subset_majorant

end Rebuild.StripGap

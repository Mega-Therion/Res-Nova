import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import ConicalCasimir
import CornerCharge

/-!
# Both horizon closures use one and the same 2π

The conical Casimir factor vanishes at opening `2π`. The temperature that
turns surface gravity into heat divides by that same `2π`. They are one
period, not a radian on one horizon and a turn on the other.

Dividing only one of them by `2π` produces `c H / (2π)` from `c H`. That
extra division is not implied by either closure. This file does not derive
that quotient, and it does not identify it with a measured galactic scale.
-/

namespace ResNova.SameTwoPi

open Real ResNova.ConicalCasimir ResNova.CornerCharge

theorem smooth_opening_eq_thermal_divisor {opening : ℝ} (hβ : 0 < opening)
    (hzero : casimirShape opening = 0) :
    opening = 2 * Real.pi ∧ horizonTemperature 1 = 1 / opening := by
  have hopen : opening = 2 * Real.pi := (casimirShape_zero_iff hβ).mp hzero
  refine ⟨hopen, ?_⟩
  unfold horizonTemperature
  rw [hopen]

/-- Counting one closure per radian and the other per turn divides by the shared period again. -/
noncomputable def mixedAcceleration (c H : ℝ) : ℝ :=
  c * H / (2 * Real.pi)

/-- Counting both closures with the same period leaves the product. -/
def sharedAcceleration (c H : ℝ) : ℝ :=
  c * H

theorem mixed_is_shared_over_the_period (c H : ℝ) :
    mixedAcceleration c H = sharedAcceleration c H / (2 * Real.pi) := by
  unfold mixedAcceleration sharedAcceleration
  ring

theorem mixed_ne_shared {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    mixedAcceleration c H ≠ sharedAcceleration c H := by
  intro h
  have hpos : (0 : ℝ) < c * H := mul_pos hc hH
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hgt : (1 : ℝ) < 2 * Real.pi := by linarith
  unfold mixedAcceleration sharedAcceleration at h
  have hden : (2 : ℝ) * Real.pi ≠ 0 := by positivity
  have hmul : c * H = c * H * (2 * Real.pi) := by
    have := congrArg (fun t : ℝ => t * (2 * Real.pi)) h
    rwa [div_mul_cancel₀ _ hden] at this
  nlinarith

end ResNova.SameTwoPi

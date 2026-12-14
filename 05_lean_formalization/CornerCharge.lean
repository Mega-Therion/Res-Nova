import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import DescentPegs

/-!
# A corner boost charge does not select the circle latitude

In the Einstein–Hilbert normalization with `G = 1`, the Noether charge of a
boost in the normal plane of a corner is linear in the boost angle:

```text
Q(A, ψ) = ψ A / (8π).
```

Linearity is the whole content of this model. It is the standard
normalization, taken as a definition, not an integral of the corner
symplectic potential.

What follows:

* The charge vanishes if and only if the boost does, for positive area.
* A nonzero charge can be rescaled to any other nonzero charge by rescaling
  the boost. The charge has no preferred nonzero angle.
* Setting the charge equal to `A/(8π)` forces the boost to be one radian.
  `DescentPegs` already proves `tanh 1 ≠ 1/(2π)`.
* The Euclidean factor that turns surface gravity into a temperature is the
  same `2π` in the Unruh temperature and the Gibbons–Hawking temperature.
  Their ratio is `a/H`. The `2π` cancels. It does not become a rapidity.

Nothing here derives `tanh ψ = 1/(2π)`. The latitude stays the input in
`PoincareStep`. No galactic scale is named.
-/

namespace ResNova.CornerCharge

open Real ResNova.DescentPegs

/-- Boost corner charge at `G = 1`: angle times area over `8π`. -/
noncomputable def cornerCharge (area boost : ℝ) : ℝ :=
  boost * area / (8 * Real.pi)

/-- Surface gravity turned into a temperature by the Euclidean period `2π`. -/
noncomputable def horizonTemperature (surfaceGravity : ℝ) : ℝ :=
  surfaceGravity / (2 * Real.pi)

theorem cornerCharge_linear (area boost scale : ℝ) :
    cornerCharge area (scale * boost) = scale * cornerCharge area boost := by
  unfold cornerCharge
  ring

theorem cornerCharge_zero_iff {area boost : ℝ} (hA : 0 < area) :
    cornerCharge area boost = 0 ↔ boost = 0 := by
  unfold cornerCharge
  have hden : (0 : ℝ) < 8 * Real.pi := by positivity
  have hne : (8 : ℝ) * Real.pi ≠ 0 := ne_of_gt hden
  rw [div_eq_zero_iff]
  constructor
  · rintro (h | h)
    · exact (mul_eq_zero.mp h).resolve_right hA.ne'
    · exact absurd h hne
  · intro h
    left
    rw [h]
    ring

theorem charge_ratio_is_boost_ratio {area ψ₁ ψ₂ : ℝ}
    (hA : area ≠ 0) (hψ : ψ₂ ≠ 0) :
    cornerCharge area ψ₁ / cornerCharge area ψ₂ = ψ₁ / ψ₂ := by
  unfold cornerCharge
  have hden : (8 : ℝ) * Real.pi ≠ 0 := by positivity
  field_simp [hA, hψ, hden]

/-- One area unit of charge per `8π` forces a boost of one radian. -/
theorem unit_charge_iff_one_radian {area boost : ℝ} (hA : 0 < area) :
    cornerCharge area boost = area / (8 * Real.pi) ↔ boost = 1 := by
  unfold cornerCharge
  have hden : (8 : ℝ) * Real.pi ≠ 0 := by positivity
  constructor
  · intro h
    have hmul : boost * area = area := by
      have := congrArg (fun t : ℝ => t * (8 * Real.pi)) h
      rwa [div_mul_cancel₀ _ hden, div_mul_cancel₀ _ hden] at this
    have hcomm : area * boost = area * 1 := by
      simpa [mul_comm, one_mul] using hmul
    exact mul_left_cancel₀ hA.ne' hcomm
  · intro h
    rw [h]
    ring

theorem unit_boost_ne_circle_latitude :
    tanh (1 : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) :=
  one_radian_tanh_ne_circle

theorem temperature_ratio_cancels_two_pi {a H : ℝ} (hH : H ≠ 0) :
    horizonTemperature a / horizonTemperature H = a / H := by
  unfold horizonTemperature
  have hden : (2 : ℝ) * Real.pi ≠ 0 := by positivity
  field_simp [hH, hden]

/-- The cancelled ratio at the circle celerity is not the circle latitude. -/
theorem kms_ratio_at_circle_ne_latitude :
    ((1 : ℝ) / Real.sqrt (4 * Real.pi ^ 2 - 1)) ≠ (1 : ℝ) / (2 * Real.pi) := by
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hrad : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : 0 < Real.sqrt (4 * Real.pi ^ 2 - 1) := Real.sqrt_pos.mpr hrad
  have hcross : (2 : ℝ) * Real.pi = Real.sqrt (4 * Real.pi ^ 2 - 1) := by
    have hden : (2 : ℝ) * Real.pi ≠ 0 := by positivity
    field_simp [hsqrt.ne', hden] at h
    linarith
  have hsq : (2 * Real.pi) ^ 2 = 4 * Real.pi ^ 2 - 1 := by
    have := congrArg (fun t : ℝ => t ^ 2) hcross
    rwa [sq_sqrt hrad.le] at this
  nlinarith [sq_nonneg (Real.pi - 2)]

end ResNova.CornerCharge

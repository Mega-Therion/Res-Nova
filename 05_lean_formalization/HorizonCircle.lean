import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import HorizonScale
import PoincareStep

/-!
# The thermal circle on the KMS horizon

`HorizonScale` proves that equating the Unruh temperature to the Gibbons–Hawking
temperature gives `a = c H`. The factor `2π` cancels, so `a = c H / (2π)` is
not that equilibrium.

`PoincareStep` names a different use of the same circle. If the cone angle
is `2π μ_std`, a one-radian cone angle gives `tanh ψ = 1/(2π)` and
`sinh ψ = 1/√(4π² − 1)`. That one-radian condition is an input; it is not
rapidity one radian.

This module sets the horizon acceleration to the KMS value `a_H = c H` and
proves the distinguished acceleration is

```text
a_* = c H / √(4π² − 1)
```

and that `μ_std(a_*/a_H) = 1/(2π)`. It also proves `a_*` is not the old divisor
`c H / (2π)`. The Freeman surface density at `a_*` is therefore not the density
`HorizonScale` writes by feeding that old divisor into `Σ = a / (2π G)`.
The dimensionless ratio of the two accelerations is strictly above `1.012`.
On the neighborhood used by `paper15_slip_tenfold_shift`, the gate-slip factor
`1 + δ` is strictly below `1.012`, so the circle factor is not that slip.
Matching either number to a measured galactic `a₀` or surface density is a
comparison with data, not a theorem of this file.
-/

namespace ResNova.HorizonCircle

open Real PoincareStep ResNova.MuStdDuality

/-- Acceleration whose Unruh temperature equals the Gibbons–Hawking temperature. -/
noncomputable def kmsAcceleration (c H : ℝ) : ℝ := c * H

/-- Acceleration whose response on that horizon's thermal circle is `1/(2π)`. -/
noncomputable def circleAcceleration (c H : ℝ) : ℝ :=
  kmsAcceleration c H * sinh thermalRapidity

theorem circle_acceleration_eq (c H : ℝ) :
    circleAcceleration c H = (c * H) / sqrt (4 * Real.pi ^ 2 - 1) := by
  unfold circleAcceleration kmsAcceleration
  rw [thermalRapidity_sinh]
  ring

theorem circle_ne_two_pi_divisor {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    circleAcceleration c H ≠ (c * H) / (2 * Real.pi) := by
  rw [circle_acceleration_eq]
  intro h
  have hpos : 0 < c * H := mul_pos hc hH
  have hsqrt : 0 < sqrt (4 * Real.pi ^ 2 - 1) := by
    have hpi : (3 : ℝ) < Real.pi := pi_gt_three
    exact sqrt_pos.mpr (by nlinarith)
  have h2 : 0 < 2 * Real.pi := by positivity
  have hscale : (2 : ℝ) * Real.pi = sqrt (4 * Real.pi ^ 2 - 1) := by
    have hsne : sqrt (4 * Real.pi ^ 2 - 1) ≠ 0 := hsqrt.ne'
    have h2ne : 2 * Real.pi ≠ 0 := h2.ne'
    have hposne : c * H ≠ 0 := hpos.ne'
    field_simp [hsne, h2ne, hposne] at h
    simpa [mul_comm] using h
  have hsq : (2 * Real.pi) ^ 2 = 4 * Real.pi ^ 2 - 1 := by
    calc (2 * Real.pi) ^ 2 = sqrt (4 * Real.pi ^ 2 - 1) ^ 2 := by rw [hscale]
      _ = 4 * Real.pi ^ 2 - 1 := by
        rw [sq_sqrt]
        have hpi : (3 : ℝ) < Real.pi := pi_gt_three
        nlinarith
  nlinarith [hscale, hsq]

theorem circle_over_two_pi_divisor {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    circleAcceleration c H / ((c * H) / (2 * Real.pi))
      = (2 * Real.pi) / sqrt (4 * Real.pi ^ 2 - 1) := by
  rw [circle_acceleration_eq]
  have hpos : 0 < c * H := mul_pos hc hH
  have hsqrt : sqrt (4 * Real.pi ^ 2 - 1) ≠ 0 := by
    have hpi : (3 : ℝ) < Real.pi := pi_gt_three
    exact (sqrt_pos.mpr (by nlinarith)).ne'
  have h2 : 2 * Real.pi ≠ 0 := by positivity
  field_simp [hpos.ne', hsqrt, h2]

theorem mu_at_circle {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    mu_std (circleAcceleration c H / kmsAcceleration c H) = (1 : ℝ) / (2 * Real.pi) := by
  have hne : kmsAcceleration c H ≠ 0 := by
    unfold kmsAcceleration
    positivity
  unfold circleAcceleration
  rw [show kmsAcceleration c H * sinh thermalRapidity / kmsAcceleration c H
      = sinh thermalRapidity by field_simp [hne]]
  exact thermalRapidity_mu

theorem freeman_density_at_circle (c H G : ℝ) (hG : 0 < G) :
    ResNova.HorizonScale.freeman_surface_density (circleAcceleration c H) G
      = (c * H) / (2 * Real.pi * G * sqrt (4 * Real.pi ^ 2 - 1)) := by
  unfold ResNova.HorizonScale.freeman_surface_density
  rw [circle_acceleration_eq]
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hsqrt : sqrt (4 * Real.pi ^ 2 - 1) ≠ 0 := (sqrt_pos.mpr (by nlinarith)).ne'
  have hden : 2 * Real.pi * G ≠ 0 := by positivity
  field_simp [hsqrt, hden]

theorem freeman_circle_ne_divisor {c H G : ℝ} (hc : 0 < c) (hH : 0 < H) (hG : 0 < G) :
    ResNova.HorizonScale.freeman_surface_density (circleAcceleration c H) G
      ≠ ResNova.HorizonScale.freeman_surface_density ((c * H) / (2 * Real.pi)) G := by
  intro hEq
  have hpi : (0 : ℝ) < Real.pi := by linarith [pi_gt_three]
  have hCircle :=
    ResNova.HorizonScale.freeman_surface_density_relation (circleAcceleration c H) G hG hpi
  have hOld :=
    ResNova.HorizonScale.freeman_surface_density_relation ((c * H) / (2 * Real.pi)) G hG hpi
  have hAccel : circleAcceleration c H = (c * H) / (2 * Real.pi) := by
    calc circleAcceleration c H
        = ResNova.HorizonScale.freeman_surface_density (circleAcceleration c H) G
            * (2 * Real.pi * G) := hCircle.symm
      _ = ResNova.HorizonScale.freeman_surface_density ((c * H) / (2 * Real.pi)) G
            * (2 * Real.pi * G) := by rw [hEq]
      _ = (c * H) / (2 * Real.pi) := hOld
  exact circle_ne_two_pi_divisor hc hH hAccel

theorem circle_factor_gt_1012 :
    (2 * Real.pi) / sqrt (4 * Real.pi ^ 2 - 1) > (1012 : ℝ) / 1000 := by
  have hlo : (3.1415 : ℝ) < Real.pi := pi_gt_d4
  have hhi : Real.pi < (3.1416 : ℝ) := pi_lt_d4
  have hden : 0 < sqrt (4 * Real.pi ^ 2 - 1) := by
    have hpi : (3 : ℝ) < Real.pi := pi_gt_three
    exact sqrt_pos.mpr (by nlinarith)
  have hdenHi : 0 < sqrt (4 * (3.1416 : ℝ) ^ 2 - 1) := by
    refine sqrt_pos.mpr (by norm_num)
  have hden_lt : sqrt (4 * Real.pi ^ 2 - 1) < sqrt (4 * (3.1416 : ℝ) ^ 2 - 1) := by
    apply sqrt_lt_sqrt
    · have hpi : (3 : ℝ) < Real.pi := pi_gt_three
      nlinarith
    · nlinarith [hhi]
  have hproxy :
      (2 * (3.1415 : ℝ)) / sqrt (4 * (3.1416 : ℝ) ^ 2 - 1) > (1012 : ℝ) / 1000 := by
    rw [gt_iff_lt, lt_div_iff₀ hdenHi]
    have hsqArg : 0 ≤ 4 * (3.1416 : ℝ) ^ 2 - 1 := by norm_num
    have hleft_nonneg : 0 ≤ (1012 / 1000 : ℝ) * sqrt (4 * (3.1416 : ℝ) ^ 2 - 1) := by
      positivity
    have hright_nonneg : 0 ≤ 2 * (3.1415 : ℝ) := by norm_num
    apply (sq_lt_sq₀ hleft_nonneg hright_nonneg).mp
    rw [mul_pow, sq_sqrt hsqArg]
    norm_num
  have hnum : 2 * (3.1415 : ℝ) < 2 * Real.pi := by linarith [hlo]
  calc
      (2 * Real.pi) / sqrt (4 * Real.pi ^ 2 - 1)
        > (2 * (3.1415 : ℝ)) / sqrt (4 * Real.pi ^ 2 - 1) := by
          gcongr
    _ > (2 * (3.1415 : ℝ)) / sqrt (4 * (3.1416 : ℝ) ^ 2 - 1) := by
          gcongr
    _ > (1012 : ℝ) / 1000 := hproxy

/-- On the neighborhood of `paper15_slip_tenfold_shift`, the slip factor stays below the
threshold that the thermal-circle factor has already cleared. -/
theorem paper15_slip_below_circle_factor {θ κ : ℝ}
    (hθ1 : (69 / 100 : ℝ) < θ) (hθ2 : θ < 71 / 100)
    (hκ1 : (95 / 100 : ℝ) < κ) (hκ2 : κ < 96 / 100) :
    let δ := (1 - θ) ^ 2 * θ / (4 + κ + θ)
    1 + δ < (2 * Real.pi) / sqrt (4 * Real.pi ^ 2 - 1) := by
  intro δ
  have hnum : (1 - θ) ^ 2 * θ < (31 / 100 : ℝ) ^ 2 * (69 / 100) := by
    set t : ℝ := θ - 69 / 100 with ht
    have ht0 : 0 < t := by linarith
    have ht1 : t < 2 / 100 := by linarith
    have hθ : θ = 69 / 100 + t := by rw [ht]; ring
    have h1θ : 1 - θ = 31 / 100 - t := by rw [hθ]; ring
    rw [h1θ, hθ]
    have htail : t * (7 / 100) + t ^ 2 < (31 / 100) * (107 / 100) := by
      have hloose : t * (7 / 100) + t ^ 2 < (2 / 100) * (7 / 100) + (2 / 100) ^ 2 := by
        nlinarith
      have hconst : (2 / 100 : ℝ) * (7 / 100) + (2 / 100) ^ 2 < (31 / 100) * (107 / 100) := by
        norm_num
      linarith
    have hdiff : (31 / 100 - t) ^ 2 * (69 / 100 + t) - (31 / 100) ^ 2 * (69 / 100)
        = t * (-(31 / 100) * (107 / 100) + t * (7 / 100) + t ^ 2) := by
      ring
    have hneg : -(31 / 100) * (107 / 100) + t * (7 / 100) + t ^ 2 < 0 := by
      linarith
    have hprod : t * (-(31 / 100) * (107 / 100) + t * (7 / 100) + t ^ 2) < 0 :=
      mul_neg_of_pos_of_neg ht0 hneg
    linarith
  have hden : (564 / 100 : ℝ) < 4 + κ + θ := by
    linarith
  have hdenPos : 0 < 4 + κ + θ := by linarith
  have hBound : δ < (12 : ℝ) / 1000 := by
    dsimp only [δ]
    rw [div_lt_iff₀ hdenPos]
    calc (1 - θ) ^ 2 * θ
        < (31 / 100 : ℝ) ^ 2 * (69 / 100) := hnum
      _ < (12 / 1000) * (564 / 100) := by norm_num
      _ < (12 / 1000) * (4 + κ + θ) := by
          gcongr
  have hCircle := circle_factor_gt_1012
  dsimp only [δ] at hBound
  linarith

end ResNova.HorizonCircle

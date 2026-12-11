import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Artanh
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan
import MuStdUniqueness
import PostulateReduction

/-!
# Conditional de Sitter latitude and the Gudermannian scale

If a latitude is the Gudermannian of a rapidity whose hyperbolic tangent is
`1/(2π)`, the paired celerity is exactly

```text
sinh(artanh(1/(2π))) = 1 / √(4π² − 1)
```

and `μ_std` of that celerity is `1/(2π)`. The Gudermannian identity then says
the circular latitude and the arctangent of that celerity are the same angle.

The factor `1/(2π)` is an input of this module, not a derived horizon law.
Nothing here identifies proper acceleration with celerity, selects a one-radian
cone, or derives `a₀`.
-/

namespace DeSitterGudermannianBridge

open Real ResNova.MuStdUniqueness PostulateReduction

theorem two_pi_latitude_mem_Ioo :
    (1 : ℝ) / (2 * Real.pi) ∈ Set.Ioo (-(1 : ℝ)) 1 := by
  refine ⟨?_, ?_⟩
  · have hpos : (0 : ℝ) < 1 / (2 * Real.pi) := by positivity
    linarith
  · rw [div_lt_one (by positivity : (0 : ℝ) < 2 * Real.pi)]
    have hpi : (3 : ℝ) < Real.pi := pi_gt_three
    linarith

theorem sinh_artanh_two_pi_latitude :
    sinh (artanh ((1 : ℝ) / (2 * Real.pi))) = 1 / sqrt (4 * Real.pi ^ 2 - 1) := by
  rw [sinh_artanh two_pi_latitude_mem_Ioo]
  have hsq : 1 - ((1 : ℝ) / (2 * Real.pi)) ^ 2 =
      (4 * Real.pi ^ 2 - 1) / (4 * Real.pi ^ 2) := by
    field_simp
    ring
  have hpos : (0 : ℝ) < 4 * Real.pi ^ 2 - 1 := by
    have hpi : (3 : ℝ) < Real.pi := pi_gt_three
    nlinarith
  have h4 : (4 : ℝ) * Real.pi ^ 2 = (2 * Real.pi) ^ 2 := by ring
  rw [hsq, sqrt_div hpos.le, h4, sqrt_sq (by positivity : (0 : ℝ) ≤ 2 * Real.pi)]
  field_simp

theorem mu_std_of_two_pi_celerity :
    mu_std (1 / sqrt (4 * Real.pi ^ 2 - 1)) = (1 : ℝ) / (2 * Real.pi) := by
  rw [← sinh_artanh_two_pi_latitude, mu_std_sinh, tanh_artanh two_pi_latitude_mem_Ioo]

theorem gudermannian_two_pi_latitude :
    arcsin ((1 : ℝ) / (2 * Real.pi)) = arctan (1 / sqrt (4 * Real.pi ^ 2 - 1)) := by
  have h := gudermannian (artanh ((1 : ℝ) / (2 * Real.pi)))
  rw [tanh_artanh two_pi_latitude_mem_Ioo, sinh_artanh_two_pi_latitude] at h
  exact h

end DeSitterGudermannianBridge

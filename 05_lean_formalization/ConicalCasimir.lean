import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# The conical Casimir zero does not select the circle latitude

A conformal field on a two-dimensional cone of opening `β` has a vacuum
factor that vanishes exactly when the cone is smooth:

```text
C(β) = 2π / β − β / (2π).
```

For positive opening, `C(β) = 0` if and only if `β = 2π`. That is the
Euclidean period which removes the conical singularity. It is the same `2π`
already used to turn surface gravity into a temperature.

One radian is not that opening: `C(1) ≠ 0`. The circle latitude is not that
opening either: `2π ≠ 1/(2π)`.

The shape `C` is the definition of this model. This file does not evaluate
a heat kernel. It does not derive `tanh ψ = 1/(2π)`. No galactic scale is
named.
-/

namespace ResNova.ConicalCasimir

open Real

/-- Conformal cone factor. Zero at the smooth opening `2π`. -/
noncomputable def casimirShape (opening : ℝ) : ℝ :=
  2 * Real.pi / opening - opening / (2 * Real.pi)

theorem casimirShape_zero_iff {opening : ℝ} (hβ : 0 < opening) :
    casimirShape opening = 0 ↔ opening = 2 * Real.pi := by
  unfold casimirShape
  have htwo : (0 : ℝ) < 2 * Real.pi := by positivity
  constructor
  · intro h
    have hcross : (2 * Real.pi) ^ 2 = opening ^ 2 := by
      have hden : opening ≠ 0 := hβ.ne'
      have hpi : 2 * Real.pi ≠ 0 := htwo.ne'
      have := congrArg (fun t : ℝ => t * opening * (2 * Real.pi)) h
      field_simp [hden, hpi] at this
      linarith
    have hsq : opening ^ 2 = (2 * Real.pi) ^ 2 := hcross.symm
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with h | h
    · exact h
    · linarith
  · intro h
    rw [h]
    ring

theorem one_radian_is_not_smooth :
    casimirShape 1 ≠ 0 := by
  intro h
  have hiff := (casimirShape_zero_iff (by norm_num : (0 : ℝ) < 1)).mp h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  linarith

theorem smooth_opening_ne_latitude :
    (2 : ℝ) * Real.pi ≠ (1 : ℝ) / (2 * Real.pi) := by
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hlt : (1 : ℝ) / (2 * Real.pi) < 1 := by
    refine (div_lt_one (by positivity)).mpr ?_
    linarith
  have hgt : (1 : ℝ) < 2 * Real.pi := by linarith
  linarith

end ResNova.ConicalCasimir

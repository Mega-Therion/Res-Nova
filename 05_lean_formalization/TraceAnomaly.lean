import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# The trace anomaly does not select the circle latitude

On a flat Rindler corner the curvature invariants vanish, so the conformal
trace anomaly vanishes with them. A zero trace does not prefer a nonzero
rapidity.

On a constant-curvature horizon the anomaly is modeled by the standard
scaling, with the spin-content coefficient left explicit:

```text
⟨T⟩ = coefficient · scale^4.
```

The same coefficient on two horizons cancels in the ratio, leaving
`(a / H)^4`. That is not `1/(2π)`, including at the circle celerity
`1/√(4π² − 1)`.

The coefficient and the quartic scaling are the definition of this model.
This file does not evaluate a heat kernel. It does not derive
`tanh ψ = 1/(2π)`. No galactic scale is named.
-/

namespace ResNova.TraceAnomaly

open Real

/-- Flat-corner anomaly. The curvature invariants are zero. -/
def flatAnomaly : ℝ := 0

/-- Constant-curvature anomaly: spin content times the scale to the fourth. -/
def anomalyTrace (coefficient scale : ℝ) : ℝ :=
  coefficient * scale ^ 4

theorem flat_anomaly_ne_latitude :
    flatAnomaly ≠ (1 : ℝ) / (2 * Real.pi) := by
  unfold flatAnomaly
  intro h
  have hpos : (0 : ℝ) < 1 / (2 * Real.pi) := by positivity
  linarith

theorem anomaly_ratio {coefficient a H : ℝ}
    (hc : coefficient ≠ 0) (hH : H ≠ 0) :
    anomalyTrace coefficient a / anomalyTrace coefficient H = (a / H) ^ 4 := by
  unfold anomalyTrace
  have hpow : H ^ 4 ≠ 0 := pow_ne_zero 4 hH
  field_simp [hc, hpow]

theorem circle_quartic_ne_latitude :
    ((1 : ℝ) / Real.sqrt (4 * Real.pi ^ 2 - 1)) ^ 4 ≠ (1 : ℝ) / (2 * Real.pi) := by
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hrad : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : 0 < Real.sqrt (4 * Real.pi ^ 2 - 1) := Real.sqrt_pos.mpr hrad
  have hsq : (Real.sqrt (4 * Real.pi ^ 2 - 1)) ^ 2 = 4 * Real.pi ^ 2 - 1 :=
    sq_sqrt hrad.le
  have hfourth : (Real.sqrt (4 * Real.pi ^ 2 - 1)) ^ 4 = (4 * Real.pi ^ 2 - 1) ^ 2 := by
    rw [show (Real.sqrt (4 * Real.pi ^ 2 - 1)) ^ 4
        = ((Real.sqrt (4 * Real.pi ^ 2 - 1)) ^ 2) ^ 2 by ring, hsq]
  have hden : (4 * Real.pi ^ 2 - 1) ^ 2 ≠ 0 := by positivity
  have hcross : (4 * Real.pi ^ 2 - 1) ^ 2 = 2 * Real.pi := by
    have hlat : (2 : ℝ) * Real.pi ≠ 0 := by positivity
    field_simp [hsqrt.ne', hlat, hden] at h
    rw [hfourth] at h
    linarith
  nlinarith [sq_nonneg (Real.pi - 3)]

end ResNova.TraceAnomaly

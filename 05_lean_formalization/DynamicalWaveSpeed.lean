import TensorSpeed

/-!
# Wave speed of the dynamical external direction

The Newtonian angle in `dynamical_external.py` completes to

```text
S = ∫ √−g [ R/16πG + (K/2) g^{μν} ∂_μ θ ∂_ν θ − V(θ) ]
```

θ is a scalar. It does not multiply the tensor kinetic term and it carries
no Einstein-aether coefficient c₁₃. The corpus formula is c_T² = 1/(1 − c₁₃).
-/

namespace ResNova.DynamicalWaveSpeed

open ResNova.TensorSpeed

/-- The angle field has no aether shear. -/
def angleFieldC13 : ℝ := 0

theorem angle_field_tensor_speed :
    c_T_sq angleFieldC13 = 1 := by
  unfold angleFieldC13
  exact c_T_sq_at_zero

/-- A nonzero shear coupling moves the speed off 1. -/
theorem shear_coupling_moves_the_speed (c13 : ℝ) (h : c13 ≠ 0) (hden : (1 : ℝ) - c13 ≠ 0) :
    c_T_sq c13 ≠ 1 := by
  unfold c_T_sq
  intro hspeed
  have hmul := congrArg (fun t : ℝ => t * (1 - c13)) hspeed
  rw [div_mul_cancel₀ (1 : ℝ) hden, one_mul] at hmul
  have hc : c13 = 0 := by linarith
  exact h hc

end ResNova.DynamicalWaveSpeed

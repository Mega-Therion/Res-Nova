import DynamicalWaveSpeed

/-!
# Einstein-aether shear

The shear coupling of a unit timelike vector enters the corpus tensor-speed
formula as `c₁₃`. The speed is `1 / (1 − c₁₃)`. That equals 1 exactly when
the shear coefficient vanishes, provided the denominator is nonzero.

A pure expansion has no shear. The coefficient is the only dial.
-/

namespace ResNova.AetherShear

open ResNova.TensorSpeed ResNova.DynamicalWaveSpeed

/-- The shear coefficient is the aether parameter `c₁₃`. -/
def c13OfShear (shearCoefficient : ℝ) : ℝ :=
  shearCoefficient

/-- The value fixed by the wave-speed bound. -/
def chosenShear : ℝ := 0

theorem chosen_shear_is_luminal :
    c_T_sq (c13OfShear chosenShear) = 1 := by
  unfold c13OfShear chosenShear
  exact c_T_sq_at_zero

theorem shear_speed_sq (shearCoefficient : ℝ) :
    c_T_sq (c13OfShear shearCoefficient) = 1 / (1 - shearCoefficient) := by
  rfl

theorem shear_is_luminal_iff (shearCoefficient : ℝ)
    (hden : (1 : ℝ) - shearCoefficient ≠ 0) :
    c_T_sq (c13OfShear shearCoefficient) = 1 ↔ shearCoefficient = 0 := by
  unfold c13OfShear
  constructor
  · intro hspeed
    by_contra hnz
    exact shear_coupling_moves_the_speed shearCoefficient hnz hden hspeed
  · intro hzero
    rw [hzero]
    exact c_T_sq_at_zero

end ResNova.AetherShear

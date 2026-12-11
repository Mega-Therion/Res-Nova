import AetherShear

/-!
# Covariant parent of host deletion

The chosen Newtonian scalar is `|g − g_e|²`. A scalar built from one
covector is a function of its norm. Subtracting a fixed external vector
breaks that: a quarter turn of `g` alone changes the value.

The parent is a second scalar `χ`. The norm `|∂Φ − ∂χ|²` is invariant when
both covectors are rotated together. In the quasistatic limit that norm is
the chosen scalar when `∇χ` is the host field.

Both fields are minimally coupled scalars, so the aether coefficient `c₁₃`
is 0 and `c_T² = 1/(1 − c₁₃)` equals 1.

This does not force `∇χ` to equal the host field. That identification is a
boundary condition.
-/

namespace ResNova.HostParent

open ResNova.TensorSpeed

/-- The chosen square in the plane. -/
def chosenY (gx gy ex ey : ℝ) : ℝ :=
  (gx - ex) ^ 2 + (gy - ey) ^ 2

/-- Turning the total field alone, while the external vector stays fixed, changes the square. -/
theorem one_vector_is_not_scalar :
    chosenY 1 0 1 0 ≠ chosenY 0 1 1 0 := by
  unfold chosenY
  norm_num

/-- A quarter turn of both covectors leaves the chosen square unchanged. -/
theorem joint_quarter_turn (gx gy ex ey : ℝ) :
    chosenY (-gy) gx (-ey) ex = chosenY gx gy ex ey := by
  unfold chosenY
  ring

/-- The two-scalar parent has no aether shear. -/
def parentC13 : ℝ := 0

theorem parent_is_luminal : c_T_sq parentC13 = 1 := by
  unfold parentC13
  exact c_T_sq_at_zero

end ResNova.HostParent

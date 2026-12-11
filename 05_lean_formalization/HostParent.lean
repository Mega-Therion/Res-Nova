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

The same linear source on both fields leaves `Φ − χ` source-free. The dwarf
density is that source difference. Exact subtraction for every mass pair is
additivity of the mass-to-acceleration map. Constant `μ` is additive. The
nonlinear equation does not preserve the split.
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

/-- Source of `Φ − χ` when each field is sourced linearly. -/
def sourceDifference (sPhi sChi : ℝ) : ℝ :=
  sPhi - sChi

/-- The same source on both fields leaves `Φ − χ` source-free. -/
theorem same_source_cancels (s : ℝ) : sourceDifference s s = 0 := by
  unfold sourceDifference
  ring

/-- Splitting the density leaves the dwarf as the source of `Φ − χ`. -/
theorem dwarf_is_the_source_difference (host dwarf : ℝ) :
    sourceDifference (host + dwarf) host = dwarf := by
  unfold sourceDifference
  ring

/-- Failure of `f(host + dwarf) = f(host) + f(dwarf)`. -/
def splitDefect (f : ℝ → ℝ) (host dwarf : ℝ) : ℝ :=
  f (host + dwarf) - f host - f dwarf

/-- A zero defect at every pair is additivity. -/
theorem zero_defect_is_additive (f : ℝ → ℝ)
    (hdef : ∀ host dwarf, splitDefect f host dwarf = 0) (host dwarf : ℝ) :
    f (host + dwarf) = f host + f dwarf := by
  have h := hdef host dwarf
  unfold splitDefect at h
  linarith

/-- Constant `μ` sends enclosed mass to a multiple of itself, and the defect vanishes. -/
theorem constant_mu_splits (k host dwarf : ℝ) :
    splitDefect (fun m => k * m) host dwarf = 0 := by
  unfold splitDefect
  ring

/-- The two-scalar parent has no aether shear. -/
def parentC13 : ℝ := 0

theorem parent_is_luminal : c_T_sq parentC13 = 1 := by
  unfold parentC13
  exact c_T_sq_at_zero

end ResNova.HostParent

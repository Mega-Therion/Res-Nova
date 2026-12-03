import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Data.Real.Basic
import Mathlib.Data.Fin.VecNotation

/-!
# Handedness is visible only from one dimension up

The mirror flip of the plane, diag(1, −1), has determinant −1, so no rotation of the
plane realises it: from inside the plane a left hand cannot be turned into a right one.
Add one dimension and diag(1, −1, −1) is a rotation (determinant 1, orthogonal) that
acts on the plane z = 0 exactly as the flip. R.W. Yett's inside/outside reading of the
two hands; standard linear algebra. Claude Code CLI, 2026-12-02.
-/

namespace ChiralityOneUp

open Matrix

/-- The mirror flip of the plane. -/
def flip2 : Matrix (Fin 2) (Fin 2) ℝ := diagonal ![1, -1]

/-- The same flip with one dimension added: a half-turn about the x-axis. -/
def turn3 : Matrix (Fin 3) (Fin 3) ℝ := diagonal ![1, -1, -1]

theorem flip2_det : flip2.det = -1 := by
  simp [flip2, det_diagonal, Fin.prod_univ_two]

/-- Inside the plane the flip is not a rotation. -/
theorem flip2_not_rotation : flip2 ∉ specialOrthogonalGroup (Fin 2) ℝ := by
  intro h
  have := (mem_specialOrthogonalGroup_iff.mp h).2
  rw [flip2_det] at this
  norm_num at this

theorem turn3_det : turn3.det = 1 := by
  simp [turn3, det_diagonal, Fin.prod_univ_three]

theorem turn3_orthogonal : turn3ᵀ * turn3 = 1 := by
  rw [turn3, diagonal_transpose, diagonal_mul_diagonal, ← diagonal_one]
  congr 1
  ext i
  fin_cases i <;> norm_num

/-- One dimension up, the flip is a rotation. -/
theorem turn3_rotation : turn3 ∈ specialOrthogonalGroup (Fin 3) ℝ := by
  rw [mem_specialOrthogonalGroup_iff]
  refine ⟨?_, turn3_det⟩
  rw [mem_orthogonalGroup_iff']
  exact turn3_orthogonal

/-- On the plane z = 0 the rotation acts exactly as the flip. -/
theorem turn3_restricts (x y : ℝ) :
    turn3 *ᵥ ![x, y, 0] = ![(flip2 *ᵥ ![x, y]) 0, (flip2 *ᵥ ![x, y]) 1, 0] := by
  ext i
  fin_cases i <;> simp [turn3, flip2, mulVec_diagonal]

#print axioms flip2_not_rotation
#print axioms turn3_rotation
#print axioms turn3_restricts

end ChiralityOneUp

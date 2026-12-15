-- E8SimpleRootRealIndependence.lean
-- Exact coordinate-matrix determinant and real linear independence of the
-- eight doubled E8 simple roots. Algebraic linear algebra only; no lattice
-- covolume theorem, theta modularity, operator, mass-gap, or physics is proved.

import E8Roots
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic.NormDet

/-!
# Real linear independence of the E8 simple roots

`E8Roots` defines eight simple roots in the doubled integer coordinate model.
This module forms the explicit `8 × 8` matrix whose columns are those roots and
proves that its determinant is exactly `256`. After casting the determinant to
the reals, mathlib's nonsingular-matrix column-independence theorem implies
that the eight roots are linearly independent over `ℝ`.

The nonzero value `256 = 2^8` is a normalization fact about the **doubled**
coordinate realization. It is not a covolume or unimodularity theorem. In
particular, this file does not rescale the lattice by `1/2`, does not construct
a mathlib `ZLattice` basis, and does not prove theta-series modularity.
-/

namespace ResNova.E8SimpleRootRealIndependence

open ResNova.E8Roots

/-- Explicit matrix whose columns are the eight doubled simple roots, with rows
indexed by coordinates. -/
def simpleRootMatrixInt : Matrix (Fin 8) (Fin 8) ℤ :=
  !![2, 0, 0, 0, 0, 0, 0, -1;
     -2, 2, 0, 0, 0, 0, 0, -1;
     0, -2, 2, 0, 0, 0, 0, -1;
     0, 0, -2, 2, 0, 0, 0, -1;
     0, 0, 0, -2, 2, 0, 0, -1;
     0, 0, 0, 0, -2, 2, 0, 1;
     0, 0, 0, 0, 0, -2, 2, 1;
     0, 0, 0, 0, 0, 0, 2, -1]

/-- The matrix entries are exactly the simple-root coordinates. -/
theorem simpleRootMatrixInt_apply (i j : Fin 8) :
    simpleRootMatrixInt i j = simpleRoot j i := by
  fin_cases i <;> fin_cases j <;> decide

/-- The determinant of the doubled simple-root coordinate matrix is `256`. -/
theorem simpleRootMatrixInt_determinant_eq_256 :
    Matrix.det simpleRootMatrixInt = 256 := by
  unfold simpleRootMatrixInt
  eval_det

/-- The same matrix with entries cast to the reals. -/
def simpleRootMatrixReal : Matrix (Fin 8) (Fin 8) ℝ :=
  fun i j => (simpleRoot j i : ℝ)

/-- The real matrix is the integer coordinate matrix cast entrywise. -/
lemma simpleRootMatrixReal_eq_intCast :
    simpleRootMatrixReal = simpleRootMatrixInt.map fun x : ℤ => (x : ℝ) := by
  ext i j
  simp only [Matrix.map_apply, simpleRootMatrixReal]
  rw [simpleRootMatrixInt_apply]

/-- The real simple-root matrix is nonsingular. -/
theorem simpleRootMatrixReal_det_ne_zero :
    Matrix.det simpleRootMatrixReal ≠ 0 := by
  rw [simpleRootMatrixReal_eq_intCast]
  rw [← Int.cast_det simpleRootMatrixInt]
  rw [simpleRootMatrixInt_determinant_eq_256]
  norm_num

/-- The eight doubled simple roots are linearly independent over the reals. -/
theorem simpleRootReal_linearIndependent :
    LinearIndependent ℝ (fun j i => (simpleRoot j i : ℝ)) := by
  exact Matrix.linearIndependent_cols_of_det_ne_zero simpleRootMatrixReal_det_ne_zero

#print axioms simpleRootMatrixInt_apply
#print axioms simpleRootMatrixInt_determinant_eq_256
#print axioms simpleRootMatrixReal_eq_intCast
#print axioms simpleRootMatrixReal_det_ne_zero
#print axioms simpleRootReal_linearIndependent

end ResNova.E8SimpleRootRealIndependence

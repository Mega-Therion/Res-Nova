-- E8SimpleRootCovolume.lean
-- Mathlib ZLattice packaging and covolume normalization for the integer span
-- of the eight doubled E8 simple roots. Lattice measure/linear algebra only;
-- no theta modularity, operator, mass-gap, or physical interpretation is proved.

import E8SimpleRootRealIndependence
import Mathlib.Algebra.Module.ZLattice.Covolume
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas


/-!
# Covolume normalization of the E8 simple-root lattice span

This module packages the eight independent doubled simple roots as a real
`Module.Basis`, restricts that basis to the integers with mathlib's
`Basis.restrictScalars`, and applies `ZLattice.covolume_eq_det`.

The doubled-coordinate simple-root span has covolume `256 = 2^8`. Scaling every
basis vector by `1/2`, the normalization that undoes the corpus' doubled
coordinates, gives covolume `1`.

Boundary: the covolume statements here are about the mathlib integer spans
constructed below. `E8SimpleRootLatticeBasis` separately proves the unique
integer simple-root coordinate theorem for the corpus' doubled lattice. A
separate coercion/set-identification artifact should connect those objects
inside mathlib before this is described as a fully transported covolume theorem
for the original embedded lattice set. This file does not prove dual-lattice
self-duality, theta-series modularity, Poisson summation, or any physics.
-/

namespace ResNova.E8SimpleRootCovolume

open Module
open ResNova.E8Roots
open ResNova.E8SimpleRootRealIndependence

/-- The eight doubled simple roots as real coordinate vectors. -/
def simpleRootRealVec (j : Fin 8) : Fin 8 → ℝ :=
  fun i => (simpleRoot j i : ℝ)

theorem simpleRootRealVec_linearIndependent :
    LinearIndependent ℝ simpleRootRealVec :=
  simpleRootReal_linearIndependent

open scoped Classical in
/-- The real basis determined by the eight independent simple roots. -/
noncomputable def simpleRootRealBasis : Module.Basis (Fin 8) ℝ (Fin 8 → ℝ) :=
  basisOfPiSpaceOfLinearIndependent simpleRootRealVec_linearIndependent

/-- The integer span of the doubled simple roots in real coordinate space. -/
def doubledE8SimpleRootSpan : Submodule ℤ (Fin 8 → ℝ) :=
  Submodule.span ℤ (Set.range simpleRootRealBasis)

/-- The same simple-root basis, viewed as an integer basis of the doubled span. -/
noncomputable def doubledSimpleRootIntBasis :
    Module.Basis (Fin 8) ℤ doubledE8SimpleRootSpan :=
  simpleRootRealBasis.restrictScalars ℤ

instance : DiscreteTopology doubledE8SimpleRootSpan := by
  unfold doubledE8SimpleRootSpan
  infer_instance

instance : IsZLattice ℝ doubledE8SimpleRootSpan := by
  unfold doubledE8SimpleRootSpan
  infer_instance

theorem simpleRootMatrixReal_determinant_eq_256 :
    Matrix.det simpleRootMatrixReal = 256 := by
  rw [simpleRootMatrixReal_eq_intCast]
  rw [← Int.cast_det simpleRootMatrixInt]
  rw [simpleRootMatrixInt_determinant_eq_256]
  norm_num

theorem doubledE8SimpleRootSpan_covolume_eq_256 :
    ZLattice.covolume doubledE8SimpleRootSpan = 256 := by
  rw [ZLattice.covolume_eq_det doubledE8SimpleRootSpan
    doubledSimpleRootIntBasis]
  have hbasisfun : ((↑) ∘ doubledSimpleRootIntBasis) = simpleRootRealBasis := by
    funext i
    unfold doubledSimpleRootIntBasis
    exact Module.Basis.restrictScalars_apply ℤ simpleRootRealBasis i
  rw [hbasisfun]
  have hmatrix :
      Matrix.of simpleRootRealBasis = simpleRootMatrixReal.transpose := by
    ext i j
    simp only [Matrix.of_apply, Matrix.transpose_apply]
    simp [simpleRootRealBasis, simpleRootRealVec, simpleRootMatrixReal]
  rw [hmatrix, Matrix.det_transpose, simpleRootMatrixReal_determinant_eq_256]
  norm_num


/-- Scaling factor converting the doubled coordinate realization to the standard root normalization. -/
noncomputable def normalizedSimpleRootRealBasis : Module.Basis (Fin 8) ℝ (Fin 8 → ℝ) :=
  simpleRootRealBasis.isUnitSMul (w := fun _ => (1 / 2 : ℝ))
    (fun _ => isUnit_iff_ne_zero.mpr (by norm_num : (1 / 2 : ℝ) ≠ 0))

/-- The standard-normalized integer span of the simple roots. -/
def normalizedE8SimpleRootSpan : Submodule ℤ (Fin 8 → ℝ) :=
  Submodule.span ℤ (Set.range normalizedSimpleRootRealBasis)

/-- The scaled simple-root basis as an integer basis of its span. -/
noncomputable def normalizedSimpleRootIntBasis :
    Module.Basis (Fin 8) ℤ normalizedE8SimpleRootSpan :=
  normalizedSimpleRootRealBasis.restrictScalars ℤ

instance : DiscreteTopology normalizedE8SimpleRootSpan := by
  unfold normalizedE8SimpleRootSpan
  infer_instance

instance : IsZLattice ℝ normalizedE8SimpleRootSpan := by
  unfold normalizedE8SimpleRootSpan
  infer_instance

theorem normalizedE8SimpleRootSpan_covolume_eq_one :
    ZLattice.covolume normalizedE8SimpleRootSpan = 1 := by
  rw [ZLattice.covolume_eq_det normalizedE8SimpleRootSpan
    normalizedSimpleRootIntBasis]
  have hbasisfun : ((↑) ∘ normalizedSimpleRootIntBasis) =
      normalizedSimpleRootRealBasis := by
    funext i
    unfold normalizedSimpleRootIntBasis
    exact Module.Basis.restrictScalars_apply ℤ normalizedSimpleRootRealBasis i
  rw [hbasisfun]
  have hmatrix :
      Matrix.of normalizedSimpleRootRealBasis =
        (1 / 2 : ℝ) • simpleRootMatrixReal.transpose := by
    ext i j
    simp only [Matrix.of_apply, Matrix.transpose_apply, Matrix.smul_apply]
    have hscale : normalizedSimpleRootRealBasis i =
        (1 / 2 : ℝ) • simpleRootRealBasis i := by
      unfold normalizedSimpleRootRealBasis
      exact Module.Basis.isUnitSMul_apply _ i
    rw [hscale]
    simp [simpleRootRealBasis, simpleRootRealVec, simpleRootMatrixReal]
  rw [hmatrix, Matrix.det_smul, Matrix.det_transpose,
    simpleRootMatrixReal_determinant_eq_256]
  norm_num

#print axioms simpleRootRealVec_linearIndependent
#print axioms simpleRootMatrixReal_determinant_eq_256
#print axioms doubledE8SimpleRootSpan_covolume_eq_256
#print axioms normalizedE8SimpleRootSpan_covolume_eq_one

end ResNova.E8SimpleRootCovolume

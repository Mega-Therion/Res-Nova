-- E8SimpleRootNormalizedTransport.lean
-- Normalized lattice-set transport for the corpus E8 lattice, using the
-- covolume module's canonical simple-root span. Lattice algebra only; no dual
-- lattice, theta modularity, operator, mass-gap, or physics is proved.

import E8SimpleRootLatticeTransport

/-!
# Normalized transport of the corpus E8 lattice

`E8SimpleRootLatticeTransport` identifies the doubled corpus lattice image
with the covolume module's doubled simple-root span. This module scales that
set-level transport by `1/2`, the normalization that undoes the corpus'
doubled coordinates.

The proof uses mathlib's pointwise scalar-multiplication theorem for integer
spans and the canonical doubled lattice-set transport theorem. It does not
prove dual-lattice self-duality, theta-series modularity, Poisson summation,
or any physical statement.
-/

namespace ResNova.E8SimpleRootNormalizedTransport

open ResNova.E8Roots
open scoped Pointwise

/-- The standard-normalized real image of the corpus' doubled E8 lattice. -/
def normalizedE8LatticeRealImage : Set (Fin 8 → ℝ) :=
  (fun x => (1 / 2 : ℝ) • x) ''
    E8SimpleRootLatticeTransport.doubledE8LatticeRealImage

/-- Each normalized simple-root basis vector is half the corresponding doubled
simple-root basis vector. -/
lemma normalizedSimpleRootRealBasis_apply (j : Fin 8) :
    E8SimpleRootCovolume.normalizedSimpleRootRealBasis j =
      (1 / 2 : ℝ) • E8SimpleRootCovolume.simpleRootRealBasis j := by
  unfold E8SimpleRootCovolume.normalizedSimpleRootRealBasis
  exact Module.Basis.isUnitSMul_apply _ j

/-- The normalized simple-root span is the `1/2` pointwise scaling of the
doubled simple-root span. -/
theorem normalizedE8SimpleRootSpan_eq_smul_doubledSpan :
    E8SimpleRootCovolume.normalizedE8SimpleRootSpan =
      (1 / 2 : ℝ) • E8SimpleRootCovolume.doubledE8SimpleRootSpan := by
  unfold E8SimpleRootCovolume.normalizedE8SimpleRootSpan
    E8SimpleRootCovolume.normalizedSimpleRootRealBasis
    E8SimpleRootCovolume.doubledE8SimpleRootSpan
  symm
  exact ZSpan.smul E8SimpleRootCovolume.simpleRootRealBasis
    (show (1 / 2 : ℝ) ≠ 0 by norm_num)

/-- The normalized simple-root lattice span is exactly the half-scaled real
image of the corpus' doubled E8 lattice. -/
theorem normalizedE8SimpleRootSpan_eq_scaledLatticeRealImage :
    (E8SimpleRootCovolume.normalizedE8SimpleRootSpan : Set (Fin 8 → ℝ)) =
      normalizedE8LatticeRealImage := by
  calc (E8SimpleRootCovolume.normalizedE8SimpleRootSpan : Set (Fin 8 → ℝ))
      = (((1 / 2 : ℝ) • E8SimpleRootCovolume.doubledE8SimpleRootSpan :
          Submodule ℤ (Fin 8 → ℝ)) : Set (Fin 8 → ℝ)) := by
        rw [normalizedE8SimpleRootSpan_eq_smul_doubledSpan]
    _ = (1 / 2 : ℝ) •
          (E8SimpleRootCovolume.doubledE8SimpleRootSpan : Set (Fin 8 → ℝ)) :=
        Submodule.coe_pointwise_smul _ _
    _ = (1 / 2 : ℝ) •
          E8SimpleRootLatticeTransport.doubledE8LatticeRealImage := by
        rw [E8SimpleRootLatticeTransport.doubledE8SimpleRootSpan_eq_latticeRealImage]
    _ = normalizedE8LatticeRealImage := rfl

#print axioms normalizedSimpleRootRealBasis_apply
#print axioms normalizedE8SimpleRootSpan_eq_smul_doubledSpan
#print axioms normalizedE8SimpleRootSpan_eq_scaledLatticeRealImage

end ResNova.E8SimpleRootNormalizedTransport

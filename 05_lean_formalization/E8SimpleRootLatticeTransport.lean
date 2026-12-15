-- E8SimpleRootLatticeTransport.lean
-- Set-level transport between the corpus' doubled E8 lattice predicate and the
-- integer span of its simple roots in real coordinate space. Algebraic lattice
-- transport only; no covolume theorem, dual lattice, theta modularity,
-- operator, mass-gap, or physics is proved.

import E8SimpleRootCovolume
import E8SimpleRootLatticeBasis
import Mathlib.LinearAlgebra.Basis.Submodule
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic

/-!
# Transport from the corpus E8 lattice to the mathlib simple-root span

`E8SimpleRootLatticeBasis` proves that every vector in the corpus' doubled E8
lattice has unique integer simple-root coordinates. This module casts that
integer coordinate model into real coordinate space and proves the missing
set-level identification with the integer span of the eight simple roots.

This is the doubled-coordinate transport theorem only. It does not prove the
measure-theoretic covolume theorem, dual-lattice self-duality, theta-series
modularity, Poisson summation, or any physical statement.
-/

namespace ResNova.E8SimpleRootLatticeTransport

open ResNova.E8Roots
open ResNova.E8SimpleRootLatticeBasis
open ResNova.E8SimpleRootRealIndependence

/-- The eight doubled simple roots as real coordinate vectors, canonically
reusing the covolume module's realization. -/
def simpleRootRealVec (j : Fin 8) : Fin 8 → ℝ :=
  E8SimpleRootCovolume.simpleRootRealVec j

theorem simpleRootRealVec_linearIndependent :
    LinearIndependent ℝ simpleRootRealVec :=
  E8SimpleRootCovolume.simpleRootRealVec_linearIndependent

/-- The real basis determined by the eight independent simple roots,
canonically reused from the covolume artifact. -/
noncomputable def simpleRootRealBasis : Module.Basis (Fin 8) ℝ (Fin 8 → ℝ) :=
  E8SimpleRootCovolume.simpleRootRealBasis

/-- The integer span of the doubled simple roots in real coordinate space,
canonically reused from the covolume artifact. -/
def doubledE8SimpleRootSpan : Submodule ℤ (Fin 8 → ℝ) :=
  E8SimpleRootCovolume.doubledE8SimpleRootSpan

/-- Coordinatewise cast of corpus integer vectors into real coordinate space. -/
def realVecOfIntVec (y : Vec) : Fin 8 → ℝ :=
  fun i => (y i : ℝ)

/-- The image of the corpus' doubled E8 lattice in real coordinate space. -/
def doubledE8LatticeRealImage : Set (Fin 8 → ℝ) :=
  realVecOfIntVec '' {y | InE8Lattice y}

/-- Casting a simple-root combination is the corresponding real sum of basis vectors. -/
lemma realVecOfIntVec_simpleRootCombination (c : Fin 8 → ℤ) :
    realVecOfIntVec (simpleRootCombination c) =
      ∑ j, algebraMap ℤ ℝ (c j) • E8SimpleRootCovolume.simpleRootRealBasis j := by
  funext i
  simp [realVecOfIntVec, simpleRootCombination, E8SimpleRootCovolume.simpleRootRealBasis,
    E8SimpleRootCovolume.simpleRootRealVec, Finset.sum_apply, smul_eq_mul]

/-- The doubled mathlib simple-root span is exactly the real embedding of the
corpus' doubled E8 lattice. -/
theorem doubledE8SimpleRootSpan_eq_latticeRealImage :
    (E8SimpleRootCovolume.doubledE8SimpleRootSpan : Set (Fin 8 → ℝ)) = doubledE8LatticeRealImage := by
  ext x
  constructor
  · intro hx
    have hcoords :=
      (E8SimpleRootCovolume.simpleRootRealBasis.mem_span_iff_repr_mem ℤ x).mp hx
    let c : Fin 8 → ℤ := fun j => Classical.choose (hcoords j)
    have hc : ∀ j, algebraMap ℤ ℝ (c j) = E8SimpleRootCovolume.simpleRootRealBasis.repr x j :=
      fun j => Classical.choose_spec (hcoords j)
    refine ⟨simpleRootCombination c, lattice_simpleRootCombination c, ?_⟩
    calc realVecOfIntVec (simpleRootCombination c)
        = ∑ j, algebraMap ℤ ℝ (c j) • E8SimpleRootCovolume.simpleRootRealBasis j :=
          realVecOfIntVec_simpleRootCombination c
      _ = ∑ j, E8SimpleRootCovolume.simpleRootRealBasis.repr x j • E8SimpleRootCovolume.simpleRootRealBasis j := by
          apply Finset.sum_congr rfl
          intro j _
          rw [hc j]
      _ = x := E8SimpleRootCovolume.simpleRootRealBasis.sum_repr x
  · rintro ⟨y, hy, rfl⟩
    rcases (simpleRoot_lattice_basis y).mp hy with ⟨c, hc, _⟩
    subst y
    rw [realVecOfIntVec_simpleRootCombination]
    refine Submodule.sum_mem _ fun j _ => ?_
    rw [algebraMap_smul ℝ]
    exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨j, rfl⟩)

#print axioms simpleRootRealVec_linearIndependent
#print axioms realVecOfIntVec_simpleRootCombination
#print axioms doubledE8SimpleRootSpan_eq_latticeRealImage

end ResNova.E8SimpleRootLatticeTransport

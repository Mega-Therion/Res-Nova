-- E8SimpleRootLatticeBasis.lean
-- Unique simple-root coordinates for the doubled E8 lattice. Finite integer
-- linear algebra only; no covolume theorem, theta modularity, operator,
-- mass-gap, or physical interpretation is proved.

import E8SimpleRootGeneration
import Mathlib.Tactic

/-!
# Unique simple-root coordinates for the doubled E8 lattice

`E8SimpleRootGeneration` proves that every vector in the corpus' doubled E8
lattice is an integer combination of the eight simple roots. This module adds
the inverse-function uniqueness half: the same inverse coefficient formulas
recover the coefficients of any simple-root combination. Together these facts
give an exact existence-and-uniqueness lattice-coordinate theorem.

This is still finite integer linear algebra in the doubled coordinate model. It
is not yet a mathlib `ZLattice`/measure-theoretic covolume artifact.
-/

namespace ResNova.E8SimpleRootLatticeBasis

open ResNova.E8Roots
open ResNova.E8SimpleRootGeneration

/-- Coordinatewise integer linear combination of the eight simple roots. -/
def simpleRootCombination (c : Fin 8 → ℤ) : Vec :=
  fun i => ∑ j, c j * simpleRoot j i

/-- The inverse coefficient map is a left inverse on simple-root combinations. -/
theorem simpleRootCoeff_combination (c : Fin 8 → ℤ) (j : Fin 8) :
    simpleRootCoeff (simpleRootCombination c) j = c j := by
  fin_cases j <;> simp [simpleRootCoeff, coeffNumerator, coeffDenominator,
    simpleRootCombination, Fin.sum_univ_eight, simpleRoot] <;> omega

/-- Integer coefficients of a simple-root combination are unique. -/
theorem simpleRoot_coefficient_unique {c d : Fin 8 → ℤ}
    (h : simpleRootCombination c = simpleRootCombination d) :
    c = d := by
  funext j
  calc c j = simpleRootCoeff (simpleRootCombination c) j := by
        rw [simpleRootCoeff_combination]
    _ = simpleRootCoeff (simpleRootCombination d) j := by rw [h]
    _ = d j := by rw [simpleRootCoeff_combination]

/-- A simple-root combination is the finite sum of integer-scaled roots. -/
lemma simpleRootCombination_eq_sum (c : Fin 8 → ℤ) :
    simpleRootCombination c = ∑ j, c j • simpleRoot j := by
  funext i
  simp [simpleRootCombination, Finset.sum_apply, smul_eq_mul]

/-- Every integer combination of the simple roots lies in the doubled lattice. -/
theorem lattice_simpleRootCombination (c : Fin 8 → ℤ) :
    InE8Lattice (simpleRootCombination c) := by
  rw [simpleRootCombination_eq_sum]
  exact Finset.sum_induction (fun j => c j • simpleRoot j) InE8Lattice
    (fun x y hx hy => lattice_add hx hy) lattice_zero
    (fun j _ => lattice_smul_int (simpleRoot_isRoot j).1)

/-- The doubled lattice is exactly the lattice of unique integer simple-root coordinates. -/
theorem simpleRoot_lattice_basis (y : Vec) :
    InE8Lattice y ↔ ∃! c : Fin 8 → ℤ, simpleRootCombination c = y := by
  constructor
  · intro hy
    rcases simpleRoot_generation y hy with ⟨c, hc⟩
    have hcfun : simpleRootCombination c = y := by
      funext i
      exact (hc i).symm
    refine ⟨c, hcfun, ?_⟩
    intro d hd
    exact simpleRoot_coefficient_unique (hd.trans hcfun.symm)
  · rintro ⟨c, hc, _⟩
    rw [← hc]
    exact lattice_simpleRootCombination c

#print axioms simpleRootCoeff_combination
#print axioms simpleRoot_coefficient_unique
#print axioms lattice_simpleRootCombination
#print axioms simpleRoot_lattice_basis

end ResNova.E8SimpleRootLatticeBasis

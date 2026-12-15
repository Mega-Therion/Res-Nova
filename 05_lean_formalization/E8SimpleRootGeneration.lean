-- E8SimpleRootGeneration.lean
-- Constructive integer generation of the doubled E8 lattice by its eight
-- simple roots. Algebraic lattice arithmetic only; no theta modularity,
-- covolume theorem, operator, mass-gap, or physical interpretation is proved.

import E8Roots
import Mathlib.Tactic

/-!
# Constructive generation of the doubled E8 lattice by simple roots

The inverse coefficient formulas used here were isolated in the 2026-12-15
number-theory pass 13. This module makes them machine-checked: for every vector
in the corpus' doubled E8 lattice, the displayed coefficient numerators are
divisible by their denominators, and the resulting integer coefficients rebuild
the vector coordinatewise in the simple-root basis.

This is an explicit integer-span generation theorem in the doubled coordinate
model. It does not by itself prove coefficient uniqueness, a covolume/index
theorem, lattice-theta modularity, or any physics.
-/

namespace ResNova.E8SimpleRootGeneration

open ResNova.E8Roots

/-- Numerators of the rational inverse coefficients in the simple-root basis. -/
def coeffNumerator : Fin 8 → Vec → ℤ
  | 0, y => y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - y 6 + y 7
  | 1, y => -y 2 - y 3 - y 4 - y 5 - y 6 + y 7
  | 2, y => -y 0 - y 1 - y 2 - 3*y 3 - 3*y 4 - 3*y 5 - 3*y 6 + 3*y 7
  | 3, y => -y 0 - y 1 - y 2 - y 3 - 2*y 4 - 2*y 5 - 2*y 6 + 2*y 7
  | 4, y => -3*y 0 - 3*y 1 - 3*y 2 - 3*y 3 - 3*y 4 - 5*y 5 - 5*y 6 + 5*y 7
  | 5, y => -y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - 2*y 6 + 2*y 7
  | 6, y => -y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - y 6 + 3*y 7
  | 7, y => -y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - y 6 + y 7

/-- Denominators of the rational inverse coefficients in the simple-root basis. -/
def coeffDenominator : Fin 8 → ℤ
  | 0 => 4
  | 1 => 2
  | 2 => 4
  | 3 => 2
  | 4 => 4
  | 5 => 2
  | 6 => 4
  | 7 => 2

/-- Constructive integer coefficients of a lattice vector in the simple-root basis. -/
def simpleRootCoeff (y : Vec) (j : Fin 8) : ℤ :=
  coeffNumerator j y / coeffDenominator j

/-- The inverse-coefficient numerators are integral on every doubled-lattice vector. -/
theorem coeffNumerator_dvd (y : Vec) (hy : InE8Lattice y) (j : Fin 8) :
    coeffDenominator j ∣ coeffNumerator j y := by
  rcases hy with ⟨hpar, hsumlat⟩
  rw [Fin.sum_univ_eight] at hsumlat
  rcases hpar with heven | hodd
  · have e0 := heven 0
    have e1 := heven 1
    have e2 := heven 2
    have e3 := heven 3
    have e4 := heven 4
    have e5 := heven 5
    have e6 := heven 6
    have e7 := heven 7
    rcases e0 with ⟨x0, hx0⟩
    rcases e1 with ⟨x1, hx1⟩
    rcases e2 with ⟨x2, hx2⟩
    rcases e3 with ⟨x3, hx3⟩
    rcases e4 with ⟨x4, hx4⟩
    rcases e5 with ⟨x5, hx5⟩
    rcases e6 with ⟨x6, hx6⟩
    rcases e7 with ⟨x7, hx7⟩
    fin_cases j <;> simp [coeffDenominator, coeffNumerator] <;> omega
  · have o0 := hodd 0
    have o1 := hodd 1
    have o2 := hodd 2
    have o3 := hodd 3
    have o4 := hodd 4
    have o5 := hodd 5
    have o6 := hodd 6
    have o7 := hodd 7
    rcases o0 with ⟨x0, hx0⟩
    rcases o1 with ⟨x1, hx1⟩
    rcases o2 with ⟨x2, hx2⟩
    rcases o3 with ⟨x3, hx3⟩
    rcases o4 with ⟨x4, hx4⟩
    rcases o5 with ⟨x5, hx5⟩
    rcases o6 with ⟨x6, hx6⟩
    rcases o7 with ⟨x7, hx7⟩
    fin_cases j <;> simp [coeffDenominator, coeffNumerator] <;> omega

/-- Each constructive coefficient is the exact quotient of its certified numerator. -/
theorem coeff_eq_numerator (y : Vec) (hy : InE8Lattice y) (j : Fin 8) :
    coeffDenominator j * simpleRootCoeff y j = coeffNumerator j y := by
  calc coeffDenominator j * simpleRootCoeff y j
      = simpleRootCoeff y j * coeffDenominator j := by rw [mul_comm]
    _ = coeffNumerator j y := by
      simpa [simpleRootCoeff] using Int.ediv_mul_cancel (coeffNumerator_dvd y hy j)

/-- Every doubled-E8 lattice vector is an integer linear combination of the simple roots. -/
theorem simpleRoot_generation (y : Vec) (hy : InE8Lattice y) :
    ∃ c : Fin 8 → ℤ, ∀ i, y i = ∑ j, c j * simpleRoot j i := by
  refine ⟨simpleRootCoeff y, ?_⟩
  intro i
  have k0 : 4 * simpleRootCoeff y 0 =
      y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - y 6 + y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 0
  have k1 : 2 * simpleRootCoeff y 1 =
      -y 2 - y 3 - y 4 - y 5 - y 6 + y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 1
  have k2 : 4 * simpleRootCoeff y 2 =
      -y 0 - y 1 - y 2 - 3*y 3 - 3*y 4 - 3*y 5 - 3*y 6 + 3*y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 2
  have k3 : 2 * simpleRootCoeff y 3 =
      -y 0 - y 1 - y 2 - y 3 - 2*y 4 - 2*y 5 - 2*y 6 + 2*y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 3
  have k4 : 4 * simpleRootCoeff y 4 =
      -3*y 0 - 3*y 1 - 3*y 2 - 3*y 3 - 3*y 4 - 5*y 5 - 5*y 6 + 5*y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 4
  have k5 : 2 * simpleRootCoeff y 5 =
      -y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - 2*y 6 + 2*y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 5
  have k6 : 4 * simpleRootCoeff y 6 =
      -y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - y 6 + 3*y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 6
  have k7 : 2 * simpleRootCoeff y 7 =
      -y 0 - y 1 - y 2 - y 3 - y 4 - y 5 - y 6 + y 7 := by
    simpa [coeffDenominator, coeffNumerator] using coeff_eq_numerator y hy 7
  fin_cases i <;> simp [Fin.sum_univ_eight, simpleRoot] <;> omega

#print axioms coeffNumerator_dvd
#print axioms coeff_eq_numerator
#print axioms simpleRoot_generation

end ResNova.E8SimpleRootGeneration

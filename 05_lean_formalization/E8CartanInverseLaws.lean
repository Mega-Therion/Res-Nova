-- E8CartanInverseLaws.lean
-- Inverse-free integer inverse laws for the explicit E8 Cartan matrix.
-- Matrix algebra only; no lattice self-duality, theta modularity, operator,
-- mass-gap, or physics is proved.

import E8CartanDeterminant
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-!
# Inverse-free E8 Cartan inverse laws

`E8CartanDeterminant` proves `det cartanE8 = 1` over `ℤ`. This module uses
mathlib's nonsingular-inverse machinery to expose the resulting integer matrix
inverse laws without computing or displaying explicit inverse entries.

These laws are only the coefficient-inversion ingredient needed by a later
dual-lattice proof. They do not define the dual lattice, prove self-duality,
or make any analytic or physical claim.
-/

namespace E8CartanInverseLaws

open ResNova.E8Roots

/-- The integer Cartan determinant is a unit. -/
theorem cartanE8_det_isUnit : IsUnit (Matrix.det cartanE8) := by
  rw [E8CartanDeterminant.cartanE8_determinant_eq_one]
  exact isUnit_one

/-- The nonsingular integer inverse is a right inverse of `cartanE8`. -/
theorem cartanE8_mul_inverse : cartanE8 * cartanE8⁻¹ = 1 :=
  Matrix.mul_nonsing_inv cartanE8 cartanE8_det_isUnit

/-- The nonsingular integer inverse is a left inverse of `cartanE8`. -/
theorem cartanE8_inverse_mul : cartanE8⁻¹ * cartanE8 = 1 :=
  Matrix.nonsing_inv_mul cartanE8 cartanE8_det_isUnit

#print axioms cartanE8_det_isUnit
#print axioms cartanE8_mul_inverse
#print axioms cartanE8_inverse_mul

end E8CartanInverseLaws

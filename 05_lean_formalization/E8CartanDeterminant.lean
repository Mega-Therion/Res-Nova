-- E8CartanDeterminant.lean
-- Exact finite matrix arithmetic for the E8 Cartan matrix. This is a narrow
-- determinant receipt only; it is not yet a proof that the simple roots
-- generate the full E8 lattice.

import E8Roots
import Mathlib.Tactic.NormDet

/-!
# E8 Cartan determinant receipt

`E8Roots` defines the explicit E8 Cartan matrix `cartanE8` on the doubled
integer lattice and proves that the simple-root Gram matrix is entrywise
`4 * cartanE8`. This module adds the deferred finite determinant computation:

* `det(cartanE8) = 1`;
* consequently, the doubled simple-root Gram determinant is `4^8 = 65536`.

These are exact finite integer matrix statements. They close the determinant
computation recorded as deferred in `E8Roots`, but they do **not** prove that
the simple roots generate the full E8 lattice. That lattice-generation statement
additionally requires a basis/span argument connecting lattice vectors to the
simple-root coordinates. No modular form, theta series, spectral gap, operator,
or physical claim is made here.
-/

namespace E8CartanDeterminant

open ResNova.E8Roots

/-- The Cartan determinant is exactly one. -/
theorem cartanE8_determinant_eq_one : Matrix.det cartanE8 = 1 := by
  unfold cartanE8
  eval_det

/-- The Cartan determinant is nonzero. -/
theorem cartanE8_determinant_ne_zero : Matrix.det cartanE8 ≠ 0 := by
  rw [cartanE8_determinant_eq_one]
  norm_num

/-- Gram matrix of the eight simple roots as a matrix. -/
def simpleRootGram : Matrix (Fin 8) (Fin 8) ℤ :=
  fun i j => dot (simpleRoot i) (simpleRoot j)

/-- The Gram matrix is literally `4` times the Cartan matrix. -/
theorem simpleRootGram_eq_four_smul_cartan :
    simpleRootGram = (4 : ℤ) • cartanE8 := by
  ext i j
  simp [simpleRootGram, gram_eq_four_cartan]

/-- The doubled simple-root Gram determinant is `4^8`. -/
theorem simpleRootGram_determinant_eq_four_pow_eight :
    Matrix.det simpleRootGram = 4 ^ 8 := by
  rw [simpleRootGram_eq_four_smul_cartan, Matrix.det_smul, cartanE8_determinant_eq_one]
  simp

/-- Numerical form of the doubled simple-root Gram determinant. -/
theorem simpleRootGram_determinant_eq_65536 :
    Matrix.det simpleRootGram = 65536 := by
  rw [simpleRootGram_determinant_eq_four_pow_eight]
  norm_num

#print axioms cartanE8_determinant_eq_one
#print axioms cartanE8_determinant_ne_zero
#print axioms simpleRootGram_eq_four_smul_cartan
#print axioms simpleRootGram_determinant_eq_four_pow_eight
#print axioms simpleRootGram_determinant_eq_65536

end E8CartanDeterminant

-- E8ThetaRamanujanHeckeReceipt.lean
-- Exact finite integer arithmetic extending the initial Eisenstein/delta receipt
-- through q^6. No general Hecke theory, modularity, or physics is proved here.

import E8ThetaRamanujanBridge

/-!
# E8 theta / Ramanujan delta q^4–q^6 coefficient and small Hecke receipt

This companion module extends `E8ThetaRamanujanBridge` from `q^3` through `q^6`
by the same explicit integer-convolution arithmetic. It then records two small
coefficient-level Hecke spot checks:

* `tau(2) tau(3) = tau(6)`;
* `tau(2)^2 - 2^11 = tau(4)`.

These are finite arithmetic checks on the initial coefficients only. They do
not prove the general Hecke recursion, multiplicativity for arbitrary coprime
indices, the Deligne bound, modularity, or any physical operator statement.
-/

namespace E8ThetaRamanujanHeckeReceipt

open E8ThetaRamanujanBridge

/-- Normalized E4 coefficients at `q^4` through `q^6`. -/
def eisenstein4Coeff4 : Int := 17520
def eisenstein4Coeff5 : Int := 30240
def eisenstein4Coeff6 : Int := 60480

/-- Normalized E6 coefficients at `q^4` through `q^6`. -/
def eisenstein6Coeff4 : Int := -532728
def eisenstein6Coeff5 : Int := -1575504
def eisenstein6Coeff6 : Int := -4058208

/-- Integer convolution coefficients of `E4^3` at `q^4` through `q^6`. -/
def eisenstein4CubeCoeff4 : Int :=
  3 * eisenstein4Coeff4 +
    6 * eisenstein4Coeff1 * eisenstein4Coeff3 +
    3 * eisenstein4Coeff2 * eisenstein4Coeff2 +
    3 * eisenstein4Coeff1 * eisenstein4Coeff1 * eisenstein4Coeff2
def eisenstein4CubeCoeff5 : Int :=
  3 * eisenstein4Coeff5 +
    6 * eisenstein4Coeff1 * eisenstein4Coeff4 +
    6 * eisenstein4Coeff2 * eisenstein4Coeff3 +
    3 * eisenstein4Coeff1 * eisenstein4Coeff1 * eisenstein4Coeff3 +
    3 * eisenstein4Coeff1 * eisenstein4Coeff2 * eisenstein4Coeff2
def eisenstein4CubeCoeff6 : Int :=
  3 * eisenstein4Coeff6 +
    6 * eisenstein4Coeff1 * eisenstein4Coeff5 +
    6 * eisenstein4Coeff2 * eisenstein4Coeff4 +
    3 * eisenstein4Coeff3 * eisenstein4Coeff3 +
    3 * eisenstein4Coeff1 * eisenstein4Coeff1 * eisenstein4Coeff4 +
    6 * eisenstein4Coeff1 * eisenstein4Coeff2 * eisenstein4Coeff3 +
    eisenstein4Coeff2 * eisenstein4Coeff2 * eisenstein4Coeff2

/-- Integer convolution coefficients of `E6^2` at `q^4` through `q^6`. -/
def eisenstein6SquareCoeff4 : Int :=
  2 * eisenstein6Coeff4 +
    2 * eisenstein6Coeff1 * eisenstein6Coeff3 +
    eisenstein6Coeff2 * eisenstein6Coeff2
def eisenstein6SquareCoeff5 : Int :=
  2 * eisenstein6Coeff5 +
    2 * eisenstein6Coeff1 * eisenstein6Coeff4 +
    2 * eisenstein6Coeff2 * eisenstein6Coeff3
def eisenstein6SquareCoeff6 : Int :=
  2 * eisenstein6Coeff6 +
    2 * eisenstein6Coeff1 * eisenstein6Coeff5 +
    2 * eisenstein6Coeff2 * eisenstein6Coeff4 +
    eisenstein6Coeff3 * eisenstein6Coeff3

/-- Initial Ramanujan tau coefficients as exact integers. -/
def ramanujanTau1 : Int := 1
def ramanujanTau2 : Int := -24
def ramanujanTau3 : Int := 252
def ramanujanTau4 : Int := -1472
def ramanujanTau5 : Int := 4830
def ramanujanTau6 : Int := -6048

/-- The normalized E4 coefficients at `q^4` through `q^6`. -/
theorem eisenstein4_coefficients_q4_to_q6 :
    eisenstein4Coeff4 = 17520 ∧ eisenstein4Coeff5 = 30240 ∧ eisenstein4Coeff6 = 60480 := by
  decide

/-- The normalized E6 coefficients at `q^4` through `q^6`. -/
theorem eisenstein6_coefficients_q4_to_q6 :
    eisenstein6Coeff4 = -532728 ∧ eisenstein6Coeff5 = -1575504 ∧ eisenstein6Coeff6 = -4058208 := by
  decide

/-- Integer convolution of `E4^3` at `q^4` through `q^6`. -/
theorem eisenstein4_cube_coefficients_q4_to_q6 :
    eisenstein4CubeCoeff4 = 396974160 ∧
    eisenstein4CubeCoeff5 = 4632858720 ∧
    eisenstein4CubeCoeff6 = 34413301440 := by
  decide

/-- Integer convolution of `E6^2` at `q^4` through `q^6`. -/
theorem eisenstein6_square_coefficients_q4_to_q6 :
    eisenstein6SquareCoeff4 = 399517776 ∧
    eisenstein6SquareCoeff5 = 4624512480 ∧
    eisenstein6SquareCoeff6 = 34423752384 := by
  decide

/-- The Jacobi difference is exactly `1728` times the first six tau coefficients. -/
theorem delta_coefficients_q1_to_q6_exact :
    eisenstein4CubeCoeff1 - eisenstein6SquareCoeff1 = 1728 * ramanujanTau1 ∧
    eisenstein4CubeCoeff2 - eisenstein6SquareCoeff2 = 1728 * ramanujanTau2 ∧
    eisenstein4CubeCoeff3 - eisenstein6SquareCoeff3 = 1728 * ramanujanTau3 ∧
    eisenstein4CubeCoeff4 - eisenstein6SquareCoeff4 = 1728 * ramanujanTau4 ∧
    eisenstein4CubeCoeff5 - eisenstein6SquareCoeff5 = 1728 * ramanujanTau5 ∧
    eisenstein4CubeCoeff6 - eisenstein6SquareCoeff6 = 1728 * ramanujanTau6 := by
  decide

/-- The first six Ramanujan coefficients used in the finite receipt. -/
theorem ramanujan_tau_q1_to_q6_values :
    ramanujanTau1 = 1 ∧ ramanujanTau2 = -24 ∧ ramanujanTau3 = 252 ∧
    ramanujanTau4 = -1472 ∧ ramanujanTau5 = 4830 ∧ ramanujanTau6 = -6048 := by
  decide

/-- Finite coefficient-level Hecke spot checks: coprime multiplicativity at `(2,3)`
    and the prime-power recursion at `(2,2)`. These are initial-window arithmetic
    checks only, not the general Hecke theorem. -/
theorem ramanujan_hecke_initial_spot_checks :
    ramanujanTau2 * ramanujanTau3 = ramanujanTau6 ∧
    ramanujanTau2 ^ 2 - (2 : Int) ^ 11 = ramanujanTau4 := by
  decide

#print axioms eisenstein4_coefficients_q4_to_q6
#print axioms eisenstein6_coefficients_q4_to_q6
#print axioms eisenstein4_cube_coefficients_q4_to_q6
#print axioms eisenstein6_square_coefficients_q4_to_q6
#print axioms delta_coefficients_q1_to_q6_exact
#print axioms ramanujan_tau_q1_to_q6_values
#print axioms ramanujan_hecke_initial_spot_checks

end E8ThetaRamanujanHeckeReceipt

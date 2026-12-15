-- E8NormalizedSimpleRootGram.lean
-- Normalized real Gram matrix of the E8 simple-root basis. Lattice algebra
-- only; no dual lattice, self-duality theorem, theta modularity, operator,
-- mass-gap, or physics is proved.

import E8SimpleRootNormalizedTransport

/-!
# Normalized E8 simple-root Gram matrix

The corpus proves the doubled simple-root Gram identity
`dot (simpleRoot i) (simpleRoot j) = 4 * cartanE8 i j`. The normalized basis is
half the doubled basis, so its real coordinate Gram matrix is exactly the
Cartan matrix. This is the generator-level integrality input for a later
self-duality proof; it is not itself a dual-lattice theorem.
-/

namespace ResNova.E8NormalizedSimpleRootGram

open ResNova.E8Roots
open ResNova.E8SimpleRootCovolume

def dotReal (x y : Fin 8 → ℝ) : ℝ :=
  ∑ k, x k * y k

lemma simpleRootRealBasis_apply (i k : Fin 8) :
    simpleRootRealBasis i k = (simpleRoot i k : ℝ) := by
  have hcoe : (⇑simpleRootRealBasis : Fin 8 → Fin 8 → ℝ) = simpleRootRealVec :=
    coe_basisOfPiSpaceOfLinearIndependent simpleRootRealVec_linearIndependent
  rw [hcoe, simpleRootRealVec]

lemma simpleRootRealBasis_dot_eq_cast (i j : Fin 8) :
    (∑ k, simpleRootRealBasis i k * simpleRootRealBasis j k) =
      (dot (simpleRoot i) (simpleRoot j) : ℝ) := by
  unfold dot
  rw [Int.cast_sum]
  apply Finset.sum_congr rfl
  intro k _
  rw [Int.cast_mul, simpleRootRealBasis_apply, simpleRootRealBasis_apply]

theorem normalizedSimpleRootRealBasis_dot_eq_cartan (i j : Fin 8) :
    dotReal (normalizedSimpleRootRealBasis i) (normalizedSimpleRootRealBasis j) =
      (cartanE8 i j : ℝ) := by
  rw [ResNova.E8SimpleRootNormalizedTransport.normalizedSimpleRootRealBasis_apply i]
  rw [ResNova.E8SimpleRootNormalizedTransport.normalizedSimpleRootRealBasis_apply j]
  simp only [dotReal, Pi.smul_apply, smul_eq_mul]
  have hfactor :
      (∑ k, (1 / 2 : ℝ) * simpleRootRealBasis i k *
        ((1 / 2 : ℝ) * simpleRootRealBasis j k)) =
        (1 / 4 : ℝ) * (∑ k, simpleRootRealBasis i k * simpleRootRealBasis j k) := by
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k _
    ring
  rw [hfactor, simpleRootRealBasis_dot_eq_cast, gram_eq_four_cartan]
  push_cast
  ring

#print axioms simpleRootRealBasis_apply
#print axioms simpleRootRealBasis_dot_eq_cast
#print axioms normalizedSimpleRootRealBasis_dot_eq_cartan

end ResNova.E8NormalizedSimpleRootGram

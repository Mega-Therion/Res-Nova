-- E8NormalizedLatticeSelfDuality.lean
-- Inverse-coefficient converse and coordinate self-duality of the normalized
-- E8 simple-root span. Lattice algebra only. No theta modularity, Poisson
-- summation, Theta_E8 = E4, operator, mass gap, or physics is proved.

import E8CartanInverseLaws
import E8NormalizedSimpleRootIntegrality
import E8SimpleRootNormalizedTransport
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-!
# Normalized E8 simple-root lattice self-duality

The merged rungs supply:

* the normalized simple-root Gram identity;
* integrality of `dotReal` on the normalized integer span;
* the integer Cartan inverse laws;
* the covolume-`1` span and its transport onto the half-scaled corpus lattice image.

This module proves the missing converse: a real coordinate vector whose inner
product with every normalized simple root is an integer lies in the normalized
span. Bilinearity promotes that generator test to the full coordinate dual.
Together with span integrality, the normalized span equals its coordinate dual.
Transport carries that equality onto `normalizedE8LatticeRealImage`.

Boundary: this is self-duality of this integer span for the coordinate dot
product. It does not prove theta modularity, Poisson summation, `Theta_E8 = E4`,
an operator, a mass gap, or any physics.
-/

namespace ResNova.E8NormalizedLatticeSelfDuality

open ResNova.E8Roots
open ResNova.E8SimpleRootCovolume
open ResNova.E8NormalizedSimpleRootGram
open ResNova.E8NormalizedSimpleRootIntegrality
open ResNova.E8SimpleRootNormalizedTransport
open E8CartanInverseLaws

/-- Real coordinates of a vector in the normalized simple-root basis. -/
noncomputable def basisCoord (y : Fin 8 → ℝ) : Fin 8 → ℝ :=
  normalizedSimpleRootRealBasis.repr y

lemma basisCoord_sum (y : Fin 8 → ℝ) :
    y = ∑ i, basisCoord y i • normalizedSimpleRootRealBasis i := by
  simp [basisCoord, normalizedSimpleRootRealBasis.sum_repr y]

lemma dotReal_smul_right (c : ℝ) (x y : Fin 8 → ℝ) :
    dotReal x (c • y) = c * dotReal x y := by
  simp only [dotReal, Pi.smul_apply, smul_eq_mul]
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl ?_
  intro k _
  ring

lemma dotReal_sum_right (x : Fin 8 → ℝ) (f : Fin 8 → Fin 8 → ℝ) :
    dotReal x (∑ i, f i) = ∑ i, dotReal x (f i) := by
  simp only [dotReal]
  simp_rw [Finset.sum_apply, Finset.mul_sum]
  rw [Finset.sum_comm]

lemma mul_mulVec (M N : Matrix (Fin 8) (Fin 8) ℝ) (v : Fin 8 → ℝ) :
    (M * N).mulVec v = M.mulVec (N.mulVec v) := by
  ext i
  simp only [Matrix.mulVec_apply_eq_sum, Matrix.mul_apply, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl ?_
  intro k _
  refine Finset.sum_congr rfl ?_
  intro j _
  ring

lemma dotReal_basis_eq_cartan_mulVec (y : Fin 8 → ℝ) (j : Fin 8) :
    dotReal (normalizedSimpleRootRealBasis j) y =
      ((cartanE8.map (Int.castRingHom ℝ)).mulVec (basisCoord y)) j := by
  conv_lhs => rw [basisCoord_sum y]
  rw [dotReal_sum_right]
  simp_rw [dotReal_smul_right]
  have hterm :
      (∑ i, basisCoord y i *
          dotReal (normalizedSimpleRootRealBasis j)
            (normalizedSimpleRootRealBasis i)) =
        (∑ i, (cartanE8 j i : ℝ) * basisCoord y i) := by
    refine Finset.sum_congr rfl ?_
    intro i _
    rw [normalizedSimpleRootRealBasis_dot_eq_cartan, mul_comm]
  rw [hterm]
  simp [Matrix.mulVec_apply_eq_sum, Matrix.map_apply]

/-- Vectors integral against every normalized simple root. -/
def generatorIntegralSet : Set (Fin 8 → ℝ) :=
  {y | ∀ i, ∃ z : ℤ, dotReal (normalizedSimpleRootRealBasis i) y = z}

/-- The coordinate dual of the normalized simple-root span. -/
def normalizedE8Dual : Set (Fin 8 → ℝ) :=
  {y | ∀ x, x ∈ normalizedE8SimpleRootSpan → ∃ z : ℤ, dotReal x y = z}

theorem normalizedSpan_subset_dual :
    (normalizedE8SimpleRootSpan : Set (Fin 8 → ℝ)) ⊆ normalizedE8Dual := by
  intro y hy x hx
  exact dotReal_integral_of_mem_normalizedSpan hx hy

theorem generatorIntegral_of_mem_dual {y : Fin 8 → ℝ} (hy : y ∈ normalizedE8Dual) :
    y ∈ generatorIntegralSet := by
  intro i
  exact hy (normalizedSimpleRootRealBasis i)
    (Submodule.subset_span (Set.mem_range_self i))

theorem mem_dual_of_generatorIntegral {y : Fin 8 → ℝ}
    (h : y ∈ generatorIntegralSet) : y ∈ normalizedE8Dual := by
  intro x hx
  unfold normalizedE8SimpleRootSpan at hx
  refine Submodule.span_induction
      (p := fun x _ => ∃ z : ℤ, dotReal x y = (z : ℝ))
      ?base ?zero ?add ?smul hx
  · intro a ha
    obtain ⟨i, rfl⟩ := ha
    exact h i
  · exact ⟨0, by simp [dotReal_zero_left]⟩
  · intro a b _ _ ha hb
    obtain ⟨ma, hma⟩ := ha
    obtain ⟨mb, hmb⟩ := hb
    refine ⟨ma + mb, ?_⟩
    rw [dotReal_add_left, hma, hmb, Int.cast_add]
  · intro r a _ ha
    obtain ⟨m, hm⟩ := ha
    refine ⟨r * m, ?_⟩
    rw [dotReal_int_smul_left, hm, Int.cast_mul]

theorem generatorIntegralSet_eq_dual :
    generatorIntegralSet = normalizedE8Dual := by
  ext y
  constructor
  · exact mem_dual_of_generatorIntegral
  · exact generatorIntegral_of_mem_dual

private lemma cartan_cast_inverse_mul :
    (cartanE8⁻¹).map (Int.castRingHom ℝ) * cartanE8.map (Int.castRingHom ℝ) = 1 := by
  rw [← Matrix.map_mul, cartanE8_inverse_mul]
  exact Matrix.map_one (Int.castRingHom ℝ) (by simp) (by simp)

lemma cast_inverse_mulVec (v : Fin 8 → ℤ) (i : Fin 8) :
    (((cartanE8⁻¹).map (Int.castRingHom ℝ)).mulVec (fun j => (v j : ℝ))) i =
      ((∑ j, cartanE8⁻¹ i j * v j : ℤ) : ℝ) := by
  rw [Matrix.mulVec_apply_eq_sum]
  refine Eq.trans ?_ (map_sum (Int.castRingHom ℝ)
    (fun j => cartanE8⁻¹ i j * v j) Finset.univ).symm
  refine Finset.sum_congr rfl ?_
  intro j _
  rw [Matrix.map_apply]
  exact (map_mul (Int.castRingHom ℝ) (cartanE8⁻¹ i j) (v j)).symm

theorem mem_normalizedSpan_of_forall_generator_dot_integral {y : Fin 8 → ℝ}
    (h : ∀ i, ∃ z : ℤ, dotReal (normalizedSimpleRootRealBasis i) y = z) :
    y ∈ normalizedE8SimpleRootSpan := by
  classical
  let z : Fin 8 → ℤ := fun i => Classical.choose (h i)
  have hz : ∀ i, dotReal (normalizedSimpleRootRealBasis i) y = z i :=
    fun i => Classical.choose_spec (h i)
  let n : Fin 8 → ℤ := fun i => ∑ j, cartanE8⁻¹ i j * z j
  have hcoord : ∀ i, basisCoord y i = (n i : ℝ) := by
    intro i
    have hone : ((1 : Matrix (Fin 8) (Fin 8) ℝ).mulVec (basisCoord y)) i =
        basisCoord y i := by
      simp [Matrix.one_mulVec]
    rw [← hone, ← congr_fun
      (congr_arg (fun M : Matrix (Fin 8) (Fin 8) ℝ => M.mulVec (basisCoord y))
        cartan_cast_inverse_mul) i]
    rw [mul_mulVec]
    have hgram :
        (cartanE8.map (Int.castRingHom ℝ)).mulVec (basisCoord y) =
          fun j => (z j : ℝ) := by
      funext j
      rw [← dotReal_basis_eq_cartan_mulVec, hz]
    rw [hgram, cast_inverse_mulVec z i]
  have hyrep : y = ∑ i, (n i : ℝ) • normalizedSimpleRootRealBasis i := by
    conv_lhs => rw [basisCoord_sum y]
    simp_rw [hcoord]
  rw [hyrep]
  refine Submodule.sum_mem _ ?_
  intro i _
  rw [Int.cast_smul_eq_zsmul]
  exact Submodule.smul_mem _
    (n i) (Submodule.subset_span (Set.mem_range_self i))

theorem dual_subset_normalizedSpan :
    normalizedE8Dual ⊆ (normalizedE8SimpleRootSpan : Set (Fin 8 → ℝ)) := by
  intro y hy
  exact mem_normalizedSpan_of_forall_generator_dot_integral
    (generatorIntegral_of_mem_dual hy)

theorem normalizedE8SimpleRootSpan_eq_dual :
    (normalizedE8SimpleRootSpan : Set (Fin 8 → ℝ)) = normalizedE8Dual := by
  apply Set.Subset.antisymm
  · exact normalizedSpan_subset_dual
  · exact dual_subset_normalizedSpan

/-- The half-scaled corpus lattice image is the same self-dual set. -/
theorem normalizedE8LatticeRealImage_eq_dual :
    normalizedE8LatticeRealImage = normalizedE8Dual := by
  rw [← normalizedE8SimpleRootSpan_eq_scaledLatticeRealImage,
    normalizedE8SimpleRootSpan_eq_dual]

#print axioms cast_inverse_mulVec
#print axioms mul_mulVec
#print axioms basisCoord_sum
#print axioms dotReal_smul_right
#print axioms dotReal_sum_right
#print axioms dotReal_basis_eq_cartan_mulVec
#print axioms normalizedSpan_subset_dual
#print axioms generatorIntegral_of_mem_dual
#print axioms mem_dual_of_generatorIntegral
#print axioms generatorIntegralSet_eq_dual
#print axioms mem_normalizedSpan_of_forall_generator_dot_integral
#print axioms dual_subset_normalizedSpan
#print axioms normalizedE8SimpleRootSpan_eq_dual
#print axioms normalizedE8LatticeRealImage_eq_dual

end ResNova.E8NormalizedLatticeSelfDuality

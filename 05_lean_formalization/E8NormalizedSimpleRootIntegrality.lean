-- E8NormalizedSimpleRootIntegrality.lean
-- Integrality of normalized E8 simple-root span inner products. Lattice
-- algebra only; no dual-lattice converse, self-duality theorem, theta
-- modularity, operator, mass-gap, or physics is proved.

import E8NormalizedSimpleRootGram

/-!
# Integrality across the normalized E8 simple-root span

The normalized simple-root Gram matrix has integer Cartan entries. This module
extends that generator-level integrality across the integer span in both
arguments of the coordinate real dot product.

This is only one inclusion-level input for a later self-duality proof. It does
not define the dual lattice, prove the converse coefficient-integrality
argument, or make any analytic or physical claim.
-/

namespace ResNova.E8NormalizedSimpleRootIntegrality

open ResNova.E8Roots
open ResNova.E8SimpleRootCovolume
open ResNova.E8NormalizedSimpleRootGram

lemma dotReal_zero_left (y : Fin 8 → ℝ) : dotReal 0 y = 0 := by
  simp [dotReal]

lemma dotReal_zero_right (x : Fin 8 → ℝ) : dotReal x 0 = 0 := by
  simp [dotReal]

lemma dotReal_add_left (x y z : Fin 8 → ℝ) :
    dotReal (x + y) z = dotReal x z + dotReal y z := by
  simp only [dotReal, Pi.add_apply]
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro k _
  ring

lemma dotReal_add_right (x y z : Fin 8 → ℝ) :
    dotReal x (y + z) = dotReal x y + dotReal x z := by
  simp only [dotReal, Pi.add_apply]
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro k _
  ring

lemma dotReal_int_smul_left (r : ℤ) (x y : Fin 8 → ℝ) :
    dotReal (r • x) y = (r : ℝ) * dotReal x y := by
  simp only [dotReal, Pi.smul_apply, zsmul_eq_mul]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k _
  ring

lemma dotReal_int_smul_right (r : ℤ) (x y : Fin 8 → ℝ) :
    dotReal x (r • y) = (r : ℝ) * dotReal x y := by
  simp only [dotReal, Pi.smul_apply, zsmul_eq_mul]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k _
  ring

theorem dotReal_integral_of_mem_normalizedSpan {x y : Fin 8 → ℝ}
    (hx : x ∈ normalizedE8SimpleRootSpan)
    (hy : y ∈ normalizedE8SimpleRootSpan) :
    ∃ z : ℤ, dotReal x y = z := by
  unfold normalizedE8SimpleRootSpan at hx hy
  refine Submodule.span_induction₂
    (p := fun x y _ _ => ∃ z : ℤ, dotReal x y = (z : ℝ))
    ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx hy
  · intro a b ha hb
    obtain ⟨i, rfl⟩ := ha
    obtain ⟨j, rfl⟩ := hb
    exact ⟨cartanE8 i j, normalizedSimpleRootRealBasis_dot_eq_cartan i j⟩
  · intro b hb
    exact ⟨0, by simp [dotReal_zero_left]⟩
  · intro a ha
    exact ⟨0, by simp [dotReal_zero_right]⟩
  · intro a b c ha hb hc hac hbc
    obtain ⟨ma, hma⟩ := hac
    obtain ⟨mb, hmb⟩ := hbc
    refine ⟨ma + mb, ?_⟩
    rw [dotReal_add_left, hma, hmb, Int.cast_add]
  · intro a b c ha hb hc hab hbc
    obtain ⟨ma, hma⟩ := hab
    obtain ⟨mb, hmb⟩ := hbc
    refine ⟨ma + mb, ?_⟩
    rw [dotReal_add_right, hma, hmb, Int.cast_add]
  · intro r a b ha hb hab
    obtain ⟨m, hm⟩ := hab
    refine ⟨r * m, ?_⟩
    rw [dotReal_int_smul_left, hm, Int.cast_mul]
  · intro r a b ha hb hab
    obtain ⟨m, hm⟩ := hab
    refine ⟨r * m, ?_⟩
    rw [dotReal_int_smul_right, hm, Int.cast_mul]

#print axioms dotReal_zero_left
#print axioms dotReal_zero_right
#print axioms dotReal_add_left
#print axioms dotReal_add_right
#print axioms dotReal_int_smul_left
#print axioms dotReal_int_smul_right
#print axioms dotReal_integral_of_mem_normalizedSpan

end ResNova.E8NormalizedSimpleRootIntegrality

-- EisensteinDeltaCoefficients.lean
-- Pinned-mathlib analytic coefficient receipt for the level-one modular
-- discriminant. This is a modular-forms arithmetic bridge only; it is not a
-- lattice theta theorem, a general Ramanujan tau/Hecke theory, or physics.

import Mathlib.NumberTheory.ModularForms.LevelOne.GradedRing
import Mathlib.NumberTheory.ArithmeticFunction.Misc

noncomputable section

namespace EisensteinDeltaCoefficients

open UpperHalfPlane ModularForm ModularFormClass MatrixGroups EisensteinSeries ArithmeticFunction
open scoped ArithmeticFunction.sigma

/-- The numerator `E₄^3 - E₆^2` as a level-one weight-12 modular form. -/
noncomputable def eisensteinDeltaNumerator : ModularForm 𝒮ℒ 12 :=
  ModularForm.mcast (by decide) (E₄.pow 3) - ModularForm.mcast (by decide) (E₆.pow 2)

lemma eisensteinDeltaNumerator_apply (z : ℍ) :
    eisensteinDeltaNumerator z = E₄ z ^ 3 - E₆ z ^ 2 := by
  simp only [eisensteinDeltaNumerator, coe_mcast, coe_pow, sub_apply, Pi.pow_apply]

lemma eisensteinDeltaNumerator_qExpansion_eq :
    qExpansion 1 eisensteinDeltaNumerator =
      qExpansion 1 E₄ * qExpansion 1 E₄ * qExpansion 1 E₄ -
        qExpansion 1 E₆ * qExpansion 1 E₆ := by
  simp only [eisensteinDeltaNumerator, coe_sub, coe_mcast,
    ModularForm.qExpansion_sub one_pos one_mem_strictPeriods_SL,
    ModularForm.qExpansion_pow one_pos one_mem_strictPeriods_SL]
  ring

lemma eisensteinDeltaNumerator_eq_1728_smul_discriminant :
    eisensteinDeltaNumerator =
      (1728 : ℂ) • (CuspForm.discriminant : ModularForm 𝒮ℒ 12) := by
  ext z
  rw [eisensteinDeltaNumerator_apply]
  change E₄ z ^ 3 - E₆ z ^ 2 = (1728 : ℂ) * ModularForm.discriminant z
  rw [ModularForm.discriminant_eq_E₄_cube_sub_E₆_sq z]
  ring

lemma eisensteinDeltaNumerator_qExpansion_eq_1728_smul :
    qExpansion 1 eisensteinDeltaNumerator =
      (1728 : ℂ) • qExpansion 1 CuspForm.discriminant := by
  rw [eisensteinDeltaNumerator_eq_1728_smul_discriminant]
  exact ModularForm.qExpansion_smul one_pos one_mem_strictPeriods_SL (1728 : ℂ)
    CuspForm.discriminant

/-- The second coefficient of the level-one weight-four Eisenstein series. -/
lemma E₄_qExpansion_coeff_two : (qExpansion 1 E₄).coeff 2 = 2160 := by
  norm_num [E_qExpansion_coeff _ ⟨2, rfl⟩,
    show bernoulli 4 = -1 / 30 by decide +kernel,
    show σ 3 2 = 9 by decide +kernel]

/-- The third coefficient of the level-one weight-four Eisenstein series. -/
lemma E₄_qExpansion_coeff_three : (qExpansion 1 E₄).coeff 3 = 6720 := by
  norm_num [E_qExpansion_coeff _ ⟨2, rfl⟩,
    show bernoulli 4 = -1 / 30 by decide +kernel,
    show σ 3 3 = 28 by decide +kernel]

/-- The fourth coefficient of the level-one weight-four Eisenstein series. -/
lemma E₄_qExpansion_coeff_four : (qExpansion 1 E₄).coeff 4 = 17520 := by
  norm_num [E_qExpansion_coeff _ ⟨2, rfl⟩,
    show bernoulli 4 = -1 / 30 by decide +kernel,
    show σ 3 4 = 73 by decide +kernel]

/-- The fifth coefficient of the level-one weight-four Eisenstein series. -/
lemma E₄_qExpansion_coeff_five : (qExpansion 1 E₄).coeff 5 = 30240 := by
  norm_num [E_qExpansion_coeff _ ⟨2, rfl⟩,
    show bernoulli 4 = -1 / 30 by decide +kernel,
    show σ 3 5 = 126 by decide +kernel]

/-- The sixth coefficient of the level-one weight-four Eisenstein series. -/
lemma E₄_qExpansion_coeff_six : (qExpansion 1 E₄).coeff 6 = 60480 := by
  norm_num [E_qExpansion_coeff _ ⟨2, rfl⟩,
    show bernoulli 4 = -1 / 30 by decide +kernel,
    show σ 3 6 = 252 by decide +kernel]

/-- The second coefficient of the level-one weight-six Eisenstein series. -/
lemma E₆_qExpansion_coeff_two : (qExpansion 1 E₆).coeff 2 = -16632 := by
  norm_num [E_qExpansion_coeff _ ⟨3, rfl⟩,
    show bernoulli 6 = 1 / 42 by decide +kernel,
    show σ 5 2 = 33 by decide +kernel]

/-- The third coefficient of the level-one weight-six Eisenstein series. -/
lemma E₆_qExpansion_coeff_three : (qExpansion 1 E₆).coeff 3 = -122976 := by
  norm_num [E_qExpansion_coeff _ ⟨3, rfl⟩,
    show bernoulli 6 = 1 / 42 by decide +kernel,
    show σ 5 3 = 244 by decide +kernel]

/-- The fourth coefficient of the level-one weight-six Eisenstein series. -/
lemma E₆_qExpansion_coeff_four : (qExpansion 1 E₆).coeff 4 = -532728 := by
  norm_num [E_qExpansion_coeff _ ⟨3, rfl⟩,
    show bernoulli 6 = 1 / 42 by decide +kernel,
    show σ 5 4 = 1057 by decide +kernel]

/-- The fifth coefficient of the level-one weight-six Eisenstein series. -/
lemma E₆_qExpansion_coeff_five : (qExpansion 1 E₆).coeff 5 = -1575504 := by
  norm_num [E_qExpansion_coeff _ ⟨3, rfl⟩,
    show bernoulli 6 = 1 / 42 by decide +kernel,
    show σ 5 5 = 3126 by decide +kernel]

/-- The sixth coefficient of the level-one weight-six Eisenstein series. -/
lemma E₆_qExpansion_coeff_six : (qExpansion 1 E₆).coeff 6 = -4058208 := by
  norm_num [E_qExpansion_coeff _ ⟨3, rfl⟩,
    show bernoulli 6 = 1 / 42 by decide +kernel,
    show σ 5 6 = 8052 by decide +kernel]

/-- Constant numerator coefficient. -/
lemma eisensteinDeltaNumerator_qExpansion_coeff_zero :
    (qExpansion 1 eisensteinDeltaNumerator).coeff 0 = 0 := by
  rw [eisensteinDeltaNumerator_qExpansion_eq]
  norm_num [PowerSeries.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    Finset.sum_range_succ, -PowerSeries.coeff_zero_eq_constantCoeff,
    E_qExpansion_coeff_zero _ ⟨2, rfl⟩, E_qExpansion_coeff_zero _ ⟨3, rfl⟩]

/-- First numerator coefficient. -/
lemma eisensteinDeltaNumerator_qExpansion_coeff_one :
    (qExpansion 1 eisensteinDeltaNumerator).coeff 1 = 1728 := by
  rw [eisensteinDeltaNumerator_qExpansion_eq]
  norm_num [PowerSeries.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    Finset.sum_range_succ,
    E_qExpansion_coeff_zero _ ⟨2, rfl⟩, E_qExpansion_coeff_zero _ ⟨3, rfl⟩,
    E₄_qExpansion_coeff_one, E₆_qExpansion_coeff_one]

/-- Second numerator coefficient. -/
lemma eisensteinDeltaNumerator_qExpansion_coeff_two :
    (qExpansion 1 eisensteinDeltaNumerator).coeff 2 = -41472 := by
  rw [eisensteinDeltaNumerator_qExpansion_eq]
  norm_num [PowerSeries.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    Finset.sum_range_succ,
    E_qExpansion_coeff_zero _ ⟨2, rfl⟩, E_qExpansion_coeff_zero _ ⟨3, rfl⟩,
    E₄_qExpansion_coeff_one, E₆_qExpansion_coeff_one,
    E₄_qExpansion_coeff_two, E₆_qExpansion_coeff_two]

/-- Third numerator coefficient. -/
lemma eisensteinDeltaNumerator_qExpansion_coeff_three :
    (qExpansion 1 eisensteinDeltaNumerator).coeff 3 = 435456 := by
  rw [eisensteinDeltaNumerator_qExpansion_eq]
  norm_num [PowerSeries.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    Finset.sum_range_succ,
    E_qExpansion_coeff_zero _ ⟨2, rfl⟩, E_qExpansion_coeff_zero _ ⟨3, rfl⟩,
    E₄_qExpansion_coeff_one, E₆_qExpansion_coeff_one,
    E₄_qExpansion_coeff_two, E₆_qExpansion_coeff_two,
    E₄_qExpansion_coeff_three, E₆_qExpansion_coeff_three]

/-- Fourth numerator coefficient. -/
lemma eisensteinDeltaNumerator_qExpansion_coeff_four :
    (qExpansion 1 eisensteinDeltaNumerator).coeff 4 = -2543616 := by
  rw [eisensteinDeltaNumerator_qExpansion_eq]
  norm_num [PowerSeries.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    Finset.sum_range_succ,
    E_qExpansion_coeff_zero _ ⟨2, rfl⟩, E_qExpansion_coeff_zero _ ⟨3, rfl⟩,
    E₄_qExpansion_coeff_one, E₆_qExpansion_coeff_one,
    E₄_qExpansion_coeff_two, E₆_qExpansion_coeff_two,
    E₄_qExpansion_coeff_three, E₆_qExpansion_coeff_three,
    E₄_qExpansion_coeff_four, E₆_qExpansion_coeff_four]

/-- Fifth numerator coefficient. -/
lemma eisensteinDeltaNumerator_qExpansion_coeff_five :
    (qExpansion 1 eisensteinDeltaNumerator).coeff 5 = 8346240 := by
  rw [eisensteinDeltaNumerator_qExpansion_eq]
  norm_num [PowerSeries.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    Finset.sum_range_succ,
    E_qExpansion_coeff_zero _ ⟨2, rfl⟩, E_qExpansion_coeff_zero _ ⟨3, rfl⟩,
    E₄_qExpansion_coeff_one, E₆_qExpansion_coeff_one,
    E₄_qExpansion_coeff_two, E₆_qExpansion_coeff_two,
    E₄_qExpansion_coeff_three, E₆_qExpansion_coeff_three,
    E₄_qExpansion_coeff_four, E₆_qExpansion_coeff_four,
    E₄_qExpansion_coeff_five, E₆_qExpansion_coeff_five]

/-- Sixth numerator coefficient. -/
lemma eisensteinDeltaNumerator_qExpansion_coeff_six :
    (qExpansion 1 eisensteinDeltaNumerator).coeff 6 = -10450944 := by
  rw [eisensteinDeltaNumerator_qExpansion_eq]
  norm_num [PowerSeries.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    Finset.sum_range_succ,
    E_qExpansion_coeff_zero _ ⟨2, rfl⟩, E_qExpansion_coeff_zero _ ⟨3, rfl⟩,
    E₄_qExpansion_coeff_one, E₆_qExpansion_coeff_one,
    E₄_qExpansion_coeff_two, E₆_qExpansion_coeff_two,
    E₄_qExpansion_coeff_three, E₆_qExpansion_coeff_three,
    E₄_qExpansion_coeff_four, E₆_qExpansion_coeff_four,
    E₄_qExpansion_coeff_five, E₆_qExpansion_coeff_five,
    E₄_qExpansion_coeff_six, E₆_qExpansion_coeff_six]

lemma cuspDiscriminant_coeff_of_numerator {n : ℕ} {c : ℂ}
    (hn : (qExpansion 1 eisensteinDeltaNumerator).coeff n = c) :
    (qExpansion 1 CuspForm.discriminant).coeff n = c / 1728 := by
  have h := (congrArg (fun f : PowerSeries ℂ ↦ f.coeff n)
    eisensteinDeltaNumerator_qExpansion_eq_1728_smul).symm
  rw [PowerSeries.coeff_smul, smul_eq_mul, hn] at h
  linear_combination h / 1728

/-- The constant coefficient of the modular discriminant vanishes. -/
lemma cuspDiscriminant_qExpansion_coeff_zero :
    (qExpansion 1 CuspForm.discriminant).coeff 0 = 0 := by
  calc (qExpansion 1 CuspForm.discriminant).coeff 0
      = (0 : ℂ) / 1728 :=
        cuspDiscriminant_coeff_of_numerator eisensteinDeltaNumerator_qExpansion_coeff_zero
    _ = 0 := by norm_num

/-- The first coefficient of the modular discriminant is one. -/
lemma cuspDiscriminant_qExpansion_coeff_one :
    (qExpansion 1 CuspForm.discriminant).coeff 1 = 1 := by
  calc (qExpansion 1 CuspForm.discriminant).coeff 1
      = (1728 : ℂ) / 1728 :=
        cuspDiscriminant_coeff_of_numerator eisensteinDeltaNumerator_qExpansion_coeff_one
    _ = 1 := by norm_num

/-- The second coefficient of the modular discriminant is `-24`. -/
lemma cuspDiscriminant_qExpansion_coeff_two :
    (qExpansion 1 CuspForm.discriminant).coeff 2 = -24 := by
  calc (qExpansion 1 CuspForm.discriminant).coeff 2
      = (-41472 : ℂ) / 1728 :=
        cuspDiscriminant_coeff_of_numerator eisensteinDeltaNumerator_qExpansion_coeff_two
    _ = -24 := by norm_num

/-- The third coefficient of the modular discriminant is `252`. -/
lemma cuspDiscriminant_qExpansion_coeff_three :
    (qExpansion 1 CuspForm.discriminant).coeff 3 = 252 := by
  calc (qExpansion 1 CuspForm.discriminant).coeff 3
      = (435456 : ℂ) / 1728 :=
        cuspDiscriminant_coeff_of_numerator eisensteinDeltaNumerator_qExpansion_coeff_three
    _ = 252 := by norm_num

/-- The fourth coefficient of the modular discriminant is `-1472`. -/
lemma cuspDiscriminant_qExpansion_coeff_four :
    (qExpansion 1 CuspForm.discriminant).coeff 4 = -1472 := by
  calc (qExpansion 1 CuspForm.discriminant).coeff 4
      = (-2543616 : ℂ) / 1728 :=
        cuspDiscriminant_coeff_of_numerator eisensteinDeltaNumerator_qExpansion_coeff_four
    _ = -1472 := by norm_num

/-- The fifth coefficient of the modular discriminant is `4830`. -/
lemma cuspDiscriminant_qExpansion_coeff_five :
    (qExpansion 1 CuspForm.discriminant).coeff 5 = 4830 := by
  calc (qExpansion 1 CuspForm.discriminant).coeff 5
      = (8346240 : ℂ) / 1728 :=
        cuspDiscriminant_coeff_of_numerator eisensteinDeltaNumerator_qExpansion_coeff_five
    _ = 4830 := by norm_num

/-- The sixth coefficient of the modular discriminant is `-6048`. -/
lemma cuspDiscriminant_qExpansion_coeff_six :
    (qExpansion 1 CuspForm.discriminant).coeff 6 = -6048 := by
  calc (qExpansion 1 CuspForm.discriminant).coeff 6
      = (-10450944 : ℂ) / 1728 :=
        cuspDiscriminant_coeff_of_numerator eisensteinDeltaNumerator_qExpansion_coeff_six
    _ = -6048 := by norm_num

/-- The Ramanujan coefficient window `τ(1)…τ(6)` read from the discriminant q-expansion. -/
theorem cuspDiscriminant_qExpansion_window :
    (qExpansion 1 CuspForm.discriminant).coeff 0 = 0 ∧
    (qExpansion 1 CuspForm.discriminant).coeff 1 = 1 ∧
    (qExpansion 1 CuspForm.discriminant).coeff 2 = -24 ∧
    (qExpansion 1 CuspForm.discriminant).coeff 3 = 252 ∧
    (qExpansion 1 CuspForm.discriminant).coeff 4 = -1472 ∧
    (qExpansion 1 CuspForm.discriminant).coeff 5 = 4830 ∧
    (qExpansion 1 CuspForm.discriminant).coeff 6 = -6048 :=
  ⟨cuspDiscriminant_qExpansion_coeff_zero,
   cuspDiscriminant_qExpansion_coeff_one,
   cuspDiscriminant_qExpansion_coeff_two,
   cuspDiscriminant_qExpansion_coeff_three,
   cuspDiscriminant_qExpansion_coeff_four,
   cuspDiscriminant_qExpansion_coeff_five,
   cuspDiscriminant_qExpansion_coeff_six⟩

#print axioms eisensteinDeltaNumerator_apply
#print axioms eisensteinDeltaNumerator_qExpansion_eq
#print axioms eisensteinDeltaNumerator_eq_1728_smul_discriminant
#print axioms eisensteinDeltaNumerator_qExpansion_eq_1728_smul
#print axioms E₄_qExpansion_coeff_two
#print axioms E₄_qExpansion_coeff_three
#print axioms E₄_qExpansion_coeff_four
#print axioms E₄_qExpansion_coeff_five
#print axioms E₄_qExpansion_coeff_six
#print axioms E₆_qExpansion_coeff_two
#print axioms E₆_qExpansion_coeff_three
#print axioms E₆_qExpansion_coeff_four
#print axioms E₆_qExpansion_coeff_five
#print axioms E₆_qExpansion_coeff_six
#print axioms eisensteinDeltaNumerator_qExpansion_coeff_zero
#print axioms eisensteinDeltaNumerator_qExpansion_coeff_one
#print axioms eisensteinDeltaNumerator_qExpansion_coeff_two
#print axioms eisensteinDeltaNumerator_qExpansion_coeff_three
#print axioms eisensteinDeltaNumerator_qExpansion_coeff_four
#print axioms eisensteinDeltaNumerator_qExpansion_coeff_five
#print axioms eisensteinDeltaNumerator_qExpansion_coeff_six
#print axioms cuspDiscriminant_coeff_of_numerator
#print axioms cuspDiscriminant_qExpansion_coeff_zero
#print axioms cuspDiscriminant_qExpansion_coeff_one
#print axioms cuspDiscriminant_qExpansion_coeff_two
#print axioms cuspDiscriminant_qExpansion_coeff_three
#print axioms cuspDiscriminant_qExpansion_coeff_four
#print axioms cuspDiscriminant_qExpansion_coeff_five
#print axioms cuspDiscriminant_qExpansion_coeff_six
#print axioms cuspDiscriminant_qExpansion_window

end EisensteinDeltaCoefficients

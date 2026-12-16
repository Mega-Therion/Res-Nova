-- E8ThetaInitialCoefficients.lean
-- Initial lattice-shell / Eisenstein coefficient bridge. Finite lattice
-- combinatorics and pinned-mathlib modular-form coefficients only; no theta
-- transformation law, full theta-series identity, operator, mass gap, or
-- physics is proved here.

import E8Roots
import EisensteinDeltaCoefficients

/-!
# E8 theta initial coefficient bridge

The normalized E8 theta series has initial coefficients `1 + 240 q + …` because
the zero shell is the origin and the first nonzero shell is the 240-root shell.
This module makes only that initial finite comparison precise in the corpus'
doubled integer coordinates:

* the norm-zero shell is exactly the zero vector;
* the squared-norm `8` shell is exactly the already-classified E8 root shell;
* that shell has cardinality `240`;
* the actual pinned-mathlib level-one Eisenstein q-expansion of `E₄` has
  coefficients `1` at `q⁰` and `240` at `q¹`.

This is a coefficient-level consistency bridge. It does not prove Poisson
summation, theta modularity, the full identity `Θ_E8 = E₄`, the shell count at
`q²` or higher, an operator, a mass gap, or any physics.
-/

namespace ResNova.E8ThetaInitialCoefficients

open ResNova.E8Roots
open EisensteinDeltaCoefficients
open UpperHalfPlane ModularForm ModularFormClass MatrixGroups EisensteinSeries ArithmeticFunction
open scoped ArithmeticFunction.sigma

/-- The `m`-th doubled-lattice theta shell: lattice vectors of squared norm `8m`.
In undoubled coordinates this is squared norm `2m`, hence exponent `m` in the
standard even-lattice theta convention. -/
def doubledNormShell (m : ℤ) : Set Vec :=
  {y | InE8Lattice y ∧ normSq y = 8 * m}

lemma eq_zero_of_normSq_eq_zero {y : Vec} (h : normSq y = 0) : y = 0 := by
  ext i
  change (∑ j, y j * y j) = 0 at h
  have hz : y i * y i = 0 :=
    (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => mul_self_nonneg (y j))).mp h
      i (Finset.mem_univ i)
  exact mul_self_eq_zero.mp hz

/-- The zero-energy shell is exactly the origin. -/
theorem zero_shell_eq_singleton : doubledNormShell 0 = {0} := by
  ext y
  constructor
  · intro hy
    have hnorm : normSq y = 0 := by
      simpa [doubledNormShell] using hy.2
    exact eq_zero_of_normSq_eq_zero hnorm
  · intro hy
    rw [Set.mem_singleton_iff] at hy
    subst y
    constructor
    · exact lattice_zero
    · simp [normSq, dot]

/-- The first nonzero shell is exactly the classified E8 root shell. -/
theorem first_shell_eq_root_set :
    doubledNormShell 1 = (rootFinset : Set Vec) := by
  ext y
  constructor
  · intro hy
    apply mem_rootFinset_iff.mpr
    constructor
    · exact hy.1
    · simpa [doubledNormShell] using hy.2
  · intro hy
    have hr : IsE8Root y := mem_rootFinset_iff.mp hy
    constructor
    · exact hr.1
    · simp [doubledNormShell, hr.2]

/-- The first shell cardinality is the proved E8 root count. -/
theorem first_shell_card_240 :
    Fintype.card {y : Vec // IsE8Root y} = 240 :=
  e8_root_count

/-- The actual pinned-mathlib `E₄` q-expansion has constant coefficient `1`. -/
theorem eisenstein4_qExpansion_coeff_zero :
    (qExpansion 1 E₄).coeff 0 = 1 :=
  E_qExpansion_coeff_zero (by norm_num : 3 ≤ 4) ⟨2, rfl⟩

/-- The actual pinned-mathlib `E₄` q-expansion has linear coefficient `240`. -/
theorem eisenstein4_qExpansion_coeff_one :
    (qExpansion 1 E₄).coeff 1 = 240 :=
  E₄_qExpansion_coeff_one

/-- Packaged initial coefficient bridge: the zero shell is singleton, the first
shell is the root shell of cardinality `240`, and these finite shell data match
the first two actual `E₄` q-expansion coefficients. This is only an initial
coefficient comparison, not the analytic theta-modularity theorem. -/
theorem initial_theta_coefficient_bridge :
    doubledNormShell 0 = {0} ∧
    doubledNormShell 1 = (rootFinset : Set Vec) ∧
    Fintype.card {y : Vec // IsE8Root y} = 240 ∧
    (qExpansion 1 E₄).coeff 0 = 1 ∧
    (qExpansion 1 E₄).coeff 1 = 240 := by
  exact ⟨zero_shell_eq_singleton, first_shell_eq_root_set, first_shell_card_240,
    eisenstein4_qExpansion_coeff_zero, eisenstein4_qExpansion_coeff_one⟩

#print axioms eq_zero_of_normSq_eq_zero
#print axioms zero_shell_eq_singleton
#print axioms first_shell_eq_root_set
#print axioms first_shell_card_240
#print axioms eisenstein4_qExpansion_coeff_zero
#print axioms eisenstein4_qExpansion_coeff_one
#print axioms initial_theta_coefficient_bridge

end ResNova.E8ThetaInitialCoefficients

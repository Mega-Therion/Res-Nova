import InclusionExclusionInverse
import TritInclusionExclusion

/-!
# The weights inside `invert` are the unique exact sieve

`InclusionExclusionInverse.invert` multiplies each partial bundle by
`(-1) ^ #(S \ T)`. `TritInclusionExclusion.exact_sieve_unique` says every
exact sieve over `ℤ` equals those weights. `exact_sieve_ne_zero` says none
of them is the held value `0`.

So a trit-valued exact inverse is impossible. The approximate sieve, with
its held-layer error and its separate reserve count, is `ApproximateTritSieve`.

No claim about the Riemann zeta function.
-/

namespace InvertSieveUnique

open Finset InclusionExclusionInverse TritInclusionExclusion

/-- The coefficient `invert` places on a remainder of size `n`. -/
def invertWeight (n : ℕ) : ℤ :=
  (-1) ^ n

theorem invert_uses_that_weight {α : Type*} [DecidableEq α] (S T : Finset α) :
    (-1 : ℤ) ^ (S \ T).card = invertWeight (S \ T).card :=
  rfl

/-- Every exact sieve is the weight sequence inside `invert`. -/
theorem invert_weights_are_the_unique_exact_sieve (w : ℕ → ℤ) (hw : ExactSieve w) (n : ℕ) :
    w n = invertWeight n := by
  simpa [invertWeight] using exact_sieve_unique w hw n

/-- The coefficient on a remainder is a pole, `1` or `-1`, never the held value `0`. -/
theorem invert_weight_is_a_pole (n : ℕ) : invertWeight n = 1 ∨ invertWeight n = -1 := by
  simpa [invertWeight] using exact_sieve_ne_zero invertWeight sign_is_exact_sieve n

theorem exact_sieve_never_held (w : ℕ → ℤ) (hw : ExactSieve w) (n : ℕ) : w n ≠ 0 := by
  rcases exact_sieve_ne_zero w hw n with h | h
  · simp [h]
  · simp [h]

#print axioms invert_weights_are_the_unique_exact_sieve
#print axioms invert_weight_is_a_pole
#print axioms exact_sieve_never_held

end InvertSieveUnique

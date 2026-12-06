import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Analysis.SpecialFunctions.Log.Base

/-!
# The trit-valued inclusion–exclusion wall

Aim-point BLK-2236 / BLK-2246: formalize a trit-valued inclusion–exclusion
that retains more information than the sign-valued sieve, with an exact
`log2(3/2)` reserve per degenerate term.

What this file proves `[P]`:

* `exact_sieve_unique` — the sign weights `(−1)^j` are the *unique*
  exact inversion weights over `ℤ`. Any sieve `w` satisfying the
  exact-inversion recursion is forced term-by-term to be `(−1)^j`.
* `exact_sieve_ne_zero` — consequently no exact sieve ever emits the
  held value `0`. A trit-valued sieve that uses the held state cannot
  be exact: the wall is a theorem, not a difficulty.
* `trit_bit_reserve` — the per-symbol capacity difference between a
  three-outcome alphabet and a two-outcome alphabet is exactly
  `log2(3/2)` bits.

What this file does NOT prove `[O]`:

* A recovery that makes the held-layer error vanish. `ApproximateTritSieve`
  writes held on a chosen finite set of sizes, gives the integer defect,
  counts one `log2(3/2)` reserve per held size, and returns `f S` plus
  that error. The reserve and the error stay different objects.
* Any physical or information-geometric interpretation of the reserve.

No claim about the Riemann zeta function.
-/

namespace TritInclusionExclusion

open Finset

/-- A weight sequence `w : ℕ → ℤ` is an *exact sieve* when `w 0 = 1` and
    for every nonempty remainder size `m` the signed binomial sum
    vanishes: `∑_{j=0}^{m} C(m,j) · w j = 0`. This is the algebraic form
    of "inverting inclusion–exclusion exactly": applied to the subset
    lattice it recovers `f S` from `bundle f S` for every `f`, and the
    condition is also necessary (take `f` supported on a single layer). -/
def ExactSieve (w : ℕ → ℤ) : Prop :=
  w 0 = 1 ∧ ∀ m : ℕ, 0 < m →
    ∑ j ∈ range (m + 1), (m.choose j : ℤ) * w j = 0

/-- The sign weights are an exact sieve: `(1 + (−1))^m = 0` for `m ≥ 1`. -/
theorem sign_is_exact_sieve : ExactSieve (fun j => (-1 : ℤ) ^ j) := by
  constructor
  · simp
  · intro m hm
    have hfull := Int.alternating_sum_range_choose_of_ne (n := m) (Nat.ne_of_gt hm)
    rw [← hfull]
    apply sum_congr rfl
    intro j _
    rw [mul_comm]

/-- The partial alternating binomial sum: dropping the top term of the
    vanishing full sum leaves `−(−1)^m`. -/
theorem alt_partial (m : ℕ) (hm : 0 < m) :
    ∑ j ∈ range m, ((m.choose j : ℤ) * (-1 : ℤ) ^ j) = -(-1 : ℤ) ^ m := by
  have hfull := Int.alternating_sum_range_choose_of_ne (n := m) (Nat.ne_of_gt hm)
  have halt' : ∑ j ∈ range (m + 1), ((m.choose j : ℤ) * (-1 : ℤ) ^ j) = 0 := by
    rw [← hfull]
    apply sum_congr rfl
    intro j _
    rw [mul_comm]
  have hsplit : ∑ j ∈ range (m + 1), ((m.choose j : ℤ) * (-1 : ℤ) ^ j)
      = (∑ j ∈ range m, ((m.choose j : ℤ) * (-1 : ℤ) ^ j)) + (-1 : ℤ) ^ m := by
    rw [sum_range_succ]
    congr 1
    rw [Nat.choose_self]; norm_num
  rw [hsplit] at halt'
  linarith

/-- Splitting the top term out of the sieve equation: the weight at `m`
    is minus the lower binomial sum. -/
theorem exact_sieve_top (w : ℕ → ℤ) (hw : ExactSieve w) {m : ℕ} (hm : 0 < m) :
    w m = -∑ j ∈ range m, (m.choose j : ℤ) * w j := by
  have h := hw.2 m hm
  rw [sum_range_succ] at h
  rw [Nat.choose_self, Nat.cast_one, one_mul] at h
  linarith

/-- **The wall theorem.** The sign weights are the unique exact sieve:
    every exact sieve satisfies `w n = (−1)^n`. -/
theorem exact_sieve_unique (w : ℕ → ℤ) (hw : ExactSieve w) (n : ℕ) :
    w n = (-1 : ℤ) ^ n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    cases n with
    | zero => exact hw.1
    | succ n =>
      have hm : 0 < n + 1 := Nat.succ_pos n
      rw [exact_sieve_top w hw hm]
      have hsum : ∑ j ∈ range (n + 1), ((n + 1).choose j : ℤ) * w j
          = ∑ j ∈ range (n + 1), ((n + 1).choose j : ℤ) * (-1 : ℤ) ^ j := by
        apply sum_congr rfl
        intro j hj
        rw [Finset.mem_range] at hj
        have hlt : j < n + 1 := hj
        rw [ih j (by omega)]
      rw [hsum, alt_partial (n + 1) hm, neg_neg]

/-- The sign weights never emit the held value: `(-1)^n ∈ {1, -1}`. -/
theorem neg_one_pow_mem (n : ℕ) : (-1 : ℤ) ^ n = 1 ∨ (-1 : ℤ) ^ n = -1 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ]
    rcases ih with h | h <;> rw [h] <;> simp

/-- No exact sieve ever emits the held value: exact inversion is
    sign-valued, so the trit state `0` is unavailable to it. -/
theorem exact_sieve_ne_zero (w : ℕ → ℤ) (hw : ExactSieve w) (n : ℕ) :
    w n = 1 ∨ w n = -1 := by
  rw [exact_sieve_unique w hw n]
  exact neg_one_pow_mem n

/-- The per-symbol capacity difference between a three-outcome alphabet
    and a two-outcome alphabet is exactly `log2(3/2)` bits `[P]`. -/
theorem trit_bit_reserve :
    Real.logb 2 3 - Real.logb 2 2 = Real.logb 2 (3 / 2 : ℝ) := by
  rw [Real.logb_div (b := 2) (by norm_num : (3 : ℝ) ≠ 0)
    (by norm_num : (2 : ℝ) ≠ 0)]

end TritInclusionExclusion

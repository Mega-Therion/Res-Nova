import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Nat.Factorization.PrimePow
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.Topology.Algebra.InfiniteSum.Basic

/-!
# Prime side against the diagonal, through the prime `2`

Step 2, in the range where it is a finite comparison. For a test function `h`
that vanishes at `log n` for every integer `n ≥ 3`, the prime side

`∑ Λ(n) h(log n) / √n`

has only the summand `n = 2`. If `|h(log 2)| ≤ h(0)` and `h(0) ≥ 0`, that
summand is at most `h(0)`, because `log 2 / √2 < 1`.

Through the prime `3`, with every `n ≥ 4` invisible, the prime side is the sum
of the two terms. That sum is at most `(log 2 / √2 + log 3 / √3) h(0)` when
both samples are at most `h(0)`. The coefficient sum is strictly greater than
`1`, so a test function saturated at both primes has prime side strictly above
`h(0)`. From `4` on, the prime powers `4 = 2²` and `5` already have coefficient
`log 2 / 2 + log 5 / √5 > 1`. Saturated there, with `2` and `3` invisible and
every `n ≥ 6` invisible, the prime side is strictly larger than `h(0)`.
From `6` on, `6` itself is not a prime power. The prime powers `7`, `8 = 2³`,
and `9 = 3²` have coefficient `log 7 / √7 + log 2 / √8 + log 3 / 3 > 1`.
Saturated there, with `2` through `5` invisible and every `n ≥ 10` invisible,
the prime side is strictly larger than `h(0)`. From `10` on, `10` and `12`
are not prime powers. The primes `11` and `13` have coefficient
`log 11 / √11 + log 13 / √13 > 1`. Saturated there, with `2` through `9`
invisible and every `n ≥ 14` invisible, the prime side is strictly larger
than `h(0)`. From `14` on, `14`, `15`, and `18` are not prime powers.
The prime powers `16 = 2⁴`, `17`, and `19` have coefficient
`log 2 / 4 + log 17 / √17 + log 19 / √19 > 1`. Saturated there, with `2`
through `13` invisible and every `n ≥ 20` invisible, the prime side is
strictly larger than `h(0)`. Later prime powers are not included. The
Riemann hypothesis is not proved.
-/

open ArithmeticFunction Finset

namespace Rebuild.PrimeDiagonal

/-- One summand of the prime side. The term at `0` is set to `0`. -/
noncomputable def primeTerm (h : ℝ → ℝ) (n : ℕ) : ℝ :=
  if n = 0 then 0
  else (ArithmeticFunction.vonMangoldt n : ℝ) * h (Real.log n) / Real.sqrt n

/-- `∑ Λ(n) h(log n) / √n`. -/
noncomputable def primeSide (h : ℝ → ℝ) : ℝ :=
  ∑' n : ℕ, primeTerm h n

theorem primeTerm_zero (h : ℝ → ℝ) : primeTerm h 0 = 0 := by
  simp [primeTerm]

theorem primeTerm_one (h : ℝ → ℝ) : primeTerm h 1 = 0 := by
  unfold primeTerm
  rw [if_neg (by decide : (1 : ℕ) ≠ 0)]
  simp [vonMangoldt_apply_one]

theorem primeTerm_of_three_le {h : ℝ → ℝ} {n : ℕ} (hn : 3 ≤ n)
    (hvanish : h (Real.log n) = 0) : primeTerm h n = 0 := by
  have hn0 : n ≠ 0 := by omega
  unfold primeTerm
  rw [if_neg hn0, hvanish, mul_zero, zero_div]

theorem primeTerm_two (h : ℝ → ℝ) :
    primeTerm h 2 = Real.log 2 * h (Real.log 2) / Real.sqrt 2 := by
  unfold primeTerm
  rw [if_neg (by decide : (2 : ℕ) ≠ 0), vonMangoldt_apply_prime Nat.prime_two]
  rfl

private theorem primeTerm_ne_two {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 3 ≤ n → h (Real.log n) = 0) {n : ℕ} (hn : n ≠ 2) :
    primeTerm h n = 0 := by
  rcases n with _ | n
  · exact primeTerm_zero h
  · rcases n with _ | n
    · exact primeTerm_one h
    · rcases n with _ | n
      · exact absurd rfl hn
      · exact primeTerm_of_three_le (by omega) (hvanish _ (by omega))

theorem summable_primeTerm_of_tail {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 3 ≤ n → h (Real.log n) = 0) :
    Summable (primeTerm h) := by
  refine summable_of_hasFiniteSupport ?_
  refine (Set.finite_singleton (2 : ℕ)).subset ?_
  intro n hn
  by_contra hne
  have : primeTerm h n = 0 := primeTerm_ne_two hvanish (by simpa [Set.mem_singleton_iff] using hne)
  exact hn this

/-- Only `n = 2` remains. -/
theorem primeSide_eq_two {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 3 ≤ n → h (Real.log n) = 0) :
    primeSide h = Real.log 2 * h (Real.log 2) / Real.sqrt 2 := by
  rw [primeSide, tsum_eq_single 2 (fun n hn => primeTerm_ne_two hvanish hn), primeTerm_two]

theorem log_two_div_sqrt_two_lt_one : Real.log 2 / Real.sqrt 2 < 1 := by
  have hlog : Real.log 2 < 7 / 10 := by
    have := Real.log_two_lt_d9
    norm_num at this
    linarith
  have hsqrt : 7 / 10 < Real.sqrt 2 := by
    have hsq : (7 / 10 : ℝ) ^ 2 < 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 2 := by norm_num
    rw [← Real.sq_sqrt hnonneg] at hsq
    have := (sq_lt_sq).mp hsq
    have h710 : 0 ≤ (7 / 10 : ℝ) := by norm_num
    have hsq2 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg _
    simpa [abs_of_nonneg h710, abs_of_nonneg hsq2] using this
  have hpos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  rw [div_lt_one hpos]
  linarith

/-- The prime side through `n = 2` does not exceed the diagonal value `h(0)`. -/
theorem primeSide_le_diagonal {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 3 ≤ n → h (Real.log n) = 0)
    (h0 : 0 ≤ h 0) (hbound : |h (Real.log 2)| ≤ h 0) :
    primeSide h ≤ h 0 := by
  rw [primeSide_eq_two hvanish]
  set a : ℝ := Real.log 2
  set b : ℝ := Real.sqrt 2
  set c : ℝ := h (Real.log 2)
  have ha : 0 ≤ a := Real.log_nonneg (by norm_num)
  have hb : 0 < b := Real.sqrt_pos.mpr (by norm_num)
  have hcoe : |a * c / b| = (a / b) * |c| := by
    rw [abs_div, abs_mul, abs_of_nonneg ha, abs_of_pos hb]
    ring
  have hle : (a / b) * |c| ≤ (a / b) * h 0 :=
    mul_le_mul_of_nonneg_left hbound (div_nonneg ha hb.le)
  have hfrac : a / b ≤ 1 := le_of_lt log_two_div_sqrt_two_lt_one
  have hlt : (a / b) * h 0 ≤ h 0 := by
    calc
      (a / b) * h 0 ≤ 1 * h 0 := mul_le_mul_of_nonneg_right hfrac h0
      _ = h 0 := one_mul _
  have habs : a * c / b ≤ |a * c / b| := le_abs_self _
  exact le_trans (le_trans habs (le_of_eq hcoe)) (le_trans hle hlt)

theorem primeTerm_three (h : ℝ → ℝ) :
    primeTerm h 3 = Real.log 3 * h (Real.log 3) / Real.sqrt 3 := by
  unfold primeTerm
  rw [if_neg (by decide : (3 : ℕ) ≠ 0), vonMangoldt_apply_prime Nat.prime_three]
  rfl

private theorem primeTerm_outside_two_three {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 4 ≤ n → h (Real.log n) = 0) {n : ℕ}
    (hn2 : n ≠ 2) (hn3 : n ≠ 3) : primeTerm h n = 0 := by
  rcases n with _ | n
  · exact primeTerm_zero h
  · rcases n with _ | n
    · exact primeTerm_one h
    · rcases n with _ | n
      · exact absurd rfl hn2
      · rcases n with _ | n
        · exact absurd rfl hn3
        · exact primeTerm_of_three_le (by omega) (hvanish _ (by omega))

theorem summable_primeTerm_of_tail_four {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 4 ≤ n → h (Real.log n) = 0) :
    Summable (primeTerm h) := by
  refine summable_of_hasFiniteSupport ?_
  refine ((Set.finite_singleton (3 : ℕ)).insert 2).subset ?_
  intro n hn
  by_contra hne
  have hnin : n ≠ 2 ∧ n ≠ 3 := by
    simpa [Set.mem_insert_iff, Set.mem_singleton_iff] using hne
  exact hn (primeTerm_outside_two_three hvanish hnin.1 hnin.2)

/-- The prime side is the sum of the terms at `2` and at `3`. -/
theorem primeSide_eq_two_three {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 4 ≤ n → h (Real.log n) = 0) :
    primeSide h = Real.log 2 * h (Real.log 2) / Real.sqrt 2 +
      Real.log 3 * h (Real.log 3) / Real.sqrt 3 := by
  have hzero : ∀ n : ℕ, n ∉ ({2, 3} : Finset ℕ) → primeTerm h n = 0 := by
    intro n hn
    have hn2 : n ≠ 2 := by
      intro h
      exact hn (by simp [h])
    have hn3 : n ≠ 3 := by
      intro h
      exact hn (by simp [h])
    exact primeTerm_outside_two_three hvanish hn2 hn3
  rw [primeSide, tsum_eq_sum hzero, Finset.sum_pair (by decide : (2 : ℕ) ≠ 3),
    primeTerm_two, primeTerm_three]

theorem log_two_div_sqrt_two_add_log_three_div_sqrt_three_gt_one :
    1 < Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3 := by
  have hlog2 : 69 / 100 < Real.log 2 := by
    have := Real.log_two_gt_d9
    norm_num at this
    linarith
  have hsqrt2 : Real.sqrt 2 < 17 / 12 := by
    have hsq : (2 : ℝ) < (17 / 12) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 17 / 12 := by norm_num
    have h2 : (0 : ℝ) ≤ 2 := by norm_num
    rw [← Real.sq_sqrt h2] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio2 : 207 / 425 < Real.log 2 / Real.sqrt 2 := by
    have hden : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (207 / 425) * (17 / 12) = (69 / 100 : ℝ) := by norm_num
    have hlt : (207 / 425) * Real.sqrt 2 < (207 / 425) * (17 / 12) :=
      mul_lt_mul_of_pos_left hsqrt2 (by norm_num)
    linarith
  have hlog32 : 2 / 5 ≤ Real.log (3 / 2) := by
    have h := Real.le_log_one_add_of_nonneg (x := (1 / 2 : ℝ)) (by norm_num)
    have hleft : 2 * (1 / 2 : ℝ) / ((1 / 2) + 2) = 2 / 5 := by norm_num
    have hright : (1 : ℝ) + 1 / 2 = 3 / 2 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog3 : 109 / 100 < Real.log 3 := by
    have hpos2 : (0 : ℝ) < 2 := by norm_num
    have hpos32 : (0 : ℝ) < 3 / 2 := by norm_num
    have hmul : Real.log 2 + Real.log (3 / 2) = Real.log 3 := by
      rw [← Real.log_mul hpos2.ne' hpos32.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog32, hmul]
  have hsqrt3 : Real.sqrt 3 < 7 / 4 := by
    have hsq : (3 : ℝ) < (7 / 4) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 7 / 4 := by norm_num
    have h3 : (0 : ℝ) ≤ 3 := by norm_num
    rw [← Real.sq_sqrt h3] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio3 : 109 / 175 < Real.log 3 / Real.sqrt 3 := by
    have hden : 0 < Real.sqrt 3 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (109 / 175) * (7 / 4) = (109 / 100 : ℝ) := by norm_num
    have hlt : (109 / 175) * Real.sqrt 3 < (109 / 175) * (7 / 4) :=
      mul_lt_mul_of_pos_left hsqrt3 (by norm_num)
    linarith
  have hsum : 1 < (207 / 425 : ℝ) + 109 / 175 := by norm_num
  linarith

/-- Both prime terms together are at most the sum of the two coefficients times `h(0)`. -/
theorem primeSide_le_two_three {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 4 ≤ n → h (Real.log n) = 0)
    (h2 : |h (Real.log 2)| ≤ h 0) (h3 : |h (Real.log 3)| ≤ h 0) :
    primeSide h ≤ (Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3) * h 0 := by
  rw [primeSide_eq_two_three hvanish]
  have hlog2 : 0 ≤ Real.log 2 := Real.log_nonneg (by norm_num)
  have hlog3 : 0 ≤ Real.log 3 := Real.log_nonneg (by norm_num)
  have hs2 : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have hs3 : 0 < Real.sqrt 3 := Real.sqrt_pos.mpr (by norm_num)
  have ha : |Real.log 2 * h (Real.log 2) / Real.sqrt 2| =
      (Real.log 2 / Real.sqrt 2) * |h (Real.log 2)| := by
    rw [abs_div, abs_mul, abs_of_nonneg hlog2, abs_of_pos hs2]
    ring
  have hb : |Real.log 3 * h (Real.log 3) / Real.sqrt 3| =
      (Real.log 3 / Real.sqrt 3) * |h (Real.log 3)| := by
    rw [abs_div, abs_mul, abs_of_nonneg hlog3, abs_of_pos hs3]
    ring
  have hsum_abs : Real.log 2 * h (Real.log 2) / Real.sqrt 2 +
      Real.log 3 * h (Real.log 3) / Real.sqrt 3 ≤
      |Real.log 2 * h (Real.log 2) / Real.sqrt 2| +
        |Real.log 3 * h (Real.log 3) / Real.sqrt 3| := by
    exact add_le_add (le_abs_self _) (le_abs_self _)
  have hscale2 : (Real.log 2 / Real.sqrt 2) * |h (Real.log 2)| ≤
      (Real.log 2 / Real.sqrt 2) * h 0 :=
    mul_le_mul_of_nonneg_left h2 (div_nonneg hlog2 hs2.le)
  have hscale3 : (Real.log 3 / Real.sqrt 3) * |h (Real.log 3)| ≤
      (Real.log 3 / Real.sqrt 3) * h 0 :=
    mul_le_mul_of_nonneg_left h3 (div_nonneg hlog3 hs3.le)
  have hdist : (Real.log 2 / Real.sqrt 2) * h 0 + (Real.log 3 / Real.sqrt 3) * h 0 =
      (Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3) * h 0 := by ring
  calc
    Real.log 2 * h (Real.log 2) / Real.sqrt 2 +
        Real.log 3 * h (Real.log 3) / Real.sqrt 3 ≤
      |Real.log 2 * h (Real.log 2) / Real.sqrt 2| +
        |Real.log 3 * h (Real.log 3) / Real.sqrt 3| := hsum_abs
    _ = (Real.log 2 / Real.sqrt 2) * |h (Real.log 2)| +
        (Real.log 3 / Real.sqrt 3) * |h (Real.log 3)| := by rw [ha, hb]
    _ ≤ (Real.log 2 / Real.sqrt 2) * h 0 + (Real.log 3 / Real.sqrt 3) * h 0 :=
      add_le_add hscale2 hscale3
    _ = (Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3) * h 0 := hdist

/-- Saturated at both primes, the prime side is strictly larger than `h(0)`. -/
theorem primeSide_gt_diagonal_of_two_and_three {h : ℝ → ℝ}
    (hvanish : ∀ n : ℕ, 4 ≤ n → h (Real.log n) = 0)
    (h0 : 0 < h 0) (h2 : h (Real.log 2) = h 0) (h3 : h (Real.log 3) = h 0) :
    h 0 < primeSide h := by
  rw [primeSide_eq_two_three hvanish, h2, h3]
  have hpos : 0 < Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3 := by
    have := log_two_div_sqrt_two_add_log_three_div_sqrt_three_gt_one
    linarith
  have hmul : (Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3) * h 0 =
      Real.log 2 * h 0 / Real.sqrt 2 + Real.log 3 * h 0 / Real.sqrt 3 := by ring
  have hgt : h 0 < (Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3) * h 0 := by
    have hcoeff := log_two_div_sqrt_two_add_log_three_div_sqrt_three_gt_one
    calc
      h 0 = 1 * h 0 := by ring
      _ < (Real.log 2 / Real.sqrt 2 + Real.log 3 / Real.sqrt 3) * h 0 :=
        mul_lt_mul_of_pos_right hcoeff h0
  linarith

theorem primeTerm_of_value_zero {h : ℝ → ℝ} {n : ℕ} (hn : n ≠ 0)
    (hz : h (Real.log n) = 0) : primeTerm h n = 0 := by
  unfold primeTerm
  rw [if_neg hn, hz, mul_zero, zero_div]

theorem primeTerm_four (h : ℝ → ℝ) :
    primeTerm h 4 = Real.log 2 * h (Real.log 4) / 2 := by
  unfold primeTerm
  rw [if_neg (by decide : (4 : ℕ) ≠ 0)]
  have hpow : (4 : ℕ) = 2 ^ 2 := by decide
  rw [hpow, vonMangoldt_apply_pow (by decide : (2 : ℕ) ≠ 0), vonMangoldt_apply_prime Nat.prime_two]
  have hback : ((2 : ℕ) ^ 2) = 4 := by decide
  have hsqrt : Real.sqrt (4 : ℝ) = 2 := by
    have : (4 : ℝ) = 2 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 2)]
  simp [hback, hsqrt]

theorem primeTerm_five (h : ℝ → ℝ) :
    primeTerm h 5 = Real.log 5 * h (Real.log 5) / Real.sqrt 5 := by
  unfold primeTerm
  rw [if_neg (by decide : (5 : ℕ) ≠ 0), vonMangoldt_apply_prime (by decide : Nat.Prime 5)]
  rfl

private theorem primeTerm_outside_four_five {h : ℝ → ℝ}
    (h2 : h (Real.log 2) = 0) (h3 : h (Real.log 3) = 0)
    (hvanish : ∀ n : ℕ, 6 ≤ n → h (Real.log n) = 0) {n : ℕ}
    (hn4 : n ≠ 4) (hn5 : n ≠ 5) : primeTerm h n = 0 := by
  rcases n with _ | n
  · exact primeTerm_zero h
  · rcases n with _ | n
    · exact primeTerm_one h
    · rcases n with _ | n
      · exact primeTerm_of_value_zero (by decide) h2
      · rcases n with _ | n
        · exact primeTerm_of_value_zero (by decide) h3
        · rcases n with _ | n
          · exact absurd rfl hn4
          · rcases n with _ | n
            · exact absurd rfl hn5
            · exact primeTerm_of_three_le (by omega) (hvanish _ (by omega))

/-- From `4` on, the first two prime powers are the whole prime side when everything
else is invisible. -/
theorem primeSide_eq_four_five {h : ℝ → ℝ}
    (h2 : h (Real.log 2) = 0) (h3 : h (Real.log 3) = 0)
    (hvanish : ∀ n : ℕ, 6 ≤ n → h (Real.log n) = 0) :
    primeSide h = Real.log 2 * h (Real.log 4) / 2 +
      Real.log 5 * h (Real.log 5) / Real.sqrt 5 := by
  have hzero : ∀ n : ℕ, n ∉ ({4, 5} : Finset ℕ) → primeTerm h n = 0 := by
    intro n hn
    have hn4 : n ≠ 4 := by
      intro h
      exact hn (by simp [h])
    have hn5 : n ≠ 5 := by
      intro h
      exact hn (by simp [h])
    exact primeTerm_outside_four_five h2 h3 hvanish hn4 hn5
  rw [primeSide, tsum_eq_sum hzero, Finset.sum_pair (by decide : (4 : ℕ) ≠ 5),
    primeTerm_four, primeTerm_five]

theorem log_two_div_two_add_log_five_div_sqrt_five_gt_one :
    1 < Real.log 2 / 2 + Real.log 5 / Real.sqrt 5 := by
  have hlog2 : 69 / 100 < Real.log 2 := by
    have := Real.log_two_gt_d9
    norm_num at this
    linarith
  have hlog54 : 2 / 9 ≤ Real.log (5 / 4) := by
    have h := Real.le_log_one_add_of_nonneg (x := (1 / 4 : ℝ)) (by norm_num)
    have hleft : 2 * (1 / 4 : ℝ) / ((1 / 4) + 2) = 2 / 9 := by norm_num
    have hright : (1 : ℝ) + 1 / 4 = 5 / 4 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog5 : 721 / 450 < Real.log 5 := by
    have h4 : Real.log 4 = 2 * Real.log 2 := by
      have : (4 : ℝ) = 2 ^ 2 := by norm_num
      rw [this, Real.log_pow]
      norm_num
    have hsplit : Real.log 4 + Real.log (5 / 4) = Real.log 5 := by
      have hpos4 : (0 : ℝ) < 4 := by norm_num
      have hpos54 : (0 : ℝ) < 5 / 4 := by norm_num
      rw [← Real.log_mul hpos4.ne' hpos54.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog54, h4, hsplit]
  have hsqrt5 : Real.sqrt 5 < 9 / 4 := by
    have hsq : (5 : ℝ) < (9 / 4) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 9 / 4 := by norm_num
    have h5 : (0 : ℝ) ≤ 5 := by norm_num
    rw [← Real.sq_sqrt h5] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio5 : 1442 / 2025 < Real.log 5 / Real.sqrt 5 := by
    have hden : 0 < Real.sqrt 5 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (1442 / 2025) * (9 / 4) = (721 / 450 : ℝ) := by norm_num
    have hlt : (1442 / 2025) * Real.sqrt 5 < (1442 / 2025) * (9 / 4) :=
      mul_lt_mul_of_pos_left hsqrt5 (by norm_num)
    linarith
  have hratio4 : 69 / 200 < Real.log 2 / 2 := by
    have hden : (0 : ℝ) < 2 := by norm_num
    rw [lt_div_iff₀ hden]
    linarith
  have hsum : 1 < (69 / 200 : ℝ) + 1442 / 2025 := by norm_num
  linarith

/-- Saturated on the prime powers `4` and `5`, the tail from `4` on already
exceeds `h(0)`. -/
theorem primeSide_gt_diagonal_of_four_and_five {h : ℝ → ℝ}
    (h2 : h (Real.log 2) = 0) (h3 : h (Real.log 3) = 0)
    (hvanish : ∀ n : ℕ, 6 ≤ n → h (Real.log n) = 0)
    (h0 : 0 < h 0) (h4 : h (Real.log 4) = h 0) (h5 : h (Real.log 5) = h 0) :
    h 0 < primeSide h := by
  rw [primeSide_eq_four_five h2 h3 hvanish, h4, h5]
  have hcoeff := log_two_div_two_add_log_five_div_sqrt_five_gt_one
  have hmul : (Real.log 2 / 2 + Real.log 5 / Real.sqrt 5) * h 0 =
      Real.log 2 * h 0 / 2 + Real.log 5 * h 0 / Real.sqrt 5 := by ring
  have hgt : h 0 < (Real.log 2 / 2 + Real.log 5 / Real.sqrt 5) * h 0 := by
    calc
      h 0 = 1 * h 0 := by ring
      _ < (Real.log 2 / 2 + Real.log 5 / Real.sqrt 5) * h 0 :=
        mul_lt_mul_of_pos_right hcoeff h0
  linarith

theorem primeTerm_six (h : ℝ → ℝ) : primeTerm h 6 = 0 := by
  unfold primeTerm
  rw [if_neg (by decide : (6 : ℕ) ≠ 0), vonMangoldt_apply,
    if_neg (by decide : ¬ IsPrimePow (6 : ℕ))]
  simp

theorem primeTerm_seven (h : ℝ → ℝ) :
    primeTerm h 7 = Real.log 7 * h (Real.log 7) / Real.sqrt 7 := by
  unfold primeTerm
  rw [if_neg (by decide : (7 : ℕ) ≠ 0), vonMangoldt_apply_prime (by decide : Nat.Prime 7)]
  rfl

theorem primeTerm_eight (h : ℝ → ℝ) :
    primeTerm h 8 = Real.log 2 * h (Real.log 8) / Real.sqrt 8 := by
  unfold primeTerm
  rw [if_neg (by decide : (8 : ℕ) ≠ 0)]
  have hpow : (8 : ℕ) = 2 ^ 3 := by decide
  rw [hpow, vonMangoldt_apply_pow (by decide : (3 : ℕ) ≠ 0), vonMangoldt_apply_prime Nat.prime_two]
  have hback : ((2 : ℕ) ^ 3) = 8 := by decide
  simp [hback]

theorem primeTerm_nine (h : ℝ → ℝ) :
    primeTerm h 9 = Real.log 3 * h (Real.log 9) / 3 := by
  unfold primeTerm
  rw [if_neg (by decide : (9 : ℕ) ≠ 0)]
  have hpow : (9 : ℕ) = 3 ^ 2 := by decide
  rw [hpow, vonMangoldt_apply_pow (by decide : (2 : ℕ) ≠ 0),
    vonMangoldt_apply_prime (by decide : Nat.Prime 3)]
  have hback : ((3 : ℕ) ^ 2) = 9 := by decide
  have hsqrt : Real.sqrt (9 : ℝ) = 3 := by
    have : (9 : ℝ) = 3 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 3)]
  simp [hback, hsqrt]

private theorem primeTerm_outside_seven_eight_nine {h : ℝ → ℝ}
    (h2 : h (Real.log 2) = 0) (h3 : h (Real.log 3) = 0)
    (h4 : h (Real.log 4) = 0) (h5 : h (Real.log 5) = 0)
    (hvanish : ∀ n : ℕ, 10 ≤ n → h (Real.log n) = 0) {n : ℕ}
    (hn7 : n ≠ 7) (hn8 : n ≠ 8) (hn9 : n ≠ 9) : primeTerm h n = 0 := by
  by_cases hlt : n < 6
  · rcases n with _ | n
    · exact primeTerm_zero h
    · rcases n with _ | n
      · exact primeTerm_one h
      · rcases n with _ | n
        · exact primeTerm_of_value_zero (by decide) h2
        · rcases n with _ | n
          · exact primeTerm_of_value_zero (by decide) h3
          · rcases n with _ | n
            · exact primeTerm_of_value_zero (by decide) h4
            · rcases n with _ | n
              · exact primeTerm_of_value_zero (by decide) h5
              · omega
  · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_lt hlt)
    rcases k with _ | _ | _ | _ | k
    · rw [hk]; exact primeTerm_six h
    · exact absurd (by omega) hn7
    · exact absurd (by omega) hn8
    · exact absurd (by omega) hn9
    · exact primeTerm_of_three_le (by omega) (hvanish _ (by omega))

/-- From `6` on, the first three prime powers are the whole prime side when
everything else is invisible. `6` contributes nothing. -/
theorem primeSide_eq_seven_eight_nine {h : ℝ → ℝ}
    (h2 : h (Real.log 2) = 0) (h3 : h (Real.log 3) = 0)
    (h4 : h (Real.log 4) = 0) (h5 : h (Real.log 5) = 0)
    (hvanish : ∀ n : ℕ, 10 ≤ n → h (Real.log n) = 0) :
    primeSide h = Real.log 7 * h (Real.log 7) / Real.sqrt 7 +
      Real.log 2 * h (Real.log 8) / Real.sqrt 8 +
      Real.log 3 * h (Real.log 9) / 3 := by
  have hzero : ∀ n : ℕ, n ∉ ({7, 8, 9} : Finset ℕ) → primeTerm h n = 0 := by
    intro n hn
    have hn7 : n ≠ 7 := by
      intro h
      exact hn (by simp [h])
    have hn8 : n ≠ 8 := by
      intro h
      exact hn (by simp [h])
    have hn9 : n ≠ 9 := by
      intro h
      exact hn (by simp [h])
    exact primeTerm_outside_seven_eight_nine h2 h3 h4 h5 hvanish hn7 hn8 hn9
  rw [primeSide, tsum_eq_sum hzero]
  have hsum : ∑ n ∈ ({7, 8, 9} : Finset ℕ), primeTerm h n =
      primeTerm h 7 + primeTerm h 8 + primeTerm h 9 := by
    rw [show ({7, 8, 9} : Finset ℕ) = insert 7 (insert 8 {9}) by decide]
    rw [Finset.sum_insert (by decide : (7 : ℕ) ∉ insert 8 {9}),
      Finset.sum_insert (by decide : (8 : ℕ) ∉ ({9} : Finset ℕ)),
      Finset.sum_singleton]
    ring
  rw [hsum, primeTerm_seven, primeTerm_eight, primeTerm_nine]

theorem log_seven_div_sqrt_seven_add_log_two_div_sqrt_eight_add_log_three_div_three_gt_one :
    1 < Real.log 7 / Real.sqrt 7 + Real.log 2 / Real.sqrt 8 + Real.log 3 / 3 := by
  have hlog2 : 69 / 100 < Real.log 2 := by
    have := Real.log_two_gt_d9
    norm_num at this
    linarith
  have hlog74 : 6 / 11 ≤ Real.log (7 / 4) := by
    have h := Real.le_log_one_add_of_nonneg (x := (3 / 4 : ℝ)) (by norm_num)
    have hleft : 2 * (3 / 4 : ℝ) / ((3 / 4) + 2) = 6 / 11 := by norm_num
    have hright : (1 : ℝ) + 3 / 4 = 7 / 4 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog7 : 1059 / 550 < Real.log 7 := by
    have h4 : Real.log 4 = 2 * Real.log 2 := by
      have : (4 : ℝ) = 2 ^ 2 := by norm_num
      rw [this, Real.log_pow]
      norm_num
    have hsplit : Real.log 4 + Real.log (7 / 4) = Real.log 7 := by
      have hpos4 : (0 : ℝ) < 4 := by norm_num
      have hpos74 : (0 : ℝ) < 7 / 4 := by norm_num
      rw [← Real.log_mul hpos4.ne' hpos74.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog74, h4, hsplit]
  have hsqrt7 : Real.sqrt 7 < 53 / 20 := by
    have hsq : (7 : ℝ) < (53 / 20) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 53 / 20 := by norm_num
    have h7 : (0 : ℝ) ≤ 7 := by norm_num
    rw [← Real.sq_sqrt h7] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio7 : 2118 / 2915 < Real.log 7 / Real.sqrt 7 := by
    have hden : 0 < Real.sqrt 7 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (2118 / 2915) * (53 / 20) = (1059 / 550 : ℝ) := by norm_num
    have hlt : (2118 / 2915) * Real.sqrt 7 < (2118 / 2915) * (53 / 20) :=
      mul_lt_mul_of_pos_left hsqrt7 (by norm_num)
    linarith
  have hsqrt8 : Real.sqrt 8 < 17 / 6 := by
    have hsq : (8 : ℝ) < (17 / 6) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 17 / 6 := by norm_num
    have h8 : (0 : ℝ) ≤ 8 := by norm_num
    rw [← Real.sq_sqrt h8] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio8 : 207 / 850 < Real.log 2 / Real.sqrt 8 := by
    have hden : 0 < Real.sqrt 8 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (207 / 850) * (17 / 6) = (69 / 100 : ℝ) := by norm_num
    have hlt : (207 / 850) * Real.sqrt 8 < (207 / 850) * (17 / 6) :=
      mul_lt_mul_of_pos_left hsqrt8 (by norm_num)
    linarith
  have hlog32 : 2 / 5 ≤ Real.log (3 / 2) := by
    have h := Real.le_log_one_add_of_nonneg (x := (1 / 2 : ℝ)) (by norm_num)
    have hleft : 2 * (1 / 2 : ℝ) / ((1 / 2) + 2) = 2 / 5 := by norm_num
    have hright : (1 : ℝ) + 1 / 2 = 3 / 2 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog3 : 109 / 100 < Real.log 3 := by
    have hpos2 : (0 : ℝ) < 2 := by norm_num
    have hpos32 : (0 : ℝ) < 3 / 2 := by norm_num
    have hmul : Real.log 2 + Real.log (3 / 2) = Real.log 3 := by
      rw [← Real.log_mul hpos2.ne' hpos32.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog32, hmul]
  have hratio9 : 109 / 300 < Real.log 3 / 3 := by
    have hden : (0 : ℝ) < 3 := by norm_num
    rw [lt_div_iff₀ hden]
    linarith
  have hsum : 1 < (2118 / 2915 : ℝ) + 207 / 850 + 109 / 300 := by norm_num
  linarith

/-- Saturated on the prime powers `7`, `8`, and `9`, the tail from `6` on
already exceeds `h(0)`. -/
theorem primeSide_gt_diagonal_of_seven_eight_nine {h : ℝ → ℝ}
    (h2 : h (Real.log 2) = 0) (h3 : h (Real.log 3) = 0)
    (h4 : h (Real.log 4) = 0) (h5 : h (Real.log 5) = 0)
    (hvanish : ∀ n : ℕ, 10 ≤ n → h (Real.log n) = 0)
    (h0 : 0 < h 0) (h7 : h (Real.log 7) = h 0) (h8 : h (Real.log 8) = h 0)
    (h9 : h (Real.log 9) = h 0) :
    h 0 < primeSide h := by
  rw [primeSide_eq_seven_eight_nine h2 h3 h4 h5 hvanish, h7, h8, h9]
  have hcoeff :=
    log_seven_div_sqrt_seven_add_log_two_div_sqrt_eight_add_log_three_div_three_gt_one
  have hmul : (Real.log 7 / Real.sqrt 7 + Real.log 2 / Real.sqrt 8 + Real.log 3 / 3) * h 0 =
      Real.log 7 * h 0 / Real.sqrt 7 + Real.log 2 * h 0 / Real.sqrt 8 +
        Real.log 3 * h 0 / 3 := by ring
  have hgt : h 0 <
      (Real.log 7 / Real.sqrt 7 + Real.log 2 / Real.sqrt 8 + Real.log 3 / 3) * h 0 := by
    calc
      h 0 = 1 * h 0 := by ring
      _ < (Real.log 7 / Real.sqrt 7 + Real.log 2 / Real.sqrt 8 + Real.log 3 / 3) * h 0 :=
        mul_lt_mul_of_pos_right hcoeff h0
  linarith

theorem primeTerm_ten (h : ℝ → ℝ) : primeTerm h 10 = 0 := by
  unfold primeTerm
  rw [if_neg (by decide : (10 : ℕ) ≠ 0), vonMangoldt_apply,
    if_neg (by decide : ¬ IsPrimePow (10 : ℕ))]
  simp

theorem primeTerm_eleven (h : ℝ → ℝ) :
    primeTerm h 11 = Real.log 11 * h (Real.log 11) / Real.sqrt 11 := by
  unfold primeTerm
  rw [if_neg (by decide : (11 : ℕ) ≠ 0), vonMangoldt_apply_prime (by decide : Nat.Prime 11)]
  rfl

theorem primeTerm_twelve (h : ℝ → ℝ) : primeTerm h 12 = 0 := by
  unfold primeTerm
  rw [if_neg (by decide : (12 : ℕ) ≠ 0), vonMangoldt_apply,
    if_neg (by decide : ¬ IsPrimePow (12 : ℕ))]
  simp

theorem primeTerm_thirteen (h : ℝ → ℝ) :
    primeTerm h 13 = Real.log 13 * h (Real.log 13) / Real.sqrt 13 := by
  unfold primeTerm
  rw [if_neg (by decide : (13 : ℕ) ≠ 0), vonMangoldt_apply_prime (by decide : Nat.Prime 13)]
  rfl

private theorem primeTerm_early {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 9 → h (Real.log n) = 0)
    (n : ℕ) (hn2 : 2 ≤ n) (hn9 : n ≤ 9) : primeTerm h n = 0 :=
  primeTerm_of_value_zero (by omega) (hearly n hn2 hn9)

private theorem primeTerm_outside_eleven_thirteen {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 9 → h (Real.log n) = 0)
    (hvanish : ∀ n : ℕ, 14 ≤ n → h (Real.log n) = 0) {n : ℕ}
    (hn11 : n ≠ 11) (hn13 : n ≠ 13) : primeTerm h n = 0 := by
  by_cases hlt : n < 10
  · have hdisj : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6 ∨ n = 7 ∨
        n = 8 ∨ n = 9 := by omega
    rcases hdisj with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact primeTerm_zero h
    · exact primeTerm_one h
    · apply primeTerm_early hearly 2 <;> decide
    · apply primeTerm_early hearly 3 <;> decide
    · apply primeTerm_early hearly 4 <;> decide
    · apply primeTerm_early hearly 5 <;> decide
    · apply primeTerm_early hearly 6 <;> decide
    · apply primeTerm_early hearly 7 <;> decide
    · apply primeTerm_early hearly 8 <;> decide
    · apply primeTerm_early hearly 9 <;> decide
  · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_lt hlt)
    rcases k with _ | _ | _ | _ | k
    · rw [hk]; exact primeTerm_ten h
    · exact absurd (by omega) hn11
    · rw [hk]; exact primeTerm_twelve h
    · exact absurd (by omega) hn13
    · exact primeTerm_of_three_le (by omega) (hvanish _ (by omega))

/-- From `10` on, the primes `11` and `13` are the whole prime side when
everything else is invisible. `10` and `12` contribute nothing. -/
theorem primeSide_eq_eleven_thirteen {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 9 → h (Real.log n) = 0)
    (hvanish : ∀ n : ℕ, 14 ≤ n → h (Real.log n) = 0) :
    primeSide h = Real.log 11 * h (Real.log 11) / Real.sqrt 11 +
      Real.log 13 * h (Real.log 13) / Real.sqrt 13 := by
  have hzero : ∀ n : ℕ, n ∉ ({11, 13} : Finset ℕ) → primeTerm h n = 0 := by
    intro n hn
    have hn11 : n ≠ 11 := by
      intro h
      exact hn (by simp [h])
    have hn13 : n ≠ 13 := by
      intro h
      exact hn (by simp [h])
    exact primeTerm_outside_eleven_thirteen hearly hvanish hn11 hn13
  rw [primeSide, tsum_eq_sum hzero, Finset.sum_pair (by decide : (11 : ℕ) ≠ 13),
    primeTerm_eleven, primeTerm_thirteen]

theorem log_eleven_div_sqrt_eleven_add_log_thirteen_div_sqrt_thirteen_gt_one :
    1 < Real.log 11 / Real.sqrt 11 + Real.log 13 / Real.sqrt 13 := by
  have hlog2 : 69 / 100 < Real.log 2 := by
    have := Real.log_two_gt_d9
    norm_num at this
    linarith
  have hlog118 : 6 / 19 ≤ Real.log (11 / 8) := by
    have h := Real.le_log_one_add_of_nonneg (x := (3 / 8 : ℝ)) (by norm_num)
    have hleft : 2 * (3 / 8 : ℝ) / ((3 / 8) + 2) = 6 / 19 := by norm_num
    have hright : (1 : ℝ) + 3 / 8 = 11 / 8 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog11 : 4533 / 1900 < Real.log 11 := by
    have h8 : Real.log 8 = 3 * Real.log 2 := by
      have : (8 : ℝ) = 2 ^ 3 := by norm_num
      rw [this, Real.log_pow]
      norm_num
    have hsplit : Real.log 8 + Real.log (11 / 8) = Real.log 11 := by
      have hpos8 : (0 : ℝ) < 8 := by norm_num
      have hpos118 : (0 : ℝ) < 11 / 8 := by norm_num
      rw [← Real.log_mul hpos8.ne' hpos118.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog118, h8, hsplit]
  have hsqrt11 : Real.sqrt 11 < 10 / 3 := by
    have hsq : (11 : ℝ) < (10 / 3) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 10 / 3 := by norm_num
    have h11 : (0 : ℝ) ≤ 11 := by norm_num
    rw [← Real.sq_sqrt h11] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio11 : 13599 / 19000 < Real.log 11 / Real.sqrt 11 := by
    have hden : 0 < Real.sqrt 11 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (13599 / 19000) * (10 / 3) = (4533 / 1900 : ℝ) := by norm_num
    have hlt : (13599 / 19000) * Real.sqrt 11 < (13599 / 19000) * (10 / 3) :=
      mul_lt_mul_of_pos_left hsqrt11 (by norm_num)
    linarith
  have hlog138 : 10 / 21 ≤ Real.log (13 / 8) := by
    have h := Real.le_log_one_add_of_nonneg (x := (5 / 8 : ℝ)) (by norm_num)
    have hleft : 2 * (5 / 8 : ℝ) / ((5 / 8) + 2) = 10 / 21 := by norm_num
    have hright : (1 : ℝ) + 5 / 8 = 13 / 8 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog13 : 5347 / 2100 < Real.log 13 := by
    have h8 : Real.log 8 = 3 * Real.log 2 := by
      have : (8 : ℝ) = 2 ^ 3 := by norm_num
      rw [this, Real.log_pow]
      norm_num
    have hsplit : Real.log 8 + Real.log (13 / 8) = Real.log 13 := by
      have hpos8 : (0 : ℝ) < 8 := by norm_num
      have hpos138 : (0 : ℝ) < 13 / 8 := by norm_num
      rw [← Real.log_mul hpos8.ne' hpos138.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog138, h8, hsplit]
  have hsqrt13 : Real.sqrt 13 < 47 / 13 := by
    have hsq : (13 : ℝ) < (47 / 13) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 47 / 13 := by norm_num
    have h13 : (0 : ℝ) ≤ 13 := by norm_num
    rw [← Real.sq_sqrt h13] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio13 : 69511 / 98700 < Real.log 13 / Real.sqrt 13 := by
    have hden : 0 < Real.sqrt 13 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (69511 / 98700) * (47 / 13) = (5347 / 2100 : ℝ) := by norm_num
    have hlt : (69511 / 98700) * Real.sqrt 13 < (69511 / 98700) * (47 / 13) :=
      mul_lt_mul_of_pos_left hsqrt13 (by norm_num)
    linarith
  have hsum : 1 < (13599 / 19000 : ℝ) + 69511 / 98700 := by norm_num
  linarith

/-- Saturated on the primes `11` and `13`, the tail from `10` on already
exceeds `h(0)`. -/
theorem primeSide_gt_diagonal_of_eleven_and_thirteen {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 9 → h (Real.log n) = 0)
    (hvanish : ∀ n : ℕ, 14 ≤ n → h (Real.log n) = 0)
    (h0 : 0 < h 0) (h11 : h (Real.log 11) = h 0) (h13 : h (Real.log 13) = h 0) :
    h 0 < primeSide h := by
  rw [primeSide_eq_eleven_thirteen hearly hvanish, h11, h13]
  have hcoeff := log_eleven_div_sqrt_eleven_add_log_thirteen_div_sqrt_thirteen_gt_one
  have hmul : (Real.log 11 / Real.sqrt 11 + Real.log 13 / Real.sqrt 13) * h 0 =
      Real.log 11 * h 0 / Real.sqrt 11 + Real.log 13 * h 0 / Real.sqrt 13 := by ring
  have hgt : h 0 < (Real.log 11 / Real.sqrt 11 + Real.log 13 / Real.sqrt 13) * h 0 := by
    calc
      h 0 = 1 * h 0 := by ring
      _ < (Real.log 11 / Real.sqrt 11 + Real.log 13 / Real.sqrt 13) * h 0 :=
        mul_lt_mul_of_pos_right hcoeff h0
  linarith

theorem primeTerm_fourteen (h : ℝ → ℝ) : primeTerm h 14 = 0 := by
  unfold primeTerm
  rw [if_neg (by decide : (14 : ℕ) ≠ 0), vonMangoldt_apply,
    if_neg (by decide : ¬ IsPrimePow (14 : ℕ))]
  simp

theorem primeTerm_fifteen (h : ℝ → ℝ) : primeTerm h 15 = 0 := by
  have hnot : ¬ IsPrimePow (15 : ℕ) := by
    intro hpow
    rw [isPrimePow_iff_unique_prime_dvd] at hpow
    obtain ⟨p, ⟨-, -⟩, hu⟩ := hpow
    have h3 : p = 3 := (hu 3 (by decide)).symm
    have h5 : p = 5 := (hu 5 (by decide)).symm
    omega
  unfold primeTerm
  rw [if_neg (by decide : (15 : ℕ) ≠ 0), vonMangoldt_apply, if_neg hnot]
  simp

theorem primeTerm_sixteen (h : ℝ → ℝ) :
    primeTerm h 16 = Real.log 2 * h (Real.log 16) / 4 := by
  unfold primeTerm
  rw [if_neg (by decide : (16 : ℕ) ≠ 0)]
  have hpow : (16 : ℕ) = 2 ^ 4 := by decide
  rw [hpow, vonMangoldt_apply_pow (by decide : (4 : ℕ) ≠ 0), vonMangoldt_apply_prime Nat.prime_two]
  have hback : ((2 : ℕ) ^ 4) = 16 := by decide
  have hsqrt : Real.sqrt (16 : ℝ) = 4 := by
    have : (16 : ℝ) = 4 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 4)]
  simp [hback, hsqrt]

theorem primeTerm_seventeen (h : ℝ → ℝ) :
    primeTerm h 17 = Real.log 17 * h (Real.log 17) / Real.sqrt 17 := by
  unfold primeTerm
  rw [if_neg (by decide : (17 : ℕ) ≠ 0), vonMangoldt_apply_prime (by decide : Nat.Prime 17)]
  rfl

theorem primeTerm_eighteen (h : ℝ → ℝ) : primeTerm h 18 = 0 := by
  have hnot : ¬ IsPrimePow (18 : ℕ) := by
    intro hpow
    rw [isPrimePow_iff_unique_prime_dvd] at hpow
    obtain ⟨p, ⟨-, -⟩, hu⟩ := hpow
    have h2 : p = 2 := (hu 2 (by decide)).symm
    have h3 : p = 3 := (hu 3 (by decide)).symm
    omega
  unfold primeTerm
  rw [if_neg (by decide : (18 : ℕ) ≠ 0), vonMangoldt_apply, if_neg hnot]
  simp

theorem primeTerm_nineteen (h : ℝ → ℝ) :
    primeTerm h 19 = Real.log 19 * h (Real.log 19) / Real.sqrt 19 := by
  unfold primeTerm
  rw [if_neg (by decide : (19 : ℕ) ≠ 0), vonMangoldt_apply_prime (by decide : Nat.Prime 19)]
  rfl

private theorem primeTerm_through_thirteen {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 13 → h (Real.log n) = 0)
    (n : ℕ) (hn2 : 2 ≤ n) (hn13 : n ≤ 13) : primeTerm h n = 0 :=
  primeTerm_of_value_zero (by omega) (hearly n hn2 hn13)

private theorem primeTerm_outside_sixteen_seventeen_nineteen {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 13 → h (Real.log n) = 0)
    (hvanish : ∀ n : ℕ, 20 ≤ n → h (Real.log n) = 0) {n : ℕ}
    (hn16 : n ≠ 16) (hn17 : n ≠ 17) (hn19 : n ≠ 19) : primeTerm h n = 0 := by
  by_cases hlt : n < 14
  · have hdisj : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6 ∨ n = 7 ∨
        n = 8 ∨ n = 9 ∨ n = 10 ∨ n = 11 ∨ n = 12 ∨ n = 13 := by omega
    rcases hdisj with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact primeTerm_zero h
    · exact primeTerm_one h
    · apply primeTerm_through_thirteen hearly 2 <;> decide
    · apply primeTerm_through_thirteen hearly 3 <;> decide
    · apply primeTerm_through_thirteen hearly 4 <;> decide
    · apply primeTerm_through_thirteen hearly 5 <;> decide
    · apply primeTerm_through_thirteen hearly 6 <;> decide
    · apply primeTerm_through_thirteen hearly 7 <;> decide
    · apply primeTerm_through_thirteen hearly 8 <;> decide
    · apply primeTerm_through_thirteen hearly 9 <;> decide
    · apply primeTerm_through_thirteen hearly 10 <;> decide
    · apply primeTerm_through_thirteen hearly 11 <;> decide
    · apply primeTerm_through_thirteen hearly 12 <;> decide
    · apply primeTerm_through_thirteen hearly 13 <;> decide
  · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_lt hlt)
    rcases k with _ | _ | _ | _ | _ | _ | k
    · rw [hk]; exact primeTerm_fourteen h
    · rw [hk]; exact primeTerm_fifteen h
    · exact absurd (by omega) hn16
    · exact absurd (by omega) hn17
    · rw [hk]; exact primeTerm_eighteen h
    · exact absurd (by omega) hn19
    · exact primeTerm_of_three_le (by omega) (hvanish _ (by omega))

/-- From `14` on, the prime powers `16`, `17`, and `19` are the whole prime
side when everything else is invisible. `14`, `15`, and `18` contribute nothing. -/
theorem primeSide_eq_sixteen_seventeen_nineteen {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 13 → h (Real.log n) = 0)
    (hvanish : ∀ n : ℕ, 20 ≤ n → h (Real.log n) = 0) :
    primeSide h = Real.log 2 * h (Real.log 16) / 4 +
      Real.log 17 * h (Real.log 17) / Real.sqrt 17 +
      Real.log 19 * h (Real.log 19) / Real.sqrt 19 := by
  have hzero : ∀ n : ℕ, n ∉ ({16, 17, 19} : Finset ℕ) → primeTerm h n = 0 := by
    intro n hn
    have hn16 : n ≠ 16 := by
      intro h
      exact hn (by simp [h])
    have hn17 : n ≠ 17 := by
      intro h
      exact hn (by simp [h])
    have hn19 : n ≠ 19 := by
      intro h
      exact hn (by simp [h])
    exact primeTerm_outside_sixteen_seventeen_nineteen hearly hvanish hn16 hn17 hn19
  rw [primeSide, tsum_eq_sum hzero]
  have hsum : ∑ n ∈ ({16, 17, 19} : Finset ℕ), primeTerm h n =
      primeTerm h 16 + primeTerm h 17 + primeTerm h 19 := by
    rw [show ({16, 17, 19} : Finset ℕ) = insert 16 (insert 17 {19}) by decide]
    rw [Finset.sum_insert (by decide : (16 : ℕ) ∉ insert 17 {19}),
      Finset.sum_insert (by decide : (17 : ℕ) ∉ ({19} : Finset ℕ)),
      Finset.sum_singleton]
    ring
  rw [hsum, primeTerm_sixteen, primeTerm_seventeen, primeTerm_nineteen]

theorem log_two_div_four_add_log_seventeen_div_sqrt_seventeen_add_log_nineteen_div_sqrt_nineteen_gt_one :
    1 < Real.log 2 / 4 + Real.log 17 / Real.sqrt 17 + Real.log 19 / Real.sqrt 19 := by
  have hlog2 : 69 / 100 < Real.log 2 := by
    have := Real.log_two_gt_d9
    norm_num at this
    linarith
  have hratio16 : 69 / 400 < Real.log 2 / 4 := by
    have hden : (0 : ℝ) < 4 := by norm_num
    rw [lt_div_iff₀ hden]
    linarith
  have hlog1716 : 2 / 33 ≤ Real.log (17 / 16) := by
    have h := Real.le_log_one_add_of_nonneg (x := (1 / 16 : ℝ)) (by norm_num)
    have hleft : 2 * (1 / 16 : ℝ) / ((1 / 16) + 2) = 2 / 33 := by norm_num
    have hright : (1 : ℝ) + 1 / 16 = 17 / 16 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog17 : 2327 / 825 < Real.log 17 := by
    have h16 : Real.log 16 = 4 * Real.log 2 := by
      have : (16 : ℝ) = 2 ^ 4 := by norm_num
      rw [this, Real.log_pow]
      norm_num
    have hsplit : Real.log 16 + Real.log (17 / 16) = Real.log 17 := by
      have hpos16 : (0 : ℝ) < 16 := by norm_num
      have hpos1716 : (0 : ℝ) < 17 / 16 := by norm_num
      rw [← Real.log_mul hpos16.ne' hpos1716.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog1716, h16, hsplit]
  have hsqrt17 : Real.sqrt 17 < 33 / 8 := by
    have hsq : (17 : ℝ) < (33 / 8) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 33 / 8 := by norm_num
    have h17 : (0 : ℝ) ≤ 17 := by norm_num
    rw [← Real.sq_sqrt h17] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio17 : 18616 / 27225 < Real.log 17 / Real.sqrt 17 := by
    have hden : 0 < Real.sqrt 17 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (18616 / 27225) * (33 / 8) = (2327 / 825 : ℝ) := by norm_num
    have hlt : (18616 / 27225) * Real.sqrt 17 < (18616 / 27225) * (33 / 8) :=
      mul_lt_mul_of_pos_left hsqrt17 (by norm_num)
    linarith
  have hlog1916 : 6 / 35 ≤ Real.log (19 / 16) := by
    have h := Real.le_log_one_add_of_nonneg (x := (3 / 16 : ℝ)) (by norm_num)
    have hleft : 2 * (3 / 16 : ℝ) / ((3 / 16) + 2) = 6 / 35 := by norm_num
    have hright : (1 : ℝ) + 3 / 16 = 19 / 16 := by norm_num
    rw [hleft, hright] at h
    exact h
  have hlog19 : 513 / 175 < Real.log 19 := by
    have h16 : Real.log 16 = 4 * Real.log 2 := by
      have : (16 : ℝ) = 2 ^ 4 := by norm_num
      rw [this, Real.log_pow]
      norm_num
    have hsplit : Real.log 16 + Real.log (19 / 16) = Real.log 19 := by
      have hpos16 : (0 : ℝ) < 16 := by norm_num
      have hpos1916 : (0 : ℝ) < 19 / 16 := by norm_num
      rw [← Real.log_mul hpos16.ne' hpos1916.ne']
      congr 1
      norm_num
    linarith [hlog2, hlog1916, h16, hsplit]
  have hsqrt19 : Real.sqrt 19 < 22 / 5 := by
    have hsq : (19 : ℝ) < (22 / 5) ^ 2 := by norm_num
    have hnonneg : (0 : ℝ) ≤ 22 / 5 := by norm_num
    have h19 : (0 : ℝ) ≤ 19 := by norm_num
    rw [← Real.sq_sqrt h19] at hsq
    have := (sq_lt_sq).mp hsq
    simpa [abs_of_nonneg hnonneg, abs_of_nonneg (Real.sqrt_nonneg _)] using this
  have hratio19 : 513 / 770 < Real.log 19 / Real.sqrt 19 := by
    have hden : 0 < Real.sqrt 19 := Real.sqrt_pos.mpr (by norm_num)
    rw [lt_div_iff₀ hden]
    have hprod : (513 / 770) * (22 / 5) = (513 / 175 : ℝ) := by norm_num
    have hlt : (513 / 770) * Real.sqrt 19 < (513 / 770) * (22 / 5) :=
      mul_lt_mul_of_pos_left hsqrt19 (by norm_num)
    linarith
  have hsum : 1 < (69 / 400 : ℝ) + 18616 / 27225 + 513 / 770 := by norm_num
  linarith

/-- Saturated on the prime powers `16`, `17`, and `19`, the tail from `14` on
already exceeds `h(0)`. -/
theorem primeSide_gt_diagonal_of_sixteen_seventeen_nineteen {h : ℝ → ℝ}
    (hearly : ∀ n : ℕ, 2 ≤ n → n ≤ 13 → h (Real.log n) = 0)
    (hvanish : ∀ n : ℕ, 20 ≤ n → h (Real.log n) = 0)
    (h0 : 0 < h 0) (h16 : h (Real.log 16) = h 0) (h17 : h (Real.log 17) = h 0)
    (h19 : h (Real.log 19) = h 0) :
    h 0 < primeSide h := by
  rw [primeSide_eq_sixteen_seventeen_nineteen hearly hvanish, h16, h17, h19]
  have hcoeff :=
    log_two_div_four_add_log_seventeen_div_sqrt_seventeen_add_log_nineteen_div_sqrt_nineteen_gt_one
  have hmul : (Real.log 2 / 4 + Real.log 17 / Real.sqrt 17 + Real.log 19 / Real.sqrt 19) * h 0 =
      Real.log 2 * h 0 / 4 + Real.log 17 * h 0 / Real.sqrt 17 +
        Real.log 19 * h 0 / Real.sqrt 19 := by ring
  have hgt : h 0 <
      (Real.log 2 / 4 + Real.log 17 / Real.sqrt 17 + Real.log 19 / Real.sqrt 19) * h 0 := by
    calc
      h 0 = 1 * h 0 := by ring
      _ < (Real.log 2 / 4 + Real.log 17 / Real.sqrt 17 + Real.log 19 / Real.sqrt 19) * h 0 :=
        mul_lt_mul_of_pos_right hcoeff h0
  linarith

#print axioms Rebuild.PrimeDiagonal.primeSide_gt_diagonal_of_sixteen_seventeen_nineteen
#print axioms Rebuild.PrimeDiagonal.primeSide_gt_diagonal_of_eleven_and_thirteen
#print axioms Rebuild.PrimeDiagonal.primeSide_gt_diagonal_of_seven_eight_nine
#print axioms Rebuild.PrimeDiagonal.primeSide_le_diagonal
#print axioms Rebuild.PrimeDiagonal.primeSide_gt_diagonal_of_four_and_five
#print axioms Rebuild.PrimeDiagonal.primeSide_le_two_three
#print axioms Rebuild.PrimeDiagonal.primeSide_gt_diagonal_of_two_and_three

end Rebuild.PrimeDiagonal

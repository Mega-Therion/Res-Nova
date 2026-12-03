/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/formal/PerfectSO.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (7/8 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

/-
  PerfectSO.lean — the dimension of SO(2^p), Mersenne primes, and perfect numbers.

  CREATION FRAME
  --------------
  Motivation: dim SO(m) = m(m-1)/2. For m = 2^p this equals 2^(p-1)(2^p - 1),
  exactly the Euclid form of an even perfect number. So whenever 2^p - 1 is a
  Mersenne prime, the Lie-group dimension dim SO(2^p) is a *perfect number*.
  This is a genuine (if small) bridge between Lie-group combinatorics and
  classical number theory, machine-checked here.

  HONESTY SCOPE
  -------------
  `soDim` is the *arithmetic* dimension m(m-1)/2 as a `ℕ`; we do NOT construct the
  Lie group SO(m). The perfect-number content is Euclid's theorem, imported in
  substance from Mathlib.

  NOTE ON PROVENANCE
  ------------------
  Mathlib's Euclid theorem `perfect_two_pow_mul_mersenne_of_prime` lives in the
  Archive (`Archive/Wiedijk100Theorems/PerfectNumbers.lean`, Theorem 70, author
  Aaron Anderson). The Archive olean is not built in this checkout, so importing it
  would trigger a fragile on-the-fly build. Instead the two short lemmas are
  re-derived VERBATIM from that file against this same Mathlib checkout, so every
  lemma name is guaranteed to resolve. This is legitimate re-derivation from
  Mathlib library lemmas (sigma / isMultiplicative_sigma / geom_sum), NOT an axiom.
-/

import Mathlib.NumberTheory.LucasLehmer
import Mathlib.NumberTheory.ArithmeticFunction.Misc
import Mathlib.Tactic.NormNum.Prime

open ArithmeticFunction Finset
open scoped sigma

namespace PerfectSO

/-! ### Euclid's theorem (re-derived from Archive/Wiedijk100Theorems/PerfectNumbers.lean) -/

/-- σ₁(2^k) = mersenne (k+1).  (Aaron Anderson, Theorems100.Nat.) -/
theorem sigma_two_pow_eq_mersenne_succ (k : ℕ) : σ 1 (2 ^ k) = mersenne (k + 1) := by
  simp_rw [sigma_one_apply, mersenne, ← one_add_one_eq_two, ← geom_sum_mul_add 1 (k + 1)]
  norm_num

/-- Euclid's theorem that Mersenne primes induce perfect numbers.
    (Aaron Anderson, Theorems100.Nat.perfect_two_pow_mul_mersenne_of_prime.) -/
theorem perfect_two_pow_mul_mersenne_of_prime (k : ℕ) (pr : (mersenne (k + 1)).Prime) :
    Nat.Perfect (2 ^ k * mersenne (k + 1)) := by
  rw [Nat.perfect_iff_sum_divisors_eq_two_mul, ← mul_assoc, ← pow_succ', ← sigma_one_apply,
    mul_comm,
    isMultiplicative_sigma.map_mul_of_coprime ((Odd.coprime_two_right (by simp)).pow_right _),
    sigma_two_pow_eq_mersenne_succ]
  · simp [pr, sigma_one_apply]
  · positivity

/-! ### The SO dimension -/

/-- The dimension of the special orthogonal group SO(m), as a natural number: m(m-1)/2. -/
def soDim (m : ℕ) : ℕ := m * (m - 1) / 2

/-- Theorem 1: for `1 ≤ p`, `soDim (2^p) = 2^(p-1) * (2^p - 1)`.
    The division by 2 is exact because `2^p` is even. -/
theorem soDim_pow_two (p : ℕ) (hp : 1 ≤ p) :
    soDim (2 ^ p) = 2 ^ (p - 1) * (2 ^ p - 1) := by
  unfold soDim
  -- rewrite the leading 2^p as 2^(p-1) * 2 so the /2 cancels exactly
  have hpp : 2 ^ p = 2 ^ (p - 1) * 2 := by
    rw [← pow_succ, Nat.sub_add_cancel hp]
  rw [hpp]
  -- goal: 2^(p-1) * 2 * (2^(p-1)*2 - 1) / 2 = 2^(p-1) * (2^(p-1)*2 - 1)
  rw [mul_comm (2 ^ (p - 1)) 2, mul_assoc, Nat.mul_div_cancel_left _ (by norm_num : 0 < 2)]

/-- Theorem 2 [conditional on a Mersenne prime]: if `2^p - 1` is prime, then
    `soDim (2^p)` is a perfect number. Bridged through `soDim_pow_two`. -/
theorem soDim_pow_two_perfect (p : ℕ) (hp : 1 ≤ p) (h : (mersenne p).Prime) :
    Nat.Perfect (soDim (2 ^ p)) := by
  rw [soDim_pow_two p hp]
  -- identify 2^p - 1 with mersenne p, and p with (p-1)+1
  have hmer : (2 : ℕ) ^ p - 1 = mersenne p := rfl
  have hk : p = (p - 1) + 1 := (Nat.sub_add_cancel hp).symm
  rw [hmer]
  rw [hk] at h ⊢
  exact perfect_two_pow_mul_mersenne_of_prime (p - 1) h

/-! ### Concrete sanity check: SO(32), dimension 496, a perfect number -/

/-- `soDim 32 = 496` (dim SO(32) = 32·31/2). -/
theorem soDim_32 : soDim 32 = 496 := by decide

/-- 496 is perfect (the third perfect number), obtained from the general theorem
    at `p = 5` since `mersenne 5 = 31` is prime. -/
theorem perfect_496 : Nat.Perfect 496 := by
  have h : Nat.Perfect (soDim (2 ^ 5)) :=
    soDim_pow_two_perfect 5 (by norm_num) (by norm_num [mersenne])
  have e : (2 : ℕ) ^ 5 = 32 := by norm_num
  rw [e, soDim_32] at h
  exact h

end PerfectSO

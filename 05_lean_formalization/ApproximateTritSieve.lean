import InclusionExclusionInverse
import TritInclusionExclusion
import FirstRungTension

/-!
# The approximate trit sieve

An exact sieve over `ℤ` is forced to the signs `(-1)^n`, so it cannot write
the held value `0`. This module writes held on a chosen finite set of
positive sizes and keeps the two consequences separate:

* the integer defect of the binomial sieve, which is the signed choose-mass
  of those held sizes;
* the alphabet reserve `log₂(3/2)`, counted once per held size.

On the boolean lattice the same weights return `f S` plus that held-layer
error. Grouped by size, each positive held `k` leaks by
`(-(-1)^k)` times the sum of `bundle f` on the subsets whose remainder
has size `k`. The error is not the reserve, and the reserve is not a zeta value.
-/

namespace ApproximateTritSieve

open Finset InclusionExclusionInverse TritInclusionExclusion FirstRung

variable {α : Type*} [DecidableEq α]

/-- Held on the positive sizes in `H`. Size `0` stays `1`, so the empty
layer is never the held state. -/
def approxWeight (H : Finset ℕ) (n : ℕ) : ℤ :=
  if n = 0 then 1 else if n ∈ H then 0 else (-1) ^ n

def sieveDefect (w : ℕ → ℤ) (m : ℕ) : ℤ :=
  ∑ j ∈ range (m + 1), (m.choose j : ℤ) * w j

/-- Same coefficient as `invert`, on a remainder of the given size. -/
def invertWith (w : ℕ → ℤ) (g : Finset α → ℤ) (S : Finset α) : ℤ :=
  ∑ T ∈ S.powerset, w (S \ T).card * g T

theorem zero_stays_one (H : Finset ℕ) : approxWeight H 0 = 1 := by
  simp [approxWeight]

theorem approx_is_trit (H : Finset ℕ) (n : ℕ) :
    approxWeight H n = -1 ∨ approxWeight H n = 0 ∨ approxWeight H n = 1 := by
  unfold approxWeight
  by_cases h0 : n = 0
  · simp [h0]
  · by_cases hH : n ∈ H
    · simp [h0, hH]
    · have hsign := neg_one_pow_mem n
      simp only [h0, hH, ite_false]
      rcases hsign with h | h <;> simp [h]

theorem sign_defect_vanishes {m : ℕ} (hm : 0 < m) :
    sieveDefect (fun j => (-1 : ℤ) ^ j) m = 0 :=
  sign_is_exact_sieve.2 m hm

lemma weight_gap (H : Finset ℕ) (n : ℕ) :
    approxWeight H n - (-1 : ℤ) ^ n =
      if n = 0 ∨ n ∉ H then 0 else -(-1 : ℤ) ^ n := by
  unfold approxWeight
  by_cases h0 : n = 0
  · simp [h0]
  · by_cases hH : n ∈ H
    · simp [h0, hH]
    · simp [h0, hH]

theorem approx_defect (H : Finset ℕ) {m : ℕ} (hm : 0 < m) :
    sieveDefect (approxWeight H) m =
      ∑ j ∈ (range (m + 1)).filter (fun j => j ≠ 0 ∧ j ∈ H),
        (m.choose j : ℤ) * (-(-1 : ℤ) ^ j) := by
  have hdiff :
      sieveDefect (approxWeight H) m - sieveDefect (fun j => (-1 : ℤ) ^ j) m =
        ∑ j ∈ range (m + 1),
          (m.choose j : ℤ) * (approxWeight H j - (-1 : ℤ) ^ j) := by
    simp only [sieveDefect, ← sum_sub_distrib]
    refine sum_congr rfl ?_
    intro j _
    ring
  rw [sign_defect_vanishes hm, sub_zero] at hdiff
  rw [hdiff]
  have hstep :
      ∑ j ∈ range (m + 1), (m.choose j : ℤ) * (approxWeight H j - (-1 : ℤ) ^ j) =
        ∑ j ∈ range (m + 1),
          if j ≠ 0 ∧ j ∈ H then (m.choose j : ℤ) * (-(-1 : ℤ) ^ j) else 0 := by
    refine sum_congr rfl ?_
    intro j _
    rw [weight_gap]
    by_cases h0 : j = 0
    · simp [h0]
    · by_cases hH : j ∈ H
      · simp [h0, hH]
      · simp [h0, hH]
  rw [hstep, sum_filter]

theorem holding_breaks_exactness (H : Finset ℕ) (hH : ∃ n, n ≠ 0 ∧ n ∈ H) :
    ¬ ExactSieve (approxWeight H) := by
  intro hw
  obtain ⟨n, hn⟩ := hH
  obtain ⟨hn0, hnH⟩ := hn
  let H' := H.erase 0
  have hn' : n ∈ H' := by
    refine mem_erase.mpr ⟨hn0, hnH⟩
  have hne : H'.Nonempty := Exists.intro n hn'
  let m := H'.min' hne
  have hmH' : m ∈ H' := Finset.min'_mem H' hne
  have hm0 : m ≠ 0 := (mem_erase.mp hmH').1
  have hmpos : 0 < m := Nat.pos_of_ne_zero hm0
  have hmH : m ∈ H := (mem_erase.mp hmH').2
  have hdef := approx_defect H hmpos
  have honly :
      (range (m + 1)).filter (fun j => j ≠ 0 ∧ j ∈ H) = {m} := by
    ext j
    constructor
    · intro hj
      rw [mem_filter, mem_range] at hj
      rcases hj with ⟨hjR, hj0, hjH⟩
      have hj' : j ∈ H' := mem_erase.mpr ⟨hj0, hjH⟩
      have hjle : j ≤ m := by
        have : j < m + 1 := hjR
        omega
      have hmle : m ≤ j := Finset.min'_le H' j hj'
      have hjEq : j = m := le_antisymm hjle hmle
      exact mem_singleton.mpr hjEq
    · intro hj
      rw [mem_singleton] at hj
      subst hj
      refine mem_filter.mpr ⟨mem_range.mpr (Nat.lt_succ_self m), ⟨hm0, hmH⟩⟩
  rw [honly, sum_singleton, Nat.choose_self, Nat.cast_one, one_mul] at hdef
  have hzero : sieveDefect (approxWeight H) m = 0 := hw.2 m hmpos
  have hpole : -(-1 : ℤ) ^ m ≠ 0 := by
    rcases neg_one_pow_mem m with h | h <;> simp [h]
  exact hpole (by simpa [hzero] using hdef.symm)

/-- One copy of the alphabet reserve per held positive size at most `m`. -/
def heldCount (H : Finset ℕ) (m : ℕ) : ℕ :=
  ((H.erase 0).filter (fun j => j ≤ m)).card

theorem one_reserve_copy : Real.logb 2 3 - 1 = Real.logb 2 (3 / 2) := by
  have h := capacity_split
  linarith

theorem retained_reserve (H : Finset ℕ) (m : ℕ) :
    (heldCount H m : ℝ) * (Real.logb 2 3 - 1) =
      (heldCount H m : ℝ) * Real.logb 2 (3 / 2) := by
  rw [one_reserve_copy]

theorem invertWith_sign (g : Finset α → ℤ) (S : Finset α) :
    invertWith (fun n => (-1 : ℤ) ^ n) g S = invert g S := by
  rfl

theorem approximate_inversion (H : Finset ℕ) (f : Finset α → ℤ) (S : Finset α) :
    invertWith (approxWeight H) (bundle f) S =
      f S +
        ∑ T ∈ S.powerset.filter (fun T => (S \ T).card ≠ 0 ∧ (S \ T).card ∈ H),
          (-(-1 : ℤ) ^ (S \ T).card) * bundle f T := by
  have hdiff :
      invertWith (approxWeight H) (bundle f) S - invert (bundle f) S =
        ∑ T ∈ S.powerset,
          (approxWeight H (S \ T).card - (-1 : ℤ) ^ (S \ T).card) * bundle f T := by
    simp only [invertWith, invert, ← sum_sub_distrib]
    refine sum_congr rfl ?_
    intro T _
    ring
  rw [invert_bundle f S] at hdiff
  have hsum :
      invertWith (approxWeight H) (bundle f) S =
        f S +
          ∑ T ∈ S.powerset,
            (approxWeight H (S \ T).card - (-1 : ℤ) ^ (S \ T).card) * bundle f T :=
    (eq_add_of_sub_eq hdiff).trans (add_comm _ _)
  rw [hsum]
  have hstep :
      ∑ T ∈ S.powerset,
          (approxWeight H (S \ T).card - (-1 : ℤ) ^ (S \ T).card) * bundle f T =
        ∑ T ∈ S.powerset,
          if (S \ T).card ≠ 0 ∧ (S \ T).card ∈ H then
            (-(-1 : ℤ) ^ (S \ T).card) * bundle f T
          else 0 := by
    refine sum_congr rfl ?_
    intro T _
    rw [weight_gap]
    by_cases h0 : (S \ T).card = 0
    · simp [h0]
    · by_cases hH : (S \ T).card ∈ H
      · simp [h0, hH]
      · simp [h0, hH]
  rw [hstep, sum_filter]

/-- The positive sizes on which `approxWeight` writes held. -/
def heldLayers (H : Finset ℕ) : Finset ℕ :=
  H.erase 0

theorem approximate_inversion_by_layer (H : Finset ℕ) (f : Finset α → ℤ) (S : Finset α) :
    invertWith (approxWeight H) (bundle f) S =
      f S +
        ∑ k ∈ heldLayers H,
          (-(-1 : ℤ) ^ k) *
            ∑ T ∈ S.powerset.filter (fun T => (S \ T).card = k), bundle f T := by
  rw [approximate_inversion]
  let dom := S.powerset.filter (fun T => (S \ T).card ≠ 0 ∧ (S \ T).card ∈ H)
  have hmem : ∀ T ∈ dom, (S \ T).card ∈ heldLayers H := by
    intro T hT
    obtain ⟨_, h0, hH⟩ := mem_filter.mp hT
    exact mem_erase.mpr ⟨h0, hH⟩
  have hflat :=
    sum_fiberwise_of_maps_to (s := dom) (t := heldLayers H)
      (g := fun T => (S \ T).card) hmem
      (fun T => (-(-1 : ℤ) ^ (S \ T).card) * bundle f T)
  have hfac : ∀ k,
      ∑ T ∈ dom with (S \ T).card = k, (-(-1 : ℤ) ^ (S \ T).card) * bundle f T =
        (-(-1 : ℤ) ^ k) * ∑ T ∈ dom with (S \ T).card = k, bundle f T := by
    intro k
    rw [mul_sum]
    refine sum_congr rfl ?_
    intro T hT
    have hk := (mem_filter.mp hT).2
    rw [hk, mul_comm]
  have hdom : ∀ k ∈ heldLayers H,
      (dom.filter (fun T => (S \ T).card = k)) =
        S.powerset.filter (fun T => (S \ T).card = k) := by
    intro k hk
    ext T
    constructor
    · intro hT
      obtain ⟨hTdom, hkT⟩ := mem_filter.mp hT
      obtain ⟨hTS, _⟩ := mem_filter.mp hTdom
      exact mem_filter.mpr ⟨hTS, hkT⟩
    · intro hT
      obtain ⟨hTS, hkT⟩ := mem_filter.mp hT
      have hk0 : k ≠ 0 := (mem_erase.mp hk).1
      have hkH : k ∈ H := (mem_erase.mp hk).2
      refine mem_filter.mpr ⟨mem_filter.mpr ⟨hTS, ?_⟩, hkT⟩
      rw [hkT]
      exact ⟨hk0, hkH⟩
  rw [← hflat]
  refine congrArg (fun t => f S + t) ?_
  refine sum_congr rfl ?_
  intro k hk
  rw [hfac, hdom k hk]

theorem empty_held_returns_f (f : Finset α → ℤ) (S : Finset α) :
    invertWith (approxWeight ∅) (bundle f) S = f S := by
  rw [approximate_inversion_by_layer]
  simp [heldLayers]

#print axioms approx_defect
#print axioms holding_breaks_exactness
#print axioms retained_reserve
#print axioms approximate_inversion
#print axioms approximate_inversion_by_layer
#print axioms empty_held_returns_f

end ApproximateTritSieve

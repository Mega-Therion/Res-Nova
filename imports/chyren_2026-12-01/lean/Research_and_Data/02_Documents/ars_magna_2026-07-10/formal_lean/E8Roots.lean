import Mathlib.Data.Finset.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.NormNum

/-!
# The E₈ root system — machine-verified enumeration

The constitutional dimension m = 240 is the *count* of E₈'s roots; the roots
themselves live in ℝ⁸. This file makes that count a theorem instead of a
sentence: the E₈ root system has exactly **240** elements — **112** integer
roots (±eᵢ ± eⱼ, i < j) and **128** half-integer roots (all coordinates ±½,
evenly many minus signs) — and every root has squared norm 2.

**Coordinate convention (doubled).** To stay in decidable integer arithmetic
we represent a root `v ∈ ℝ⁸` by `w = 2v ∈ ℤ⁸`. Then:
- integer roots ±eᵢ ± eⱼ    ↦ two coordinates ±2, rest 0; `Σ wᵢ² = 8`
- half-integer roots (±½)⁸  ↦ all coordinates ±1;        `Σ wᵢ² = 8`
- `‖v‖² = 2  ⟺  Σ wᵢ² = 8`, and `Σ vᵢ ∈ 2ℤ ⟺ 4 ∣ Σ wᵢ`.

**Checkpoint-3 context (M-theory notes 007).** E₈ has no 240-dimensional
representation (its smallest nontrivial rep is the 248 adjoint), so the group
acting on a root-indexed ℝ²⁴⁰ is the Weyl group W(E₈) permuting these 240
roots — not E₈ itself. **Branch W is law (RWY decision, 2026-07-04):** the
constitutional space is *root-indexed and W(E₈)-covariant*; the 8 Cartan
directions are internal fiber geometry, not extra constitutional axes (see
the Cartan-fiber paragraph of THE_LAW_OF_GOD_MASTER.md and the ledger entry).
These are the 240 objects being indexed.

No `axiom`, no `sorry`, no `native_decide`. The two cardinalities are
established by kernel-level `decide` over the explicit finite enumerations;
all other facts are proven structurally. Audit guards pin every theorem to
the core axioms.
-/

set_option maxRecDepth 1000000
set_option maxHeartbeats 2000000

namespace YettParadigm.E8

open Finset

/-- Integer-type E₈ roots in doubled coordinates: vectors in `{-2,0,2}⁸`
    with squared length 8 — i.e. exactly two nonzero coordinates, each ±2.
    These are the `±eᵢ ± eⱼ` roots, doubled. -/
def intRoots : Finset (Fin 8 → ℤ) :=
  (Fintype.piFinset fun _ => ({-2, 0, 2} : Finset ℤ)).filter
    (fun w => ∑ i, w i * w i = 8)

/-- Half-integer-type E₈ roots in doubled coordinates: vectors in `{-1,1}⁸`
    whose coordinate sum is divisible by 4 — i.e. evenly many minus signs.
    These are the `(±½, …, ±½)` roots, doubled. -/
def halfRoots : Finset (Fin 8 → ℤ) :=
  (Fintype.piFinset fun _ => ({-1, 1} : Finset ℤ)).filter
    (fun w => (4 : ℤ) ∣ ∑ i, w i)

/-- The E₈ root system (doubled coordinates). -/
def roots : Finset (Fin 8 → ℤ) := intRoots ∪ halfRoots

/-- There are exactly 112 integer-type roots: `4 · C(8,2)` choices of
    `±eᵢ ± eⱼ` with `i < j`. Kernel-checked enumeration. -/
theorem card_intRoots : intRoots.card = 112 := by decide

/-- There are exactly 128 half-integer-type roots: `2⁷` sign patterns with
    even minus-count. Kernel-checked enumeration. -/
theorem card_halfRoots : halfRoots.card = 128 := by decide

/-- The two families are disjoint: the first coordinate is even for an
    integer-type root and odd (±1) for a half-integer-type root. -/
theorem disjoint_int_half : Disjoint intRoots halfRoots := by
  rw [Finset.disjoint_left]
  intro w hw hw'
  rw [intRoots, Finset.mem_filter, Fintype.mem_piFinset] at hw
  rw [halfRoots, Finset.mem_filter, Fintype.mem_piFinset] at hw'
  have h1 := hw.1 0
  have h2 := hw'.1 0
  simp only [Finset.mem_insert, Finset.mem_singleton] at h1 h2
  rcases h1 with h | h | h <;> rcases h2 with h' | h' <;> omega

/-- **The 240.** The E₈ root system has exactly 240 elements. -/
theorem card_roots : roots.card = 240 := by
  rw [roots, card_union_of_disjoint disjoint_int_half,
      card_intRoots, card_halfRoots]

/-- Half-integer roots have squared norm 8 (doubled): each coordinate is
    ±1, so each square is 1 and the eight of them sum to 8. -/
theorem normSq_halfRoots : ∀ w ∈ halfRoots, ∑ i, w i * w i = 8 := by
  intro w hw
  rw [halfRoots, Finset.mem_filter, Fintype.mem_piFinset] at hw
  have hsq : ∀ i, w i * w i = 1 := by
    intro i
    have h := hw.1 i
    simp only [Finset.mem_insert, Finset.mem_singleton] at h
    rcases h with h | h <;> rw [h] <;> norm_num
  rw [Finset.sum_congr rfl fun i _ => hsq i]
  decide

/-- Every root has squared norm 2 (doubled coordinates: `Σ wᵢ² = 8`).
    Integer-type roots carry the condition in their definition;
    half-integer-type roots get it from `normSq_halfRoots`. -/
theorem normSq_roots : ∀ w ∈ roots, ∑ i, w i * w i = 8 := by
  intro w hw
  rw [roots, Finset.mem_union] at hw
  rcases hw with hw | hw
  · exact (Finset.mem_filter.mp hw).2
  · exact normSq_halfRoots w hw

/-- Integer-type roots satisfy the lattice parity condition `4 ∣ Σ wᵢ`.
    Kernel-checked over the 6561-element enumeration. -/
theorem sum_intRoots_div_four : ∀ w ∈ intRoots, (4 : ℤ) ∣ ∑ i, w i := by
  decide

/-- Every root lies in the E₈ lattice parity class: coordinate sum ≡ 0 mod 4
    in doubled coordinates (`Σ vᵢ ∈ 2ℤ` undoubled). -/
theorem sum_roots_div_four : ∀ w ∈ roots, (4 : ℤ) ∣ ∑ i, w i := by
  intro w hw
  rw [roots, Finset.mem_union] at hw
  rcases hw with hw | hw
  · exact sum_intRoots_div_four w hw
  · exact (Finset.mem_filter.mp hw).2

/-- Negation preserves the integer-type family. -/
theorem neg_mem_intRoots : ∀ w ∈ intRoots, (-w) ∈ intRoots := by
  intro w hw
  rw [intRoots, Finset.mem_filter, Fintype.mem_piFinset] at hw ⊢
  refine ⟨fun i => ?_, ?_⟩
  · have := hw.1 i
    simp only [Finset.mem_insert, Finset.mem_singleton, Pi.neg_apply] at this ⊢
    omega
  · have h8 := hw.2
    have hneg : ∀ i, (-w) i * (-w) i = w i * w i := fun i => by
      simp [Pi.neg_apply]
    rw [Finset.sum_congr rfl fun i _ => hneg i]
    exact h8

/-- Negation preserves the half-integer-type family. -/
theorem neg_mem_halfRoots : ∀ w ∈ halfRoots, (-w) ∈ halfRoots := by
  intro w hw
  rw [halfRoots, Finset.mem_filter, Fintype.mem_piFinset] at hw ⊢
  refine ⟨fun i => ?_, ?_⟩
  · have := hw.1 i
    simp only [Finset.mem_insert, Finset.mem_singleton, Pi.neg_apply] at this ⊢
    omega
  · obtain ⟨c, hc⟩ := hw.2
    have hsum : ∑ i, (-w) i = -∑ i, w i := by
      simp [Pi.neg_apply]
    rw [hsum, hc]
    exact ⟨-c, by omega⟩

/-- The root system is symmetric: negation maps roots to roots. -/
theorem neg_mem_roots : ∀ w ∈ roots, (-w) ∈ roots := by
  intro w hw
  rw [roots, Finset.mem_union] at hw ⊢
  rcases hw with hw | hw
  · exact Or.inl (neg_mem_intRoots w hw)
  · exact Or.inr (neg_mem_halfRoots w hw)

/-- No root is its own negation (roots come in 120 antipodal pairs):
    a self-negating vector is zero, but every root has norm² = 2. -/
theorem neg_ne_self : ∀ w ∈ roots, -w ≠ w := by
  intro w hw heq
  have hn := normSq_roots w hw
  have hz : ∀ i, w i = 0 := by
    intro i
    have := congrFun heq i
    simp only [Pi.neg_apply] at this
    omega
  rw [Finset.sum_congr rfl fun i _ => by rw [hz i]] at hn
  simp at hn

-- Audit guards: kernel-checked, core axioms only.
/-- info: 'YettParadigm.E8.card_roots' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms card_roots

/-- info: 'YettParadigm.E8.normSq_roots' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms normSq_roots

/-- info: 'YettParadigm.E8.sum_roots_div_four' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms sum_roots_div_four

/-- info: 'YettParadigm.E8.neg_mem_roots' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_mem_roots

/-- info: 'YettParadigm.E8.neg_ne_self' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_ne_self

end YettParadigm.E8

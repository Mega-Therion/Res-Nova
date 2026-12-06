import Mathlib.Data.Nat.Choose.Sum

/-!
# Inverting inclusion-exclusion on the boolean lattice

`bundle f S` adds `f` on every `T ⊆ S`.
`invert` weights each partial bundle by `(-1) ^ #(S \ T)`.

Even size is the positive pole, odd size the negative pole. A nonempty
remainder sums to 0: that total is held. The inverse returns `f S`.

No claim about the Riemann zeta function.
-/

namespace InclusionExclusionInverse

variable {α : Type*} [DecidableEq α]

open Finset

def bundle (f : Finset α → ℤ) (S : Finset α) : ℤ :=
  ∑ T ∈ S.powerset, f T

def invert (g : Finset α → ℤ) (S : Finset α) : ℤ :=
  ∑ T ∈ S.powerset, (-1 : ℤ) ^ (S \ T).card * g T

omit [DecidableEq α] in
theorem nonempty_remainder_is_held {V : Finset α} (h : V.Nonempty) :
    ∑ A ∈ V.powerset, (-1 : ℤ) ^ #A = 0 :=
  sum_powerset_neg_one_pow_card_of_nonempty h

lemma sum_compl_sign (V : Finset α) :
    ∑ A ∈ V.powerset, (-1 : ℤ) ^ (V \ A).card
      = ∑ A ∈ V.powerset, (-1 : ℤ) ^ #A := by
  classical
  have hinj : Set.InjOn (fun A => V \ A) V.powerset := by
    intro A hA C hC h
    rw [mem_coe, mem_powerset] at hA hC
    apply_fun (fun D => V \ D) at h
    simpa [Finset.sdiff_sdiff_eq_self hA, Finset.sdiff_sdiff_eq_self hC] using h
  have hVsub : ∀ A ∈ V.powerset, V \ A ⊆ V := by
    intro A _ a ha
    exact (mem_sdiff.mp ha).1
  have himg : V.powerset.image (fun A => V \ A) = V.powerset := by
    ext B
    constructor
    · intro hB
      obtain ⟨A, hA, rfl⟩ := mem_image.mp hB
      exact mem_powerset.mpr (hVsub A hA)
    · intro hB
      refine mem_image.mpr ⟨V \ B, mem_powerset.mpr (hVsub B hB), ?_⟩
      exact Finset.sdiff_sdiff_eq_self (mem_powerset.mp hB)
  have hswap : ∑ A ∈ V.powerset.image (fun A => V \ A), (-1 : ℤ) ^ #A
      = ∑ A ∈ V.powerset, (-1 : ℤ) ^ #(V \ A) := sum_image hinj
  rw [himg] at hswap
  exact hswap.symm

lemma layer_sdiff_eq {U T S : Finset α} (hU : U ⊆ T) (_hT : T ⊆ S) :
    S \ T = (S \ U) \ (T \ U) := by
  ext a
  constructor
  · intro ha
    rcases mem_sdiff.mp ha with ⟨haS, haT⟩
    have haU : a ∉ U := fun h => haT (hU h)
    refine mem_sdiff.mpr ⟨mem_sdiff.mpr ⟨haS, haU⟩, fun haTU => haT (mem_sdiff.mp haTU).1⟩
  · intro ha
    rcases mem_sdiff.mp ha with ⟨haSU, haTU⟩
    rcases mem_sdiff.mp haSU with ⟨haS, haU⟩
    exact mem_sdiff.mpr ⟨haS, fun haT => haTU (mem_sdiff.mpr ⟨haT, haU⟩)⟩

lemma sum_layers {U S : Finset α} (hU : U ⊆ S) :
    ∑ T ∈ S.powerset with U ⊆ T, (-1 : ℤ) ^ (S \ T).card
      = ∑ A ∈ (S \ U).powerset, (-1 : ℤ) ^ ((S \ U) \ A).card := by
  classical
  let V := S \ U
  let dom := S.powerset.filter (fun T => U ⊆ T)
  have hinj : Set.InjOn (fun T => T \ U) dom := by
    intro T hT R hR h
    rw [mem_coe, mem_filter, mem_powerset] at hT hR
    apply_fun (fun D => U ∪ D) at h
    simpa [union_sdiff_of_subset hT.2, union_sdiff_of_subset hR.2] using h
  have himg : dom.image (fun T => T \ U) = V.powerset := by
    ext A
    constructor
    · intro hA
      obtain ⟨T, hT, rfl⟩ := mem_image.mp hA
      rw [mem_filter, mem_powerset] at hT
      exact mem_powerset.mpr (by
        intro a ha
        have hTa : a ∈ T ∧ a ∉ U := mem_sdiff.mp ha
        exact mem_sdiff.mpr ⟨hT.1 hTa.1, hTa.2⟩)
    · intro hA
      have hAs : A ⊆ V := mem_powerset.mp hA
      have hdis : Disjoint U A := disjoint_of_subset_right hAs disjoint_sdiff
      refine mem_image.mpr ⟨U ∪ A, ?_, ?_⟩
      · refine mem_filter.mpr ⟨mem_powerset.mpr ?_, subset_union_left⟩
        exact union_subset hU (subset_trans hAs (by
          intro a ha
          exact (mem_sdiff.mp ha).1))
      · exact union_sdiff_cancel_left hdis
  calc
    ∑ T ∈ dom, (-1 : ℤ) ^ (S \ T).card
        = ∑ A ∈ dom.image (fun T => T \ U), (-1 : ℤ) ^ (V \ A).card := by
          rw [sum_image hinj]
          refine sum_congr rfl ?_
          intro T hT
          rw [mem_filter, mem_powerset] at hT
          have hsdiff : S \ T = V \ (T \ U) := layer_sdiff_eq hT.2 hT.1
          rw [hsdiff]
    _ = ∑ A ∈ V.powerset, (-1 : ℤ) ^ (V \ A).card := by rw [himg]

set_option maxHeartbeats 2000000 in
theorem invert_bundle (f : Finset α → ℤ) (S : Finset α) :
    invert (bundle f) S = f S := by
  classical
  show ∑ T ∈ S.powerset,
      (-1 : ℤ) ^ (S \ T).card * ∑ U ∈ T.powerset, f U = f S
  simp only [mul_sum]
  rw [sum_sigma' S.powerset (fun T => T.powerset)
    (fun T U => (-1 : ℤ) ^ (S \ T).card * f U)]
  let pairs := S.powerset.sigma (fun T => T.powerset)
  have hmem : ∀ x ∈ pairs, x.snd ∈ S.powerset := by
    intro x hx
    obtain ⟨hT, hU⟩ := mem_sigma.mp hx
    exact mem_powerset.mpr (subset_trans (mem_powerset.mp hU) (mem_powerset.mp hT))
  have hflat :
      ∑ U ∈ S.powerset,
          ∑ x ∈ pairs with x.snd = U, (-1 : ℤ) ^ (S \ x.fst).card * f x.snd
        = ∑ x ∈ pairs, (-1 : ℤ) ^ (S \ x.fst).card * f x.snd := by
    exact sum_fiberwise_of_maps_to (s := pairs) (t := S.powerset)
      (g := fun (x : (T : Finset α) × Finset α) => x.snd) hmem
      (fun x => (-1 : ℤ) ^ (S \ x.fst).card * f x.snd)
  rw [← hflat]
  have hzero : ∀ U ∈ S.powerset, U ≠ S →
      (∑ x ∈ pairs with x.snd = U, (-1 : ℤ) ^ (S \ x.fst).card * f x.snd) = 0 := by
    intro U hU hUS
    have hUs : U ⊆ S := mem_powerset.mp hU
    have hne : (S \ U).Nonempty := by
      rw [nonempty_iff_ne_empty, ne_eq, sdiff_eq_empty_iff_subset]
      intro hSU
      exact hUS (Subset.antisymm hUs hSU)
    have hinner :
        ∑ x ∈ pairs with x.snd = U, (-1 : ℤ) ^ (S \ x.fst).card * f x.snd
          = ∑ T ∈ S.powerset with U ⊆ T, (-1 : ℤ) ^ (S \ T).card * f U := by
      refine sum_bij' (fun x _ => x.fst)
        (fun T _ => Sigma.mk T U) ?_ ?_ ?_ ?_ ?_
      · intro x hx
        obtain ⟨hxP, hxU⟩ := mem_filter.mp hx
        obtain ⟨hT, hUsub⟩ := mem_sigma.mp hxP
        refine mem_filter.mpr ⟨hT, ?_⟩
        rw [← hxU]
        exact mem_powerset.mp hUsub
      · intro T hT
        obtain ⟨hTS, hUT⟩ := mem_filter.mp hT
        refine mem_filter.mpr ⟨mem_sigma.mpr ⟨hTS, mem_powerset.mpr hUT⟩, rfl⟩
      · intro x hx
        obtain ⟨_, hxU⟩ := mem_filter.mp hx
        cases x with
        | mk T V =>
          simp only at hxU
          subst hxU
          rfl
      · intro T _
        rfl
      · intro x hx
        obtain ⟨_, hxU⟩ := mem_filter.mp hx
        simp [hxU]
    have hmul :
        ∑ T ∈ S.powerset with U ⊆ T, (-1 : ℤ) ^ (S \ T).card * f U
          = f U * ∑ T ∈ S.powerset with U ⊆ T, (-1 : ℤ) ^ (S \ T).card := by
      rw [mul_sum]
      refine sum_congr rfl ?_
      intro T _
      rw [mul_comm]
    rw [hinner, hmul, sum_layers hUs, sum_compl_sign, nonempty_remainder_is_held hne, mul_zero]
  rw [sum_eq_single S hzero (fun hS => absurd (mem_powerset.mpr (subset_refl S)) hS)]
  have hsing : (pairs.filter (fun x => x.snd = S)) = {Sigma.mk S S} := by
      ext x
      constructor
      · intro hx
        obtain ⟨hxP, hxS⟩ := mem_filter.mp hx
        obtain ⟨hT, hU⟩ := mem_sigma.mp hxP
        have hTF : x.fst ⊆ S := mem_powerset.mp hT
        have hUF : x.snd ⊆ x.fst := mem_powerset.mp hU
        have hFS : x.fst = S := by
          apply Subset.antisymm hTF
          intro a ha
          exact hUF (hxS ▸ ha)
        apply mem_singleton.mpr
        cases x with
        | mk T V =>
          simp only at hFS hxS
          subst hFS
          subst hxS
          rfl
      · intro hx
        rw [mem_singleton] at hx
        subst hx
        exact mem_filter.mpr ⟨mem_sigma.mpr
          ⟨mem_powerset.mpr (subset_refl S), mem_powerset.mpr (subset_refl S)⟩, rfl⟩
  rw [hsing, sum_singleton]
  simp [sdiff_self, card_empty, pow_zero]

#print axioms invert_bundle

end InclusionExclusionInverse

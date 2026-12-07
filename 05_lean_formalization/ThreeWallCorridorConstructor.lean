import ThreeWallCorridor
import T14Constructor

/-!
# Three-Wall Constrained Emergence — the bound instantiation (constructor corridor)

BLK-2388/2389 follow-through (audit BLK-2390, Devin CLI), second wall-binding:
the **Bottom Wall (possibility)** is not a free predicate here — it is the
constructor-theoretic admissibility set of T14.

* **Bottom Wall:** `ctorPoss Hol γ := Hol γ = 1` — a loop/word `γ` is
  admissible iff it admits a self-maintaining constructor, i.e. iff `γ` lies
  in `ker Hol`. By `T14.constructorSet_eq_kernel` this is *exactly* the set
  `{γ | ∀ ψ, Hol γ • ψ = ψ}`: Marletto's constructors are trivial-holonomy
  loops. `ctorPoss_set_eq_ker` and `ctorPoss_set_eq_constructorSet` make the
  identification machine-checked rather than analogical.
* **Left Wall:** `cayleyStep gens` — right multiplication by a generator
  set. Histories are words in the generators; legality requires every prefix
  state to remain inside `ker Hol`.
* **Top Wall:** `unitCost` — one credit per Cayley step (each step is one
  resolution event). The First-Rung refinement (`cost = kT·ln2·τ(p)` per
  event) is developed in `ThreeWallCorridorBound.lean`; here the corridor
  counts events.

What becomes load-bearing — all `[P]`:

* **The pinch (T2 instance).** `pinch_no_ctor_generator`: if no generator
  has trivial holonomy, every legal history has length ≤ 1 — from any
  admissible state every Cayley step lands outside `Poss`. The corridor is
  nonempty (`1 ∈ ker Hol` always) yet dead. `corridor_nonempty_but_dead`
  packages both halves.
* **Branching/emergence (T4 instance).** `legal_pair` + `emergence_step`:
  a non-identity constructor generator `g ∈ gens ∩ ker Hol` yields the legal
  affordable history `[1, g]` ending at `g ≠ 1` — the corridor produces a
  state not determined by its initial condition. `corridor_two_branches`
  gives two such histories with distinct endpoints `g ≠ h`: the corridor
  literally branches, which T4 identifies as the precondition of emergence.
* **Budget bound (T3 instance).** `ctor_histCost` (`histCost = length − 1`)
  and `ctor_budget_bound` (Muse's `length_le_budget_add_one` instantiated):
  an affordable legal history has at most `B + 1` states — `B` Cayley steps.

Honesty notes `[O]`: `unitCost` is an adopted unit price `[A]`, not derived;
the corridor is a *word problem* over `Γ` — whether any physical system's
state space is a loop group with these generators is `[I]`/`[O]`, out of
scope here. Faithfulness of the `G`-action is required only for the T14
identification, exactly as in `T14Constructor.lean`.
-/

namespace ThreeWallCorridorConstructor

open Corridor

variable {Γ : Type} {G V : Type*} [Group Γ] [Group G] [MulAction G V] [FaithfulSMul G V]

/-- **Bottom Wall.** Constructor-admissibility: `γ` is possible iff its
    holonomy is trivial — iff it admits a self-maintaining constructor (T14). -/
def ctorPoss (Hol : Γ →* G) (γ : Γ) : Prop := Hol γ = 1

/-- The admissible set is exactly `ker Hol`. -/
theorem ctorPoss_set_eq_ker (Hol : Γ →* G) :
    {γ : Γ | ctorPoss Hol γ} = (Hol.ker : Set Γ) := by
  ext γ
  simp [ctorPoss, MonoidHom.mem_ker]

/-- And, by T14, exactly the loops whose identity-cycle task is possible —
    Marletto's constructors. The Bottom Wall *is* constructor theory. -/
theorem ctorPoss_set_eq_constructorSet (Hol : Γ →* G) :
    {γ : Γ | ctorPoss Hol γ} = {γ : Γ | ∀ ψ : V, (Hol γ) • ψ = ψ} := by
  rw [ctorPoss_set_eq_ker Hol, GOD_Theory.T14.constructorSet_eq_kernel Hol]

/-- **Left Wall.** Cayley steps: right multiplication by a generator. -/
def cayleyStep (gens : Set Γ) (a b : Γ) : Prop := ∃ g ∈ gens, b = a * g

/-- **Top Wall.** Unit price per step: one credit per Cayley move. -/
def unitCost (_ _ : Γ) : Nat := 1

/-- The constructor corridor. -/
def ctorCorridor (Hol : Γ →* G) (gens : Set Γ) (B : Nat) : Corridor Γ where
  step := cayleyStep gens
  poss := ctorPoss Hol
  cost := unitCost
  budget := B

/-! ## Basic facts -/

/-- The identity loop is always admissible: `Hol 1 = 1`. The corridor is
    never empty — `ker Hol` always contains `1`. -/
theorem ctorPoss_one (Hol : Γ →* G) : ctorPoss Hol 1 := map_one Hol

/-- A legal cons-history's head state is possible. -/
theorem legal_head_poss {S : Type} (K : Corridor S) (a : S) (t : List S)
    (h : K.Legal (a :: t)) : K.poss a := by
  cases t with
  | nil => exact h
  | cons b rest => exact h.1

/-- Corridor cost counts steps: `histCost h = h.length − 1`. -/
theorem ctor_histCost (Hol : Γ →* G) (gens : Set Γ) (B : Nat) (h : List Γ) :
    (ctorCorridor Hol gens B).histCost h = h.length - 1 := by
  induction h with
  | nil => rfl
  | cons a t ih =>
    cases t with
    | nil => rfl
    | cons b rest =>
      show (ctorCorridor Hol gens B).cost a b +
          (ctorCorridor Hol gens B).histCost (b :: rest) =
        (a :: b :: rest).length - 1
      rw [ih]
      show (1 : ℕ) + ((b :: rest).length - 1) = (a :: b :: rest).length - 1
      simp only [List.length_cons]
      omega

/-- **T3 instance.** Muse's cost bound, instantiated: an affordable legal
    history has at most `B + 1` states — `B` Cayley steps inside `ker Hol`. -/
theorem ctor_budget_bound (Hol : Γ →* G) (gens : Set Γ) (B : Nat) {h : List Γ}
    (hl : (ctorCorridor Hol gens B).Legal h)
    (haff : (ctorCorridor Hol gens B).histCost h ≤ B) :
    h.length ≤ B + 1 :=
  Corridor.length_le_budget_add_one _ (fun _ _ _ => le_rfl) h B hl haff

/-! ## The pinch: nonempty but dead (T2 instance) -/

/-- **Pinch.** If no generator has trivial holonomy, no legal history can
    take a step: from an admissible `a` (`Hol a = 1`), a Cayley step
    `b = a·g` has `Hol b = Hol g ≠ 1` — outside `Poss`. Every legal history
    is a singleton. -/
theorem pinch_no_ctor_generator (Hol : Γ →* G) (gens : Set Γ) (B : Nat)
    (hgen : ∀ g ∈ gens, Hol g ≠ 1) {h : List Γ}
    (hl : (ctorCorridor Hol gens B).Legal h) : h.length ≤ 1 := by
  cases h with
  | nil =>
    simp [Corridor.Legal] at hl
  | cons a t =>
    cases t with
    | nil => simp
    | cons b rest =>
      obtain ⟨hpa, hstep, hleg⟩ := hl
      obtain ⟨g, hg, rfl⟩ := hstep
      have hpb : Hol (a * g) = 1 := legal_head_poss _ _ _ hleg
      have hpa' : Hol a = 1 := hpa
      rw [map_mul, hpa', one_mul] at hpb
      exact absurd hpb (hgen g hg)

/-- The pinch packaged: the corridor is nonempty (`[1]` is legal and free)
    yet every legal history is trivial — walls closed in, motion forbidden. -/
theorem corridor_nonempty_but_dead (Hol : Γ →* G) (gens : Set Γ) (B : Nat)
    (hgen : ∀ g ∈ gens, Hol g ≠ 1) :
    (∃ h : List Γ, (ctorCorridor Hol gens B).Legal h ∧
        (ctorCorridor Hol gens B).histCost h ≤ B) ∧
    (∀ h : List Γ, (ctorCorridor Hol gens B).Legal h → h.length ≤ 1) := by
  refine ⟨⟨[1], ?_, ?_⟩, fun h hl => pinch_no_ctor_generator Hol gens B hgen hl⟩
  · exact ctorPoss_one Hol
  · rw [ctor_histCost Hol gens B [1]]
    simp

/-! ## Emergence: the corridor branches (T4 instance) -/

/-- A non-identity constructor generator gives a two-step legal history
    `[1, g]`: the identity is possible, the Cayley step `1 ↦ g` is a rule
    step, and `g` is again possible (`Hol g = 1`). -/
theorem legal_pair (Hol : Γ →* G) (gens : Set Γ) {g : Γ}
    (hg : g ∈ gens) (hkg : Hol g = 1) {B : Nat} :
    (ctorCorridor Hol gens B).Legal [1, g] := by
  refine ⟨?_, ?_, ?_⟩
  · exact map_one Hol
  · exact ⟨g, hg, (one_mul g).symm⟩
  · exact hkg

/-- **T4 instance, single branch.** If `g ∈ gens ∩ ker Hol` is non-identity
    and the budget covers one step, `[1, g]` is a legal affordable history
    of length 2 whose endpoint `g` differs from its start `1`: the corridor
    produces a state not determined by the initial condition. -/
theorem emergence_step (Hol : Γ →* G) (gens : Set Γ) {g : Γ}
    (hg : g ∈ gens) (hkg : Hol g = 1) (hne : g ≠ 1) {B : Nat} (hB : 1 ≤ B) :
    ∃ h : List Γ, (ctorCorridor Hol gens B).Legal h ∧
      (ctorCorridor Hol gens B).histCost h ≤ B ∧
      ∃ a b : Γ, h = [a, b] ∧ a = 1 ∧ b = g ∧ b ≠ a := by
  refine ⟨[1, g], legal_pair Hol gens hg hkg, ?_, 1, g, rfl, rfl, rfl, hne⟩
  rw [ctor_histCost Hol gens B [1, g]]
  simp only [List.length_cons, List.length_nil]
  omega

/-- **T4 instance, branching.** Two distinct non-identity constructor
    generators `g ≠ h` yield two legal affordable histories `[1, g]` and
    `[1, h]` from the same initial state `1` with different endpoints —
    the corridor literally branches, which is T4's precondition for
    emergence. -/
theorem corridor_two_branches (Hol : Γ →* G) (gens : Set Γ) {g h : Γ}
    (hg : g ∈ gens) (hh : h ∈ gens) (hkg : Hol g = 1) (hkh : Hol h = 1)
    (hne : g ≠ h) {B : Nat} (hB : 1 ≤ B) :
    ∃ h₁ h₂ : List Γ, (ctorCorridor Hol gens B).Legal h₁ ∧
      (ctorCorridor Hol gens B).Legal h₂ ∧
      (ctorCorridor Hol gens B).histCost h₁ ≤ B ∧
      (ctorCorridor Hol gens B).histCost h₂ ≤ B ∧
      (∃ a b : Γ, h₁ = [a, b] ∧ a = 1 ∧ b = g) ∧
      (∃ a b : Γ, h₂ = [a, b] ∧ a = 1 ∧ b = h) ∧ g ≠ h := by
  refine ⟨[1, g], [1, h], legal_pair Hol gens hg hkg,
    legal_pair Hol gens hh hkh, ?_, ?_, ?_, ?_, hne⟩
  · rw [ctor_histCost Hol gens B [1, g]]
    simp only [List.length_cons, List.length_nil]
    omega
  · rw [ctor_histCost Hol gens B [1, h]]
    simp only [List.length_cons, List.length_nil]
    omega
  · exact ⟨1, g, rfl, rfl, rfl⟩
  · exact ⟨1, h, rfl, rfl, rfl⟩

#print axioms ctorPoss_set_eq_constructorSet
#print axioms ctor_budget_bound
#print axioms pinch_no_ctor_generator
#print axioms corridor_nonempty_but_dead
#print axioms emergence_step
#print axioms corridor_two_branches

end ThreeWallCorridorConstructor

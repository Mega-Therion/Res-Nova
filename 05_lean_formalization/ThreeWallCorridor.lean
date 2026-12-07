/-
Provenance: promoted to Res-Nova canon by Devin CLI (2026-12-07) as the schema
half of the BLK-2388/2389 binding work.
Source: The-Hood `artifacts/2026-12-07__muse__three-wall-constrained-emergence/ThreeWallCorridor.lean`
(commit 575ac1262, Muse, tier [D]; audited BLK-2390 by Devin CLI).
Adjudication note: stdlib-only schema; `step`/`poss`/`cost` are uninterpreted by
design. The load-bearing instantiations live in `ThreeWallCorridorBound.lean`.
This file is reproduced verbatim below the provenance block.
-/

/-
Three-Wall Constrained Emergence — Lean kernel (stdlib only, no Mathlib).

Companion to three-wall-constrained-emergence-formalization-2026-12-07.md (BLK-2388).

The corridor over an abstract state type S:
- Left Wall (Rules):   step relation R
- Bottom Wall (Possibility): predicate Poss
- Top Wall (Probability): step cost to Nat, budget B
A history is a List S. Legal = nonempty, all states possible, all steps in R.
Affordable = total step cost ≤ budget.

Proves the Lean forms of:
- T1 (corridor criterion): a singleton history is legal iff its state is possible;
  hence the corridor is nonempty iff some possible state exists.
- T3 (cost bound): if every rule-legal step costs ≥ 1, a legal affordable history
  has length ≤ budget + 1 — the budget buys at most that many steps.
-/

structure Corridor (S : Type) where
  step : S → S → Prop
  poss : S → Prop
  cost : S → S → Nat
  budget : Nat

namespace Corridor

variable {S : Type} (K : Corridor S)

/-- Total cost of a history: sum of step costs. -/
def histCost : List S → Nat
  | [] => 0
  | [_] => 0
  | a :: b :: rest => K.cost a b + histCost (b :: rest)

/-- A history is legal iff it is nonempty, every state is possible,
    and every step satisfies the Left-Wall rules. -/
def Legal : List S → Prop
  | [] => False
  | [s] => K.poss s
  | a :: b :: rest => K.poss a ∧ K.step a b ∧ Legal (b :: rest)

/-- T1, singleton form: [s] is legal iff s is possible. -/
theorem legal_singleton (s : S) : K.Legal [s] ↔ K.poss s :=
  Iff.rfl

/-- T1, corridor form: some legal affordable history exists iff some
    possible state exists. (Budget is a Nat, so it always covers cost 0.) -/
theorem corridor_nonempty_iff :
    (∃ h, K.Legal h ∧ K.histCost h ≤ K.budget) ↔ ∃ s, K.poss s := by
  constructor
  · rintro ⟨h, hleg, -⟩
    cases h with
    | nil => simp [Legal] at hleg
    | cons a t =>
      cases t with
      | nil => exact ⟨a, hleg⟩
      | cons b rest =>
        have h2 : K.poss a ∧ K.step a b ∧ K.Legal (b :: rest) := hleg
        exact ⟨a, h2.1⟩
  · rintro ⟨s, hs⟩
    exact ⟨[s], hs, by simp [histCost]⟩

/-- T3, cost bound: if every rule-legal step costs at least 1, then a legal
    history affordable within budget B has length at most B + 1.
    (Each step beyond the first consumes at least 1 unit of budget.) -/
theorem length_le_budget_add_one
    (hcost : ∀ a b, K.step a b → 1 ≤ K.cost a b)
    (h : List S) :
    ∀ B : Nat, K.Legal h → K.histCost h ≤ B → h.length ≤ B + 1 := by
  induction h with
  | nil =>
    intro B hleg _
    simp [Legal] at hleg
  | cons a t ih =>
    cases t with
    | nil =>
      intro B _ _
      show 1 ≤ B + 1
      omega
    | cons b rest =>
      intro B hleg haff
      have hleg2 : K.poss a ∧ K.step a b ∧ K.Legal (b :: rest) := hleg
      obtain ⟨-, hstep, hleg'⟩ := hleg2
      have hcost1 : 1 ≤ K.cost a b := hcost a b hstep
      have hstep_cost : K.histCost (a :: b :: rest)
          = K.cost a b + K.histCost (b :: rest) := rfl
      have haff' : K.histCost (b :: rest) ≤ B - K.cost a b := by omega
      have ih' := ih (B - K.cost a b) hleg' haff'
      have hlen : (a :: b :: rest).length = (b :: rest).length + 1 := rfl
      omega

end Corridor

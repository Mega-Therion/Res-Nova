import ThreeWallCorridor
import BalancedArithmetic
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# Three-Wall Constrained Emergence — the bound instantiation (trit corridor)

BLK-2388/2389 follow-through (audit BLK-2390, Devin CLI): Muse's
`ThreeWallCorridor.lean` is an honest schema — `step`/`poss`/`cost`
uninterpreted. This file binds two of the three walls to the First Rung:

* **Left Wall (rules/step):** `rungStepTrit` — a trit may persist, or a held
  trit may collapse to either pole. Poles are absorbing, matching the
  irreversibility theorems of the First Rung (`no_injective_resolution`,
  `no_recovery`).
* **Top Wall (probability/cost):** `rungCostT` — a non-self-loop step costs
  `kT·ln2·τ(lean)` of work, exactly the First-Rung order gap
  (`FirstRung.orderGap_eq`). A maximally held trit (`p = 1/2`) costs exactly
  one bit, `kT·ln2`; resolved poles carry `τ = 0` and cost nothing.
* **Bottom Wall (possibility):** `poss = True` here — every trit state is
  admissible. The nontrivial possibility binding (constructor-theoretic
  admissibility = `ker Hol`, T14) lives in `ThreeWallCorridorConstructor.lean`.

Because `cost` is real-valued, this file uses `RCorridor`, the `ℝ`-cost
variant of Muse's schema (same `Legal`/history recursion).

What becomes load-bearing:

* **T3 instance.** `histCost_eq_count`: corridor cost equals
  `kT·ln2` times the number of resolution events — the budget counts bits,
  not wall-clock steps (self-loops are free).
* **The pinch, quantitative.** `affordable_below_bit_frozen`: a budget below
  one bit (`B < kT·ln2`) makes every affordable legal history constant —
  the corridor is nonempty (any trit is possible) yet dead: nothing can
  resolve. This is T2 with numbers.
* **T4 instance.** `resolution_branches`: at `B ≥ kT·ln2`, the histories
  `[held, pos]` and `[held, neg]` are both legal and affordable — same
  initial state, two different published bits. Branching, and hence the
  precondition for emergence, is bought with exactly one bit.

Honesty notes `[O]`: the step relation is a minimal adopted dynamics
(persist-or-resolve), not derived from `mu_std`; the `kT` of the corridor is
a free parameter — no temperature is assigned; `poss = True` is correct only
because the state type already excludes non-trits.
-/

namespace ThreeWallCorridorBound

open FirstRung BalancedArithmetic

/-- Real-cost corridor: Muse's `Corridor` schema with `cost : S → S → ℝ`,
    for walls whose price is not a natural number (bits, `kT·ln2·τ`). -/
structure RCorridor (S : Type) where
  step : S → S → Prop
  poss : S → Prop
  cost : S → S → ℝ
  budget : ℝ

namespace RCorridor

variable {S : Type} (K : RCorridor S)

/-- Total cost of a history: sum of step costs. -/
def histCost : List S → ℝ
  | [] => 0
  | [_] => 0
  | a :: b :: rest => K.cost a b + histCost (b :: rest)

/-- A history is legal iff it is nonempty, every state is possible,
    and every step satisfies the Left-Wall rules. -/
def Legal : List S → Prop
  | [] => False
  | [s] => K.poss s
  | a :: b :: rest => K.poss a ∧ K.step a b ∧ Legal (b :: rest)

end RCorridor

/-! ## The trit corridor -/

/-- The lean a trit state carries, as a point of `[0,1]`:
    `neg ↦ 0`, `held ↦ 1/2`, `pos ↦ 1`. The poles are the resolved bits;
    the interior is the held state with its resolution lean. -/
noncomputable def leanOf : Trit → ℝ
  | .neg => 0
  | .held => 1 / 2
  | .pos => 1

/-- Trit-valued resolution directions. `resUpT`/`resDownT` collapse `held`
    to `pos`/`neg` and fix the poles — the absorbing-boundary shadow of
    `resUp`/`resDown` (which publish `Bit.pos`/`Bit.neg`, cf.
    `HeldResolutionOdds.up_held_is_one`, `down_held_is_zero`). -/
def resUpT : Trit → Trit
  | .held => .pos
  | t => t

def resDownT : Trit → Trit
  | .held => .neg
  | t => t

/-- **Left Wall.** A trit may persist, or resolve: `held` may step to either
    pole; poles only self-loop (resolution is irreversible). -/
def rungStepTrit (a b : Trit) : Prop :=
  b = a ∨ b = resUpT a ∨ b = resDownT a

/-- **Top Wall.** A non-self-loop step spends the First-Rung order gap of the
    departing state's lean: `kT·ln2·τ(leanOf a)`. Self-loops cost nothing —
    waiting is free, and resolved poles carry `τ = 0` anyway
    (`tension_zero`, `tension_one`). -/
noncomputable def rungCostT (kT : ℝ) (a b : Trit) : ℝ :=
  if b = a then 0 else kT * Real.log 2 * tension (leanOf a)

/-- The trit corridor at temperature-scale `kT` and budget `B`. -/
noncomputable def tritCorridor (kT B : ℝ) : RCorridor Trit where
  step := rungStepTrit
  poss := fun _ => True
  cost := rungCostT kT
  budget := B

/-! ## Step classification and pricing -/

/-- Every trit state is admissible: the Bottom Wall is the type itself. -/
theorem trit_poss (kT B : ℝ) (a : Trit) : (tritCorridor kT B).poss a :=
  True.intro

/-- **Step classification.** A non-self-loop legal step leaves only from
    `held`: the only irreversible moves in the corridor are held → pole. -/
theorem nonselfloop_held {a b : Trit} (hstep : rungStepTrit a b) (hb : b ≠ a) :
    a = .held := by
  cases a <;> cases b <;>
    simp [rungStepTrit, resUpT, resDownT] at hstep hb ⊢

/-- **The 0 and 1 ends (RY's note, BLK-2388 follow-up).** The poles sit at
    leans `0` and `1`; a legal step from a pole stays on it. So `0` and `1`
    are the two absorbing ends of the lean interval, where tension is zero
    (`tension_zero`, `tension_one`), and `held` at `1/2` is the only state
    with anywhere to go. They are the ends of the corridor, not its
    possibility or probability walls. -/
theorem pole_absorbing {a b : Trit} (hstep : rungStepTrit a b) (ha : a ≠ .held) :
    b = a := by
  by_contra hb
  exact ha (nonselfloop_held hstep hb)

theorem leanOf_poles : leanOf .neg = 0 ∧ leanOf .pos = 1 := ⟨rfl, rfl⟩

/-- Self-loops are free. -/
theorem rungCostT_self (kT : ℝ) (a : Trit) : rungCostT kT a a = 0 :=
  if_pos rfl

/-- **Every resolution costs exactly one bit-scale.** Any non-self-loop step
    departs from `held` (lean `1/2`, tension `τ = 1`), so its price is
    `kT·ln2·1 = kT·ln2` — the Landauer/Szilard bit, independent of which pole
    is chosen. The two directions are equipriced. -/
theorem rungCostT_resolution (kT : ℝ) {a b : Trit}
    (hstep : rungStepTrit a b) (hb : b ≠ a) :
    rungCostT kT a b = kT * Real.log 2 := by
  have hh := nonselfloop_held hstep hb
  subst hh
  unfold rungCostT
  rw [if_neg hb]
  show kT * Real.log 2 * tension (leanOf .held) = kT * Real.log 2
  rw [show leanOf .held = (1 / 2 : ℝ) from rfl, tension_half]
  ring

/-- **Price identification.** A resolution step's corridor cost *is* the
    First-Rung order gap `kT·ln2·τ(p)` — the Top Wall is the R10 accounting,
    not an analogy. (For a self-loop the corridor charges `0` while
    `orderGap` still reports the *stored* order — the gap is held, not
    spent; that distinction is exactly what `poss`/`cost` separate.) -/
theorem rungCostT_eq_orderGap {kT : ℝ} {a b : Trit} (hb : b ≠ a) :
    rungCostT kT a b = orderGap 0 kT (leanOf a) := by
  unfold rungCostT
  rw [if_neg hb, orderGap_eq]

/-! ## Counting resolution events -/

/-- Number of resolution events (non-self-loop steps) in a history. -/
def resCount : List Trit → ℝ
  | [] => 0
  | [_] => 0
  | a :: b :: rest => (if b = a then 0 else 1) + resCount (b :: rest)

theorem resCount_nonneg (h : List Trit) : 0 ≤ resCount h := by
  induction h with
  | nil => exact le_rfl
  | cons a t ih =>
    cases t with
    | nil => exact le_rfl
    | cons b rest =>
      show 0 ≤ (if b = a then (0 : ℝ) else 1) + resCount (b :: rest)
      apply add_nonneg
      · by_cases hb : b = a <;> simp [hb]
      · exact ih

/-- `resCount` is gap-free: it is either `0` or at least `1` — it counts
    whole resolution events, so there is no fractional middle. -/
theorem resCount_eq_zero_or_one_le (h : List Trit) :
    resCount h = 0 ∨ 1 ≤ resCount h := by
  induction h with
  | nil => exact Or.inl rfl
  | cons a t ih =>
    cases t with
    | nil => exact Or.inl rfl
    | cons b rest =>
      show (if b = a then (0 : ℝ) else 1) + resCount (b :: rest) = 0 ∨
        1 ≤ (if b = a then (0 : ℝ) else 1) + resCount (b :: rest)
      by_cases hb : b = a
      · rw [if_pos hb, zero_add]
        exact ih
      · rw [if_neg hb]
        right
        have := resCount_nonneg (b :: rest)
        linarith

/-- `resCount h = 0` means the history never resolves: every element equals
    a single state `s`. -/
theorem resCount_eq_zero_const {h : List Trit} (hz : resCount h = 0) :
    ∃ s : Trit, ∀ x ∈ h, x = s := by
  revert hz
  induction h with
  | nil =>
    intro _
    exact ⟨.held, by simp⟩
  | cons a t ih =>
    intro hz
    cases t with
    | nil => exact ⟨a, by simp⟩
    | cons b rest =>
      have hite : 0 ≤ (if b = a then (0 : ℝ) else 1) := by
        by_cases hb : b = a <;> simp [hb]
      have hnn := resCount_nonneg (b :: rest)
      have hsum : resCount (a :: b :: rest)
          = (if b = a then (0 : ℝ) else 1) + resCount (b :: rest) := rfl
      rw [hsum] at hz
      obtain ⟨h1, h2⟩ := (add_eq_zero_iff_of_nonneg hite hnn).mp hz
      have hba : b = a := by
        by_cases hb : b = a
        · exact hb
        · simp [hb] at h1
      obtain ⟨s, hs⟩ := ih h2
      refine ⟨s, ?_⟩
      intro x hx
      rcases List.mem_cons.mp hx with hxa | hx
      · rw [hxa, ← hba]
        exact hs b (by simp)
      · exact hs x hx

/-- **T3, made quantitative.** Corridor cost is exactly `kT·ln2` per
    resolution event: the budget counts *bits of order released*, not steps.
    Self-loops and already-resolved poles are free. -/
theorem histCost_eq_count {kT B : ℝ} {h : List Trit}
    (hl : (tritCorridor kT B).Legal h) :
    (tritCorridor kT B).histCost h = kT * Real.log 2 * resCount h := by
  revert hl
  induction h with
  | nil =>
    intro hl
    simp [RCorridor.Legal] at hl
  | cons a t ih =>
    intro hl
    cases t with
    | nil =>
      simp [RCorridor.histCost, resCount]
    | cons b rest =>
      obtain ⟨-, hstep, hleg⟩ := hl
      show (tritCorridor kT B).cost a b + (tritCorridor kT B).histCost (b :: rest)
           = kT * Real.log 2 * resCount (a :: b :: rest)
      rw [ih hleg]
      rw [show resCount (a :: b :: rest)
            = (if b = a then (0 : ℝ) else 1) + resCount (b :: rest) from rfl]
      by_cases hb : b = a
      · rw [hb]
        have hc : (tritCorridor kT B).cost a a = 0 := rungCostT_self kT a
        rw [if_pos rfl, hc, zero_add, zero_add]
      · have hc : (tritCorridor kT B).cost a b = kT * Real.log 2 :=
          rungCostT_resolution kT hstep hb
        rw [if_neg hb, hc]
        ring

/-! ## The quantitative pinch and the branching floor -/

/-- **The pinch, with numbers (T2 instance).** If the budget is below one
    bit (`B < kT·ln2`), every affordable legal history is constant: the
    corridor is nonempty — any trit state is possible — yet dead, because no
    resolution can be paid for. -/
theorem affordable_below_bit_frozen {kT B : ℝ} (hkT : 0 < kT)
    (hB : B < kT * Real.log 2) {h : List Trit}
    (hl : (tritCorridor kT B).Legal h)
    (haff : (tritCorridor kT B).histCost h ≤ B) :
    ∃ s : Trit, ∀ x ∈ h, x = s := by
  have hce := histCost_eq_count hl
  have hpos : 0 < kT * Real.log 2 := mul_pos hkT (by positivity)
  have hrc1 : resCount h < 1 := by
    have hle : resCount h ≤ B / (kT * Real.log 2) := by
      rw [le_div_iff₀ hpos, mul_comm (resCount h) (kT * Real.log 2)]
      rw [hce] at haff
      exact haff
    have hlt : B / (kT * Real.log 2) < 1 := (div_lt_one hpos).mpr hB
    exact lt_of_le_of_lt hle hlt
  have hz : resCount h = 0 := by
    rcases resCount_eq_zero_or_one_le h with h0 | h1
    · exact h0
    · linarith
  exact resCount_eq_zero_const hz

/-- **Branching floor (T4 instance).** At `B ≥ kT·ln2`, resolving a held
    trit up (`[held, pos]`) and down (`[held, neg]`) are both legal and
    affordable: the corridor branches into the two published bits for
    exactly one bit of budget. Same initial state, two different outcomes —
    the precondition for emergence, priced. -/
theorem resolution_branches {kT B : ℝ} (hB : kT * Real.log 2 ≤ B) :
    (tritCorridor kT B).Legal [.held, .pos] ∧
    (tritCorridor kT B).Legal [.held, .neg] ∧
    (tritCorridor kT B).histCost [.held, .pos] ≤ B ∧
    (tritCorridor kT B).histCost [.held, .neg] ≤ B := by
  have hcost : ∀ q : Trit, q = .pos ∨ q = .neg →
      (tritCorridor kT B).histCost [.held, q] = kT * Real.log 2 := by
    intro q hq
    show (tritCorridor kT B).cost .held q +
        (tritCorridor kT B).histCost [q] = kT * Real.log 2
    rw [show (tritCorridor kT B).histCost [q] = 0 from rfl, add_zero]
    have hqne : q ≠ .held := by
      rcases hq with rfl | rfl <;> decide
    have hstep : rungStepTrit .held q := by
      rcases hq with rfl | rfl
      · exact Or.inr (Or.inl rfl)
      · exact Or.inr (Or.inr rfl)
    exact rungCostT_resolution kT hstep hqne
  have hleg : ∀ q : Trit, rungStepTrit .held q → (tritCorridor kT B).Legal [.held, q] := by
    intro q hstep
    exact ⟨True.intro, hstep, True.intro⟩
  exact ⟨hleg .pos (Or.inr (Or.inl rfl)),
         hleg .neg (Or.inr (Or.inr rfl)),
         by rw [hcost .pos (Or.inl rfl)]; exact hB,
         by rw [hcost .neg (Or.inr rfl)]; exact hB⟩

#print axioms pole_absorbing
#print axioms rungCostT_resolution
#print axioms rungCostT_eq_orderGap
#print axioms histCost_eq_count
#print axioms affordable_below_bit_frozen
#print axioms resolution_branches

end ThreeWallCorridorBound

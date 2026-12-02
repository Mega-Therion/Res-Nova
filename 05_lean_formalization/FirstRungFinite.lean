import Mathlib.Data.Fintype.Card

/-!
# The First Rung — finite core

Trit/Bit, the irreversibility of resolution (pigeonhole), no-recovery,
and the balanced-ternary gate laws (AND = min, OR = max on {-1, 0, +1}).
Finite combinatorics only; no physical claim is made by this file.
-/

namespace FirstRung

/-- The trit: three states. `held` is the suspended state — both poles
    present, neither selected. It is a value, not an absence. -/
inductive Trit : Type
  | neg : Trit
  | held : Trit
  | pos : Trit
deriving DecidableEq, Repr

/-- A bit: a resolved trit — the third state spent. -/
inductive Bit : Type
  | neg : Bit
  | pos : Bit
deriving DecidableEq, Repr

instance : Fintype Trit where
  elems := {Trit.neg, Trit.held, Trit.pos}
  complete := by
    intro x
    cases x <;> simp

instance : Fintype Bit where
  elems := {Bit.neg, Bit.pos}
  complete := by
    intro x
    cases x <;> simp

theorem card_trit : Fintype.card Trit = 3 := by decide

theorem card_bit : Fintype.card Bit = 2 := by decide

/-- **The first theorem of the rung.** Every resolution map from trits to
    bits is many-to-one: resolution necessarily forgets. There is no way
    to choose that avoids the loss, because 3 > 2. -/
theorem no_injective_resolution (f : Trit → Bit) : ¬ Function.Injective f := by
  intro hf
  have h := Fintype.card_le_of_injective f hf
  rw [card_trit, card_bit] at h
  exact absurd h (by decide)

/-- **No recovery.** No map back from bits can undo a resolution:
    whatever was held is gone from the record. -/
theorem no_recovery (f : Trit → Bit) (g : Bit → Trit)
    (h : Function.LeftInverse g f) : False :=
  no_injective_resolution f h.injective

/-- The balanced-ternary embedding: neg ↦ -1, held ↦ 0, pos ↦ +1. -/
def toInt : Trit → ℤ
  | Trit.neg => -1
  | Trit.held => 0
  | Trit.pos => 1

/-- Ternary AND is min on {-1, 0, +1}: the weakest state governs. -/
def tand : Trit → Trit → Trit
  | Trit.neg, _ => Trit.neg
  | _, Trit.neg => Trit.neg
  | Trit.pos, Trit.pos => Trit.pos
  | _, _ => Trit.held

/-- Ternary OR is max on {-1, 0, +1}: the strongest state governs. -/
def tor : Trit → Trit → Trit
  | Trit.pos, _ => Trit.pos
  | _, Trit.pos => Trit.pos
  | Trit.neg, Trit.neg => Trit.neg
  | _, _ => Trit.held

theorem tand_eq_min : ∀ a b : Trit, toInt (tand a b) = min (toInt a) (toInt b) := by
  decide

theorem tor_eq_max : ∀ a b : Trit, toInt (tor a b) = max (toInt a) (toInt b) := by
  decide

/-- The held state is a fixed point of both gates against itself:
    suspension composes with suspension and stays suspension. -/
theorem held_idem : tand Trit.held Trit.held = Trit.held ∧
    tor Trit.held Trit.held = Trit.held := by decide

#print axioms no_injective_resolution
#print axioms no_recovery
#print axioms tand_eq_min
#print axioms tor_eq_max
#print axioms held_idem

end FirstRung

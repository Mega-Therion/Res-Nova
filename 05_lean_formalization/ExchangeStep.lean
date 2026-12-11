import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import JunctionBit

/-!
# One contact exchanges the energy drop

`JunctionBit` names the exchange current and classifies a bit as a source, a
constraint, or redundant. This file writes the scalar balance across one
contact: the exchange is the drop from the incoming energy to the outgoing
energy.

* A nonzero drop is a source.
* A held energy whose leaf datum differs from that energy is a constraint.
* A held energy whose leaf datum repeats that energy is redundant.

The three roles are exhaustive for this balance. No spacetime component of
`T_{μν}^{(s)}` is derived. Madelung's equations are not in this file. The
latitude stays the input in `PoincareStep`. A measured galactic scale is not
a theorem here.
-/

namespace ResNova.ExchangeStep

open ResNova.JunctionBit

/-- Energy dropped across one contact. -/
def stepExchange (before after : ℝ) : ℝ :=
  before - after

theorem step_exchange_zero_iff (before after : ℝ) :
    stepExchange before after = 0 ↔ before = after := by
  unfold stepExchange
  constructor <;> intro h <;> linarith

theorem energy_drop_is_source {before after : ℝ} (h : before ≠ after) :
    bitRole (stepExchange before after) 0 0 = BitRole.source := by
  apply bitRole_source
  intro hz
  exact h ((step_exchange_zero_iff before after).mp hz)

theorem held_energy_is_redundant (energy : ℝ) :
    bitRole (stepExchange energy energy) energy energy = BitRole.redundant := by
  apply bitRole_redundant
  · unfold stepExchange
    ring
  · rfl

theorem held_energy_foreign_datum_is_constraint {energy datum : ℝ} (h : datum ≠ energy) :
    bitRole (stepExchange energy energy) datum energy = BitRole.constraint := by
  apply bitRole_constraint
  · unfold stepExchange
    ring
  · exact h

/-- Every contact is a source, a constraint, or redundant, and the role is the energy drop. -/
theorem contact_roles (before after datum : ℝ) :
    (bitRole (stepExchange before after) datum before = BitRole.source ∧ before ≠ after) ∨
      (bitRole (stepExchange before after) datum before = BitRole.constraint ∧
        before = after ∧ datum ≠ before) ∨
        (bitRole (stepExchange before after) datum before = BitRole.redundant ∧
          before = after ∧ datum = before) := by
  rcases bitRole_trichotomy (stepExchange before after) datum before with h | h | h
  · exact Or.inl ⟨h.1, fun heq => h.2 ((step_exchange_zero_iff before after).mpr heq)⟩
  · exact Or.inr (Or.inl ⟨h.1, (step_exchange_zero_iff before after).mp h.2.1, h.2.2⟩)
  · exact Or.inr (Or.inr ⟨h.1, (step_exchange_zero_iff before after).mp h.2.1, h.2.2⟩)

end ResNova.ExchangeStep

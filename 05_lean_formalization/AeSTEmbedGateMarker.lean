import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# T27.4 — Embed / obl4 gate marker `[D]`

Records Bridge 001D gate state after Minkowski (77) 8/8:
`(obl1 ∧ obl2 ∧ obl3) ∨ obl4` remains **unmet**. T24.4/T25.3 witness
obstructions do not discharge global obl4.

**Physical ontology (R14):** Packet embedding into a control functional
is a physical gate, not a Minkowski specialization count. Completing
the (77) Minkowski table does not close the embed gate.

`0 sorry`. `[C]↛[D]`.
-/

noncomputable section

namespace ResNova.AeSTEmbedGateMarker

inductive Obl where
  | unmet | met
  deriving DecidableEq, Repr

def obl1 : Obl := .unmet
def obl2 : Obl := .unmet
def obl3 : Obl := .unmet
def obl4 : Obl := .unmet

def gate : Prop :=
  (obl1 = .met ∧ obl2 = .met ∧ obl3 = .met) ∨ obl4 = .met

theorem gate_open : ¬ gate := by
  intro h
  cases h with
  | inl hl => simp [obl1] at hl
  | inr hr => simp [obl4] at hr

def minkowski_77_complete : Prop := True
theorem minkowski_done : minkowski_77_complete := trivial

/-- Completing Minkowski (77) does not meet obl4. -/
theorem minkowski_does_not_meet_obl4 :
    minkowski_77_complete ∧ obl4 = .unmet :=
  ⟨trivial, rfl⟩

def C_to_D : Prop := False
theorem no_C_to_D : ¬ C_to_D := fun h => nomatch h

theorem t274_ledger :
    ¬ gate ∧
    minkowski_77_complete ∧
    obl4 = .unmet ∧
    ¬ C_to_D :=
  ⟨gate_open, minkowski_done, rfl, no_C_to_D⟩

end ResNova.AeSTEmbedGateMarker

import Mathlib.Data.Real.Basic

/-!
# T16.3 — Embed conjunction insufficiency `[D]` wall

T15.3 sealed each witness alone as insufficient. This slice seals that
the **conjunction** of WZ ∧ scaling ∧ packetEnergy is still false (hence
cannot discharge), and that a dedicated `conjunction_discharges_gate`
flag remains unmet. Gate open. `[C]↛[D]`.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTEmbedConjunctionInsufficiency

inductive Obl where
  | unmet
  | met
  deriving DecidableEq, Repr

def obl1 : Obl := .unmet
def obl2 : Obl := .unmet
def obl3 : Obl := .unmet
def obl4 : Obl := .unmet

def WZ_ok : Prop := False
def scaling_ok : Prop := False
def packet_ok : Prop := False

theorem wz_false : ¬ WZ_ok := fun h => nomatch h
theorem scaling_false : ¬ scaling_ok := fun h => nomatch h
theorem packet_false : ¬ packet_ok := fun h => nomatch h

def all_three_witnesses : Prop := WZ_ok ∧ scaling_ok ∧ packet_ok

theorem conjunction_fails : ¬ all_three_witnesses := by
  intro h
  exact wz_false h.1

/-- Dedicated flag: even granting the three witnesses would discharge. -/
def conjunction_discharges_gate : Prop := False
theorem conjunction_does_not_discharge :
    ¬ conjunction_discharges_gate := fun h => nomatch h

def left_disjunct : Prop := obl1 = .met ∧ obl2 = .met ∧ obl3 = .met
def right_disjunct : Prop := obl4 = .met
def promotion_gate : Prop := left_disjunct ∨ right_disjunct

theorem left_fails : ¬ left_disjunct := by
  intro h
  have : obl1 = .met := h.1
  simp [obl1] at this

theorem right_fails : ¬ right_disjunct := by
  intro h
  simp [right_disjunct, obl4] at h

theorem gate_open : ¬ promotion_gate := by
  intro h
  cases h with
  | inl hl => exact left_fails hl
  | inr hr => exact right_fails hr

def C_promoted_to_D : Prop := False
theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h

theorem t163_ledger :
    ¬ all_three_witnesses ∧
    ¬ conjunction_discharges_gate ∧
    ¬ promotion_gate ∧
    ¬ C_promoted_to_D :=
  ⟨conjunction_fails, conjunction_does_not_discharge, gate_open, no_C_to_D⟩

end ResNova.AeSTEmbedConjunctionInsufficiency

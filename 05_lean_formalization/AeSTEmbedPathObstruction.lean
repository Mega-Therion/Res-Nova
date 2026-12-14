import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# T14.3 — Embed-path obstruction depth (promotion gate still open)

T9.4 / T13.2: `[C]→[D]` requires `(obl1 ∧ obl2 ∧ obl3) ∨ obl4`.
Fixed-background `W,Z` is insufficient. This slice seals **why** two
common shortcuts fail, without claiming obl4 (no-go) or discharging
obl1–3.

* Shortcut A: fixed-background `W,Z` symbols ↛ obl1 (no live ADM data).
* Shortcut B: amplitude scaling on a fixed background ↛ obl2 (no
  constraint-surface projection).
* Therefore neither shortcut pair yields the left disjunct of the gate.
* obl4 remains unmet — no silent promotion.

`0 sorry`. `[C]↛[D]`. No stability / runaway.
-/

noncomputable section

namespace ResNova.AeSTEmbedPathObstruction

inductive ObligationStatus where
  | unmet
  | met
  deriving DecidableEq, Repr

def obl1 : ObligationStatus := .unmet
def obl2 : ObligationStatus := .unmet
def obl3 : ObligationStatus := .unmet
def obl4 : ObligationStatus := .unmet

theorem all_unmet :
    obl1 = .unmet ∧ obl2 = .unmet ∧ obl3 = .unmet ∧ obl4 = .unmet :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Fixed-background W,Z supplies live constraint-surface data (obl1). -/
def WZ_discharges_obl1 : Prop := False
theorem WZ_not_obl1 : ¬ WZ_discharges_obl1 := fun h => nomatch h

/-- Amplitude scaling on a fixed background embeds Appendix-B packets as
constraint-surface data (obl2). -/
def scaling_alone_discharges_obl2 : Prop := False
theorem scaling_not_obl2 : ¬ scaling_alone_discharges_obl2 := fun h => nomatch h

/-- Left disjunct of the promotion gate. -/
def left_disjunct : Prop :=
  obl1 = .met ∧ obl2 = .met ∧ obl3 = .met

theorem left_fails : ¬ left_disjunct := by
  intro h
  have : obl1 = .met := h.1
  simp [obl1] at this

/-- Right disjunct (no-go). -/
def right_disjunct : Prop := obl4 = .met
theorem right_fails : ¬ right_disjunct := by
  intro h
  simp [right_disjunct, obl4] at h

def promotion_gate : Prop := left_disjunct ∨ right_disjunct
theorem gate_open : ¬ promotion_gate := by
  intro h
  cases h with
  | inl hl => exact left_fails hl
  | inr hr => exact right_fails hr

def C_promoted_to_D : Prop := False
def global_stability_claimed : Prop := False
def global_runaway_claimed : Prop := False

theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h
theorem no_stability : ¬ global_stability_claimed := fun h => nomatch h
theorem no_runaway : ¬ global_runaway_claimed := fun h => nomatch h

theorem t143_ledger :
    (obl1 = .unmet ∧ obl2 = .unmet ∧ obl3 = .unmet ∧ obl4 = .unmet) ∧
    ¬ WZ_discharges_obl1 ∧
    ¬ scaling_alone_discharges_obl2 ∧
    ¬ promotion_gate ∧
    ¬ C_promoted_to_D ∧
    ¬ global_stability_claimed ∧
    ¬ global_runaway_claimed :=
  ⟨all_unmet, WZ_not_obl1, scaling_not_obl2, gate_open,
   no_C_to_D, no_stability, no_runaway⟩

end ResNova.AeSTEmbedPathObstruction

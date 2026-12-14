import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# T21.4 — Embed promotion gate still open `[D]` wall

Gate: `[C]→[D]` requires `(obl1 ∧ obl2 ∧ obl3) ∨ obl4`.
All four remain unmet after T20/T21 Appendix-B depth.

**Physical ontology (R14):** Naming more Acal/Bcal closed forms does not
embed packets on the live constraint surface or control energy.

`0 sorry`. `[C]↛[D]`.
-/

noncomputable section

namespace ResNova.AeSTEmbedGateStillOpen

inductive Obl where
  | unmet
  | met
  deriving DecidableEq, Repr

def obl1 : Obl := .unmet
def obl2 : Obl := .unmet
def obl3 : Obl := .unmet
def obl4 : Obl := .unmet

def nUnmet : ℕ := 4
theorem nUnmet_eq : nUnmet = 4 := rfl

def promotion_gate : Prop :=
  (obl1 = .met ∧ obl2 = .met ∧ obl3 = .met) ∨ obl4 = .met

theorem gate_open : ¬ promotion_gate := by
  intro h
  cases h with
  | inl hl =>
    have : obl1 = .met := hl.1
    simp [obl1] at this
  | inr hr =>
    simp [obl4] at hr

def C_promoted_to_D : Prop := False
theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h

/-- Appendix-B depth does not discharge obl2. -/
def appendixB_depth_discharges_obl2 : Prop := False
theorem no_AB_discharges_obl2 : ¬ appendixB_depth_discharges_obl2 :=
  fun h => nomatch h

theorem t214_ledger :
    nUnmet = 4 ∧
    ¬ promotion_gate ∧
    ¬ C_promoted_to_D ∧
    ¬ appendixB_depth_discharges_obl2 :=
  ⟨nUnmet_eq, gate_open, no_C_to_D, no_AB_discharges_obl2⟩

end ResNova.AeSTEmbedGateStillOpen

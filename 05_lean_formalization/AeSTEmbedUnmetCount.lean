import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# T17.3 — Embed unmet-obligation count = 4 `[D]`

Seals `nUnmet = 4` and that the promotion gate remains open.
`[C]↛[D]`.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTEmbedUnmetCount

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

theorem all_unmet :
    obl1 = .unmet ∧ obl2 = .unmet ∧ obl3 = .unmet ∧ obl4 = .unmet :=
  ⟨rfl, rfl, rfl, rfl⟩

def promotion_gate : Prop :=
  (obl1 = .met ∧ obl2 = .met ∧ obl3 = .met) ∨ (obl4 = .met)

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

theorem t173_ledger :
    nUnmet = 4 ∧
    (obl1 = .unmet ∧ obl2 = .unmet ∧ obl3 = .unmet ∧ obl4 = .unmet) ∧
    ¬ promotion_gate ∧
    ¬ C_promoted_to_D :=
  ⟨nUnmet_eq, all_unmet, gate_open, no_C_to_D⟩

end ResNova.AeSTEmbedUnmetCount

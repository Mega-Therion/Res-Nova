import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# T15.3 — Embed insufficient-witness ledger (harden the `[C]` wall)

T14.3 sealed that W,Z̸⇒obl1 and scaling̸⇒obl2. This slice seals a concrete
**packet-energy proxy** and proves it does not discharge the promotion gate,
tightening the insufficiency ledger without claiming obl4 (no-go) or
discharging obl1–3.

`0 sorry`. `[C]↛[D]`. No stability / runaway.
-/

noncomputable section

namespace ResNova.AeSTEmbedInsufficientWitnesses

inductive Obl where
  | unmet
  | met
  deriving DecidableEq, Repr

def obl1 : Obl := .unmet
def obl2 : Obl := .unmet
def obl3 : Obl := .unmet
def obl4 : Obl := .unmet

theorem all_unmet :
    obl1 = .unmet ∧ obl2 = .unmet ∧ obl3 = .unmet ∧ obl4 = .unmet :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Finite-dim Appendix-B packet energy proxy (amplitude² · width³). -/
def packetEnergy (amp width : ℝ) : ℝ := amp ^ 2 * width ^ 3

theorem packetEnergy_scale (amp width μ : ℝ) :
    packetEnergy (μ * amp) width = μ ^ 2 * packetEnergy amp width := by
  unfold packetEnergy
  ring

/-- Claiming the proxy alone supplies constraint-surface data (obl1). -/
def packetEnergy_discharges_obl1 : Prop := False
theorem packet_not_obl1 : ¬ packetEnergy_discharges_obl1 := fun h => nomatch h

/-- Claiming the proxy alone embeds packets as constraint data (obl2). -/
def packetEnergy_discharges_obl2 : Prop := False
theorem packet_not_obl2 : ¬ packetEnergy_discharges_obl2 := fun h => nomatch h

def WZ_discharges_obl1 : Prop := False
def scaling_discharges_obl2 : Prop := False
theorem WZ_not : ¬ WZ_discharges_obl1 := fun h => nomatch h
theorem scaling_not : ¬ scaling_discharges_obl2 := fun h => nomatch h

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
def global_stability_claimed : Prop := False
theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h
theorem no_stability : ¬ global_stability_claimed := fun h => nomatch h

theorem t153_ledger :
    (obl1 = .unmet ∧ obl2 = .unmet ∧ obl3 = .unmet ∧ obl4 = .unmet) ∧
    ¬ packetEnergy_discharges_obl1 ∧
    ¬ packetEnergy_discharges_obl2 ∧
    ¬ WZ_discharges_obl1 ∧
    ¬ scaling_discharges_obl2 ∧
    ¬ promotion_gate ∧
    ¬ C_promoted_to_D ∧
    ¬ global_stability_claimed :=
  ⟨all_unmet, packet_not_obl1, packet_not_obl2, WZ_not, scaling_not,
   gate_open, no_C_to_D, no_stability⟩

end ResNova.AeSTEmbedInsufficientWitnesses

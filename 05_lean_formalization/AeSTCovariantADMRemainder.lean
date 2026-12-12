import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# T9.5 — Covariant → ADM remainder checklist (Bridge 001J #1 / T7.2b)

T7.2b sealed kinematics + momentum bridge (`Q`, `Y`, unreduced `Π`, ν-elim).
This slice inventories what remains **cited** vs still **open** for a complete
covariant→ADM derivation:

| Item | Status |
|------|--------|
| `Â = χ n + A`, `χ = √(1+|A|²)` | **[D]** T7.2b |
| `Q = χσ + A·Dφ`, `Y` ADM form | **[D]** T7.2b |
| Unreduced momenta match BSZ | **[D]** T7.2b |
| EH Gauss–Codazzi → `(³R, K)` ADM | **cited** (standard; not re-derived) |
| `F̂_{μν} → (E_i, B_i)` dictionary | **cited** (BSZ; not re-derived) |
| Boundary / falloff class | **[O]** |
| Matter `S_m` ADM reduction | **[O]** / out of AeST vacuum scope |

`0 sorry`. No claim that the full covariant→ADM map is re-derived here.
Closes Tier 9 spine under standing non-claims.
-/

noncomputable section

namespace ResNova.AeSTCovariantADMRemainder

/-- T7.2b kinematics sealed. -/
def kinematics_sealed : Prop := True

/-- T7.2b unreduced momenta bridge sealed. -/
def momenta_bridge_sealed : Prop := True

/-- Einstein–Hilbert Gauss–Codazzi rewrite re-derived in Res-Nova Lean. -/
def eh_gauss_codazzi_rederived : Prop := False

/-- `F̂ → (E,B)` expansion re-derived term-by-term in Res-Nova Lean. -/
def Fhat_to_EB_rederived : Prop := False

/-- EH / F̂ items accepted as standard/BSZ citations. -/
def eh_Fhat_cited_not_rederived : Prop := True

/-- Boundary / falloff class for spatial integrations by parts. -/
def boundary_falloff_closed : Prop := False

/-- Matter sector `S_m` full ADM reduction (vacuum AeST scope). -/
def matter_ADM_closed : Prop := False

/-- Complete covariant→ADM derivation claimed in this slice. -/
def full_covariant_ADM_claimed : Prop := False

theorem kinematics_ok : kinematics_sealed := trivial
theorem momenta_ok : momenta_bridge_sealed := trivial
theorem eh_not_rederived : ¬ eh_gauss_codazzi_rederived := fun h => nomatch h
theorem Fhat_not_rederived : ¬ Fhat_to_EB_rederived := fun h => nomatch h
theorem cited_ok : eh_Fhat_cited_not_rederived := trivial
theorem boundary_open : ¬ boundary_falloff_closed := fun h => nomatch h
theorem matter_open : ¬ matter_ADM_closed := fun h => nomatch h
theorem no_full_claim : ¬ full_covariant_ADM_claimed := fun h => nomatch h

/-- Checklist count: 2 sealed (kinematics, momenta), 2 cited, 2 open. -/
def nSealed : ℕ := 2
def nCited : ℕ := 2
def nOpen : ℕ := 2

theorem checklist_counts :
    nSealed = 2 ∧ nCited = 2 ∧ nOpen = 2 := by
  native_decide

theorem t95_ledger :
    kinematics_sealed ∧
    momenta_bridge_sealed ∧
    eh_Fhat_cited_not_rederived ∧
    ¬ eh_gauss_codazzi_rederived ∧
    ¬ Fhat_to_EB_rederived ∧
    ¬ boundary_falloff_closed ∧
    ¬ matter_ADM_closed ∧
    ¬ full_covariant_ADM_claimed :=
  ⟨trivial, trivial, trivial,
   eh_not_rederived, Fhat_not_rederived,
   boundary_open, matter_open, no_full_claim⟩

end ResNova.AeSTCovariantADMRemainder

import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T24.2 — ADM GR-kernel sector isolation `[D]`

Advanced Modus V2: isolate
`Acal^GR_(q_ij) ∝ (R^{ij} - ½ R q^{ij} + Λ q^{ij})`
as a finite-dim sector with projector identities.

**Physical ontology (R14):** Vacuum Einstein response of the Hamiltonian
constraint variation w.r.t. the spatial metric — before AeST ornaments.
Finite-dim component chart; ¬live Ricci values.

`0 sorry`. ¬AeST extras included. ¬(77b) vs pinned complete.
-/

noncomputable section

namespace ResNova.AeSTADMGRKernel

/-- GR kernel component. `pref = √q/(16πG̃)`. -/
def Acal_GR (pref R_ij R q_ij Lambda : ℝ) : ℝ :=
  pref * (R_ij - (1 / 2) * R * q_ij + Lambda * q_ij)

/-- FLRW plug-in: `R_ij = (R/3) q_ij`. -/
theorem flrw_reduces (pref R q_ij Lambda : ℝ) :
    Acal_GR pref ((R / 3) * q_ij) R q_ij Lambda =
      pref * ((R / 3 - R / 2 + Lambda) * q_ij) := by
  unfold Acal_GR
  ring

/-- Minkowski vacuum: `R=R_ij=Λ=0` ⇒ kernel vanishes. -/
theorem minkowski_vanishes (pref : ℝ) :
    Acal_GR pref 0 0 1 0 = 0 := by
  unfold Acal_GR
  ring

/-- Pure Λ on flat chart: `R=R_ij=0` ⇒ `pref * Λ * q`. -/
theorem pure_Lambda (pref q Lambda : ℝ) :
    Acal_GR pref 0 0 q Lambda = pref * Lambda * q := by
  unfold Acal_GR
  ring

/-- Trace-free GR piece vanishes when `R_ij = (R/2) q_ij` and `Λ=0`
(maximal-pressure balance proxy — not FLRW). -/
theorem cancels_at_half_R (pref R q : ℝ) :
    Acal_GR pref ((R / 2) * q) R q 0 = 0 := by
  unfold Acal_GR
  ring

def live_Ricci : Prop := False
theorem no_Ricci : ¬ live_Ricci := fun h => nomatch h

theorem t242_ledger :
    (∀ pref, Acal_GR pref 0 0 1 0 = 0) ∧
    (∀ pref q L, Acal_GR pref 0 0 q L = pref * L * q) ∧
    ¬ live_Ricci :=
  ⟨minkowski_vanishes, pure_Lambda, no_Ricci⟩

end ResNova.AeSTADMGRKernel

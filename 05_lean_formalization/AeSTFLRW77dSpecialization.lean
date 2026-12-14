import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T26.2 — FLRW (77d) specialization `[D]`

On FLRW with `N^i=0` and constant `N` (`DN=0`, shiftLie=0):
`Π̇^i ≈ -N · Acal_(A_i)`. Using the T21 kinetic sector (curl/grad off):
`Π̇^i ≈ -N · Acal_A_kin`.

**Physical ontology (R14):** Isotropic vector-momentum response to the
AeST kinetic stress on an FLRW slice with no shift.

`0 sorry`. ¬curl live. ¬vs pinned complete.
-/

noncomputable section

namespace ResNova.AeSTFLRW77dSpecialization

def Acal_A_kin (Gt C1 Xi C2 A_i KB Pi_i : ℝ) : ℝ :=
  Gt * (C1 / Xi) * ((C1 * C2 / Xi) * A_i - KB * Pi_i)

def Pi_i_dot (N Acal : ℝ) : ℝ := -N * Acal

theorem flrw_rhs (N Gt C1 Xi C2 A KB Pi : ℝ) :
    Pi_i_dot N (Acal_A_kin Gt C1 Xi C2 A KB Pi) =
      -N * Acal_A_kin Gt C1 Xi C2 A KB Pi := rfl

theorem vanishes_when_kin_zero (N Gt Xi C2 A KB : ℝ) :
    Pi_i_dot N (Acal_A_kin Gt 0 Xi C2 A KB 0) = 0 := by
  unfold Pi_i_dot Acal_A_kin
  ring

/-- Minkowski vector vacuum: `C1=0`, `Pi_i=0` ⇒ freeze for any N. -/
theorem minkowski_vector_freezes (N Gt Xi C2 A KB : ℝ) :
    Pi_i_dot N (Acal_A_kin Gt 0 Xi C2 A KB 0) = 0 :=
  vanishes_when_kin_zero N Gt Xi C2 A KB

def curl_live : Prop := False
def vs_pinned : Prop := False
theorem no_curl : ¬ curl_live := fun h => nomatch h
theorem no_pinned : ¬ vs_pinned := fun h => nomatch h

theorem t262_ledger :
    (∀ N Gt Xi C2 A KB,
      Pi_i_dot N (Acal_A_kin Gt 0 Xi C2 A KB 0) = 0) ∧
    ¬ curl_live ∧ ¬ vs_pinned :=
  ⟨vanishes_when_kin_zero, no_curl, no_pinned⟩

end ResNova.AeSTFLRW77dSpecialization

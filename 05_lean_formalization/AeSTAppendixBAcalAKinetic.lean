import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T21.2 — Appendix-B `Acal_(A_i)` kinetic finite-dim `[D]`

Source: BSZ Appendix B leading kinetic block of `Acal_(A_i)`:
`(8π G̃/√q)(C₁/Ξ)[ (C₁ C₂/Ξ) A^i - ((2-K_B)/K_B) Π^i ]`.
Curl/`ε D B` and gradient remainders stay schematic.

**Physical ontology (R14):** Kinetic response of the vector-momentum
equation `Π̇^i ≈ -N Acal_(A_i) + …` (77d) to `(C₁,Π^i,A^i)`.
Finite-dim ℝ charts; ¬live curl tensors.

`0 sorry`. ¬full curved Acal live tensors.
-/

noncomputable section

namespace ResNova.AeSTAppendixBAcalAKinetic

/-- Kinetic proxy. `Gt` absorbs `8π G̃/√q`; `KB_factor=(2-K_B)/K_B`. -/
def Acal_A_kin (Gt C1 Xi C2 A_i KB_factor Pi_i : ℝ) : ℝ :=
  Gt * (C1 / Xi) * ((C1 * C2 / Xi) * A_i - KB_factor * Pi_i)

theorem minkowski_vanishes_when_C1_Pi_zero
    (Gt Xi C2 A_i KB_factor : ℝ) :
    Acal_A_kin Gt 0 Xi C2 A_i KB_factor 0 = 0 := by
  unfold Acal_A_kin
  ring

/-- When `A=0`: reduces to `-Gt (C₁/Ξ) KB_factor Π^i`. -/
theorem when_A_zero (Gt C1 Xi C2 KB_factor Pi_i : ℝ) :
    Acal_A_kin Gt C1 Xi C2 0 KB_factor Pi_i =
      -Gt * (C1 / Xi) * KB_factor * Pi_i := by
  unfold Acal_A_kin
  ring

theorem linear_in_Gt (Gt C1 Xi C2 A_i KB Pi μ : ℝ) :
    Acal_A_kin (μ * Gt) C1 Xi C2 A_i KB Pi =
      μ * Acal_A_kin Gt C1 Xi C2 A_i KB Pi := by
  unfold Acal_A_kin
  ring

def curl_sector_live : Prop := False
theorem no_curl_live : ¬ curl_sector_live := fun h => nomatch h

theorem t212_ledger :
    (∀ Gt Xi C2 A KB, Acal_A_kin Gt 0 Xi C2 A KB 0 = 0) ∧
    (∀ Gt C1 Xi C2 KB Pi,
      Acal_A_kin Gt C1 Xi C2 0 KB Pi =
        -Gt * (C1 / Xi) * KB * Pi) ∧
    ¬ curl_sector_live :=
  ⟨minkowski_vanishes_when_C1_Pi_zero, when_A_zero, no_curl_live⟩

end ResNova.AeSTAppendixBAcalAKinetic

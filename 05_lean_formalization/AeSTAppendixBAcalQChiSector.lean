import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T22.1 — Appendix-B `Acal_(q_ij)` χ / A·Dφ sector `[D]`

Source: BSZ Appendix B middle block of `Acal_(q_ij)` (no `R^{ij}`):
`(1/(2χ))(((2-K_B)/K_B)Π·Dφ - (C₁C₂/Ξ)A·Dφ - D·Π) A^i A^j
 - (χ C₁ C₂/Ξ)((C₂/Ξ)A·Dφ A^i A^j + A^{(i}D^{j)}φ)`.

**Physical ontology (R14):** χ-weighted vector–scalar shear response in
the metric-momentum equation (77b). Finite-dim ℝ charts; ¬curvature.

`0 sorry`. ¬live `R^{ij}` tensors.
-/

noncomputable section

namespace ResNova.AeSTAppendixBAcalQChiSector

/-- Proxy: `prefA = A^i A^j` factor; `S` = scalar brace
`KB_factor·Π·Dφ - (C1 C2/Ξ) Adphi - divΠ`; `chiTerm` absorbs the
second line `(χ C1 C2/Ξ)(…)`. -/
def Acal_q_chi (chiInv2 S prefA chiTerm : ℝ) : ℝ :=
  chiInv2 * S * prefA - chiTerm

theorem vanishes_when_A_and_chiTerm_zero (chiInv2 S : ℝ) :
    Acal_q_chi chiInv2 S 0 0 = 0 := by
  unfold Acal_q_chi
  ring

theorem linear_in_prefA (chiInv2 S prefA μ : ℝ) :
    Acal_q_chi chiInv2 S (μ * prefA) 0 =
      μ * Acal_q_chi chiInv2 S prefA 0 := by
  unfold Acal_q_chi
  ring

/-- Minkowski: `A=0`, `Dφ=0`, `Π=0` ⇒ sector 0. -/
theorem minkowski_zero (chiInv2 : ℝ) :
    Acal_q_chi chiInv2 0 0 0 = 0 := by
  unfold Acal_q_chi
  ring

def curvature_live : Prop := False
theorem no_curv : ¬ curvature_live := fun h => nomatch h

theorem t221_ledger :
    (∀ c S, Acal_q_chi c S 0 0 = 0) ∧
    (∀ c, Acal_q_chi c 0 0 0 = 0) ∧
    ¬ curvature_live :=
  ⟨vanishes_when_A_and_chiTerm_zero, minkowski_zero, no_curv⟩

end ResNova.AeSTAppendixBAcalQChiSector

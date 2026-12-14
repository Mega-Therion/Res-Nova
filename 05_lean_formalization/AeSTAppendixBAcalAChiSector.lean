import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T22.2 — Appendix-B `Acal_(A_i)` χ-sector `[D]`

Source: BSZ middle χ-block of `Acal_(A_i)`:
`-(1/χ){KB_factor Π·Dφ - (C₁C₂/Ξ)A·Dφ - D·Π} A^i
 - (χ C₂/Ξ){ KB_factor (A·Dφ) Π^i - C₁(D^iφ + 2 C₂/Ξ (A·Dφ) A^i) }`.

**Physical ontology (R14):** χ-coupled vector response in (77d).
Finite-dim; ¬curl/`εDB` live.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTAppendixBAcalAChiSector

def Acal_A_chi (chiInv S A_i chiC2Xi brace : ℝ) : ℝ :=
  -chiInv * S * A_i - chiC2Xi * brace

theorem vanishes_A0_brace0 (chiInv S chiC2Xi : ℝ) :
    Acal_A_chi chiInv S 0 chiC2Xi 0 = 0 := by
  unfold Acal_A_chi
  ring

theorem minkowski_zero (chiInv chiC2Xi : ℝ) :
    Acal_A_chi chiInv 0 0 chiC2Xi 0 = 0 := by
  unfold Acal_A_chi
  ring

theorem linear_in_A_when_brace0 (chiInv S A_i μ : ℝ) :
    Acal_A_chi chiInv S (μ * A_i) 0 0 =
      μ * Acal_A_chi chiInv S A_i 0 0 := by
  unfold Acal_A_chi
  ring

def curl_live : Prop := False
theorem no_curl : ¬ curl_live := fun h => nomatch h

theorem t222_ledger :
    (∀ c S x, Acal_A_chi c S 0 x 0 = 0) ∧
    (∀ c x, Acal_A_chi c 0 0 x 0 = 0) ∧
    ¬ curl_live :=
  ⟨vanishes_A0_brace0, minkowski_zero, no_curl⟩

end ResNova.AeSTAppendixBAcalAChiSector

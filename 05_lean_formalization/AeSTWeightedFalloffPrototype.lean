import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp

/-!
# T11.1 — Weighted 1D poly-decay falloff prototype

T10.1 marked compact/rapid classes admissible. This slice advances the
**asymptotic-flat class** with an explicit 1D poly-decay prototype:

* poly-decay majorant `C / (1+R)ⁿ`;
* product of two unit majorants at rate `n=1` is `1/(1+R)²`;
* concrete witnesses: `R=9 ⇒ 1/100`, `R=99 ⇒ 1/10000` (larger `R` smaller).

This does **not** prove AeST Cauchy data on ℝ³ satisfy such decay.

`0 sorry`. ¬AeST ℝ³ falloff theorem; ¬asymptotic-flat sufficiency for AeST.
-/

noncomputable section

namespace ResNova.AeSTWeightedFalloffPrototype

/-- Poly-decay majorant `C / (1+R)ⁿ`. -/
def polyMajorant (C R : ℝ) (n : ℕ) : ℝ := C / (1 + R) ^ n

/-- Absolute surface-product majorant (product of two poly-decays). -/
def productMajorant (Cu Cv R : ℝ) (n : ℕ) : ℝ :=
  polyMajorant Cu R n * polyMajorant Cv R n

/-- For unit coefficients and `n=1`, product majorant is `1/(1+R)²`. -/
theorem unit_n1_product (R : ℝ) :
    productMajorant 1 1 R 1 = 1 / (1 + R) ^ 2 := by
  unfold productMajorant polyMajorant
  field_simp

/-- Concrete witness: `R=9` ⇒ product majorant `= 1/100`. -/
theorem witness_R9 :
    productMajorant 1 1 9 1 = (1 : ℝ) / 100 := by
  unfold productMajorant polyMajorant
  norm_num

/-- Concrete witness: `R=99` ⇒ product majorant `= 1/10000`. -/
theorem witness_R99 :
    productMajorant 1 1 99 1 = (1 : ℝ) / 10000 := by
  unfold productMajorant polyMajorant
  norm_num

/-- Witness comparison: product at `R=99` is strictly below product at `R=9`. -/
theorem witness_monotone :
    productMajorant 1 1 99 1 < productMajorant 1 1 9 1 := by
  rw [witness_R9, witness_R99]
  norm_num

/-- AeST ℝ³ Cauchy-data falloff theorem — still open. -/
def aest_R3_falloff_theorem : Prop := False

/-- Asymptotic-flat sufficiency for AeST data — still open. -/
def asymptotic_flat_sufficiency_proved : Prop := False

theorem no_R3 : ¬ aest_R3_falloff_theorem := fun h => nomatch h
theorem no_asymp : ¬ asymptotic_flat_sufficiency_proved := fun h => nomatch h

theorem t111_ledger :
    productMajorant 1 1 9 1 = (1 : ℝ) / 100 ∧
    productMajorant 1 1 99 1 = (1 : ℝ) / 10000 ∧
    productMajorant 1 1 99 1 < productMajorant 1 1 9 1 ∧
    ¬ aest_R3_falloff_theorem ∧
    ¬ asymptotic_flat_sufficiency_proved :=
  ⟨witness_R9, witness_R99, witness_monotone, no_R3, no_asymp⟩

end ResNova.AeSTWeightedFalloffPrototype

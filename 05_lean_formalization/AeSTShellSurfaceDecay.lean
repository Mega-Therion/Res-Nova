import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# T12.1 — 3D shell surface integrand decay prototype

T11.1 sealed the 1D product majorant at rate `n=1`. On ℝ³, the sphere
area factor is `4π R²` (here `fourPi` is a positive placeholder).
Rate-`n=1` product yields
`I₁(R) = fourPi · R²/(1+R)²`, which at `R=1` equals `fourPi/4` (order-one).

Upgrade to product rate `n=2`:
`I₂(R) = fourPi · R²/(1+R)⁴`, with `I₂(0)=0` and `I₂(1)=fourPi/16`.

`0 sorry`. ¬AeST ℝ³ falloff theorem.
-/

noncomputable section

namespace ResNova.AeSTShellSurfaceDecay

/-- Insufficient `n=1` shell integrand. -/
def shellIntegrand_n1 (fourPi R : ℝ) : ℝ :=
  fourPi * R ^ 2 / (1 + R) ^ 2

/-- Sufficient-rate prototype: product rate `n=2`. -/
def shellIntegrand (fourPi R : ℝ) : ℝ :=
  fourPi * R ^ 2 / (1 + R) ^ 4

theorem witness_R0 (fourPi : ℝ) : shellIntegrand fourPi 0 = 0 := by
  unfold shellIntegrand
  norm_num

theorem witness_R1 (fourPi : ℝ) :
    shellIntegrand fourPi 1 = fourPi / 16 := by
  unfold shellIntegrand
  norm_num

theorem n1_at_R1 (fourPi : ℝ) :
    shellIntegrand_n1 fourPi 1 = fourPi / 4 := by
  unfold shellIntegrand_n1
  norm_num

theorem n2_smaller_than_n1_at_R1
    {fourPi : ℝ} (h : 0 < fourPi) :
    shellIntegrand fourPi 1 < shellIntegrand_n1 fourPi 1 := by
  rw [witness_R1, n1_at_R1]
  linarith

def aest_R3_falloff_theorem : Prop := False
theorem no_R3 : ¬ aest_R3_falloff_theorem := fun h => nomatch h

theorem t121_ledger (fourPi : ℝ) :
    shellIntegrand fourPi 0 = 0 ∧
    shellIntegrand fourPi 1 = fourPi / 16 ∧
    shellIntegrand_n1 fourPi 1 = fourPi / 4 ∧
    ¬ aest_R3_falloff_theorem :=
  ⟨witness_R0 fourPi, witness_R1 fourPi, n1_at_R1 fourPi, no_R3⟩

end ResNova.AeSTShellSurfaceDecay

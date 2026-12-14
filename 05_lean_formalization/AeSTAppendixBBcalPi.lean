import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T20.1 — Appendix-B `Bcal_(Π)` closed form `[D]`

Source: BSZ arXiv:2307.15126v3 Appendix B (`AB_coeff`):
`Bcal_(Π) = (1/Ξ) { (8π G̃/√q) C₁ + χ C₂ (A·Dφ) }`
with `C₁ ≡ Π - ((2-K_B)/K_B)(A·Π)`, `C₂ ≡ 2((2-K_B)/K_B)+μ-ν`,
`Ξ = χ²ν - (2((2-K_B)/K_B)+μ)|A|²`.

**Physical ontology (R14):** `Bcal_(Π)` is the coefficient of the
smeared Hamiltonian variation w.r.t. the scalar momentum `Π` — it
drives `φ̇ ≈ N Bcal_(Π) + N^i D_i φ` (77e). Finite-dim ℝ symbols stand
for pointwise scalar charts; ¬PDE on a manifold; ¬live curved tensors.

`0 sorry`. ¬full curved Acal live tensors.
-/

noncomputable section

namespace ResNova.AeSTAppendixBBcalPi

/-- Finite-dim proxy for Appendix-B `Bcal_(Π)`.
`Gt_over_sqrt_q` absorbs `8π G̃/√q`; `Adphi` stands for `A·Dφ`. -/
def Bcal_Pi (Xi Gt_over_sqrt_q C1 chi C2 Adphi : ℝ) : ℝ :=
  (1 / Xi) * (Gt_over_sqrt_q * C1 + chi * C2 * Adphi)

theorem Bcal_Pi_rfl (Xi Gt C1 chi C2 Adphi : ℝ) :
    Bcal_Pi Xi Gt C1 chi C2 Adphi =
      (1 / Xi) * (Gt * C1 + chi * C2 * Adphi) := rfl

/-- Vanishes when `C₁ = 0` and `A·Dφ = 0` (any `Ξ ≠ 0` chart). -/
theorem vanishes_when_C1_Adphi_zero (Xi Gt chi C2 : ℝ) :
    Bcal_Pi Xi Gt 0 chi C2 0 = 0 := by
  unfold Bcal_Pi
  ring

/-- Linear in `C₁` when `A·Dφ = 0`. -/
theorem linear_in_C1_when_Adphi_zero (Xi Gt C1 chi C2 μ : ℝ) :
    Bcal_Pi Xi Gt (μ * C1) chi C2 0 =
      μ * Bcal_Pi Xi Gt C1 chi C2 0 := by
  unfold Bcal_Pi
  ring

/-- Minkowski background §VI: `A=0`, `χ=1`, `Ξ=ν`, `C₁=Π̄`
⇒ `Bcal_(Π) = (8π G̃/√q) Π / ν`. -/
def minkowski_Bcal_Pi (nu Gt_over_sqrt_q PiBar : ℝ) : ℝ :=
  Bcal_Pi nu Gt_over_sqrt_q PiBar 1 0 0

theorem minkowski_reduces (nu Gt PiBar : ℝ) (hnu : nu ≠ 0) :
    minkowski_Bcal_Pi nu Gt PiBar = Gt * PiBar / nu := by
  unfold minkowski_Bcal_Pi Bcal_Pi
  field_simp [hnu]
  ring

/-- `C₁` definition proxy. -/
def C1 (Pi KB_factor A_dot_Pi : ℝ) : ℝ :=
  Pi - KB_factor * A_dot_Pi

theorem C1_when_A_zero (Pi KB_factor : ℝ) :
    C1 Pi KB_factor 0 = Pi := by
  unfold C1
  ring

/-- `C₂` definition proxy. -/
def C2 (KB_factor mu nu : ℝ) : ℝ :=
  2 * KB_factor + mu - nu

def full_curved_Acal_live_tensors : Prop := False
theorem no_full_curved : ¬ full_curved_Acal_live_tensors := fun h => nomatch h

theorem t201_ledger :
    (∀ Xi Gt chi C2, Bcal_Pi Xi Gt 0 chi C2 0 = 0) ∧
    (∀ Xi Gt C1 chi C2 μ,
      Bcal_Pi Xi Gt (μ * C1) chi C2 0 =
        μ * Bcal_Pi Xi Gt C1 chi C2 0) ∧
    (∀ Pi KB, C1 Pi KB 0 = Pi) ∧
    ¬ full_curved_Acal_live_tensors :=
  ⟨vanishes_when_C1_Adphi_zero, linear_in_C1_when_Adphi_zero,
   C1_when_A_zero, no_full_curved⟩

end ResNova.AeSTAppendixBBcalPi

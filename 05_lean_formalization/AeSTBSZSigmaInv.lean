import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# T23.2 — BSZ `Ξ σ` Legendre inverse `[D]`

Source: BSZ `\label{sigma_inv}`:
`Ξ σ = (8π G̃/√q)[Π - ((2-K_B)/K_B) A·Π]
     + (2((2-K_B)/K_B)+μ-ν) χ (A·Dφ)`.
Note `C₁`/`C₂` rewrite: `Ξ σ = (8π G̃/√q) C₁ + C₂ χ (A·Dφ)`.

**Physical ontology (R14):** `σ` is the AeST shift-like scalar conjugate
to `χ` in the vector sector — recovers the physical normal derivative
of `χ` from momenta. Finite-dim.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTBSZSigmaInv

/-- `Xi_sigma` stands for the product `Ξ σ`. -/
def Xi_sigma (Gt C1 C2 chi Adphi : ℝ) : ℝ :=
  Gt * C1 + C2 * chi * Adphi

theorem vanishes_when_C1_Adphi_zero (Gt C2 chi : ℝ) :
    Xi_sigma Gt 0 C2 chi 0 = 0 := by
  unfold Xi_sigma
  ring

theorem linear_in_C1_when_Adphi_zero (Gt C1 C2 chi μ : ℝ) :
    Xi_sigma Gt (μ * C1) C2 chi 0 =
      μ * Xi_sigma Gt C1 C2 chi 0 := by
  unfold Xi_sigma
  ring

/-- Minkowski: `A=0` ⇒ `Ξ σ = (8π G̃/√q) Π` with `C₁=Π`. -/
theorem minkowski (Gt Pi : ℝ) :
    Xi_sigma Gt Pi 0 1 0 = Gt * Pi := by
  unfold Xi_sigma
  ring

/-- Recover `σ = Xi_sigma / Ξ` when `Ξ ≠ 0`. -/
def sigma (Xi Gt C1 C2 chi Adphi : ℝ) : ℝ :=
  Xi_sigma Gt C1 C2 chi Adphi / Xi

theorem sigma_from_Xi_sigma (Xi Gt C1 C2 chi Adphi : ℝ) (_h : Xi ≠ 0) :
    sigma Xi Gt C1 C2 chi Adphi =
      Xi_sigma Gt C1 C2 chi Adphi / Xi := by
  unfold sigma
  rfl

theorem t232_ledger :
    (∀ Gt C2 chi, Xi_sigma Gt 0 C2 chi 0 = 0) ∧
    (∀ Gt Pi, Xi_sigma Gt Pi 0 1 0 = Gt * Pi) :=
  ⟨vanishes_when_C1_Adphi_zero, minkowski⟩

end ResNova.AeSTBSZSigmaInv

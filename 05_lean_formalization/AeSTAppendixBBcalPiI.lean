import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T20.4 — Appendix-B `Bcal_(Π^i)` kinetic / Minkowski reduction `[D]`

Source: BSZ Appendix B:
`Bcal_(Π^i) = - D_i χ - χ ((2-K_B)/K_B) { D_i φ + (1/Ξ) C₂ (A·Dφ) A_i }
  + (8π G̃)/(K_B √q) { Π_i - ((2-K_B)/Ξ) C₁ A_i }`
and `Bcal^i_(Π^j) = -χ δ^i_j`.

**Physical ontology (R14):** `Bcal_(Π^i)` drives the vector evolution
`Ȧ_i ≈ N Bcal_(Π^i) - χ D_i N + …` (77c). On Minkowski (`Dχ=Dφ=A=0`,
`χ=1`) it collapses to the kinetic response `(8π G̃)/(K_B √q) Π_i`.
Finite-dim ℝ charts; derivative symbols are algebraic placeholders.

`0 sorry`. ¬full curved Acal live tensors.
-/

noncomputable section

namespace ResNova.AeSTAppendixBBcalPiI

/-- Finite-dim proxy. `Dchi`/`Dphi` stand for covariant derivatives;
`Gt_over_KB_sqrt_q` absorbs `(8π G̃)/(K_B √q)`; `KB_factor=(2-K_B)/K_B`. -/
def Bcal_Pi_i
    (Dchi chi KB_factor Dphi Xi C2 Adphi A_i Gt_over_KB_sqrt_q Pi_i
      C1 : ℝ) : ℝ :=
  -Dchi
    - chi * KB_factor * (Dphi + (1 / Xi) * C2 * Adphi * A_i)
    + Gt_over_KB_sqrt_q * (Pi_i - ((KB_factor) / Xi) * C1 * A_i)

/-- Minkowski §VI: `Dχ=Dφ=0`, `A=0`, `χ=1` ⇒ `(8π G̃)/(K_B √q) Π_i`. -/
theorem minkowski_reduces
    (KB_factor Xi C2 Gt Pi_i C1 : ℝ) :
    Bcal_Pi_i 0 1 KB_factor 0 Xi C2 0 0 Gt Pi_i C1 =
      Gt * Pi_i := by
  unfold Bcal_Pi_i
  ring

/-- Vanishes when all driving fields vanish. -/
theorem vanishes_at_zero
    (chi KB_factor Xi C2 Gt C1 : ℝ) :
    Bcal_Pi_i 0 chi KB_factor 0 Xi C2 0 0 Gt 0 C1 = 0 := by
  unfold Bcal_Pi_i
  ring

/-- Linear in `Π_i` on the Minkowski chart. -/
theorem minkowski_linear_in_Pi
    (KB_factor Xi C2 Gt Pi_i C1 μ : ℝ) :
    Bcal_Pi_i 0 1 KB_factor 0 Xi C2 0 0 Gt (μ * Pi_i) C1 =
      μ * Bcal_Pi_i 0 1 KB_factor 0 Xi C2 0 0 Gt Pi_i C1 := by
  unfold Bcal_Pi_i
  ring

/-- `Bcal^i_(Π^j) = -χ δ` (diagonal proxy). -/
def Bcal_i_Pi_j_diag (chi : ℝ) : ℝ := -chi
theorem Bcal_i_Pi_j_diag_eq (chi : ℝ) : Bcal_i_Pi_j_diag chi = -chi := rfl
theorem minkowski_diag : Bcal_i_Pi_j_diag 1 = -1 := rfl

def full_curved_Acal_live_tensors : Prop := False
theorem no_full_curved : ¬ full_curved_Acal_live_tensors := fun h => nomatch h

theorem t204_ledger :
    (∀ KB Xi C2 Gt Pi C1,
      Bcal_Pi_i 0 1 KB 0 Xi C2 0 0 Gt Pi C1 = Gt * Pi) ∧
    (∀ chi KB Xi C2 Gt C1,
      Bcal_Pi_i 0 chi KB 0 Xi C2 0 0 Gt 0 C1 = 0) ∧
    Bcal_i_Pi_j_diag 1 = -1 ∧
    ¬ full_curved_Acal_live_tensors :=
  ⟨minkowski_reduces, vanishes_at_zero, minkowski_diag, no_full_curved⟩

end ResNova.AeSTAppendixBBcalPiI

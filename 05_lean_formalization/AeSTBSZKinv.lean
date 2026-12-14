import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T23.1 — BSZ `K^{ij}` Legendre inverse `[D]`

Source: BSZ `\label{K_inv}`:
`K^{ij} = (16π G̃/√q)(Π^{ij} - ½ Π̂ q^{ij})`.

**Physical ontology (R14):** Extrinsic curvature recovered from the
ADM metric momentum — the physical velocity of the spatial metric in
the Hamiltonian formulation. Finite-dim component proxy.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTBSZKinv

def K_ij (Gt_over_sqrt_q Pi_ij PiHat_half_q : ℝ) : ℝ :=
  (16 * Gt_over_sqrt_q) * (Pi_ij - PiHat_half_q)

theorem vanishes_when_tracefree_proj_zero (Gt : ℝ) :
    K_ij Gt 0 0 = 0 := by
  unfold K_ij
  ring

theorem linear_in_Gt (Gt Pi half μ : ℝ) :
    K_ij (μ * Gt) Pi half = μ * K_ij Gt Pi half := by
  unfold K_ij
  ring

/-- When `Π^{ij} = ½ Π̂ q^{ij}` (pure trace), `K=0`. -/
theorem vanishes_on_pure_trace (Gt t : ℝ) :
    K_ij Gt t t = 0 := by
  unfold K_ij
  ring

theorem t231_ledger :
    (∀ Gt, K_ij Gt 0 0 = 0) ∧
    (∀ Gt t, K_ij Gt t t = 0) ∧
    (∀ Gt Pi h μ, K_ij (μ * Gt) Pi h = μ * K_ij Gt Pi h) :=
  ⟨vanishes_when_tracefree_proj_zero, vanishes_on_pure_trace, linear_in_Gt⟩

end ResNova.AeSTBSZKinv

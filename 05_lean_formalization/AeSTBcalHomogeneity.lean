import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T16.1 — `Bcal_(Π^{ij})` homogeneity / scaling `[D]`

T15.1 sealed trace-proportional vanishing. This slice seals that the
finite-dim `Bcal` proxy is **homogeneous of degree 1** in the momentum
chart and **linear** in the Newton factor `Gt_over_sqrt_q`.

`0 sorry`. ¬curved Acal live tensors.
-/

noncomputable section

namespace ResNova.AeSTBcalHomogeneity

def Bcal_Pi_ij_proxy (Gt_over_sqrt_q Pi_ij PiHat q_ij : ℝ) : ℝ :=
  (16 * Gt_over_sqrt_q) * (2 * Pi_ij - PiHat * q_ij)

theorem linear_in_Gt (Gt Pi_ij PiHat q_ij μ : ℝ) :
    Bcal_Pi_ij_proxy (μ * Gt) Pi_ij PiHat q_ij =
      μ * Bcal_Pi_ij_proxy Gt Pi_ij PiHat q_ij := by
  unfold Bcal_Pi_ij_proxy
  ring

theorem homogeneous_degree1_in_momenta (Gt Pi_ij PiHat q_ij μ : ℝ) :
    Bcal_Pi_ij_proxy Gt (μ * Pi_ij) (μ * PiHat) q_ij =
      μ * Bcal_Pi_ij_proxy Gt Pi_ij PiHat q_ij := by
  unfold Bcal_Pi_ij_proxy
  ring

theorem vanishes_at_zero_momenta (Gt q_ij : ℝ) :
    Bcal_Pi_ij_proxy Gt 0 0 q_ij = 0 := by
  unfold Bcal_Pi_ij_proxy
  ring

def full_curved_Acal_live_tensors : Prop := False
theorem no_full_curved : ¬ full_curved_Acal_live_tensors := fun h => nomatch h

theorem t161_ledger :
    (∀ Gt Pi PiHat q μ,
      Bcal_Pi_ij_proxy (μ * Gt) Pi PiHat q =
        μ * Bcal_Pi_ij_proxy Gt Pi PiHat q) ∧
    (∀ Gt Pi PiHat q μ,
      Bcal_Pi_ij_proxy Gt (μ * Pi) (μ * PiHat) q =
        μ * Bcal_Pi_ij_proxy Gt Pi PiHat q) ∧
    (∀ Gt q, Bcal_Pi_ij_proxy Gt 0 0 q = 0) ∧
    ¬ full_curved_Acal_live_tensors :=
  ⟨linear_in_Gt, homogeneous_degree1_in_momenta, vanishes_at_zero_momenta,
   no_full_curved⟩

end ResNova.AeSTBcalHomogeneity

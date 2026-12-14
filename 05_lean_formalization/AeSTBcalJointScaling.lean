import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T17.1 — Joint Bcal scaling `[D]`

Combines T16.1 linearities: simultaneous scale of `Gt` by `μ` and
momenta by `λ` multiplies Bcal by `μ·λ`.

`0 sorry`. ¬curved Acal live tensors.
-/

noncomputable section

namespace ResNova.AeSTBcalJointScaling

def Bcal (Gt Pi PiHat q : ℝ) : ℝ :=
  (16 * Gt) * (2 * Pi - PiHat * q)

theorem joint_scale (Gt Pi PiHat q μ ell : ℝ) :
    Bcal (μ * Gt) (ell * Pi) (ell * PiHat) q =
      (μ * ell) * Bcal Gt Pi PiHat q := by
  unfold Bcal
  ring

theorem joint_scale_zero_mom (Gt q μ ell : ℝ) :
    Bcal (μ * Gt) (ell * 0) (ell * 0) q = 0 := by
  unfold Bcal
  ring

def full_curved_Acal_live : Prop := False
theorem no_full : ¬ full_curved_Acal_live := fun h => nomatch h

theorem t171_ledger :
    (∀ Gt Pi Ph q μ ell,
      Bcal (μ * Gt) (ell * Pi) (ell * Ph) q = (μ * ell) * Bcal Gt Pi Ph q) ∧
    ¬ full_curved_Acal_live :=
  ⟨joint_scale, no_full⟩

end ResNova.AeSTBcalJointScaling

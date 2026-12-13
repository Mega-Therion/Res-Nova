import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T28.1 — FLRW (77f) specialization `[D]`

On FLRW with `N^i=0`: `Π̇ ≈ D_i(-N Acal^i_(φ))`. Finite-dim proxy:
`Π̇ = -N · Acal_i_phi`. Using T20.3 pure-kinetic piece when vector/
gradient remainder vanishes: `Acal_i_phi = KB_factor · χ · Π^i`.

**Physical ontology (R14):** Scalar-momentum response to the AeST
kinetic flux density on an FLRW slice with no shift — isotropic
conservation current without live curved Div.

`0 sorry`. ¬live curved `Acal^i_(φ)`. ¬manifold Div.
-/

noncomputable section

namespace ResNova.AeSTFLRW77fSpecialization

/-- Pure kinetic `Acal^i_(φ)` when `A=Dφ=B=0`. -/
def Acal_i_phi_kin (KB_factor chi Pi_i : ℝ) : ℝ :=
  KB_factor * chi * Pi_i

/-- FLRW / no-shift (77f) proxy: `Π̇ = -N · Acal_i_phi`. -/
def Pidot (N Acal : ℝ) : ℝ := -N * Acal

theorem flrw_rhs (N KB chi Pi : ℝ) :
    Pidot N (Acal_i_phi_kin KB chi Pi) =
      -N * Acal_i_phi_kin KB chi Pi := rfl

theorem vanishes_when_Pi_zero (N KB chi : ℝ) :
    Pidot N (Acal_i_phi_kin KB chi 0) = 0 := by
  unfold Pidot Acal_i_phi_kin
  ring

/-- Minkowski scalar-vector vacuum: `Π^i=0` ⇒ freeze for any N. -/
theorem minkowski_scalar_mom_freezes (N KB chi : ℝ) :
    Pidot N (Acal_i_phi_kin KB chi 0) = 0 :=
  vanishes_when_Pi_zero N KB chi

/-- Linear response in `Π^i`. -/
theorem linear_in_Pi (N KB chi Pi μ : ℝ) :
    Pidot N (Acal_i_phi_kin KB chi (μ * Pi)) =
      μ * Pidot N (Acal_i_phi_kin KB chi Pi) := by
  unfold Pidot Acal_i_phi_kin
  ring

def curved_Acal_live : Prop := False
def manifold_Div : Prop := False
theorem no_curved : ¬ curved_Acal_live := fun h => nomatch h
theorem no_Div : ¬ manifold_Div := fun h => nomatch h

theorem t281_ledger :
    (∀ N KB chi, Pidot N (Acal_i_phi_kin KB chi 0) = 0) ∧
    ¬ curved_Acal_live ∧ ¬ manifold_Div :=
  ⟨vanishes_when_Pi_zero, no_curved, no_Div⟩

end ResNova.AeSTFLRW77fSpecialization

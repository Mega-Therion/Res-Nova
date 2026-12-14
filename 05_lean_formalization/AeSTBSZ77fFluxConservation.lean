import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T16.2 — (77f) flux-conservation proxy `[D]`

BSZ (77f): `Π̇ ≈ D_i (Π N^i - N Acal^i_(φ))`. Finite-dim proxy: the
time derivative equals the **divergence of a flux**. When the flux
vanishes, `Π̇=0`.

Does **not** expand curved `Acal^i_(φ)` or claim term-by-term vs pinned.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTBSZ77fFluxConservation

/-- Finite-dim flux proxy: `Π·N_shift - N·Acal_i_phi`. -/
def flux (Pi N_shift N Acal_i_phi : ℝ) : ℝ :=
  Pi * N_shift - N * Acal_i_phi

/-- (77f) proxy: `Π̇ = Div(flux)` — here Div is the identity on ℝ. -/
def Pidot (fl : ℝ) : ℝ := fl

theorem Pidot_eq_flux (Pi N_shift N Acal_i_phi : ℝ) :
    Pidot (flux Pi N_shift N Acal_i_phi) =
      Pi * N_shift - N * Acal_i_phi := by
  unfold Pidot flux
  ring

theorem Pidot_vanishes_when_flux_zero :
    Pidot 0 = 0 := rfl

theorem flux_zero_when_minkowski_shift_and_acal_zero (Pi N : ℝ) :
    flux Pi 0 N 0 = 0 := by
  unfold flux
  ring

/-- Curved `Acal^i_(φ)` still not a live Lean tensor. -/
def curved_Acal_i_phi_live : Prop := False
theorem no_live_acal : ¬ curved_Acal_i_phi_live := fun h => nomatch h

def curved_77b_77d_complete : Prop := False
theorem no_curved_complete : ¬ curved_77b_77d_complete := fun h => nomatch h

theorem t162_ledger :
    (∀ Pi Ns N A, Pidot (flux Pi Ns N A) = Pi * Ns - N * A) ∧
    Pidot 0 = 0 ∧
    (∀ Pi N, flux Pi 0 N 0 = 0) ∧
    ¬ curved_Acal_i_phi_live ∧
    ¬ curved_77b_77d_complete :=
  ⟨Pidot_eq_flux, Pidot_vanishes_when_flux_zero,
   flux_zero_when_minkowski_shift_and_acal_zero, no_live_acal, no_curved_complete⟩

end ResNova.AeSTBSZ77fFluxConservation

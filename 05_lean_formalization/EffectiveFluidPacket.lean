import Mathlib.Data.Real.Basic
import Mathlib.Tactic

/-!
# H5 — Effective fluid packet (AeST Q⁴ radiation tracker)

## Method

Constitutive potential `F(0,Q) = −c Q⁴` is an input of the surviving
cosmological branch (`Q4_PR226_running_lam_with_CDM`). Algebraic
consequences are theorems. Physics leftovers are predictions.

## Constitutive input

* Quartic tracker: `F = −c Q⁴` with `c > 0`, `Q ≠ 0`.

## Theorems (`0 sorry`)

* Energy density `ρ = F − Q ∂F/∂Q = 3 c Q⁴`.
* Pressure `P = −F = c Q⁴`.
* Equation of state `w = P/ρ = 1/3`.
* Sound speed proxy `cₛ² = (∂F/∂Q) / (Q ∂²F/∂Q²) = 1/3`.
* Continuity scaling: `d ln ρ / d ln a = −3(1+w) = −4` ⇒ `ρ ∝ a⁻⁴`.

## Predictions (not derived here)

* P1: joint CMB+BAO fits still require a free cold component `ω_cdm`
  (CDM remains in the fit; not fixed by Q⁴ algebra).
* P2: `ε_Q` / `ΔN_eff` is a free positive range, constant in time under
  the tracker, not a unique derived number.
* P3: linear anisotropic stress vanishing `Π = 0` / `E_{h_T} ≡ 0` is
  the bridge that equates the tracker to a CLASS `idr` fluid; the
  measured transfer mismatch ≤ ~1.28% is an empirical residual, not a
  theorem of this packet.

## Non-claims

* Does not re-run Planck/`CLASS` likelihoods.
* Does not derive MOND/galactic screening from Q⁴.
-/

namespace ResNova.EffectiveFluidPacket

noncomputable section

/-- Potential for the quartic radiation tracker. -/
def F (c Q : ℝ) : ℝ := -c * Q ^ 4

/-- Energy density `ρ = F − Q F_Q`. -/
def rho (c Q : ℝ) : ℝ :=
  let FQ := - (4 : ℝ) * c * Q ^ 3
  F c Q - Q * FQ

/-- Pressure `P = −F`. -/
def pressure (c Q : ℝ) : ℝ := - F c Q

/-- Equation of state. -/
def w (c Q : ℝ) : ℝ := pressure c Q / rho c Q

/-- IR sound-speed proxy `F_Q / (Q F_QQ)`. -/
def cs2 (c Q : ℝ) : ℝ :=
  let FQ := - (4 : ℝ) * c * Q ^ 3
  let FQQ := - (12 : ℝ) * c * Q ^ 2
  FQ / (Q * FQQ)

theorem rho_closed (c Q : ℝ) : rho c Q = 3 * c * Q ^ 4 := by
  unfold rho F
  ring

theorem pressure_closed (c Q : ℝ) : pressure c Q = c * Q ^ 4 := by
  unfold pressure F
  ring

theorem w_one_third (c Q : ℝ) (hc : c ≠ 0) (hQ : Q ≠ 0) :
    w c Q = 1 / 3 := by
  unfold w
  rw [pressure_closed, rho_closed]
  field_simp
  ring

theorem cs2_one_third (c Q : ℝ) (hc : c ≠ 0) (hQ : Q ≠ 0) :
    cs2 c Q = 1 / 3 := by
  unfold cs2
  field_simp
  ring

/-- Continuity exponent `−3(1+w)` at `w=1/3`. -/
theorem continuity_exponent_radiation :
    (-3 : ℝ) * (1 + 1 / 3) = -4 := by
  norm_num

/-- Tracker scaling: if `Q̄ ∝ a⁻¹` then `ρ ∝ a⁻⁴`. -/
theorem rho_scales_as_a_inv4 (c C a : ℝ) :
    rho c (C / a) = 3 * c * C ^ 4 / a ^ 4 := by
  rw [rho_closed]
  field_simp
  ring

end
end ResNova.EffectiveFluidPacket

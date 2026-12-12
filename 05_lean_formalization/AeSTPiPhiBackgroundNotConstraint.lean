import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# T7.4 — `Π = 0` is a background value, not a primary constraint (Bridge 001G §4)

At the homogeneous endpoint `A_i = 0`, `D_i φ = 0`, the reduced scalar momentum is
`Π = c · 2 K₂ (σ − Q₀)` with `c = √q / (8π G̃)`. Hence:

* `∂Π/∂σ|_end = c · 2 K₂ ≠ 0` whenever `c K₂ ≠ 0`;
* `Π = 0 ↔ σ = Q₀` on that chart — the background value, not an independent
  primary / endpoint-stratum constraint.

The frozen-ν partial map (T7.3 / Bridge 001F) has vanishing σσ entry and must not
be read as the physical Legendre Hessian. Reduced `M_σσ = 2 K₂` is the physical
factor (see `AeSTFixedAuxVsReducedHessian.lean`).

`0 sorry`. No functional Dirac algorithm claimed.
-/

noncomputable section

namespace ResNova.AeSTPiPhiBackgroundNotConstraint

/-- Reduced endpoint `σ`-block of the velocity Hessian: `2 K₂` (T7.3 / Bridge 001H). -/
def reducedM_sigma_sigma (K2 : ℝ) : ℝ := 2 * K2

/-- Frozen-ν endpoint σσ entry (incorrect physical reading): `0`. -/
def frozen_sigma_sigma : ℝ := 0

/-- Reduced endpoint scalar momentum: `Π = c · 2 K₂ (σ − Q₀)`. -/
def Pi_end (c K2 Q0 sigma : ℝ) : ℝ :=
  c * (2 * K2) * (sigma - Q0)

/-- Velocity Jacobian entry `∂Π/∂σ` at the endpoint. -/
def dPi_dsigma_end (c K2 : ℝ) : ℝ :=
  c * (2 * K2)

theorem dPi_dsigma_end_eq (c K2 : ℝ) :
    dPi_dsigma_end c K2 = c * reducedM_sigma_sigma K2 := by
  unfold dPi_dsigma_end reducedM_sigma_sigma
  ring

theorem dPi_dsigma_end_ne_zero {c K2 : ℝ}
    (hc : c ≠ 0) (hK : K2 ≠ 0) :
    dPi_dsigma_end c K2 ≠ 0 := by
  unfold dPi_dsigma_end
  exact mul_ne_zero hc (mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) hK)

/-- Background: `σ = Q₀` implies `Π = 0`. -/
theorem Pi_end_at_background (c K2 Q0 : ℝ) :
    Pi_end c K2 Q0 Q0 = 0 := by
  unfold Pi_end
  ring

/-- Conversely: if `c · 2 K₂ ≠ 0`, then `Π = 0` forces `σ = Q₀`. -/
theorem Pi_end_zero_iff_background {c K2 Q0 sigma : ℝ}
    (hc : c ≠ 0) (hK : K2 ≠ 0) :
    Pi_end c K2 Q0 sigma = 0 ↔ sigma = Q0 := by
  unfold Pi_end
  constructor
  · intro h
    have hfac : c * (2 * K2) ≠ 0 :=
      mul_ne_zero hc (mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) hK)
    have hdiff : sigma - Q0 = 0 :=
      (mul_eq_zero.mp h).resolve_left hfac
    linarith
  · intro h
    rw [h]
    ring

/-- `Π = 0` selects the background, not a constraint leaf independent of the
reduced Legendre chart. -/
theorem Pi_zero_is_background_value {c K2 Q0 sigma : ℝ}
    (hc : c ≠ 0) (hK : K2 ≠ 0) (hPi : Pi_end c K2 Q0 sigma = 0) :
    sigma = Q0 :=
  (Pi_end_zero_iff_background hc hK).mp hPi

/-- Physical `∂Π/∂σ` is not the frozen-ν zero. -/
theorem physical_dPi_ne_frozen_sigma_sigma {c K2 : ℝ}
    (hc : c ≠ 0) (hK : K2 ≠ 0) :
    dPi_dsigma_end c K2 ≠ c * frozen_sigma_sigma := by
  unfold frozen_sigma_sigma
  rw [mul_zero]
  exact dPi_dsigma_end_ne_zero hc hK

end ResNova.AeSTPiPhiBackgroundNotConstraint

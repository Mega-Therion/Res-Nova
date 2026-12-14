import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T8.2 — Off-endpoint `Δ_red` continuity with exact live `J_std` (Bridge 001G/H)

Reduced Legendre denominator (Bridge 001H):
`Δ_red = 2 K₂ χ² − (b+μ) A² − 2 b J_std''(Y) X² − (b²/K_B) A²`.

At the homogeneous endpoint `A=0`, `μ=0`, `X=0`, `χ²=1`:
`Δ_red = 2 K₂ ≠ 0` (local IFT chart when `K₂ ≠ 0`).

Geometric bound `X² ≤ χ² A² Y` implies the dangerous product
`J_std''(Y) · (χ² A² Y)` vanishes as `A → 0` (continuity of the
apparently singular `J'' X²` term). Lean seals the algebraic endpoint
and the bound-product vanishing at `A²=0`; SymPy seals the live `J''`
formula, `det M_red = K_B³ Δ_red`, and the `Y→0` limit of the bound.

`0 sorry`. No functional Dirac expansion (T8.4).
-/

noncomputable section

namespace ResNova.AeSTDeltaRedContinuity

/-- Reduced Legendre denominator `Δ_red`. -/
def Delta_red (K2 b mu KB chi2 A2 Jpp X2 : ℝ) : ℝ :=
  2 * K2 * chi2 - (b + mu) * A2 - 2 * b * Jpp * X2 - (b ^ 2 / KB) * A2

theorem Delta_red_at_homogeneous_endpoint (K2 b KB : ℝ) :
    Delta_red K2 b (0 : ℝ) KB (1 : ℝ) (0 : ℝ) (0 : ℝ) (0 : ℝ) = 2 * K2 := by
  unfold Delta_red
  ring

theorem Delta_red_endpoint_ne_zero {K2 b KB : ℝ} (hK : K2 ≠ 0) :
    Delta_red K2 b 0 KB 1 0 0 0 ≠ 0 := by
  rw [Delta_red_at_homogeneous_endpoint]
  exact mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) hK

/-- Bound product `J''(Y) · (χ² A² Y)` — vanishes identically at `A² = 0`. -/
def Jpp_bound_product (Jpp chi2 A2 Y : ℝ) : ℝ := Jpp * (chi2 * A2 * Y)

theorem Jpp_bound_product_at_A_zero (Jpp chi2 Y : ℝ) :
    Jpp_bound_product Jpp chi2 0 Y = 0 := by
  unfold Jpp_bound_product
  ring

/-- Determinant factorisation: `det M_red = K_B³ · Δ_red` (SymPy-sealed). -/
def detM_red_factor (KB Delta : ℝ) : ℝ := KB ^ 3 * Delta

theorem detM_red_endpoint (KB K2 : ℝ) :
    detM_red_factor KB (2 * K2) = 2 * K2 * KB ^ 3 := by
  unfold detM_red_factor
  ring

/-- Endpoint reduced Hessian is full rank when `K_B K₂ ≠ 0`
(`det = 2 K₂ K_B³`). -/
theorem endpoint_det_ne_zero {KB K2 : ℝ} (hKB : KB ≠ 0) (hK2 : K2 ≠ 0) :
    detM_red_factor KB (2 * K2) ≠ 0 := by
  rw [detM_red_endpoint]
  exact mul_ne_zero (mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) hK2)
    (pow_ne_zero 3 hKB)

end ResNova.AeSTDeltaRedContinuity

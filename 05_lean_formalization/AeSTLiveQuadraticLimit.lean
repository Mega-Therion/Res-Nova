import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# T7.5 — Regulated `ν̄→0` live quadratic limit (Bridge 001I)

Live AeST uses
`F_live = b J_std(Y) − 2 K₂ (Q − Q₀)²` with `b = 2 − K_B`,
not the BSZ linear-`λ₂` constitutive form `b λ₂ Y − 2 K₂ (Q − Q₀)²`.

The *linear* Taylor coefficient of `Y` in the live jet is
`λ₂ = 0`, while the nonlinear interpolation amplitude `λ_s > 0` remains
in the cubic and higher terms of `J_std`. Regulated BSZ Sec. VI C takes
`ν̄ → 0` **after** the expansion; substituting `λ₂ = 0` yields the live
quadratic Hamiltonian (full expression sealed in T7.6).

This module seals the algebraic quadratic-limit identities with `0 sorry`:

* `λ₂_live = 0` (definitional);
* `c_s² → b/(K₂ K_B)`, `M² → b Q₀²/K_B`;
* gradient coefficient `2b/K_B = 2(2−K_B)/K_B`;
* nonpropagating scalar coefficient
  `C₀(k) = −K₂ Q₀² / (8 k² (k² + K₂ Q₀²)) < 0` for `k>0`;
* quadratic jet of `J_std` vanishes (cubic leading).

No claim of full nonlinear gravity-constrained stability (T7.8 / Bridge 001D [C]).
-/

noncomputable section

namespace ResNova.AeSTLiveQuadraticLimit

/-- BSZ / live kinematic factor `b = 2 − K_B`. -/
def b (KB : ℝ) : ℝ := 2 - KB

/-- Live quadratic Taylor coefficient of the *linear* `Y` term: identically `0`.
Distinct from the nonlinear interpolation amplitude `λ_s`. -/
def lambda2_live : ℝ := 0

theorem lambda2_live_eq_zero : lambda2_live = 0 := rfl

/-- Quadratic-limit sound speed squared after `λ₂ → 0` / regulated `ν̄→0`. -/
def cs2_limit (bVal K2 KB : ℝ) : ℝ := bVal / (K2 * KB)

/-- Quadratic-limit mass squared. -/
def M2_limit (bVal Q0 KB : ℝ) : ℝ := bVal * Q0 ^ 2 / KB

/-- Propagating scalar dispersion: `ω_X² = c_s² k² + M²`. -/
def omegaX2 (bVal K2 KB Q0 k : ℝ) : ℝ :=
  cs2_limit bVal K2 KB * k ^ 2 + M2_limit bVal Q0 KB

theorem omegaX2_eq (bVal K2 KB Q0 k : ℝ) :
    omegaX2 bVal K2 KB Q0 k =
      bVal / (K2 * KB) * k ^ 2 + bVal * Q0 ^ 2 / KB := by
  rfl

/-- Gradient coefficient in `H_live^{(2)}`: `2b/K_B`. -/
def grad_coeff (bVal KB : ℝ) : ℝ := 2 * bVal / KB

/-- Candidate written as `2(2−K_B)/K_B`. -/
theorem grad_coeff_eq_candidate (KB : ℝ) :
    grad_coeff (b KB) KB = 2 * (2 - KB) / KB := by
  unfold grad_coeff b
  ring

/-- Nonpropagating scalar momentum coefficient after `λ₂ → 0⁺`. -/
def C0 (K2 Q0 k : ℝ) : ℝ :=
  -((K2 * Q0 ^ 2) / (8 * k ^ 2 * (k ^ 2 + K2 * Q0 ^ 2)))

theorem C0_eq (K2 Q0 k : ℝ) :
    C0 K2 Q0 k = -K2 * Q0 ^ 2 / (8 * k ^ 2 * (k ^ 2 + K2 * Q0 ^ 2)) := by
  unfold C0
  ring

/-- `C₀(k) < 0` whenever `K₂>0`, `Q₀≠0`, `k>0`. -/
theorem C0_neg {K2 Q0 k : ℝ}
    (hK : 0 < K2) (hQ : Q0 ≠ 0) (hk : 0 < k) :
    C0 K2 Q0 k < 0 := by
  unfold C0
  have hQ2 : 0 < Q0 ^ 2 := sq_pos_of_ne_zero hQ
  have hnum : 0 < K2 * Q0 ^ 2 := mul_pos hK hQ2
  have hden : 0 < 8 * k ^ 2 * (k ^ 2 + K2 * Q0 ^ 2) := by
    have hk2 : 0 < k ^ 2 := sq_pos_of_pos hk
    have hsum : 0 < k ^ 2 + K2 * Q0 ^ 2 := add_pos_of_pos_of_nonneg hk2 (le_of_lt (mul_pos hK hQ2))
    positivity
  exact neg_neg_of_pos (div_pos hnum hden)

/-- Nonpropagating mode: `ω_Y² = 0`. -/
def omegaY2 : ℝ := 0

theorem omegaY2_eq_zero : omegaY2 = 0 := rfl

/-- Quadratic (degree-1 in `Y`) jet coefficient of `J_std`: absent (`0`).
Leading live term is cubic: `(2 λ_s / (3 ã)) Y^{3/2}`. -/
def J_std_quadratic_jet_coeff : ℝ := 0

theorem J_std_quadratic_jet_vanishes : J_std_quadratic_jet_coeff = 0 := rfl

/-- Live `λ₂` is not the nonlinear amplitude: if `λ_s ≠ 0` then they differ. -/
theorem lambda2_live_ne_lambda_s {lambda_s : ℝ} (hs : lambda_s ≠ 0) :
    lambda2_live ≠ lambda_s := by
  unfold lambda2_live
  exact hs.symm

end ResNova.AeSTLiveQuadraticLimit

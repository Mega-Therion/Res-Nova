import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum
import AeSTHamiltonianLegendre

/-!
# T7.3 — Fixed-auxiliary Hessian ≠ physical reduced Hessian (Bridge 001G)

Bridge 001G correction: evaluating the velocity Jacobian while holding `ν` fixed
at the homogeneous live endpoint yields a rank-deficient map (σσ entry `0`). That
is **not** the physical reduced Legendre Hessian. After eliminating `ν` via its
algebraic equation, the Schur complement is `4 K₂` and the reduced endpoint
matter block is `diag(K_B, K_B, K_B, 2 K₂)` with determinant `2 K₂ K_B³`.

This module formalizes those finite-dimensional algebraic identities with
`0 sorry`. It does not claim functional ADM brackets or global stability.

Refs: Bridge 001G; issue #316; T7.2a/T7.2b receipts.
-/

noncomputable section

namespace ResNova.AeSTFixedAuxVsReducedHessian

open ResNova.AeSTHamiltonianLegendre

/-! ## 1. Frozen-ν endpoint velocity Jacobian (incorrect physical reading) -/

/-- Frozen-ν 2×2 velocity Jacobian in `(E_∥, σ)` at the homogeneous endpoint
`A=0`, `μ=ν=0`: `diag(K_B, 0)` (Bridge 001 / 001F). -/
def frozenEndpointM (KB : ℝ) : Fin 2 → Fin 2 → ℝ
  | 0, 0 => KB
  | 0, 1 => 0
  | 1, 0 => 0
  | 1, 1 => 0

theorem frozen_endpoint_sigma_sigma (KB : ℝ) : frozenEndpointM KB 1 1 = 0 := rfl

theorem frozen_endpoint_det (KB : ℝ) :
    frozenEndpointM KB 0 0 * frozenEndpointM KB 1 1
      - frozenEndpointM KB 0 1 * frozenEndpointM KB 1 0 = 0 := by
  simp [frozenEndpointM]

/-! ## 2. Coupled `(σ, ν)` auxiliary Hessian at the endpoint -/

/-- Auxiliary Lagrangian piece `L(σ,ν) = ν σ² - U_ν(ν)` (homogeneous `Q=σ`). -/
def L_aux (K2 Q0 sigma nu : ℝ) : ℝ :=
  nu * sigma ^ 2 - U_nu K2 Q0 nu

/-- Second mixed / pure derivatives of `L_aux` (exact rational expressions).
`L_σσ = 2 ν`, `L_σν = 2 σ`, `L_νν = - ∂²U_ν/∂ν²`. -/
def L_ss (nu : ℝ) : ℝ := 2 * nu
def L_sn (sigma : ℝ) : ℝ := 2 * sigma
def L_nn (K2 Q0 nu : ℝ) : ℝ := -d2U_dnu2_expr K2 Q0 nu

theorem coupled_hess_endpoint_ss : L_ss (0 : ℝ) = 0 := by
  simp [L_ss]

theorem coupled_hess_endpoint_sn (Q0 : ℝ) :
    L_sn Q0 = 2 * Q0 := by
  simp [L_sn]

theorem coupled_hess_endpoint_nn {K2 Q0 : ℝ} (hK : K2 ≠ 0) :
    L_nn K2 Q0 0 = -(Q0 ^ 2 / K2) := by
  unfold L_nn d2U_dnu2_expr
  have h1 : (1 : ℝ) - (0 : ℝ) / (2 * K2) = 1 := by ring
  rw [h1, one_pow]
  field_simp

/-- Determinant of the coupled `(σ,ν)` Hessian at the endpoint: `-4 Q₀²`. -/
theorem coupled_hess_endpoint_det {K2 Q0 : ℝ} (hK : K2 ≠ 0) :
    L_ss 0 * L_nn K2 Q0 0 - L_sn Q0 * L_sn Q0 = -4 * Q0 ^ 2 := by
  rw [coupled_hess_endpoint_ss, coupled_hess_endpoint_sn, coupled_hess_endpoint_nn hK]
  ring

theorem coupled_hess_endpoint_det_ne_zero {K2 Q0 : ℝ}
    (hK : K2 ≠ 0) (hQ : Q0 ≠ 0) :
    L_ss 0 * L_nn K2 Q0 0 - L_sn Q0 * L_sn Q0 ≠ 0 := by
  rw [coupled_hess_endpoint_det hK]
  exact mul_ne_zero (by norm_num : (-4 : ℝ) ≠ 0) (pow_ne_zero 2 hQ)

/-! ## 3. Schur complement after eliminating `ν` -/

/-- Schur complement of the `ν`-block: `L_σσ - L_σν² / L_νν`.
At the endpoint this equals `4 K₂` (Bridge 001G). -/
def schurSigma (K2 Q0 sigma nu : ℝ) : ℝ :=
  L_ss nu - L_sn sigma ^ 2 / L_nn K2 Q0 nu

theorem schur_complement_endpoint {K2 Q0 : ℝ}
    (hK : K2 ≠ 0) (hQ : Q0 ≠ 0) :
    schurSigma K2 Q0 Q0 0 = 4 * K2 := by
  unfold schurSigma
  rw [coupled_hess_endpoint_ss, coupled_hess_endpoint_sn, coupled_hess_endpoint_nn hK]
  -- 0 - (2 Q0)² / (-Q0²/K2) = 4 K2
  have hden : Q0 ^ 2 / K2 ≠ 0 := div_ne_zero (pow_ne_zero 2 hQ) hK
  field_simp
  ring

/-! ## 4. Reduced endpoint matter Hessian (physical) -/

/-- Reduced endpoint velocity Hessian diagonal entry for `σ`: `2 K₂`
(= `∂(Π/c)/∂σ` at the endpoint; T7.2a / Bridge 001H). -/
def reducedM_sigma_sigma (K2 : ℝ) : ℝ := 2 * K2

/-- Frozen σσ entry (`0`) differs from the physical reduced σσ entry (`2 K₂`). -/
theorem frozen_ne_reduced_sigma_sigma {K2 : ℝ} (hK : K2 ≠ 0) :
    (0 : ℝ) ≠ reducedM_sigma_sigma K2 := by
  unfold reducedM_sigma_sigma
  exact (mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) hK).symm

theorem frozen_endpoint_ne_reduced {KB K2 : ℝ} (hK : K2 ≠ 0) :
    frozenEndpointM KB 1 1 ≠ reducedM_sigma_sigma K2 := by
  rw [frozen_endpoint_sigma_sigma]
  exact frozen_ne_reduced_sigma_sigma hK

/-- Determinant of `diag(K_B, K_B, K_B, 2 K₂)`. -/
def detM_red_end (KB K2 : ℝ) : ℝ := KB ^ 3 * (2 * K2)

theorem det_M_red_end_eq (KB K2 : ℝ) :
    detM_red_end KB K2 = 2 * K2 * KB ^ 3 := by
  unfold detM_red_end
  ring

theorem det_M_red_end_ne_zero {KB K2 : ℝ}
    (hKB : KB ≠ 0) (hK2 : K2 ≠ 0) :
    detM_red_end KB K2 ≠ 0 := by
  rw [det_M_red_end_eq]
  exact mul_ne_zero (mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) hK2) (pow_ne_zero 3 hKB)

/-! ## 5. Bridge: on-shell auxiliary kinetic equals reduced `2 K₂ (Q−Q₀)²` -/

/-- Rearrangement of `U_nu_legendre_identity`: after eliminating `ν`,
`ν Q(ν)² − U_ν(ν) = 2 K₂ (Q(ν) − Q₀)²`. -/
theorem nu_Q_sq_minus_U_eq_reduced {K2 Q0 nu : ℝ}
    (hK : K2 ≠ 0) (hden : 2 * K2 - nu ≠ 0) :
    nu * (qOfNu K2 Q0 nu) ^ 2 - U_nu K2 Q0 nu =
      2 * K2 * (qOfNu K2 Q0 nu - Q0) ^ 2 := by
  have h := U_nu_legendre_identity (K2 := K2) (Q0 := Q0) (nu := nu) hK hden
  linarith

/-- Second `σ`-derivative of the reduced kinetic `2 K₂ (σ − Q₀)²` is `4 K₂`,
matching the Schur complement. -/
theorem reduced_kinetic_second_deriv (K2 : ℝ) :
    (2 : ℝ) * (2 * K2) = 4 * K2 := by
  ring

theorem schur_eq_reduced_kinetic_second_deriv {K2 Q0 : ℝ}
    (hK : K2 ≠ 0) (hQ : Q0 ≠ 0) :
    schurSigma K2 Q0 Q0 0 = 4 * K2 :=
  schur_complement_endpoint hK hQ

end ResNova.AeSTFixedAuxVsReducedHessian

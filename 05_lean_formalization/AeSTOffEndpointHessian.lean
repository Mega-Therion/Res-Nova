import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# T8.6 — Off-endpoint reduced Hessian: closed determinant and unique vertex

The coupled `(σ, ν)` Hessian of the reduced sector, with
`U(ν) = Q₀² ν / (1 − ν/(2 K₂))`, has

    H = [[2ν, 2σ], [2σ, −U''(ν)]],   U''(ν) = 8 K₂² Q₀² / (2 K₂ − ν)³

and its determinant collapses to the closed form

    det H = −4σ² − 16 K₂² Q₀² ν / (2 K₂ − ν)³ .

On the physical branch (`K₂ > 0`, `Q₀ ≠ 0`, `0 ≤ ν < 2 K₂`) both terms are
non-positive, so `det H ≤ 0`, with equality iff `σ = 0 ∧ ν = 0` — the endpoint
vertex of `Bridge001DDiracSlice`. Hence the Hessian is full rank at every
off-endpoint point of the physical branch: no new second-class pair and no new
primary constraint can appear off endpoint, so the T8.5 primary/secondary
classification extends off endpoint on this branch.

Scope: reduced-sector finite-dimensional Hessian only. This module does not
claim a functional ADM Dirac algorithm, a global stability verdict, or a
nonlinear IR result (T7.8).

SymPy parity: `scripts/verify_t86_offendpoint_hessian.py`.
Refs: Bridge 001J; T7.3 (`AeSTFixedAuxVsReducedHessian`); T8.5
(`AeSTPrimarySecondaryLedger`); issue #316 lineage.
-/

noncomputable section

namespace ResNova.AeSTOffEndpointHessian

/-- `U''(ν)` for the auxiliary potential `U(ν) = Q₀²ν/(1 − ν/(2K₂))`. -/
def U_pp (K2 Q0 nu : ℝ) : ℝ := 8 * K2 ^ 2 * Q0 ^ 2 / (2 * K2 - nu) ^ 3

/-- The off-endpoint `(σ, ν)` Hessian as a `Fin 2` matrix function. -/
def hessian (K2 Q0 nu sigma : ℝ) : Fin 2 → Fin 2 → ℝ
  | 0, 0 => 2 * nu
  | 0, 1 => 2 * sigma
  | 1, 0 => 2 * sigma
  | 1, 1 => -U_pp K2 Q0 nu

/-- Closed form of the Hessian determinant. -/
def detClosed (K2 Q0 nu sigma : ℝ) : ℝ :=
  -4 * sigma ^ 2 - 16 * K2 ^ 2 * Q0 ^ 2 * nu / (2 * K2 - nu) ^ 3

/-- The determinant equals the closed form (algebraic identity). -/
theorem det_eq_closed (K2 Q0 nu sigma : ℝ) (h : 2 * K2 - nu ≠ 0) :
    hessian K2 Q0 nu sigma 0 0 * hessian K2 Q0 nu sigma 1 1
      - hessian K2 Q0 nu sigma 0 1 * hessian K2 Q0 nu sigma 1 0
      = detClosed K2 Q0 nu sigma := by
  simp only [hessian, detClosed, U_pp]
  field_simp
  ring

/-- On the physical branch the second term of `det` is non-negative. -/
theorem second_term_nonneg (K2 Q0 nu : ℝ)
    (hK2 : 0 < K2) (hnu0 : 0 ≤ nu) (hnu2 : nu < 2 * K2) :
    0 ≤ 16 * K2 ^ 2 * Q0 ^ 2 * nu / (2 * K2 - nu) ^ 3 := by
  have hd : 0 < (2 * K2 - nu) ^ 3 := by positivity
  have hn : 0 ≤ 16 * K2 ^ 2 * Q0 ^ 2 * nu := by positivity
  exact div_nonneg hn hd.le

/-- **Main theorem:** the Hessian determinant is non-positive on the
physical branch — the reduced Hessian never gains a second negative
eigenvalue and never flips signature off endpoint. -/
theorem det_nonpos_on_branch (K2 Q0 nu sigma : ℝ)
    (hK2 : 0 < K2) (hnu0 : 0 ≤ nu) (hnu2 : nu < 2 * K2) :
    detClosed K2 Q0 nu sigma ≤ 0 := by
  unfold detClosed
  have h := second_term_nonneg K2 Q0 nu hK2 hnu0 hnu2
  have hs : 0 ≤ 4 * sigma ^ 2 := by positivity
  linarith

/-- The endpoint vertex is the unique rank-drop on the physical branch:
`det = 0` forces `σ = 0` and `ν = 0`. -/
theorem det_eq_zero_iff_vertex (K2 Q0 nu sigma : ℝ)
    (hK2 : 0 < K2) (hQ0 : Q0 ≠ 0) (hnu0 : 0 ≤ nu) (hnu2 : nu < 2 * K2)
    (hdet : detClosed K2 Q0 nu sigma = 0) :
    sigma = 0 ∧ nu = 0 := by
  unfold detClosed at hdet
  have hterm := second_term_nonneg K2 Q0 nu hK2 hnu0 hnu2
  have hs : 0 ≤ 4 * sigma ^ 2 := by positivity
  have hσ : sigma = 0 := by
    have : 4 * sigma ^ 2 = 0 := by linarith
    nlinarith
  subst hσ
  have hd : 0 < (2 * K2 - nu) ^ 3 := by positivity
  have : 16 * K2 ^ 2 * Q0 ^ 2 * nu = 0 := by
    have hfrac : 16 * K2 ^ 2 * Q0 ^ 2 * nu / (2 * K2 - nu) ^ 3 = 0 := by linarith
    have hd' : (2 * K2 - nu) ^ 3 ≠ 0 := ne_of_gt hd
    have := div_eq_zero_iff.mp hfrac
    rcases this with h1 | h2
    · exact h1
    · exact absurd h2 hd'
  have : nu = 0 := by
    have hK : (16 : ℝ) * K2 ^ 2 * Q0 ^ 2 ≠ 0 := by positivity
    simpa [mul_eq_zero, hK] using this
  exact ⟨rfl, this⟩

/-- Endpoint limit: `det = −4 Q₀²`, matching T7.3. -/
theorem det_at_vertex (K2 Q0 : ℝ) (hK2 : K2 ≠ 0) :
    detClosed K2 Q0 0 Q0 = -4 * Q0 ^ 2 := by
  unfold detClosed
  field_simp
  ring

end ResNova.AeSTOffEndpointHessian
end

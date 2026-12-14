import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
# T11.4 — FLRW scalar kinetic pullback candidate (closes Tier 11)

Endpoint reduced Hessian: `M_σσ = 2 K₂` (T7.3). Finite-dim kinetic
Hamiltonian densitized by an FLRW volume factor `a³` gives the candidate

`H_kin = Π² / (2 · M_σσ · a³) = Π² / (4 K₂ a³)`.

Minkowski limit `a = 1` recovers `Π² / (4 K₂)`.

This is a **pullback candidate** from known endpoint kinetic structure.
It is **not** a derivation of the full FLRW quadratic Hamiltonian by
expanding live `ℋ_red` on an FLRW background.

`0 sorry`. ¬full FLRW H derived; ¬stability.
-/

noncomputable section

namespace ResNova.AeSTFLRWScalarKineticPullback

/-- Endpoint reduced Hessian component `M_σσ = 2 K₂`. -/
def M_sigma (K2 : ℝ) : ℝ := 2 * K2

/-- FLRW volume factor candidate. -/
def vol (a : ℝ) : ℝ := a ^ 3

/-- Scalar kinetic pullback candidate. -/
def H_kin (K2 a Pi : ℝ) : ℝ :=
  Pi ^ 2 / (2 * M_sigma K2 * vol a)

theorem H_kin_simplified (K2 a Pi : ℝ) :
    H_kin K2 a Pi = Pi ^ 2 / (4 * K2 * a ^ 3) := by
  unfold H_kin M_sigma vol
  ring

/-- Minkowski limit `a = 1`. -/
theorem minkowski_limit (K2 Pi : ℝ) :
    H_kin K2 1 Pi = Pi ^ 2 / (4 * K2) := by
  rw [H_kin_simplified]
  ring

theorem H_kin_pos_of
    {K2 a Pi : ℝ} (hK : 0 < K2) (ha : 0 < a) (hPi : Pi ≠ 0) :
    0 < H_kin K2 a Pi := by
  rw [H_kin_simplified]
  have hnum : 0 < Pi ^ 2 := sq_pos_of_ne_zero hPi
  have hden : 0 < 4 * K2 * a ^ 3 := by positivity
  exact div_pos hnum hden

/-- Full FLRW quadratic Hamiltonian derived from live reduced ADM. -/
def flrw_quadratic_hamiltonian_derived : Prop := False

/-- Global FLRW stability from this pullback. -/
def flrw_stability_claimed : Prop := False

theorem not_derived : ¬ flrw_quadratic_hamiltonian_derived :=
  fun h => nomatch h
theorem no_stability : ¬ flrw_stability_claimed :=
  fun h => nomatch h

theorem t114_ledger :
    (∀ K2 a Pi, H_kin K2 a Pi = Pi ^ 2 / (4 * K2 * a ^ 3)) ∧
    (∀ K2 Pi, H_kin K2 1 Pi = Pi ^ 2 / (4 * K2)) ∧
    ¬ flrw_quadratic_hamiltonian_derived ∧
    ¬ flrw_stability_claimed :=
  ⟨H_kin_simplified, minkowski_limit, not_derived, no_stability⟩

end ResNova.AeSTFLRWScalarKineticPullback

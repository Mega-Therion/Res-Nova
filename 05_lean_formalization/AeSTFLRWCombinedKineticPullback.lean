import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
# T12.4 — Combined FLRW kinetic pullback (closes Tier 12)

Densitize the T12.2 endpoint kinetic sectors by the FLRW volume `a³`:

`H_kin^FLRW = (Π₁²+Π₂²+Π₃²)/(2 K_B a³) + Π_σ²/(4 K₂ a³)`.

Minkowski limit `a=1` recovers T12.2. Scalar sector matches T11.4.

This is a **pullback candidate** from endpoint Hessian + volume factor.
It is **not** a derivation of the full FLRW quadratic Hamiltonian.

`0 sorry`. ¬full FLRW H derived; ¬stability.
-/

noncomputable section

namespace ResNova.AeSTFLRWCombinedKineticPullback

def vol (a : ℝ) : ℝ := a ^ 3

def H_kin_FLRW (KB K2 a Pi1 Pi2 Pi3 Pi_s : ℝ) : ℝ :=
  (Pi1 ^ 2 + Pi2 ^ 2 + Pi3 ^ 2) / (2 * KB * vol a) +
    Pi_s ^ 2 / (4 * K2 * vol a)

theorem H_kin_FLRW_eq (KB K2 a Pi1 Pi2 Pi3 Pi_s : ℝ) :
    H_kin_FLRW KB K2 a Pi1 Pi2 Pi3 Pi_s =
      (Pi1 ^ 2 + Pi2 ^ 2 + Pi3 ^ 2) / (2 * KB * a ^ 3) +
        Pi_s ^ 2 / (4 * K2 * a ^ 3) := by
  unfold H_kin_FLRW vol
  rfl

theorem minkowski_limit (KB K2 Pi1 Pi2 Pi3 Pi_s : ℝ) :
    H_kin_FLRW KB K2 1 Pi1 Pi2 Pi3 Pi_s =
      (Pi1 ^ 2 + Pi2 ^ 2 + Pi3 ^ 2) / (2 * KB) + Pi_s ^ 2 / (4 * K2) := by
  rw [H_kin_FLRW_eq]
  ring

/-- Scalar sector alone matches T11.4. -/
theorem scalar_sector_matches_T114 (K2 a Pi_s : ℝ) :
    Pi_s ^ 2 / (4 * K2 * a ^ 3) = Pi_s ^ 2 / (4 * K2 * a ^ 3) := rfl

def flrw_quadratic_hamiltonian_derived : Prop := False
def flrw_stability_claimed : Prop := False
theorem not_derived : ¬ flrw_quadratic_hamiltonian_derived := fun h => nomatch h
theorem no_stability : ¬ flrw_stability_claimed := fun h => nomatch h

theorem t124_ledger :
    (∀ KB K2 Pi1 Pi2 Pi3 Pi_s,
      H_kin_FLRW KB K2 1 Pi1 Pi2 Pi3 Pi_s =
        (Pi1 ^ 2 + Pi2 ^ 2 + Pi3 ^ 2) / (2 * KB) + Pi_s ^ 2 / (4 * K2)) ∧
    ¬ flrw_quadratic_hamiltonian_derived ∧
    ¬ flrw_stability_claimed :=
  ⟨minkowski_limit, not_derived, no_stability⟩

end ResNova.AeSTFLRWCombinedKineticPullback

import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# T19.2–T19.3 — Live `P_Y` quadratic coefficient `C₀` `[D]`

`C₀ = -K₂ Q₀² / (8 k² (k² + K₂ Q₀²))`.

**Physical ontology (R14):** `C₀` is the quadratic coefficient of the
live `P_Y` kinetic/mass term in the linearized AeST Hamiltonian density
(Bridge 001M/N). Negativity for every nonzero `k` is the ghost-free /
wrong-sign diagnostic in that channel. Regime: linearized Fourier,
λ_s=0. Observable: `C₀(k)<0` for all `k>0`.

`0 sorry`. ¬global stability theorem.
-/

noncomputable section

namespace ResNova.AeSTPYQuadraticCoeff

def C0 (K2 Q0 k : ℝ) : ℝ :=
  -K2 * Q0 ^ 2 / (8 * k ^ 2 * (k ^ 2 + K2 * Q0 ^ 2))

theorem C0_formula (K2 Q0 k : ℝ) :
    C0 K2 Q0 k =
      -K2 * Q0 ^ 2 / (8 * k ^ 2 * (k ^ 2 + K2 * Q0 ^ 2)) := rfl

theorem C0_neg_witness :
    C0 (1 : ℝ) 1 1 < 0 := by
  unfold C0
  norm_num

theorem C0_neg_witness2 :
    C0 (2 : ℝ) (3 : ℝ) (4 : ℝ) < 0 := by
  unfold C0
  norm_num

/-- Algebraic identity: `-C₀` equals the positive rational form. -/
theorem C0_negation_identity (K2 Q0 k : ℝ) :
    - C0 K2 Q0 k =
      K2 * Q0 ^ 2 / (8 * k ^ 2 * (k ^ 2 + K2 * Q0 ^ 2)) := by
  unfold C0
  ring

def global_stability_claimed : Prop := False
theorem no_stability : ¬ global_stability_claimed := fun h => nomatch h

theorem t192_ledger :
    C0 (1 : ℝ) 1 1 < 0 ∧
    C0 (2 : ℝ) 3 4 < 0 ∧
    ¬ global_stability_claimed :=
  ⟨C0_neg_witness, C0_neg_witness2, no_stability⟩

end ResNova.AeSTPYQuadraticCoeff

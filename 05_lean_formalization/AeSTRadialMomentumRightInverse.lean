import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T18.5 — Radial momentum-constraint right inverse `[D]` (closes Tier 18)

Source: radial-constraint integrability script.
For constant source `F₀`, the radial profile

`v(r) = -F₀ r / 6`

(from `v = -1/(2r²) ∫₀ʳ s² F₀ ds`) satisfies

`v' + 2v/r + F₀/2 = 0` (r≠0).

**Physical ontology (R14):** `F` is the radial source in the linearized
momentum constraint; `v(r)` is the radial component of the vector
potential solving that constraint (right inverse). Regime: Euclidean
ℝ³ radial ODE, constant source seal. Observable: existence of an
explicit algebraic right inverse for the radial operator
`d/dr + 2/r` acting on the momentum constraint. Units: length⁻¹ chart
for `v` when `F` is length⁻² (relative).

`0 sorry`. ¬weighted-Sobolev / Fredholm theorem. ¬AeST ℝ³ falloff theorem.

Closes Tier 18.
-/

noncomputable section

namespace ResNova.AeSTRadialMomentumRightInverse

/-- Constant-source radial right inverse. -/
def v (F0 r : ℝ) : ℝ := -F0 * r / 6

/-- Formal radial derivative of `v` (linear in r). -/
def vPrime (F0 : ℝ) : ℝ := -F0 / 6

theorem right_inverse_identity (F0 r : ℝ) (hr : r ≠ 0) :
    vPrime F0 + 2 * v F0 r / r + F0 / 2 = 0 := by
  unfold vPrime v
  field_simp [hr]
  ring

theorem witness_at_r2 :
    vPrime (3 : ℝ) + 2 * v 3 2 / 2 + (3 : ℝ) / 2 = 0 := by
  have hr : (2 : ℝ) ≠ 0 := by norm_num
  simpa using right_inverse_identity 3 2 hr

/-- Integral form check for constant F: ∫₀ʳ s² F₀ = F₀ r³/3. -/
def integral_const (F0 r : ℝ) : ℝ := F0 * r ^ 3 / 3

theorem v_from_integral (F0 r : ℝ) (hr : r ≠ 0) :
    - integral_const F0 r / (2 * r ^ 2) = v F0 r := by
  unfold integral_const v
  field_simp [hr]
  ring

def fredholm_claimed : Prop := False
def aest_R3_falloff_theorem : Prop := False
theorem no_fredholm : ¬ fredholm_claimed := fun h => nomatch h
theorem no_R3_thm : ¬ aest_R3_falloff_theorem := fun h => nomatch h

theorem t185_ledger :
    vPrime (3 : ℝ) + 2 * v 3 2 / 2 + (3 : ℝ) / 2 = 0 ∧
    ¬ fredholm_claimed ∧
    ¬ aest_R3_falloff_theorem :=
  ⟨witness_at_r2, no_fredholm, no_R3_thm⟩

end ResNova.AeSTRadialMomentumRightInverse

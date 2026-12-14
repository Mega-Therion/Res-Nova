import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp

/-!
# T25.3 — Obl4 ratio divergence along amplitude ray `[D]`

T24.4 sealed `¬(E ≤ 1·AB)` at `A=3`. This slice seals that the ratio
`E/AB = A²` diverges under amplitude scaling `A ↦ μA` as `|μ|→∞`
(finite-dim witness: `ratio(μA) = μ² · ratio(A)`).

**Physical ontology (R14):** No fixed quadratic AB bound can dominate
quartic packet energy at large amplitude — strengthens the obl4
motivation without claiming global discharge.

`0 sorry`. ¬global obl4. `[C]↛[D]`.
-/

noncomputable section

namespace ResNova.AeSTEmbedObl4RatioDivergence

def energy (A : ℝ) : ℝ := A ^ 4
def AB (A : ℝ) : ℝ := A ^ 2
def ratio (A : ℝ) : ℝ := energy A / AB A

theorem ratio_eq_A_sq (A : ℝ) (hA : A ≠ 0) :
    ratio A = A * A := by
  unfold ratio energy AB
  field_simp [hA]

theorem ratio_scales (A μ : ℝ) (hA : A ≠ 0) :
    ratio (μ * A) = (μ * μ) * ratio A := by
  unfold ratio energy AB
  field_simp [hA]

/-- Concrete: `ratio 3 = 9`, `ratio 6 = 36 = 4·9`. -/
theorem ratio3 : ratio 3 = 9 := by
  unfold ratio energy AB
  norm_num

theorem ratio6_is_four_ratio3 : ratio 6 = 4 * ratio 3 := by
  unfold ratio energy AB
  norm_num

def obl4_global : Prop := False
def C_to_D : Prop := False
theorem no_obl4 : ¬ obl4_global := fun h => nomatch h
theorem no_C : ¬ C_to_D := fun h => nomatch h

theorem t253_ledger :
    ratio 3 = 9 ∧
    ratio 6 = 4 * ratio 3 ∧
    ¬ obl4_global ∧ ¬ C_to_D :=
  ⟨ratio3, ratio6_is_four_ratio3, no_obl4, no_C⟩

end ResNova.AeSTEmbedObl4RatioDivergence

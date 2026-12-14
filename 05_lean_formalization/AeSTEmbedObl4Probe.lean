import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp

/-!
# T24.4 — Embed obl4 amplitude-ray domination probe `[D]`

Advanced Modus V3: on a concrete finite-dim witness family, energy along
an amplitude ray grows as `A^4` while a linear Appendix-B functional
grows as `A^2`. For large `A`, energy is not dominated by that functional.

This is a **witness obstruction** for that pair — not a universal no-go
discharging obl4 for every packet family. Gate stays open unless obl4
is met globally.

**Physical ontology (R14):** Packet embedding requires energy control by
an Appendix-B functional along the amplitude scale (obl3). This witness
shows a concrete scale where a quadratic AB bound fails against quartic
energy — motivation for obl4 or a better functional, not promotion.

`0 sorry`. `[C]↛[D]`. ¬global obl4.
-/

noncomputable section

namespace ResNova.AeSTEmbedObl4Probe

/-- Quartic energy witness along amplitude `A`. -/
def energy (A : ℝ) : ℝ := A ^ 4

/-- Quadratic Appendix-B functional proxy. -/
def AB_functional (A : ℝ) : ℝ := A ^ 2

/-- Domination: `energy ≤ C * AB` for some fixed `C`. -/
def dominated_by (C A : ℝ) : Prop := energy A ≤ C * AB_functional A

/-- At `A = 0` trivial. -/
theorem dominated_at_zero (C : ℝ) : dominated_by C 0 := by
  unfold dominated_by energy AB_functional
  norm_num

/-- For `A = 3` and `C = 1`: `81 ≰ 9`. -/
theorem not_dominated_A3_C1 : ¬ dominated_by 1 3 := by
  unfold dominated_by energy AB_functional
  norm_num

/-- Scaling: `energy(μA)/AB(μA) = μ² · energy(A)/AB(A)` when `A≠0`
shows the ratio diverges as `|μ|→∞`. -/
theorem ratio_scales (A μ : ℝ) (hA : A ≠ 0) :
    energy (μ * A) / AB_functional (μ * A) =
      (μ * μ) * (energy A / AB_functional A) := by
  unfold energy AB_functional
  field_simp [hA]

def obl4_global_met : Prop := False
theorem no_global_obl4 : ¬ obl4_global_met := fun h => nomatch h

def C_promoted_to_D : Prop := False
theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h

theorem t244_ledger :
    ¬ dominated_by 1 3 ∧
    ¬ obl4_global_met ∧
    ¬ C_promoted_to_D :=
  ⟨not_dominated_A3_C1, no_global_obl4, no_C_to_D⟩

end ResNova.AeSTEmbedObl4Probe

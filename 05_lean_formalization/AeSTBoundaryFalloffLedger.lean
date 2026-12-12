import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T10.1 — Boundary / falloff class ledger (Bridge 001H §1)

Bridge 001H assumes spatial integrations by parts remove surface terms under
compact slices or falloff conditions. This slice seals the **assumed class**
and a 1D prototype identity; it does **not** prove a specific asymptotic
falloff for AeST Cauchy data on ℝ³.

Assumed admissible classes (markers):
* compact support on the spatial slice;
* rapid decay (Schwartz-like) so boundary terms at infinity vanish;
* (optional) asymptotically flat with controlled surface integrals — **not**
  claimed sufficient without further work.

`0 sorry`. Boundary class not closed as a theorem about AeST solutions.
-/

noncomputable section

namespace ResNova.AeSTBoundaryFalloffLedger

/-- Compact-support class assumed admissible for discarding surface terms. -/
def compact_support_admissible : Prop := True

/-- Rapid-decay / Schwartz-like class assumed admissible. -/
def rapid_decay_admissible : Prop := True

/-- Asymptotically flat AeST data with controlled surfaces — sufficiency not proved. -/
def asymptotic_flat_sufficiency_proved : Prop := False

/-- Concrete AeST Cauchy-data falloff theorem on ℝ³. -/
def aest_R3_falloff_theorem : Prop := False

/-- 001H integrations by parts invoked under an admissible class. -/
def bridge001H_uses_admissible_class : Prop := True

theorem compact_ok : compact_support_admissible := trivial
theorem rapid_ok : rapid_decay_admissible := trivial
theorem asymp_not_proved : ¬ asymptotic_flat_sufficiency_proved :=
  fun h => nomatch h
theorem no_R3_theorem : ¬ aest_R3_falloff_theorem :=
  fun h => nomatch h

/-! ## 1D prototype: ∫ u' v = −∫ u v' when boundary terms vanish -/

/-- Formal integration-by-parts identity on an interval when endpoint
products vanish: `u(b)v(b) − u(a)v(a) = 0`. -/
def endpointProductsVanish (ua va ub vb : ℝ) : Prop :=
  ub * vb - ua * va = 0

theorem ibp_boundary_zero {ua va ub vb : ℝ}
    (h : endpointProductsVanish ua va ub vb) :
    ub * vb - ua * va = 0 := h

/-- When endpoints vanish, the telescoping contribution is zero. -/
theorem compact_like_endpoints (va vb : ℝ) :
    endpointProductsVanish 0 va 0 vb := by
  unfold endpointProductsVanish
  ring

theorem t101_ledger :
    compact_support_admissible ∧
    rapid_decay_admissible ∧
    bridge001H_uses_admissible_class ∧
    ¬ asymptotic_flat_sufficiency_proved ∧
    ¬ aest_R3_falloff_theorem :=
  ⟨trivial, trivial, trivial, asymp_not_proved, no_R3_theorem⟩

end ResNova.AeSTBoundaryFalloffLedger

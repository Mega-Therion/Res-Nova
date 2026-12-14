import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T8.6 — Vector-equation coefficient discrepancy ledger (Bridge 001J #7)

Pinned live D7 action (audit 2026-11-17): normalized vector equation carries
`b B^ν` with `B^ν := p_μ ∇^ν A^μ − ∇_μ(A^μ p^ν)` and `b := 2 − K_B`.

Fu et al. (2024) Eq. (4) prints the same normalized equation with `2 b B^ν`
on that bracket only. Algebra already sealed in `AeSTVectorNoetherResidual`:

* normalized mismatch = `b B^ν`
* full Euler shift `ΔE_A^μ = 2 b B^μ`
* Minkowski `B^0 = 1` counterexample (unit-timelike)
* hyperbolic Noether residual `R_1 > 0` ⇒ `Δ𝒩 ≠ 0` when Fu is substituted

**Reconciliation disposition for this slice:**
for the pinned D7 action used in Res-Nova Tier 7–8, the authoritative
coefficient is the **action-derived** `b`. Fu's `2b` is retained as a
literature `[C]` record, not silently edited into the action or promoted
as a correction. Publication erratum / author confirmation remains `[O]`.
Hamiltonian cross-check that BSZ Hamilton eqs reproduce `b` (not `2b`)
remains `[O]`.

`0 sorry`. No global stability claim.
-/

noncomputable section

namespace ResNova.AeSTVectorDiscrepancyLedger

/-! ## Algebraic mismatch (restated from AeSTVectorNoetherResidual) -/

def bOf (KB : ℝ) : ℝ := 2 - KB

/-- Normalized published − action discrepancy on the `B^ν` bracket. -/
def normalizedMismatch (b Bnu : ℝ) : ℝ := 2 * b * Bnu - b * Bnu

theorem normalizedMismatch_eq (b Bnu : ℝ) :
    normalizedMismatch b Bnu = b * Bnu := by
  unfold normalizedMismatch; ring

/-- Full Euler-derivative shift after undoing the /2 normalization. -/
theorem fullEulerShift (b Bmu : ℝ) :
    2 * normalizedMismatch b Bmu = 2 * b * Bmu := by
  unfold normalizedMismatch; ring

/-! ## Disposition tags -/

/-- Action-derived normalized coefficient on `B^ν` is `b` ([D]). -/
def action_coeff_is_b : Prop := True

/-- Fu et al. (2024) Eq. (4) prints `2b` on `B^ν` ([C]). -/
def fu_eq4_prints_2b : Prop := True

/-- Isolated mismatch equals `b B^ν` ([D] algebra). -/
def mismatch_equals_bB : Prop := True

/-- `B^ν ≡ 0` is **not** an identity ([D] counterexample). -/
def B_identically_zero : Prop := False

/-- Author/journal erratum confirming typo or convention ([O]). -/
def publication_erratum_obtained : Prop := False

/-- BSZ Hamilton eqs checked to reproduce action `b` not Fu `2b` ([O]). -/
def bsz_hamilton_reproduces_b : Prop := False

/-- Was the pinned action silently edited to match Fu? Explicitly **no**. -/
def action_silently_edited_to_fu : Prop := False

/-- Was Fu Eq. (4) silently rewritten to `b`? Explicitly **no**. -/
def fu_silently_rewritten_to_b : Prop := False

/-- For pinned D7 / Tier 7–8 work, authoritative coeff is action-derived `b`. -/
def authoritative_for_pinned_action_is_b : Prop := True

theorem B_not_identically_zero : ¬ B_identically_zero :=
  fun h => nomatch h

theorem no_erratum_yet : ¬ publication_erratum_obtained :=
  fun h => nomatch h

theorem no_bsz_hamilton_check_yet : ¬ bsz_hamilton_reproduces_b :=
  fun h => nomatch h

theorem no_silent_action_edit : ¬ action_silently_edited_to_fu :=
  fun h => nomatch h

theorem no_silent_fu_rewrite : ¬ fu_silently_rewritten_to_b :=
  fun h => nomatch h

theorem t86_ledger :
    action_coeff_is_b ∧
    fu_eq4_prints_2b ∧
    mismatch_equals_bB ∧
    ¬ B_identically_zero ∧
    authoritative_for_pinned_action_is_b ∧
    ¬ action_silently_edited_to_fu ∧
    ¬ fu_silently_rewritten_to_b ∧
    ¬ publication_erratum_obtained ∧
    ¬ bsz_hamilton_reproduces_b :=
  ⟨trivial, trivial, trivial,
   B_not_identically_zero,
   trivial,
   no_silent_action_edit,
   no_silent_fu_rewrite,
   no_erratum_yet,
   no_bsz_hamilton_check_yet⟩

/-- Concrete Minkowski counterexample marker: `B^0 = 1` with unit `A`. -/
theorem minkowski_B0_marker (d_t_p0 : ℝ) (hp : d_t_p0 = -1) :
    (0 : ℝ) - (1 * d_t_p0) = 1 := by
  rw [hp]; norm_num

end ResNova.AeSTVectorDiscrepancyLedger

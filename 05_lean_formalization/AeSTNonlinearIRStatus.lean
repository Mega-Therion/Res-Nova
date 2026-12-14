import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# T7.8 — Nonlinear IR status seal (Bridge 001D / 001I §5–6)

Epistemic disposition (do not promote without new proof):

* **[D]** Exact high-gradient kernel algebra for the Appendix-B
  *conditional* regular-sector reduction (Bridge 001D; SymPy
  `verify_aest_live_high_gradient_coercivity.py`).
* **[C]** That conditional functional is unbounded below when the continuum
  includes modes `0 < k < k_crit`.
* **[O]** Transfer of the nonlinear regular-sector reduction to the
  *complete* gravity-constrained live ADM Hamiltonian.
* **[O]** FLRW / de Sitter infrared analysis (Minkowski IR not automatic).

This module seals algebraic asymptote markers and the explicit
**non-claim** of global nonlinear stability, with `0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTNonlinearIRStatus

/-- Live nonlinear correction `V(s) = b λ_s [s√(ã²+s²) − ã² arsinh(s/ã)]`
leading high-gradient quadratic coefficient: `b λ_s` (Bridge 001C/001D). -/
def V_high_grad_quad_coeff (bVal lambda_s : ℝ) : ℝ := bVal * lambda_s

theorem V_high_grad_quad_coeff_eq (bVal lambda_s : ℝ) :
    V_high_grad_quad_coeff bVal lambda_s = bVal * lambda_s := rfl

/-- Low-gradient: `J_std` / `V` starts cubic (T7.5); high-gradient: quadratic.
These asymptotes differ — cubic truncation is not the high-`s` theory. -/
def low_grad_leading_power : ℕ := 3
def high_grad_leading_power : ℕ := 2

theorem asymptotes_differ : low_grad_leading_power ≠ high_grad_leading_power := by
  native_decide

/-- Quadratic-limit parameters reused by the high-gradient kernel. -/
def cs2 (bVal K2 KB : ℝ) : ℝ := bVal / (K2 * KB)
def M2 (bVal Q0 KB : ℝ) : ℝ := bVal * Q0 ^ 2 / KB

theorem cs2_eq (bVal K2 KB : ℝ) : cs2 bVal K2 KB = bVal / (K2 * KB) := rfl
theorem M2_eq (bVal Q0 KB : ℝ) : M2 bVal Q0 KB = bVal * Q0 ^ 2 / KB := rfl

/-! ## Epistemic markers -/

/-- Conditional regular-sector unboundedness below `k_crit` is [C], not [D]
for the full covariant theory. -/
def conditional_IR_unboundedness_is_C : Prop := True

/-- FLRW / de Sitter IR analysis remains open. -/
def flrw_IR_is_open : Prop := True

/-- Full ADM / gravity-constraint transfer of the nonlinear reduction is open. -/
def full_ADM_nonlinear_transfer_is_open : Prop := True

/-- Explicit non-claim: global nonlinear stability is **not** asserted. -/
def global_nonlinear_stability_claimed : Prop := False

theorem no_global_stability_verdict :
    ¬ global_nonlinear_stability_claimed :=
  fun h => nomatch h

theorem epistemic_status :
    conditional_IR_unboundedness_is_C ∧
    flrw_IR_is_open ∧
    full_ADM_nonlinear_transfer_is_open ∧
    ¬ global_nonlinear_stability_claimed :=
  ⟨trivial, trivial, trivial, no_global_stability_verdict⟩

end ResNova.AeSTNonlinearIRStatus

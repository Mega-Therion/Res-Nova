import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T11.3 — Linearized scalar-momentum constraint kernel at vacuum

T10.3 placed the homogeneous endpoint on the constraint surface.
T7.4: `Π = c · 2 K₂ (σ − Q₀)`.

Linearizing at `σ = Q₀`, `Π = 0`:
`δΠ = c · 2 K₂ · δσ`.

Any first-order pair `(δσ, δΠ)` on this ray satisfies the linearized
scalar-momentum constraint. This shows the **tangent kernel is nonempty**
at the T10.3 vacuum. It does **not** embed Appendix-B packets or promote
`[C]→[D]`.

`0 sorry`. ¬Appendix-B embedding; ¬`[C]→[D]`; obl1–3 still unmet.
-/

noncomputable section

namespace ResNova.AeSTLinearizedVacuumKernel

/-- Endpoint scalar momentum (T7.4 / T10.3). -/
def Pi_end (c K2 Q0 sigma : ℝ) : ℝ := c * (2 * K2) * (sigma - Q0)

/-- Formal differential of `Π_end` in `σ`. -/
def dPi_end (c K2 dsigma : ℝ) : ℝ := c * (2 * K2) * dsigma

theorem linearization_identity (c K2 Q0 sigma dsigma : ℝ) :
    Pi_end c K2 Q0 (sigma + dsigma) - Pi_end c K2 Q0 sigma =
      dPi_end c K2 dsigma := by
  unfold Pi_end dPi_end
  ring

/-- First-order pairs on the linearized kernel. -/
def on_linear_kernel (c K2 dsigma dPi : ℝ) : Prop :=
  dPi = dPi_end c K2 dsigma

theorem kernel_nonempty (c K2 dsigma : ℝ) :
    on_linear_kernel c K2 dsigma (dPi_end c K2 dsigma) := by
  unfold on_linear_kernel
  rfl

/-- At vacuum, background `Π` vanishes (T10.3). -/
theorem vacuum_Pi_zero (c K2 Q0 : ℝ) :
    Pi_end c K2 Q0 Q0 = 0 := by
  unfold Pi_end
  ring

/-- Appendix-B packets embedded via this linearization. -/
def appendixB_packets_embedded : Prop := False

/-- `[C]` promoted to `[D]`. -/
def C_promoted_to_D : Prop := False

/-- Full nonlinear constraint-surface data constructed (obl1). -/
def obl_constraint_surface_data : Prop := False

theorem no_packets : ¬ appendixB_packets_embedded := fun h => nomatch h
theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h
theorem obl1_still_unmet : ¬ obl_constraint_surface_data := fun h => nomatch h

theorem t113_ledger :
    (∀ c K2 Q0 sigma dsigma,
      Pi_end c K2 Q0 (sigma + dsigma) - Pi_end c K2 Q0 sigma =
        dPi_end c K2 dsigma) ∧
    ¬ appendixB_packets_embedded ∧
    ¬ C_promoted_to_D ∧
    ¬ obl_constraint_surface_data :=
  ⟨linearization_identity, no_packets, no_C_to_D, obl1_still_unmet⟩

end ResNova.AeSTLinearizedVacuumKernel

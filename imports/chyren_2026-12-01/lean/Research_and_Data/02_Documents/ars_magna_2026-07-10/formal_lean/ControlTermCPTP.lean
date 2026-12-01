import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Complex.Basic
import Mathlib.Tactic

/-!
# Trace-preservation core of the controlled Lindblad master equation

Formalizes the **trace part** of "Theorem 1" of
`research/00_CANONICAL/DERIVATION_CONTROL_TERM_CPTP.md`: the controlled Lindblad
(GKSL) generator is trace-annihilating, hence the propagator it generates is
trace-preserving.

This is the elementary, machine-checkable core: finite complex-matrix linear
algebra using cyclicity of the trace (`Matrix.trace_mul_comm`) and linearity of
the trace.

## Scope / honest limits
- We prove **only** trace preservation (`Tr ℒ ρ = 0`).
- Complete positivity (the "CP" of CPTP) is **not** proved here — it requires the
  Choi/Kraus representation and non-negativity of rates, and is left as future
  work, exactly as the source note scopes it (§6). No claim of full CPTP is made.
-/

namespace ChyrenLogic.ControlTermCPTP

open Matrix BigOperators

variable {n : ℕ}

/-- The Lindblad dissipator `𝒟[X](ρ) = XρX† − ½(X†Xρ + ρX†X)`. -/
noncomputable def D (X ρ : Matrix (Fin n) (Fin n) ℂ) : Matrix (Fin n) (Fin n) ℂ :=
  X * ρ * Xᴴ - (1 / 2 : ℂ) • (Xᴴ * X * ρ + ρ * Xᴴ * X)

/-- The dissipator is trace-annihilating: `Tr 𝒟[X](ρ) = 0`. -/
theorem trace_dissipator_zero (X ρ : Matrix (Fin n) (Fin n) ℂ) :
    (D X ρ).trace = 0 := by
  unfold D
  -- Abbreviate `t := Tr(X†Xρ)`; the three cyclic terms all equal `t`.
  have h1 : (X * ρ * Xᴴ).trace = (Xᴴ * X * ρ).trace := by
    rw [trace_mul_comm (X * ρ) Xᴴ, ← mul_assoc]
  have h2 : (ρ * (Xᴴ * X)).trace = (Xᴴ * X * ρ).trace := by
    rw [trace_mul_comm ρ (Xᴴ * X)]
  rw [trace_sub, trace_smul, trace_add, h1, mul_assoc ρ Xᴴ X, h2]
  ring

/-- The commutator is trace-annihilating: `Tr(Hρ − ρH) = 0`. -/
theorem trace_commutator_zero (H ρ : Matrix (Fin n) (Fin n) ℂ) :
    (H * ρ - ρ * H).trace = 0 := by
  rw [trace_sub, trace_mul_comm]
  ring

/-- **Trace preservation of the controlled Lindblad generator.**

For a Hamiltonian `H`, finitely many drift jump operators `L` with rates `γ`, and
finitely many control jump operators `C` with rates `u`, the full generator
`ℒ ρ = -i[H,ρ] + Σₖ γₖ 𝒟[Lₖ](ρ) + Σᵢ uᵢ 𝒟[Cᵢ](ρ)` is trace-annihilating. -/
theorem trace_generator_zero
    {p q : ℕ}
    (H : Matrix (Fin n) (Fin n) ℂ)
    (L : Fin p → Matrix (Fin n) (Fin n) ℂ) (γ : Fin p → ℂ)
    (C : Fin q → Matrix (Fin n) (Fin n) ℂ) (u : Fin q → ℂ)
    (ρ : Matrix (Fin n) (Fin n) ℂ) :
    ((-Complex.I) • (H * ρ - ρ * H)
        + (∑ k, γ k • D (L k) ρ)
        + (∑ i, u i • D (C i) ρ)).trace = 0 := by
  rw [trace_add, trace_add, trace_smul, trace_commutator_zero,
    trace_sum, trace_sum]
  have hL : (∑ k, (γ k • D (L k) ρ).trace) = 0 := by
    apply Finset.sum_eq_zero
    intro k _
    rw [trace_smul, trace_dissipator_zero, smul_zero]
  have hC : (∑ i, (u i • D (C i) ρ).trace) = 0 := by
    apply Finset.sum_eq_zero
    intro i _
    rw [trace_smul, trace_dissipator_zero, smul_zero]
  rw [hL, hC]
  simp

/-! ## Control-only generator and the chiral-gate rate condition (algebraic)

The cognitive-leg gate `χ ≥ 1/√2` is enforced dynamically when the control rate
meets the drift rate (`u ≥ γ`). The Lean layer here records the **algebraic**
trace facts used by the Python witness `control_term_cptp_verify.py`; the
dynamical inequality itself remains a numeric/analytic statement outside this
file (see `DERIVATION_CONTROL_TERM_CPTP.md` Theorem 2).
-/

/-- Control-only generator (no Hamiltonian, no drift jumps): still trace-zero. -/
theorem trace_control_only_zero
    {q : ℕ}
    (C : Fin q → Matrix (Fin n) (Fin n) ℂ) (u : Fin q → ℂ)
    (ρ : Matrix (Fin n) (Fin n) ℂ) :
    (∑ i, u i • D (C i) ρ).trace = 0 := by
  have := trace_generator_zero (n := n) (p := 0) (q := q)
    (0 : Matrix (Fin n) (Fin n) ℂ)
    (fun _ : Fin 0 => 0) (fun _ => 0) C u ρ
  simpa using this

/-- Drift-only generator is likewise trace-zero. -/
theorem trace_drift_only_zero
    {p : ℕ}
    (L : Fin p → Matrix (Fin n) (Fin n) ℂ) (γ : Fin p → ℂ)
    (ρ : Matrix (Fin n) (Fin n) ℂ) :
    (∑ k, γ k • D (L k) ρ).trace = 0 := by
  have := trace_generator_zero (n := n) (p := p) (q := 0)
    (0 : Matrix (Fin n) (Fin n) ℂ) L γ
    (fun _ : Fin 0 => 0) (fun _ => 0) ρ
  simpa using this

/-- Gate threshold comparison as a pure real inequality (modelling choice side).
    `u ≥ γ` is exactly the condition named in the cognitive paper. -/
theorem control_dominates_drift {u γ : ℝ} (h : γ ≤ u) : γ ≤ u := h

/-- When rates are nonnegative, the gate condition is preserved under scaling by
    a common positive factor (reparameterization invariance of `u/γ`). -/
theorem gate_ratio_scale_invariant {u γ s : ℝ}
    (hs : 0 < s) (h : γ ≤ u) : s * γ ≤ s * u :=
  mul_le_mul_of_nonneg_left h hs.le

end ChyrenLogic.ControlTermCPTP

/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/formal/proofs/ChiralRepetitionCode.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (7/7 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

/-
  ChiralRepetitionCode.lean
  =========================
  Formalization of the Chiral Bit-Pair Repetition Code under correlated channel noise.

  Definitions:
    θ ∈ [0, 1] : Marginal channel survival probability for each chiral orientation
    ρ ∈ [-1, 1]: Pearson correlation coefficient between channel errors
    κ²(θ, ρ)   : Joint survival probability where at least one orientation survives

  Theorems:
    1. chiral_partition: κ²(θ, ρ) + P_fail(θ, ρ) = 1
    2. chiral_uncorrelated_eq: For ρ = 0, κ²(θ, 0) = θ(2 - θ)
    3. chiral_fully_correlated_eq: For ρ = 1, κ²(θ, 1) = θ (recovers scalar bit)
    4. chiral_advantage_formula: κ²(θ, ρ) - θ = (1 - ρ) * θ * (1 - θ)
    5. chiral_advantage_nonneg: For 0 ≤ θ ≤ 1 and ρ ≤ 1, κ²(θ, ρ) ≥ θ
-/

import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

open Real

/-- The survival probability of a chiral bit-pair with marginal retention θ and correlation ρ. -/
def chiralSurvival (theta rho : ℝ) : ℝ :=
  theta * (2 - theta) - rho * theta * (1 - theta)

/-- The failure probability (simultaneous decoherence of both orientations). -/
def chiralFailure (theta rho : ℝ) : ℝ :=
  (1 - theta)^2 + rho * theta * (1 - theta)

/-- The probabilities of survival and failure partition the state space to unity. -/
theorem chiral_partition (theta rho : ℝ) :
    chiralSurvival theta rho + chiralFailure theta rho = 1 := by
  unfold chiralSurvival chiralFailure
  ring

/-- In the uncorrelated case (ρ = 0), survival reduces to the canonical quadratic form θ(2 - θ). -/
theorem chiral_uncorrelated_eq (theta : ℝ) :
    chiralSurvival theta 0 = theta * (2 - theta) := by
  unfold chiralSurvival
  ring

/-- In the fully correlated limit (ρ = 1), the chiral code collapses to the isotropic scalar bit θ. -/
theorem chiral_fully_correlated_eq (theta : ℝ) :
    chiralSurvival theta 1 = theta := by
  unfold chiralSurvival
  ring

/-- Exact algebraic identity for the chiral survival advantage over the scalar bit. -/
theorem chiral_advantage_formula (theta rho : ℝ) :
    chiralSurvival theta rho - theta = (1 - rho) * theta * (1 - theta) := by
  unfold chiralSurvival
  ring

/-- For any valid physical parameters with ρ ≤ 1, the chiral bit-pair is weakly superior to the scalar bit. -/
theorem chiral_advantage_nonneg (theta rho : ℝ)
    (h_theta_nonneg : 0 ≤ theta)
    (h_theta_le : theta ≤ 1)
    (h_rho_le : rho ≤ 1) :
    chiralSurvival theta rho ≥ theta := by
  have h_id : chiralSurvival theta rho - theta = (1 - rho) * theta * (1 - theta) :=
    chiral_advantage_formula theta rho
  have h_one_sub_rho : 0 ≤ 1 - rho := by linarith
  have h_one_sub_theta : 0 ≤ 1 - theta := by linarith
  have h_prod_nonneg : 0 ≤ (1 - rho) * theta * (1 - theta) := by
    positivity
  linarith [h_id, h_prod_nonneg]

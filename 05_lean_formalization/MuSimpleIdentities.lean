/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/formal_proofs/MuSimpleIdentities.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (10/10 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

/-
  Algebraic identities for μ_simple / P1 / sovereign ceiling.
  Path A formal slice — no physics axioms, no sorry.

  Full P1 bundle reduction: research/00_CANONICAL/derive_p1_bundle_kinetic.py (15/15).
-/
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real

namespace ChyrenLogic.MuSimpleIdentities

open Real

/-- Sovereign ceiling: 1 - (1-θ)² = θ(2-θ). -/
theorem sovereign_ceiling_identity (θ : ℝ) :
    1 - (1 - θ) ^ 2 = θ * (2 - θ) := by
  ring

/-- At θ = 7/10, θ(2-θ) = 91/100 (so κ² = 0.91). -/
theorem kappa_sq_at_seven_tenths :
    (7 / 10 : ℝ) * (2 - 7 / 10) = 91 / 100 := by
  norm_num

/-- Dual-channel deficit expansion. -/
theorem dual_channel_deficit (θ : ℝ) :
    (1 - θ) ^ 2 * θ = θ - 2 * θ ^ 2 + θ ^ 3 := by
  ring

/-- Gate-balance after squaring: χ² = 1 - χ² and χ > 0 ⇒ χ = √(1/2). -/
theorem gate_balance_from_squared (χ : ℝ) (hpos : 0 < χ)
    (heq : χ ^ 2 = 1 - χ ^ 2) : χ = Real.sqrt (1 / 2) := by
  have h2 : 2 * χ ^ 2 = 1 := by nlinarith
  have hχ2 : χ ^ 2 = 1 / 2 := by
    field_simp at h2 ⊢
    nlinarith
  have hsq : χ = Real.sqrt (χ ^ 2) := (Real.sqrt_sq (le_of_lt hpos)).symm
  rw [hsq, hχ2]

/-- (1/√2)² = 1/2. -/
theorem one_over_sqrt_two_sq : (1 / Real.sqrt 2) ^ 2 = (1 / 2 : ℝ) := by
  field_simp
  rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]

/-- Spinor half-angle: cos²(θ/2) = (1+cos θ)/2 via cos(2α)=2cos²α-1. -/
theorem cos_sq_half_angle (θ : ℝ) :
    cos (θ / 2) ^ 2 = (1 + cos θ) / 2 := by
  have h : cos (2 * (θ / 2)) = 2 * cos (θ / 2) ^ 2 - 1 := cos_two_mul (θ / 2)
  have hθ : 2 * (θ / 2) = θ := by ring
  rw [hθ] at h
  nlinarith

/-- P1: conserved measure Rφ * cos²(θ/2) = R0 ⇒ Rφ = R0 / cos²(θ/2). -/
theorem p1_capacity_from_coherent_measure
    (Rφ R0 θ : ℝ)
    (hcos : cos (θ / 2) ≠ 0)
    (hM : Rφ * cos (θ / 2) ^ 2 = R0) :
    Rφ = R0 / cos (θ / 2) ^ 2 := by
  have hden : cos (θ / 2) ^ 2 ≠ 0 := pow_ne_zero 2 hcos
  calc
    Rφ = Rφ * cos (θ / 2) ^ 2 / cos (θ / 2) ^ 2 := by field_simp [hden]
    _ = R0 / cos (θ / 2) ^ 2 := by rw [hM]

/-- P1 two forms: R0/cos²(θ/2) = 2 R0/(1+cos θ). -/
theorem p1_two_forms (R0 θ : ℝ) :
    R0 / cos (θ / 2) ^ 2 = 2 * R0 / (1 + cos θ) := by
  rw [cos_sq_half_angle]
  field_simp

/-- √(a*b)=√a*√b for a,b ≥ 0 (wrapper). -/
theorem sqrt_mul_nonneg {a b : ℝ} (ha : 0 ≤ a) (_hb : 0 ≤ b) :
    sqrt (a * b) = sqrt a * sqrt b :=
  sqrt_mul ha b

/-- μ_simple rewrite for x > 0: x/√(1+x²) = 1/√(1+1/x²). -/
theorem mu_simple_rewrite_pos (x : ℝ) (hx : 0 < x) :
    x / sqrt (1 + x ^ 2) = 1 / sqrt (1 + 1 / x ^ 2) := by
  have hx0 : x ≠ 0 := ne_of_gt hx
  have hx2 : x ^ 2 ≠ 0 := pow_ne_zero 2 hx0
  have h2 : 0 ≤ 1 + 1 / x ^ 2 := by
    have : 0 ≤ 1 / x ^ 2 := one_div_nonneg.mpr (sq_nonneg x)
    nlinarith
  have hfactor : 1 + x ^ 2 = x ^ 2 * (1 + 1 / x ^ 2) := by
    field_simp [hx2]
    ring
  have hsqrt : sqrt (1 + x ^ 2) = x * sqrt (1 + 1 / x ^ 2) := by
    rw [hfactor, sqrt_mul_nonneg (sq_nonneg x) h2, sqrt_sq (le_of_lt hx)]
  rw [hsqrt]
  field_simp [ne_of_gt hx]

end ChyrenLogic.MuSimpleIdentities

/-
  DriftConeDuality.lean

  The complementary-angle duality between the two readings of the ceiling.

  CLAIM UNDER TEST:  the cognitive reading (cosine similarity against the
  anchor, drift angle δ) and the cap-geometric reading (cone half-angle φ,
  ceiling amplitude κ = sin φ) are THE SAME angle measured from complementary
  axes. With drift δ := π/2 − φ:

      cos δ = sin φ        (cognitive similarity IS the ceiling amplitude)
      sin δ = cos φ        (drift sine IS the cap cosine)
      gate φ = 1 − sin δ   (the cap-fraction input IS one minus the drift sine)

  and at the canonical seed cos φ = 3/10, the entire numerical chain follows
  in one step: gate input = 7/10, ceiling = √(91/100), drift sine = 3/10.

  Provenance context (Kappa_Tau_Genesis_Note, 2026-05-15): the empirical
  ADCCL threshold τ = 0.9539 was read post-hoc as cos(17.4°). Since
  cos δ = sin φ with δ + φ = 90°, that is the same angle as the cone
  half-angle 72.54° of the cap reading. This module machine-checks the
  duality itself; it does NOT establish why the empirical threshold took
  that value, nor any physical or cognitive claim — the exactification
  cos φ = 3/10 is a hypothesis here, not a derivation.
-/

import CeilingSeparation
import Mathlib.Tactic

namespace DriftConeDuality

open ResNova.GateHolonomy ChiralCeilingSeparation

/-- The drift angle: complement of the cone half-angle. -/
noncomputable def driftAngle (φ : ℝ) : ℝ := Real.pi / 2 - φ

/-- The two angles sum to a right angle, by construction. -/
theorem drift_plus_cone (φ : ℝ) : driftAngle φ + φ = Real.pi / 2 := by
  unfold driftAngle
  ring

/-- **The duality, first half:** cognitive similarity (cosine of drift) IS
    the ceiling amplitude (sine of cone). -/
theorem cos_drift_eq_sin_cone (φ : ℝ) : Real.cos (driftAngle φ) = Real.sin φ := by
  unfold driftAngle
  rw [Real.cos_pi_div_two_sub]

/-- **The duality, second half:** drift sine IS the cap cosine. -/
theorem sin_drift_eq_cos_cone (φ : ℝ) : Real.sin (driftAngle φ) = Real.cos φ := by
  unfold driftAngle
  rw [Real.sin_pi_div_two_sub]

/-- **The bridge to the gate:** the cap-fraction input is exactly one minus
    the drift sine. The "θ = 0.7" of the corpus is `1 − sin δ` wherever the
    drift reading is the primary one. -/
theorem gate_eq_one_sub_sin_drift (φ : ℝ) :
    gate φ = 1 - Real.sin (driftAngle φ) := by
  unfold gate
  rw [sin_drift_eq_cos_cone]

/-- Square-uniqueness helper: equal squares of nonnegative reals are equal. -/
private lemma eq_of_sq_eq_sq_nonneg {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (h : a ^ 2 = b ^ 2) : a = b := by
  have hfact : (a - b) * (a + b) = 0 := by linear_combination h
  cases mul_eq_zero.mp hfact with
  | inl h1 => linarith
  | inr h2 => linarith

/-- **The canonical chain.** If the cone cosine is exactly 3/10 — the
    exactification residue of the empirical 0.9539 — then with sin φ ≥ 0:
    the gate input is 7/10, the ceiling map at that input is the canonical
    ceiling, the cognitive similarity at the drift angle IS the canonical
    ceiling, and the drift sine is exactly 3/10. One seed, four readings. -/
theorem canonical_chain (φ : ℝ) (hcos : Real.cos φ = 3 / 10) (hsin : 0 ≤ Real.sin φ) :
    gate φ = 7 / 10 ∧
    kappa (gate φ) = canonicalCeiling ∧
    Real.cos (driftAngle φ) = canonicalCeiling ∧
    Real.sin (driftAngle φ) = 3 / 10 := by
  have hgate : gate φ = 7 / 10 := by
    unfold gate
    rw [hcos]
    norm_num
  have hsin_sq : Real.sin φ ^ 2 = 91 / 100 := by
    have h := Real.sin_sq_add_cos_sq φ
    rw [hcos] at h
    nlinarith
  have hsim : Real.cos (driftAngle φ) = canonicalCeiling := by
    rw [cos_drift_eq_sin_cone]
    apply eq_of_sq_eq_sq_nonneg hsin (Real.sqrt_nonneg _)
    rw [hsin_sq]
    exact canonicalCeiling_sq.symm
  refine ⟨hgate, ?_, hsim, ?_⟩
  · rw [hgate]
    exact kappa_seven_tenths
  · rw [sin_drift_eq_cos_cone]
    exact hcos

/-- **The squared exactification.** The drift sine squared is exactly
    9/100 — no extraction needed, kernel-direct. -/
theorem drift_sine_sq_canonical (φ : ℝ) (hcos : Real.cos φ = 3 / 10) :
    Real.sin (driftAngle φ) ^ 2 = 9 / 100 := by
  rw [sin_drift_eq_cos_cone, hcos]
  norm_num

end DriftConeDuality

#print axioms DriftConeDuality.cos_drift_eq_sin_cone
#print axioms DriftConeDuality.sin_drift_eq_cos_cone
#print axioms DriftConeDuality.gate_eq_one_sub_sin_drift
#print axioms DriftConeDuality.canonical_chain
#print axioms DriftConeDuality.drift_sine_sq_canonical

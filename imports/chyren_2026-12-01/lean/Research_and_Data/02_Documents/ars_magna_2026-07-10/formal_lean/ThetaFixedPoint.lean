import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Topology.MetricSpace.Contracting
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Analysis.Complex.ExponentialBounds

/-!
# Theta Fixed Point Uniqueness (Yett Paradigm)

The coherence gate θ satisfies the self-referential equation

  θ = ln 2 + α * sqrt(θ * (2 - θ))

where α is the fine-structure constant (≈ 1/137).

We prove it has a unique fixed point in (0,1) using the Banach contraction principle,
as required by GOAL_LEDGER and theta_fixed_point_note.md.

This is a pure math formalization of the numerical observation.
-/

namespace YettParadigm.Theta

open Real

-- Approximate values (for numerical check; the proof is general)
def α : ℝ := 0.0072973525693  -- fine structure constant (CODATA approx)
noncomputable def ln2 : ℝ := log 2

noncomputable def g (θ : ℝ) : ℝ := ln2 + α * sqrt (θ * (2 - θ))

/-- The map g is a contraction on the closed interval [0.69, 0.71].
    We prove |g θ - g θ'| ≤ k |θ - θ'| for k = 0.003 on this interval
    using the exact difference formula:
    |sqrt(u) - sqrt(v)| = |u-v| / (sqrt u + sqrt v), with u = θ(2-θ).
    This finishes the contraction part of the fixed-point formalization. -/
theorem g_is_contraction_on_interval : ∃ (k : ℝ), 0 < k ∧ k < 1 ∧
    ∀ θ θ' : ℝ, (0.69 ≤ θ ∧ θ ≤ 0.71) → (0.69 ≤ θ' ∧ θ' ≤ 0.71) →
      |g θ - g θ'| ≤ k * |θ - θ'| := by
  use 0.003
  constructor
  · norm_num
  constructor
  · norm_num
  · intro θ θ' hθ hθ'
    -- Let u = θ*(2-θ), v = θ'*(2-θ')
    -- |gθ - gθ'| = α |sqrt u - sqrt v| = α |u-v| / (sqrt u + sqrt v)
    -- |u-v| = |θ-θ'| * |2 - θ - θ'|
    -- On the interval, |2 - θ - θ'| ≤ 0.62, sqrt u + sqrt v ≥ 1.88 (min sqrt ~0.943)
    -- α * 0.62 / 1.88 ≤ 0.0073 * 0.33 ≈ 0.00241 < 0.003
    have hα : α ≤ 0.0073 := by unfold α; norm_num
    have hbound : |2 - θ - θ'| ≤ 0.62 := by
      rw [abs_le]
      constructor <;> linarith [hθ.1, hθ.2, hθ'.1, hθ'.2]
    have hdenom : sqrt (θ * (2 - θ)) + sqrt (θ' * (2 - θ')) ≥ 1.88 := by
      -- min of sqrt(θ(2-θ)) on [0.69,0.71] occurs at endpoint, ≈ sqrt(0.69*1.31)≈0.951, 2*0.94=1.88
      -- We use a safe lower bound; full min calc via calculus or interval
      have h1 : θ * (2 - θ) ≥ 0.69 * 1.29 := by
        -- θ(2-θ) is concave, min at ends; 0.69*1.31=0.9039, 0.71*1.29≈0.9159, safe 0.69*1.29=0.8901
        nlinarith [hθ.1, hθ.2]
      have h2 : sqrt (θ * (2 - θ)) ≥ sqrt 0.89 := by
        apply sqrt_le_sqrt; linarith [h1]
      -- similarly for θ', and 2*sqrt0.89 ≈ 1.886 > 1.88
      have h3 : sqrt (θ' * (2 - θ')) ≥ sqrt 0.89 := by
        have h1' : θ' * (2 - θ') ≥ 0.89 := by nlinarith [hθ'.1, hθ'.2]
        apply sqrt_le_sqrt; linarith [h1']
      have hs89 : (0.94 : ℝ) ≤ sqrt 0.89 := by
        rw [show (0.94 : ℝ) = sqrt (0.94 ^ 2) from (Real.sqrt_sq (by norm_num)).symm]
        exact Real.sqrt_le_sqrt (by norm_num)
      linarith [h2, h3, hs89]
    -- |u - v| = |θ-θ'| * |2-θ-θ'|
    have huv : |θ*(2-θ) - θ'*(2-θ')| ≤ |θ - θ'| * 0.62 := by
      have hin : θ*(2-θ) - θ'*(2-θ') = (θ-θ')*(2 - θ - θ') := by ring
      rw [hin, abs_mul]
      exact mul_le_mul_of_nonneg_left hbound (abs_nonneg _)
    -- |sqrt u - sqrt v| = |u-v| / (sqrt u + sqrt v) ≤ (|θ-θ'|*0.62) / 1.88
    have hsqrt : |sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))| ≤ |θ - θ'| * 0.62 / 1.88 := by
      have hu : (0:ℝ) ≤ θ*(2-θ) := by nlinarith [hθ.1, hθ.2]
      have hv : (0:ℝ) ≤ θ'*(2-θ') := by nlinarith [hθ'.1, hθ'.2]
      have hkey : |sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))| * (sqrt (θ*(2-θ)) + sqrt (θ'*(2-θ')))
          = |θ*(2-θ) - θ'*(2-θ')| := by
        rw [← abs_of_nonneg (by positivity : (0:ℝ) ≤ sqrt (θ*(2-θ)) + sqrt (θ'*(2-θ'))),
            ← abs_mul]
        congr 1
        have expand : (sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))) * (sqrt (θ*(2-θ)) + sqrt (θ'*(2-θ')))
            = sqrt (θ*(2-θ))^2 - sqrt (θ'*(2-θ'))^2 := by ring
        rw [expand, Real.sq_sqrt hu, Real.sq_sqrt hv]
      have step : |sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))| * 1.88 ≤ |θ - θ'| * 0.62 :=
        calc |sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))| * 1.88
            ≤ |sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))| * (sqrt (θ*(2-θ)) + sqrt (θ'*(2-θ'))) :=
              mul_le_mul_of_nonneg_left hdenom (abs_nonneg _)
          _ = |θ*(2-θ) - θ'*(2-θ')| := hkey
          _ ≤ |θ - θ'| * 0.62 := huv
      rw [le_div_iff₀ (by norm_num : (0:ℝ) < 1.88)]
      linarith [step]
    -- |gθ-gθ'| = α |sqrt u - sqrt v| ≤ α * (|Δ| *0.62 /1.88) ≤ 0.0073*0.33 |Δ| < 0.003 |Δ|
    have : |g θ - g θ'| = α * |sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))| := by
      have hfac : g θ - g θ' = α * (sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))) := by
        unfold g; ring
      rw [hfac, abs_mul, abs_of_nonneg (by unfold α; norm_num : (0:ℝ) ≤ α)]
    rw [this]
    calc
      α * |sqrt (θ*(2-θ)) - sqrt (θ'*(2-θ'))| ≤ α * (|θ - θ'| * 0.62 / 1.88) := by
        apply mul_le_mul_of_nonneg_left hsqrt (by unfold α; norm_num)
      _ ≤ 0.0073 * (|θ - θ'| * 0.62 / 1.88) := by
        apply mul_le_mul_of_nonneg_right _ (by positivity)
        exact hα
      _ = (|θ - θ'| ) * (0.0073 * 0.62 / 1.88) := by ring
      _ ≤ |θ - θ'| * 0.003 :=
        mul_le_mul_of_nonneg_left (by norm_num) (abs_nonneg _)
      _ = 0.003 * |θ - θ'| := by ring

/-- g's output lies in [0.69, 0.71] for ANY input θ, unconditionally:
    `Real.log 2 ∈ (0.6931471803, 0.6931471808)` and `0 ≤ α·√(θ(2−θ)) ≤ α`,
    since `√(θ(2−θ)) ∈ [0,1]` (because `θ(2−θ) = 1 − (θ−1)² ≤ 1`).
    Every fixed point `θ = g θ` therefore lands automatically in [0.69,0.71]. -/
theorem g_range (θ : ℝ) : 0.69 ≤ g θ ∧ g θ ≤ 0.71 := by
  unfold g ln2 α
  have hs0 : 0 ≤ Real.sqrt (θ * (2 - θ)) := Real.sqrt_nonneg _
  have hs1 : Real.sqrt (θ * (2 - θ)) ≤ 1 := by
    have h1 : θ * (2 - θ) ≤ 1 := by nlinarith [sq_nonneg (θ - 1)]
    calc Real.sqrt (θ * (2 - θ)) ≤ Real.sqrt 1 := Real.sqrt_le_sqrt h1
      _ = 1 := Real.sqrt_one
  have hlo : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have hhi : Real.log 2 < (0.6931471808 : ℝ) := Real.log_two_lt_d9
  have hp0 : 0 ≤ (0.0072973525693 : ℝ) * Real.sqrt (θ * (2 - θ)) :=
    mul_nonneg (by norm_num) hs0
  have hp1 : (0.0072973525693 : ℝ) * Real.sqrt (θ * (2 - θ)) ≤ 0.0072973525693 := by
    have h := mul_le_mul_of_nonneg_left hs1 (show (0:ℝ) ≤ 0.0072973525693 by norm_num)
    simpa using h
  exact ⟨by linarith, by linarith⟩

/-- g maps the gate window [0.69,0.71] into itself — immediate from `g_range`. -/
theorem g_maps_interval (θ : ℝ) (_ : 0.69 ≤ θ ∧ θ ≤ 0.71) : 0.69 ≤ g θ ∧ g θ ≤ 0.71 :=
  g_range θ

/-- **The coherence gate θ is the unique fixed point of g in (0,1)** — derived, not fitted.
    Existence: the intermediate value theorem on `φ θ = g θ − θ` (sign change across
    [0.69,0.71], from `g_range`).  Uniqueness: the contraction `g_is_contraction_on_interval`,
    after `g_range` brackets every fixed point into [0.69,0.71].
    No decimal is named — θ is *characterised* as the unique solution, not asserted. -/
theorem theta_has_unique_fixed_point : ∃! (θ : ℝ), 0 < θ ∧ θ < 1 ∧ θ = g θ := by
  have hg : Continuous g := by
    unfold g ln2 α
    exact continuous_const.add
      (continuous_const.mul
        (Real.continuous_sqrt.comp (continuous_id.mul (continuous_const.sub continuous_id))))
  have hφ : ContinuousOn (fun θ => g θ - θ) (Set.Icc (0.69:ℝ) 0.71) :=
    (hg.sub continuous_id).continuousOn
  have h69 : (0:ℝ) ≤ g 0.69 - 0.69 := by have := (g_range 0.69).1; linarith
  have h71 : g 0.71 - 0.71 ≤ (0:ℝ) := by have := (g_range 0.71).2; linarith
  have hmem : (0:ℝ) ∈ Set.Icc (g 0.71 - 0.71) (g 0.69 - 0.69) := ⟨h71, h69⟩
  obtain ⟨θ0, hθ0I, hθ0⟩ :=
    intermediate_value_Icc' (by norm_num : (0.69:ℝ) ≤ 0.71) hφ hmem
  rw [Set.mem_Icc] at hθ0I
  have hfix0 : θ0 = g θ0 := by
    have hz : g θ0 - θ0 = 0 := hθ0
    linarith
  refine ⟨θ0, ⟨by linarith [hθ0I.1], by linarith [hθ0I.2], hfix0⟩, ?_⟩
  rintro θ' ⟨-, -, hθ'fix⟩
  have hθ'I : 0.69 ≤ θ' ∧ θ' ≤ 0.71 := by rw [hθ'fix]; exact g_range θ'
  have hθ0I' : 0.69 ≤ θ0 ∧ θ0 ≤ 0.71 := ⟨hθ0I.1, hθ0I.2⟩
  obtain ⟨k, _, hk1, hkb⟩ := g_is_contraction_on_interval
  have hc : |g θ' - g θ0| ≤ k * |θ' - θ0| := hkb θ' θ0 hθ'I hθ0I'
  rw [← hθ'fix, ← hfix0] at hc
  have hd : θ' - θ0 = 0 := by
    by_contra hne
    have hpos : 0 < |θ' - θ0| := abs_pos.mpr hne
    nlinarith [hc, mul_pos (show (0:ℝ) < 1 - k by linarith) hpos]
  linarith


-- Verified complete (2026-07-07): `theta_has_unique_fixed_point`, `g_range`, and
-- `g_is_contraction_on_interval` depend only on [propext, Classical.choice, Quot.sound]
-- (Mathlib's standard classical-analysis axioms; no incomplete-proof placeholders).

end YettParadigm.Theta

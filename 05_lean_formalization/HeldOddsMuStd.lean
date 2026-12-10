import HeldResolutionOdds
import MuStdDuality

/-!
# Held-trit odds read by the live `mu_std`

`HeldResolutionOdds` gives the two directions through a held trit complementary
leans `p` and `1 − p`, whose odds are reciprocal. This module states the same
object in the live interpolating function `mu_std`, rather than in the retired
`mu_derived` branch used by `HeldOddsMu`.

For `p ∈ (0,1)` and `x = odds(p) = p/(1−p)`, the live law is exactly the first
component of the normalized two-direction lean vector:

```text
mu_std(x)   = p / sqrt(p² + (1−p)²)
mu_std(1/x) = (1−p) / sqrt(p² + (1−p)²)
```

so the two squared components sum to one. At the perfectly held lean `p = 1/2`,
`x = 1` and both components are `1/√2`.

This is an exact algebraic bridge between the held-trit direction variables and
the live `mu_std` formula. It does **not** derive Postulate R, does **not**
identify a probability or lean with the acceleration ratio `|∇Φ|/a₀`, and does
not select the physical constitutive law. The physical bridge remains open.
-/

namespace HeldOddsMuStd

open HeldResolutionOdds ResNova.MuStdDuality

/-- The live law reads the up-direction odds as the normalized up lean. -/
theorem mu_std_up_odds_normalized (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_std (odds (upLean p)) = p / Real.sqrt (p ^ 2 + (1 - p) ^ 2) := by
  have hcomp : 0 < 1 - p := by linarith
  have hcomp_ne : (1 : ℝ) - p ≠ 0 := ne_of_gt hcomp
  have hsplit :
      1 + (p / (1 - p)) ^ 2 = (p ^ 2 + (1 - p) ^ 2) / (1 - p) ^ 2 := by
    field_simp [hcomp_ne]
    all_goals ring
  have hsqrt :
      Real.sqrt (1 + (p / (1 - p)) ^ 2) =
        Real.sqrt (p ^ 2 + (1 - p) ^ 2) / (1 - p) := by
    rw [hsplit, Real.sqrt_div' _ (sq_nonneg (1 - p)), Real.sqrt_sq hcomp.le]
  unfold mu_std upLean odds
  rw [hsqrt]
  field_simp [hcomp_ne]

/-- The live law reads the reciprocal/down-direction odds as the normalized
    complementary lean. -/
theorem mu_std_down_odds_normalized (p : ℝ) (hp0 : 0 < p) (_hp1 : p < 1) :
    mu_std (odds (downLean p)) = (1 - p) / Real.sqrt (p ^ 2 + (1 - p) ^ 2) := by
  have hp_ne : p ≠ 0 := ne_of_gt hp0
  have hsplit :
      1 + ((1 - p) / p) ^ 2 = (p ^ 2 + (1 - p) ^ 2) / p ^ 2 := by
    field_simp [hp_ne]
  have hsqrt :
      Real.sqrt (1 + ((1 - p) / p) ^ 2) =
        Real.sqrt (p ^ 2 + (1 - p) ^ 2) / p := by
    rw [hsplit, Real.sqrt_div' _ (sq_nonneg p), Real.sqrt_sq hp0.le]
  unfold mu_std downLean odds
  have hden : (1 : ℝ) - (1 - p) = p := by ring
  rw [hden]
  rw [hsqrt]
  field_simp [hp_ne]

/-- The two direction components are the two live-law readings. -/
theorem direction_components_square_to_one (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_std (odds (upLean p)) ^ 2 + mu_std (odds (downLean p)) ^ 2 = 1 := by
  rw [mu_std_up_odds_normalized p hp0 hp1, mu_std_down_odds_normalized p hp0 hp1]
  have hpos : 0 < p ^ 2 + (1 - p) ^ 2 := by positivity
  rw [div_pow, div_pow, Real.sq_sqrt hpos.le]
  field_simp [hpos.ne']

/-- For every real `x`, `mu_std x` is the velocity/coordinate component of the
    boost whose celerity is `x`: `mu_std x = tanh(arsinh x)`. This is the same
    hyperbolic reading as `MuStdUniqueness.mu_std_sinh`, stated in the `x`
    coordinate. -/
theorem mu_std_eq_tanh_arsinh (x : ℝ) :
    mu_std x = Real.tanh (Real.arsinh x) := by
  unfold mu_std
  exact (Real.tanh_arsinh x).symm

/-- The up-direction odds are literally the celerity of their own arsinh
    rapidity. No physical identification is made here. -/
theorem up_odds_is_celerity (p : ℝ) :
    Real.sinh (Real.arsinh (odds (upLean p))) = odds (upLean p) :=
  Real.sinh_arsinh _

/-- The live-law reading of the up-direction odds is the boost velocity
    belonging to that celerity. -/
theorem up_component_is_boost_velocity (p : ℝ) :
    mu_std (odds (upLean p)) = Real.tanh (Real.arsinh (odds (upLean p))) :=
  mu_std_eq_tanh_arsinh _

/-- Explicit rapidity of the up-direction odds in terms of the lean. At
    `p = 1/2` this is `arsinh 1 = log(1 + √2)`. -/
theorem up_odds_rapidity_log (p : ℝ) (_hp0 : 0 < p) (hp1 : p < 1) :
    Real.arsinh (odds (upLean p)) =
      Real.log ((p + Real.sqrt (p ^ 2 + (1 - p) ^ 2)) / (1 - p)) := by
  have hcomp : 0 < 1 - p := by linarith
  have hcomp_ne : (1 : ℝ) - p ≠ 0 := ne_of_gt hcomp
  have hsplit :
      1 + (p / (1 - p)) ^ 2 = (p ^ 2 + (1 - p) ^ 2) / (1 - p) ^ 2 := by
    field_simp [hcomp_ne]
    all_goals ring
  have hsqrt :
      Real.sqrt (1 + (p / (1 - p)) ^ 2) =
        Real.sqrt (p ^ 2 + (1 - p) ^ 2) / (1 - p) := by
    rw [hsplit, Real.sqrt_div' _ (sq_nonneg (1 - p)), Real.sqrt_sq hcomp.le]
  unfold upLean odds
  unfold Real.arsinh
  rw [hsqrt]
  rw [← add_div]

/-- This normalized-lean reading is the live-branch reciprocity already proved
    for `mu_std`: reciprocal odds exchange the two direction components. -/
theorem normalized_reciprocity (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    odds (downLean p) = 1 / odds (upLean p) :=
  directions_invert_odds p hp0 hp1

/-- At perfect hold the normalized components coincide at the chiral floor. -/
theorem perfectly_hold_components (p : ℝ) (hp : p = 1 / 2) :
    mu_std (odds (upLean p)) = 1 / Real.sqrt 2 ∧
      mu_std (odds (downLean p)) = 1 / Real.sqrt 2 := by
  subst p
  constructor
  · rw [show upLean (1 / 2 : ℝ) = 1 / 2 by rfl]
    have hodds : odds (1 / 2 : ℝ) = 1 := by
      unfold odds
      norm_num
    rw [hodds]
    exact mu_std_fixed_point
  · rw [show downLean (1 / 2 : ℝ) = 1 / 2 by unfold downLean; ring]
    have hodds : odds (1 / 2 : ℝ) = 1 := by
      unfold odds
      norm_num
    rw [hodds]
    exact mu_std_fixed_point

#print axioms mu_std_up_odds_normalized
#print axioms mu_std_down_odds_normalized
#print axioms direction_components_square_to_one
#print axioms mu_std_eq_tanh_arsinh
#print axioms up_odds_is_celerity
#print axioms up_component_is_boost_velocity
#print axioms up_odds_rapidity_log
#print axioms normalized_reciprocity
#print axioms perfectly_hold_components

end HeldOddsMuStd

import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Artanh
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import FirstRungTensionMax
import HeldOddsFixedPoint
import HorizonCircle
import PoincareStep
import PostulateRAnalyticNoGo
import SMGaugeFromSU5

/-!
# The circle rapidity is not forced by the four candidate selectors

`PoincareStep.thermalRapidity` is the definition `artanh(1/(2π))`. This file
checks the four objects that were candidates to force that definition.

* KMS equilibrium (`HorizonScale`, used here through `HorizonCircle`) equates
  the Unruh and Gibbons–Hawking temperatures to `a = c H`. That acceleration
  is not the circle acceleration `c H / √(4π² − 1)`.
* Binary entropy reaches one bit only at lean `1/2`
  (`FirstRung.tension_eq_one_iff`). `μ_std` at the odds of that lean is
  `1/√2`, which is not `1/(2π)`. The vacuum lean of the circle celerity
  against horizon scale `1` is not `1/2`, so its tension is not the maximum.
* Fisher stationarity (`auxLag_stationary_iff`) holds at the circle celerity
  and at celerity `1`. The two responses differ, so the stationarity
  condition does not select one rapidity.
* The SU(5) Wilson line in `SMGaugeFromSU5` is the sign tuple
  `(1,1,1,-1,-1)`. Its commutant dimension is `12`, which is not `1/(2π)`.

Nothing here derives `tanh ψ = 1/(2π)`. That equality remains the definition.
-/

namespace ResNova.RapidityNotForced

open Real PoincareStep HeldOddsFixedPoint HeldResolutionOdds
open ResNova.HorizonCircle ResNova.MuStdDuality ResNova.PostulateRAnalyticNoGo

theorem circle_rapidity_is_definition :
    tanh thermalRapidity = (1 : ℝ) / (2 * Real.pi) := by
  unfold thermalRapidity
  exact tanh_artanh DeSitterGudermannianBridge.two_pi_latitude_mem_Ioo

/-- Equating the two horizon temperatures does not return the circle acceleration. -/
theorem kms_ne_circle {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    kmsAcceleration c H ≠ circleAcceleration c H := by
  intro h
  rw [circle_acceleration_eq] at h
  unfold kmsAcceleration at h
  have hpos : 0 < c * H := mul_pos hc hH
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hrad : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : 0 < sqrt (4 * Real.pi ^ 2 - 1) := sqrt_pos.mpr hrad
  have hmul : c * H * sqrt (4 * Real.pi ^ 2 - 1) = c * H := by
    calc
      c * H * sqrt (4 * Real.pi ^ 2 - 1)
          = (c * H) / sqrt (4 * Real.pi ^ 2 - 1) * sqrt (4 * Real.pi ^ 2 - 1) := by rw [← h]
      _ = c * H := by field_simp [hsqrt.ne']
  have hsqrt_eq : sqrt (4 * Real.pi ^ 2 - 1) = 1 := by
    apply mul_left_cancel₀ hpos.ne'
    simpa using hmul
  have hsq : 4 * Real.pi ^ 2 - 1 = 1 := by
    have := congrArg (fun t : ℝ => t ^ 2) hsqrt_eq
    rwa [sq_sqrt hrad.le, one_pow] at this
  nlinarith

/-- The entropy-maximizing lean has response `1/√2`, not the circle factor. -/
theorem entropy_max_mu_ne_circle :
    mu_std (odds (upLean (1 / 2))) ≠ (1 : ℝ) / (2 * Real.pi) := by
  rw [half_odds_mu_std]
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  rw [div_eq_div_iff (by positivity) (by positivity)] at h
  have hsqrt : Real.sqrt 2 < 2 := by
    have hlt : Real.sqrt 2 < Real.sqrt (4 : ℝ) :=
      Real.sqrt_lt_sqrt (by positivity) (by norm_num)
    have h4 : Real.sqrt (4 : ℝ) = 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num]
      exact Real.sqrt_sq (by norm_num)
    linarith
  nlinarith

/-- The circle celerity, read as a vacuum lean against scale `1`, is not lean `1/2`. -/
theorem circle_lean_not_entropy_max :
    vacuumLean (sinh thermalRapidity) 1 ≠ (2 : ℝ)⁻¹ := by
  intro h
  have hr := thermalRapidity_sinh
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hrad : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : 0 < sqrt (4 * Real.pi ^ 2 - 1) := sqrt_pos.mpr hrad
  have hs : 0 < sinh thermalRapidity := by
    rw [hr]
    positivity
  unfold vacuumLean at h
  have hden : sinh thermalRapidity + 1 ≠ 0 := by linarith
  rw [div_eq_iff hden] at h
  have hsinh : sinh thermalRapidity = 1 := by linarith
  rw [hr] at hsinh
  have hsqrt_eq : sqrt (4 * Real.pi ^ 2 - 1) = 1 := by
    field_simp [hsqrt.ne'] at hsinh
    linarith
  have hsq : 4 * Real.pi ^ 2 - 1 = 1 := by
    have := congrArg (fun t : ℝ => t ^ 2) hsqrt_eq
    rwa [sq_sqrt hrad.le, one_pow] at this
  nlinarith

theorem circle_lean_tension_ne_one :
    FirstRung.tension (vacuumLean (sinh thermalRapidity) 1) ≠ 1 := by
  intro h
  exact circle_lean_not_entropy_max ((FirstRung.tension_eq_one_iff _).mp h)

theorem muStd_eq_mu_std (x : ℝ) : muStd x = mu_std x := by
  unfold muStd mu_std
  rfl

/-- Stationarity holds at two different ratios, so it does not select the circle. -/
theorem fisher_stationarity_at_two_ratios :
    sinh thermalRapidity ≠ (1 : ℝ) ∧
      (sinh thermalRapidity) ^ 2 / 2
          - auxPotDeriv (muStd (sinh thermalRapidity)) = 0 ∧
      (1 : ℝ) ^ 2 / 2 - auxPotDeriv (muStd 1) = 0 ∧
      muStd (sinh thermalRapidity) ≠ muStd 1 := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hrad : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : 0 < sqrt (4 * Real.pi ^ 2 - 1) := sqrt_pos.mpr hrad
  have hx : 0 ≤ sinh thermalRapidity := by
    rw [thermalRapidity_sinh]
    positivity
  have hs := muStd_mem_Ico hx
  have h1 : (0 : ℝ) ≤ 1 := by norm_num
  have hs1 := muStd_mem_Ico h1
  refine ⟨?_, (auxLag_stationary_iff hx hs.1 hs.2).mpr rfl,
      (auxLag_stationary_iff h1 hs1.1 hs1.2).mpr rfl, ?_⟩
  · intro h
    rw [thermalRapidity_sinh] at h
    have hsqrt_eq : sqrt (4 * Real.pi ^ 2 - 1) = 1 := by
      field_simp [hsqrt.ne'] at h
      linarith
    have hsq : 4 * Real.pi ^ 2 - 1 = 1 := by
      have := congrArg (fun t : ℝ => t ^ 2) hsqrt_eq
      rwa [sq_sqrt hrad.le, one_pow] at this
    nlinarith
  · rw [muStd_eq_mu_std, thermalRapidity_mu, muStd_eq_mu_std, mu_std_fixed_point]
    intro h
    exact entropy_max_mu_ne_circle (by
      rw [half_odds_mu_std]
      exact h.symm)

/-- The proved Wilson line is five signs, three `+1` and two `-1`. -/
theorem wilson_entries_are_signs :
    SMFromSU5.w 0 = 1 ∧ SMFromSU5.w 1 = 1 ∧ SMFromSU5.w 2 = 1 ∧
      SMFromSU5.w 3 = -1 ∧ SMFromSU5.w 4 = -1 := by
  decide

/-- The proved Wilson invariant is the integer `12`, not the circle factor. -/
theorem wilson_commutant_ne_circle_factor :
    (SMFromSU5.commutantDim SMFromSU5.w : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) := by
  rw [SMFromSU5.wilson_commutant_is_sm]
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hlt : (1 : ℝ) / (2 * Real.pi) < 1 := by
    rw [div_lt_one (by positivity : (0 : ℝ) < 2 * Real.pi)]
    linarith
  nlinarith

#print axioms circle_rapidity_is_definition
#print axioms kms_ne_circle
#print axioms entropy_max_mu_ne_circle
#print axioms circle_lean_not_entropy_max
#print axioms circle_lean_tension_ne_one
#print axioms fisher_stationarity_at_two_ratios
#print axioms wilson_entries_are_signs
#print axioms wilson_commutant_ne_circle_factor

end ResNova.RapidityNotForced

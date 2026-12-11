import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import MuStdDuality
import PostulateReduction
import DeSitterGudermannianBridge

/-!
# The step Poincaré refused

Poincaré's 1900 fluid had inertial density `w/c²` and a latent reservoir at rest.
He called both a fiction. This module names them and proves what follows.

* The reservoir is the vacuum. With `c = 1`, its inertial density is its energy density.
* The vacuum's two-direction odds are the acceleration ratio `a / a_H`.
  The lean with those odds is `p = a / (a + a_H)`.
* The inertial response is the ratio of Unruh temperatures
  `a / √(a² + a_H²)`. That ratio is `μ_std(a/a_H)`, and it is also the
  normalized up-lean of `p`. The odds reading and the temperature reading
  are the same number.
* If the thermal response `μ_std` is the sine of the Rindler/de Sitter mixing
  angle, the cone angle on one thermal period is `2π μ_std`. A one-radian cone
  angle gives `tanh ψ = μ_std = 1/(2π)`. The distinguished rapidity is then
  `artanh(1/(2π))`, and the celerity and `μ_std` there are the identities in
  `DeSitterGudermannianBridge`. The one-radian condition is an input here; it
  is not rapidity one radian.

`a_H` is the horizon acceleration that defines the ratio. Setting it equal to
`c H_0` is a further cosmological identification, not a theorem of this file.
-/

namespace PoincareStep

open Real ResNova.MuStdDuality PostulateReduction DeSitterGudermannianBridge

/-- Inertial density of vacuum energy density `w`, in units `c = 1`. -/
def inertialDensity (w : ℝ) : ℝ := w

/-- Acceleration ratio against the horizon scale. -/
noncomputable def accelerationRatio (a aH : ℝ) : ℝ := a / aH

/-- Lean whose odds are the acceleration ratio. -/
noncomputable def vacuumLean (a aH : ℝ) : ℝ := a / (a + aH)

/-- Rapidity whose thermal response is the circle fraction `1/(2π)`. -/
noncomputable def thermalRapidity : ℝ := artanh ((1 : ℝ) / (2 * Real.pi))

theorem mu_std_eq_muStd (x : ℝ) : mu_std x = muStd x := by
  rfl

theorem mu_std_eq_uniqueness (x : ℝ) :
    mu_std x = ResNova.MuStdUniqueness.mu_std x := by
  rfl

theorem vacuumLean_mem {a aH : ℝ} (ha : 0 < a) (haH : 0 < aH) :
    0 < vacuumLean a aH ∧ vacuumLean a aH < 1 := by
  have hsum : 0 < a + aH := by linarith
  unfold vacuumLean
  constructor
  · exact div_pos ha hsum
  · rw [div_lt_one hsum]
    linarith

theorem odds_vacuumLean {a aH : ℝ} (ha : 0 < a) (haH : 0 < aH) :
    odds (vacuumLean a aH) = accelerationRatio a aH := by
  have hsum : a + aH ≠ 0 := by linarith
  have haH0 : aH ≠ 0 := haH.ne'
  unfold odds vacuumLean accelerationRatio
  field_simp [hsum, haH0]
  ring

theorem one_sub_vacuumLean {a aH : ℝ} (ha : 0 < a) (haH : 0 < aH) :
    1 - vacuumLean a aH = aH / (a + aH) := by
  have hsum : a + aH ≠ 0 := by linarith
  unfold vacuumLean
  field_simp [hsum]
  ring

/-- The normalized up-lean is the Unruh temperature ratio. -/
theorem normalized_lean_eq_temperature_ratio {a aH : ℝ} (ha : 0 < a) (haH : 0 < aH) :
    vacuumLean a aH / sqrt (vacuumLean a aH ^ 2 + (1 - vacuumLean a aH) ^ 2)
      = a / sqrt (a ^ 2 + aH ^ 2) := by
  have hsum : 0 < a + aH := by linarith
  have hsq : 0 < a ^ 2 + aH ^ 2 := by positivity
  have hden : vacuumLean a aH ^ 2 + (1 - vacuumLean a aH) ^ 2
      = (a ^ 2 + aH ^ 2) / (a + aH) ^ 2 := by
    rw [one_sub_vacuumLean ha haH]
    unfold vacuumLean
    field_simp [hsum.ne']
  rw [hden, sqrt_div hsq.le, sqrt_sq hsum.le]
  unfold vacuumLean
  field_simp [hsum.ne']

/-- Odds reading and temperature reading are the same inertial response. -/
theorem response_eq_mu_std {a aH : ℝ} (ha : 0 < a) (haH : 0 < aH) :
    mu_std (accelerationRatio a aH)
      = vacuumLean a aH / sqrt (vacuumLean a aH ^ 2 + (1 - vacuumLean a aH) ^ 2) := by
  rw [normalized_lean_eq_temperature_ratio ha haH, mu_std_eq_muStd, accelerationRatio]
  exact (muStd_eq_temperature_ratio a aH haH).symm

theorem thermalRapidity_sinh :
    sinh thermalRapidity = 1 / sqrt (4 * Real.pi ^ 2 - 1) := by
  simpa [thermalRapidity] using sinh_artanh_two_pi_latitude

theorem thermalRapidity_mu :
    mu_std (sinh thermalRapidity) = (1 : ℝ) / (2 * Real.pi) := by
  rw [thermalRapidity_sinh, mu_std_eq_uniqueness]
  exact mu_std_of_two_pi_celerity

theorem thermalRapidity_gudermannian :
    arcsin ((1 : ℝ) / (2 * Real.pi)) = arctan (sinh thermalRapidity) := by
  rw [thermalRapidity_sinh]
  exact gudermannian_two_pi_latitude

end PoincareStep

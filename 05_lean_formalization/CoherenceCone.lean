import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import DeSitterGudermannianBridge
import PostulateReduction
import MuStdUniqueness

/-!
# Cone angle and coherence-length matching at a de Sitter horizon

For positive proper acceleration `a` and horizon acceleration `aH`, define the
mixing sine `a / √(a² + aH²)`. The Rindler cone angle on one horizon period is
`2π` times that sine. Since the same ratio is `mu_std (a/aH)`, the statements

```text
cone angle = 1 radian
mu_std (a/aH) = 1/(2π)
a/aH = 1/√(4π² − 1)
```

are equivalent as algebra.

This file also separates two length scales. The full KMS-period wavelength is
`2π c² / √(a² + aH²)`; the e-folding length is smaller by `2π`, namely
`c² / √(a² + aH²)`. Matching the Rindler radius `c²/a` to the KMS wavelength is
exactly the one-radian cone condition. Matching it instead to the e-folding
length has no positive solution when `aH > 0`.

These are input-boundary theorems. They do not derive the one-radian cone
postulate, do not prove that heat transport switches at that angle, and do not
identify the resulting acceleration with a measured galactic scale.
-/

namespace ResNova.CoherenceCone

open Real PostulateReduction ResNova.MuStdUniqueness DeSitterGudermannianBridge

noncomputable section

/-- Effective quadrature acceleration of the local and horizon channels. -/
def effectiveAcceleration (a aH : ℝ) : ℝ := Real.sqrt (a ^ 2 + aH ^ 2)

/-- Mixing sine of the Rindler and de Sitter channels. -/
def mixingSine (a aH : ℝ) : ℝ := a / effectiveAcceleration a aH

/-- Rindler cone angle on one horizon period. -/
def coneAngle (a aH : ℝ) : ℝ := 2 * Real.pi * mixingSine a aH

/-- Rindler causal-horizon radius for proper acceleration `a`. -/
def rindlerRadius (c a : ℝ) : ℝ := c ^ 2 / a

/-- Full KMS-period wavelength of the quadrature thermal state. -/
def kmsWavelength (c a aH : ℝ) : ℝ :=
  2 * Real.pi * c ^ 2 / effectiveAcceleration a aH

/-- E-folding length of the same thermal correlator. -/
def efoldLength (c a aH : ℝ) : ℝ :=
  c ^ 2 / effectiveAcceleration a aH

/-- Circle celerity `1/√(4π² − 1)`. -/
def circleCelerity : ℝ := 1 / Real.sqrt (4 * Real.pi ^ 2 - 1)

theorem effectiveAcceleration_pos {a aH : ℝ} (haH : 0 < aH) :
    0 < effectiveAcceleration a aH := by
  unfold effectiveAcceleration
  exact sqrt_pos.mpr (by positivity)

theorem effectiveAcceleration_gt_self {a aH : ℝ} (ha : 0 < a) (haH : 0 < aH) :
    a < effectiveAcceleration a aH := by
  have hsq : a ^ 2 < a ^ 2 + aH ^ 2 := by nlinarith [sq_pos_of_pos haH]
  have hsqrt : Real.sqrt (a ^ 2) < Real.sqrt (a ^ 2 + aH ^ 2) :=
    sqrt_lt_sqrt (sq_nonneg a) hsq
  rw [sqrt_sq ha.le] at hsqrt
  exact hsqrt

theorem mixingSine_eq_temperature_ratio (a aH : ℝ) (haH : 0 < aH) :
    mixingSine a aH = PostulateReduction.muStd (a / aH) := by
  unfold mixingSine effectiveAcceleration
  exact muStd_eq_temperature_ratio a aH haH

theorem postulate_muStd_eq_mu_std (x : ℝ) :
    PostulateReduction.muStd x = mu_std x := rfl

theorem coneAngle_eq_two_pi_muStd (a aH : ℝ) (haH : 0 < aH) :
    coneAngle a aH = 2 * Real.pi * mu_std (a / aH) := by
  unfold coneAngle
  rw [mixingSine_eq_temperature_ratio a aH haH, postulate_muStd_eq_mu_std]

theorem coneAngle_one_iff_muStd {a aH : ℝ} (haH : 0 < aH) :
    coneAngle a aH = 1 ↔ mu_std (a / aH) = 1 / (2 * Real.pi) := by
  rw [coneAngle_eq_two_pi_muStd a aH haH]
  have hpi : 0 < 2 * Real.pi := by positivity
  constructor
  · intro h
    have hdiv := congrArg (fun z : ℝ => z / (2 * Real.pi)) h
    rwa [mul_div_cancel_left₀ _ hpi.ne'] at hdiv
  · intro h
    rw [h]
    field_simp [hpi.ne']

theorem circleCelerity_pos : 0 < circleCelerity := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hden : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  unfold circleCelerity
  exact one_div_pos.mpr (sqrt_pos.mpr hden)

theorem muStd_eq_two_pi_fraction_forward {x : ℝ} (hx : 0 < x)
    (h : mu_std x = 1 / (2 * Real.pi)) :
    x = circleCelerity := by
  have hs : 0 < Real.sqrt (1 + x ^ 2) := by positivity
  have hpi : 0 < 2 * Real.pi := by positivity
  have hcross : 2 * Real.pi * x = Real.sqrt (1 + x ^ 2) := by
    unfold mu_std at h
    field_simp [hs.ne', hpi.ne'] at h
    linarith
  have hsq : (2 * Real.pi * x) ^ 2 = 1 + x ^ 2 := by
    calc (2 * Real.pi * x) ^ 2 = (Real.sqrt (1 + x ^ 2)) ^ 2 := by rw [hcross]
      _ = 1 + x ^ 2 := by rw [sq_sqrt]; positivity
  have hcoef : 0 < 4 * Real.pi ^ 2 - 1 := by
    have hpi3 : (3 : ℝ) < Real.pi := pi_gt_three
    nlinarith
  have hxsq : x ^ 2 = 1 / (4 * Real.pi ^ 2 - 1) := by
    have : (4 * Real.pi ^ 2 - 1) * x ^ 2 = 1 := by nlinarith [hsq]
    field_simp [hcoef.ne']
    linarith
  have hrightsq : circleCelerity ^ 2 = 1 / (4 * Real.pi ^ 2 - 1) := by
    unfold circleCelerity
    rw [div_pow, one_pow, sq_sqrt hcoef.le]
  have hsame : x ^ 2 = circleCelerity ^ 2 := by rw [hxsq, hrightsq]
  have hsign := sq_eq_sq_iff_eq_or_eq_neg.mp hsame
  cases hsign with
  | inl hh => exact hh
  | inr hh =>
      have hcp := circleCelerity_pos
      nlinarith

theorem muStd_eq_two_pi_fraction_iff {x : ℝ} (hx : 0 < x) :
    mu_std x = 1 / (2 * Real.pi) ↔ x = circleCelerity := by
  constructor
  · exact muStd_eq_two_pi_fraction_forward hx
  · intro h
    rw [h]
    unfold circleCelerity
    exact mu_std_of_two_pi_celerity

theorem coneAngle_one_iff_circleCelerity {a aH : ℝ} (ha : 0 < a) (haH : 0 < aH) :
    coneAngle a aH = 1 ↔ a / aH = circleCelerity := by
  rw [coneAngle_one_iff_muStd haH]
  have hx : 0 < a / aH := div_pos ha haH
  exact muStd_eq_two_pi_fraction_iff hx

theorem kms_wavelength_match_iff_coneAngle {c a aH : ℝ}
    (hc : 0 < c) (ha : 0 < a) (haH : 0 < aH) :
    kmsWavelength c a aH = rindlerRadius c a ↔ coneAngle a aH = 1 := by
  have hc2 : c ^ 2 ≠ 0 := (sq_pos_of_pos hc).ne'
  have hA := effectiveAcceleration_pos (a := a) (aH := aH) haH
  have hAne : Real.sqrt (a ^ 2 + aH ^ 2) ≠ 0 := hA.ne'
  have ha_ne : a ≠ 0 := ha.ne'
  constructor
  · intro h
    unfold kmsWavelength rindlerRadius effectiveAcceleration at h
    have hcross : 2 * Real.pi * a = Real.sqrt (a ^ 2 + aH ^ 2) := by
      have hdiv := congrArg (fun z : ℝ => z / c ^ 2) h
      field_simp [hc2] at hdiv
      exact hdiv
    unfold coneAngle mixingSine effectiveAcceleration
    field_simp [hAne]
    nlinarith
  · intro h
    unfold coneAngle mixingSine effectiveAcceleration at h
    have hcross : 2 * Real.pi * a = Real.sqrt (a ^ 2 + aH ^ 2) := by
      field_simp [hAne] at h
      exact h
    have hfrac : 2 * Real.pi / Real.sqrt (a ^ 2 + aH ^ 2) = 1 / a := by
      field_simp [hAne, ha_ne]
      nlinarith
    unfold kmsWavelength rindlerRadius effectiveAcceleration
    calc
      2 * Real.pi * c ^ 2 / Real.sqrt (a ^ 2 + aH ^ 2)
          = c ^ 2 * (2 * Real.pi / Real.sqrt (a ^ 2 + aH ^ 2)) := by ring
      _ = c ^ 2 * (1 / a) := by rw [hfrac]
      _ = c ^ 2 / a := by ring

theorem kms_wavelength_match_iff_circleCelerity {c a aH : ℝ}
    (hc : 0 < c) (ha : 0 < a) (haH : 0 < aH) :
    kmsWavelength c a aH = rindlerRadius c a ↔ a / aH = circleCelerity := by
  rw [kms_wavelength_match_iff_coneAngle hc ha haH]
  exact coneAngle_one_iff_circleCelerity ha haH

/-- The e-folding-length alternative cannot match the Rindler radius for any
positive horizon acceleration. -/
theorem efoldLength_ne_rindlerRadius {c a aH : ℝ}
    (hc : 0 < c) (ha : 0 < a) (haH : 0 < aH) :
    efoldLength c a aH ≠ rindlerRadius c a := by
  have hc2 : c ^ 2 ≠ 0 := (sq_pos_of_pos hc).ne'
  have hAgt := effectiveAcceleration_gt_self ha haH
  have hApos := effectiveAcceleration_pos (a := a) (aH := aH) haH
  unfold efoldLength rindlerRadius effectiveAcceleration
  intro h
  have hrec : Real.sqrt (a ^ 2 + aH ^ 2) = a := by
    have hdiv := congrArg (fun z : ℝ => z / c ^ 2) h
    field_simp [hc2] at hdiv
    exact hdiv.symm
  change a < Real.sqrt (a ^ 2 + aH ^ 2) at hAgt
  rw [hrec] at hAgt
  exact (lt_irrefl a hAgt)


#print axioms effectiveAcceleration_pos
#print axioms effectiveAcceleration_gt_self
#print axioms mixingSine_eq_temperature_ratio
#print axioms postulate_muStd_eq_mu_std
#print axioms coneAngle_eq_two_pi_muStd
#print axioms coneAngle_one_iff_muStd
#print axioms circleCelerity_pos
#print axioms muStd_eq_two_pi_fraction_forward
#print axioms muStd_eq_two_pi_fraction_iff
#print axioms coneAngle_one_iff_circleCelerity
#print axioms kms_wavelength_match_iff_coneAngle
#print axioms kms_wavelength_match_iff_circleCelerity
#print axioms efoldLength_ne_rindlerRadius

end

end ResNova.CoherenceCone

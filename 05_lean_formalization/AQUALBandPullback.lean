import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic
import MuStdUniqueness

/-!
# G.O.D./AQUAL chiral-band pullback and local response coefficients

This module closes a small mathematical bridge only. The chiral-band coordinate is
identified with mu_std only as an explicit conditional hypothesis in the physical
interpretation; this file proves the algebraic map and coefficient bounds, not that
the identification is realized by a galaxy.

The AQUAL flux Jacobian has two transverse eigenvalues mu_std x and one parallel
eigenvalue mu_std x * (1 + 1/(1+x^2)). On the pulled-back band, a simple
uniform ellipticity enclosure is [1/sqrt(2), 3/2]. This enclosure is deliberately
coarser than the sharp analytic upper bound documented in the accompanying note.
-/

namespace ResNova.GODAQUALBandPullback

open ResNova.MuStdUniqueness
noncomputable section

/-- Upper endpoint of the existing chiral band, with theta = 0.70. -/
def chiralBandKappa : ℝ := Real.sqrt (91 / 100)

/-- Acceleration coordinate corresponding to chiralBandKappa under mu_std. -/
def accelerationBandUpper : ℝ := Real.sqrt 91 / 3

/-- Logarithmic slope x mu_std'(x) / mu_std(x). -/
def muStdLogSlope (x : ℝ) : ℝ := x * deriv mu_std x / mu_std x

/-- Derivative of the standard AQUAL interpolation function. -/
theorem mu_std_hasDerivAt (x : ℝ) :
    HasDerivAt mu_std (1 / Real.sqrt (1 + x ^ 2) ^ 3) x := by
  have hquot :=
    (hasDerivAt_id x).div (hasDerivAt_sqrt_one_add_sq x) (sqrt_one_add_sq_ne x)
  have hsq := sq_sqrt_one_add_sq x
  have hvalue :
      (1 * Real.sqrt (1 + x ^ 2) -
        x * (x / Real.sqrt (1 + x ^ 2))) / Real.sqrt (1 + x ^ 2) ^ 2 =
      1 / Real.sqrt (1 + x ^ 2) ^ 3 := by
    field_simp [sqrt_one_add_sq_ne x]
    rw [hsq]
    ring
  change HasDerivAt (fun y : ℝ => y / Real.sqrt (1 + y ^ 2))
    (1 / Real.sqrt (1 + x ^ 2) ^ 3) x
  exact hquot.congr_deriv hvalue

/-- Pointwise derivative, recovered from HasDerivAt. -/
theorem deriv_mu_std (x : ℝ) :
    deriv mu_std x = 1 / Real.sqrt (1 + x ^ 2) ^ 3 :=
  (mu_std_hasDerivAt x).deriv

/-- Logarithmic slope is exactly 1/(1+x^2) away from the zero branch. -/
theorem mu_std_log_slope (x : ℝ) (hx : 0 < x) :
    muStdLogSlope x = 1 / (1 + x ^ 2) := by
  unfold muStdLogSlope
  rw [deriv_mu_std]
  unfold mu_std
  have hsquare := sq_sqrt_one_add_sq x
  field_simp [hx.ne', sqrt_one_add_sq_ne x]
  rw [hsquare]
  ring

/-- At unit acceleration, mu_std is exactly the lower chiral-band endpoint. -/
theorem mu_std_at_unit :
    mu_std 1 = 1 / Real.sqrt 2 := by
  simp [mu_std]

/-- Square of the upper chiral-band endpoint. -/
theorem chiralBandKappa_sq :
    chiralBandKappa ^ 2 = 91 / 100 := by
  unfold chiralBandKappa
  rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 91 / 100)]

/-- Upper acceleration endpoint maps exactly to the upper chiral-band endpoint. -/
theorem mu_std_at_band_upper :
    mu_std accelerationBandUpper = chiralBandKappa := by
  have hsqrt91 : (Real.sqrt 91) ^ 2 = 91 :=
    Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 91)
  have hrad :
      1 + (Real.sqrt 91 / 3) ^ 2 = (10 / 3 : ℝ) ^ 2 := by
    rw [div_pow, hsqrt91]
    norm_num
  have hroot :
      Real.sqrt (1 + (Real.sqrt 91 / 3) ^ 2) = (10 / 3 : ℝ) := by
    rw [hrad, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 10 / 3)]
  unfold mu_std accelerationBandUpper chiralBandKappa
  rw [hroot]
  field_simp
  ring

/-- Transverse eigenvalue of the local AQUAL flux Jacobian. -/
def aqualTransverseEigenvalue (x : ℝ) : ℝ := mu_std x

/-- Parallel eigenvalue of the local AQUAL flux Jacobian. -/
def aqualParallelEigenvalue (x : ℝ) : ℝ :=
  mu_std x * (1 + 1 / (1 + x ^ 2))

/-- On x >= 1, mu_std is strictly positive and at most one. -/
lemma mu_std_bounds_on_unit_ray {x : ℝ} (hx : 1 ≤ x) :
    0 < mu_std x ∧ mu_std x ≤ 1 := by
  have hs : 0 < Real.sqrt (1 + x ^ 2) := sqrt_one_add_sq_pos x
  have hxpos : 0 < x := lt_of_lt_of_le zero_lt_one hx
  have habs : |mu_std x| ≤ 1 := by
    rw [mu_std, abs_div, abs_of_nonneg (Real.sqrt_nonneg _), div_le_one hs]
    exact Real.abs_le_sqrt (by nlinarith [sq_nonneg x])
  constructor
  · unfold mu_std
    positivity
  · exact le_trans (le_abs_self _) habs

/-- On x >= 1, the transverse eigenvalue is at least 1/sqrt(2). -/
lemma mu_std_lower_on_unit_ray {x : ℝ} (hx : 1 ≤ x) :
    1 / Real.sqrt 2 ≤ mu_std x := by
  have hxpos : 0 < x := lt_of_lt_of_le zero_lt_one hx
  have hx2 : 1 ≤ x ^ 2 := by nlinarith
  have hmu2 : mu_std x ^ 2 = x ^ 2 / (1 + x ^ 2) := by
    unfold mu_std
    rw [div_pow, sq_sqrt_one_add_sq]
  have hden : 0 < 1 + x ^ 2 := by positivity
  have hfrac : 1 / 2 ≤ x ^ 2 / (1 + x ^ 2) := by
    rw [le_div_iff₀ hden]
    nlinarith
  have htarget2 : (1 / Real.sqrt 2) ^ 2 = 1 / 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have htargetpos : 0 < 1 / Real.sqrt 2 := by positivity
  have hmupos : 0 < mu_std x := (mu_std_bounds_on_unit_ray hx).1
  by_contra hnot
  have hlt : mu_std x < 1 / Real.sqrt 2 := lt_of_not_ge hnot
  have hprod : 0 < (1 / Real.sqrt 2 - mu_std x) *
      (1 / Real.sqrt 2 + mu_std x) :=
    mul_pos (sub_pos.mpr hlt) (add_pos htargetpos hmupos)
  rw [show (1 / Real.sqrt 2 - mu_std x) *
      (1 / Real.sqrt 2 + mu_std x) =
      (1 / Real.sqrt 2) ^ 2 - mu_std x ^ 2 by ring] at hprod
  nlinarith [hmu2]

/-- Uniform ellipticity enclosure for both distinct eigenvalues on x >= 1.
The upper bound 3/2 is elementary; the sharper maximum is handled in the accompanying
analysis note but is not asserted as Lean-verified here. -/
theorem aqual_eigenvalues_uniformly_elliptic {x : ℝ} (hx : 1 ≤ x) :
    (1 / Real.sqrt 2 ≤ aqualTransverseEigenvalue x ∧
      aqualTransverseEigenvalue x ≤ 3 / 2) ∧
    (1 / Real.sqrt 2 ≤ aqualParallelEigenvalue x ∧
      aqualParallelEigenvalue x ≤ 3 / 2) := by
  have hmu := mu_std_bounds_on_unit_ray hx
  have hmulower := mu_std_lower_on_unit_ray hx
  have hx2 : 1 ≤ x ^ 2 := by nlinarith
  have hden : 0 < 1 + x ^ 2 := by positivity
  have hL0 : 0 ≤ 1 / (1 + x ^ 2) := by positivity
  have hLhalf : 1 / (1 + x ^ 2) ≤ 1 / 2 := by
    rw [div_le_iff₀ hden]
    nlinarith
  have hparallel_lower :
      mu_std x ≤ mu_std x * (1 + 1 / (1 + x ^ 2)) := by
    nlinarith [hmu.1, hL0]
  have hparallel_upper :
      mu_std x * (1 + 1 / (1 + x ^ 2)) ≤ 3 / 2 := by
    calc
      mu_std x * (1 + 1 / (1 + x ^ 2))
          ≤ 1 * (1 + 1 / (1 + x ^ 2)) :=
            mul_le_mul_of_nonneg_right hmu.2 (by linarith)
      _ ≤ 1 * (3 / 2) := by
            exact mul_le_mul_of_nonneg_left (by linarith) (by norm_num)
      _ = 3 / 2 := by ring
  constructor
  · constructor
    · exact hmulower
    · exact le_trans hmu.2 (by norm_num)
  · constructor
    · exact le_trans hmulower hparallel_lower
    · exact hparallel_upper

#print axioms mu_std_hasDerivAt
#print axioms mu_std_log_slope
#print axioms mu_std_at_unit
#print axioms chiralBandKappa_sq
#print axioms mu_std_at_band_upper
#print axioms aqual_eigenvalues_uniformly_elliptic

end ResNova.GODAQUALBandPullback

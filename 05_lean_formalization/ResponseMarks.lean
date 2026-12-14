import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import MuStdUniqueness

/-!
# Oscillation marks on the shape of μ_std

`μ_std(x) = x/√(1+x²)` is the response already fixed in `MuStdUniqueness`.
This file differentiates that shape. Two marks fall out of the derivatives.

* The logarithmic slope `x μ'/μ` equals `1/(1+x²)` wherever `x ≠ 0`.
  It equals `1/2` at celerity `±1`, and only there.
* The second derivative is `-3x (1+x²)^{-5/2}`. On `x > 0` its absolute
  value is three times the bend mass `x (1+x²)^{-5/2}`. That mass has one
  positive critical point, at `x = 1/2`, and the critical point is a
  strict maximum.

The circle fraction `1/(2π)` and the circle celerity `1/√(4π²−1)` are the
same closed forms named in `HorizonCircle`. Both miss these marks. The log
slope at the circle celerity equals `(4π²−1)/(4π²)`.

These are marks of the shape. The latitude stays the input
`artanh(1/(2π))` in `PoincareStep`. Graph curvature
`|μ''| / (1+(μ')²)^{3/2}` is a different function and is not computed here.
A match of either mark to a measured galactic scale is not a theorem of
this file.
-/

namespace ResNova.ResponseMarks

open Real ResNova.MuStdUniqueness

noncomputable section

/-- First derivative of `μ_std`: `(1+x²)^{-3/2}`. -/
def muStdDeriv (x : ℝ) : ℝ := (Real.sqrt (1 + x ^ 2) ^ 3)⁻¹

/-- Second derivative of `μ_std`: `-3x (1+x²)^{-5/2}`. -/
def muStdDeriv2 (x : ℝ) : ℝ := -3 * x / Real.sqrt (1 + x ^ 2) ^ 5

/-- Bend mass of the second derivative on the positive ray: `x (1+x²)^{-5/2}`. -/
def bendMass (x : ℝ) : ℝ := x / Real.sqrt (1 + x ^ 2) ^ 5

/-- Derivative of the bend mass: `(1-4x²) (1+x²)^{-7/2}`. -/
def bendMassDeriv (x : ℝ) : ℝ := (1 - 4 * x ^ 2) / Real.sqrt (1 + x ^ 2) ^ 7

/-- Circle celerity `1/√(4π²−1)`, the closed form of `sinh (artanh (1/(2π)))`. -/
def circleCelerity : ℝ := 1 / Real.sqrt (4 * Real.pi ^ 2 - 1)

theorem mu_std_hasDerivAt (x : ℝ) : HasDerivAt mu_std (muStdDeriv x) x := by
  have hs := hasDerivAt_sqrt_one_add_sq x
  have hid : HasDerivAt (fun y : ℝ => y) (1 : ℝ) x := hasDerivAt_id x
  have hne := sqrt_one_add_sq_ne x
  have hdiv := hid.fun_div hs hne
  have hsq := sq_sqrt_one_add_sq x
  have hval :
      (1 * Real.sqrt (1 + x ^ 2) - x * (x / Real.sqrt (1 + x ^ 2))) /
          Real.sqrt (1 + x ^ 2) ^ 2 = muStdDeriv x := by
    set s : ℝ := Real.sqrt (1 + x ^ 2) with hsdef
    have hsne : s ≠ 0 := by simpa [hsdef] using hne
    calc
      (1 * s - x * (x / s)) / s ^ 2 = (s ^ 2 - x ^ 2) / s ^ 3 := by
        field_simp [hsne]
      _ = (1 + x ^ 2 - x ^ 2) / s ^ 3 := by
        rw [show s ^ 2 = 1 + x ^ 2 by simpa [hsdef] using hsq]
      _ = 1 / s ^ 3 := by ring
      _ = muStdDeriv x := by simp [muStdDeriv, one_div, hsdef]
  have hmu := hdiv.congr_deriv hval
  unfold mu_std
  exact hmu

theorem deriv_mu_std (x : ℝ) : deriv mu_std x = muStdDeriv x :=
  (mu_std_hasDerivAt x).deriv

theorem muStdDeriv_hasDerivAt (x : ℝ) : HasDerivAt muStdDeriv (muStdDeriv2 x) x := by
  have hs := hasDerivAt_sqrt_one_add_sq x
  have hpow := hs.pow 3
  have hone : HasDerivAt (fun _ : ℝ => (1 : ℝ)) (0 : ℝ) x := hasDerivAt_const x 1
  have hne : Real.sqrt (1 + x ^ 2) ^ 3 ≠ 0 := pow_ne_zero 3 (sqrt_one_add_sq_ne x)
  have hdiv := hone.fun_div hpow hne
  have hval :
      (0 * Real.sqrt (1 + x ^ 2) ^ 3 -
          1 * (3 * Real.sqrt (1 + x ^ 2) ^ (3 - 1) *
            (x / Real.sqrt (1 + x ^ 2)))) /
          (Real.sqrt (1 + x ^ 2) ^ 3) ^ 2 = muStdDeriv2 x := by
    set s : ℝ := Real.sqrt (1 + x ^ 2) with hsdef
    have hsne : s ≠ 0 := sqrt_one_add_sq_ne x
    have hcoeff : 3 * s ^ (3 - 1) * (x / s) = 3 * x * s := by
      field_simp [hsne]
      ring
    calc
      (0 * s ^ 3 - 1 * (3 * s ^ (3 - 1) * (x / s))) / (s ^ 3) ^ 2
          = -(3 * x * s) / s ^ 6 := by
            rw [hcoeff]
            ring
      _ = -3 * x / s ^ 5 := by
            field_simp [hsne]
      _ = muStdDeriv2 x := by simp [muStdDeriv2, hsdef]
  have hmu := hdiv.congr_deriv hval
  have hfun :
      (fun y => 1 / ((fun y => Real.sqrt (1 + y ^ 2)) ^ 3) y) = muStdDeriv := by
    funext y
    simp [muStdDeriv, Pi.pow_apply, one_div]
  rw [hfun] at hmu
  exact hmu

theorem deriv_muStdDeriv (x : ℝ) : deriv muStdDeriv x = muStdDeriv2 x :=
  (muStdDeriv_hasDerivAt x).deriv

/-- Logarithmic slope of the response: `x μ'/μ = 1/(1+x²)`. -/
theorem log_slope_eq {x : ℝ} (hx : x ≠ 0) :
    x * muStdDeriv x / mu_std x = 1 / (1 + x ^ 2) := by
  set s : ℝ := Real.sqrt (1 + x ^ 2) with hsdef
  have hsne : s ≠ 0 := sqrt_one_add_sq_ne x
  have hsq : s ^ 2 = 1 + x ^ 2 := sq_sqrt_one_add_sq x
  calc
    x * muStdDeriv x / mu_std x
        = x * (s ^ 3)⁻¹ / (x / s) := by simp [muStdDeriv, mu_std, ← hsdef]
    _ = 1 / s ^ 2 := by field_simp [hx, hsne]
    _ = 1 / (1 + x ^ 2) := by rw [hsq]

theorem log_slope_at_unit : (1 : ℝ) * muStdDeriv 1 / mu_std 1 = 1 / 2 := by
  rw [log_slope_eq (by norm_num : (1 : ℝ) ≠ 0)]
  norm_num

/-- The log slope equals one half only at celerity `±1`. -/
theorem log_slope_eq_half_iff {x : ℝ} (hx : x ≠ 0) :
    x * muStdDeriv x / mu_std x = 1 / 2 ↔ x = 1 ∨ x = -1 := by
  rw [log_slope_eq hx]
  constructor
  · intro h
    have hden : 1 + x ^ 2 ≠ 0 := by positivity
    field_simp [hden] at h
    have hsqx : x ^ 2 = 1 := by linarith
    exact sq_eq_one_iff.mp hsqx
  · rintro (rfl | rfl) <;> norm_num

theorem half_ne_circle_fraction : (1 : ℝ) / 2 ≠ 1 / (2 * Real.pi) := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hlt : 1 / (2 * Real.pi) < (1 : ℝ) / 2 := by
    rw [div_lt_div_iff₀ (by positivity) (by norm_num : (0 : ℝ) < 2)]
    nlinarith
  exact (ne_of_lt hlt).symm

theorem bendMass_hasDerivAt (x : ℝ) : HasDerivAt bendMass (bendMassDeriv x) x := by
  have hs := hasDerivAt_sqrt_one_add_sq x
  have hpow := hs.pow 5
  have hid : HasDerivAt (fun y : ℝ => y) (1 : ℝ) x := hasDerivAt_id x
  have hne : Real.sqrt (1 + x ^ 2) ^ 5 ≠ 0 := pow_ne_zero 5 (sqrt_one_add_sq_ne x)
  have hdiv := hid.fun_div hpow hne
  have hsq := sq_sqrt_one_add_sq x
  have hval :
      (1 * Real.sqrt (1 + x ^ 2) ^ 5 -
          x * (5 * Real.sqrt (1 + x ^ 2) ^ (5 - 1) *
            (x / Real.sqrt (1 + x ^ 2)))) /
          (Real.sqrt (1 + x ^ 2) ^ 5) ^ 2 = bendMassDeriv x := by
    set s : ℝ := Real.sqrt (1 + x ^ 2) with hsdef
    have hsne : s ≠ 0 := sqrt_one_add_sq_ne x
    have hcoeff : 5 * s ^ (5 - 1) * (x / s) = 5 * x * s ^ 3 := by
      field_simp [hsne]
      ring
    have hsqs : s ^ 2 = 1 + x ^ 2 := by simpa [hsdef] using hsq
    calc
      (1 * s ^ 5 - x * (5 * s ^ (5 - 1) * (x / s))) / (s ^ 5) ^ 2
          = (s ^ 5 - 5 * x ^ 2 * s ^ 3) / s ^ 10 := by
            rw [hcoeff]
            ring
      _ = (s ^ 3 * (s ^ 2 - 5 * x ^ 2)) / s ^ 10 := by ring
      _ = (s ^ 2 - 5 * x ^ 2) / s ^ 7 := by
            field_simp [hsne]
      _ = (1 - 4 * x ^ 2) / s ^ 7 := by
            rw [hsqs]
            ring
      _ = bendMassDeriv x := by simp [bendMassDeriv, hsdef]
  have hmu := hdiv.congr_deriv hval
  unfold bendMass
  exact hmu

theorem bendMass_deriv_pos_of_lt_half {x : ℝ} (hx : 0 ≤ x) (hlt : x < 1 / 2) :
    0 < bendMassDeriv x := by
  have habs : |x| < |(1 : ℝ) / 2| := by
    rw [abs_of_nonneg hx, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
    exact hlt
  have hsq : x ^ 2 < (1 / 2) ^ 2 := (sq_lt_sq).mpr habs
  have hnum : 0 < 1 - 4 * x ^ 2 := by nlinarith [hsq]
  have hden : 0 < Real.sqrt (1 + x ^ 2) ^ 7 := pow_pos (sqrt_one_add_sq_pos x) 7
  rw [bendMassDeriv]
  exact div_pos hnum hden

theorem bendMass_deriv_neg_of_gt_half {x : ℝ} (hx : 1 / 2 < x) :
    bendMassDeriv x < 0 := by
  have hx0 : 0 < x := by linarith
  have habs : |(1 : ℝ) / 2| < |x| := by
    rw [abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2), abs_of_pos hx0]
    exact hx
  have hsq : (1 / 2) ^ 2 < x ^ 2 := (sq_lt_sq).mpr habs
  have hnum : 1 - 4 * x ^ 2 < 0 := by nlinarith [hsq]
  have hden : 0 < Real.sqrt (1 + x ^ 2) ^ 7 := pow_pos (sqrt_one_add_sq_pos x) 7
  rw [bendMassDeriv]
  exact div_neg_of_neg_of_pos hnum hden

/-- On the positive ray the bend mass is stationary only at celerity `1/2`. -/
theorem bendMass_critical_iff {x : ℝ} (hx : 0 < x) :
    bendMassDeriv x = 0 ↔ x = 1 / 2 := by
  constructor
  · intro h
    have hden : Real.sqrt (1 + x ^ 2) ^ 7 ≠ 0 := (pow_pos (sqrt_one_add_sq_pos x) 7).ne'
    rw [bendMassDeriv] at h
    have hnum : 1 - 4 * x ^ 2 = 0 := (div_eq_zero_iff.mp h).resolve_right hden
    have hquarter : x ^ 2 = (1 / 2) ^ 2 := by nlinarith [hnum]
    have : x = 1 / 2 ∨ x = -(1 / 2) := sq_eq_sq_iff_eq_or_eq_neg.mp hquarter
    exact this.resolve_right (by linarith)
  · rintro rfl
    rw [bendMassDeriv]
    have hnum : (1 : ℝ) - 4 * (1 / 2) ^ 2 = 0 := by norm_num
    rw [hnum, zero_div]

theorem bendMass_lt_of_lt_half {x : ℝ} (hx : 0 < x) (hlt : x < 1 / 2) :
    bendMass x < bendMass (1 / 2) := by
  have hcont : ContinuousOn bendMass (Set.Icc x (1 / 2)) :=
    (continuous_iff_continuousAt.mpr fun y => (bendMass_hasDerivAt y).continuousAt).continuousOn
  have hff' : ∀ y ∈ Set.Ioo x (1 / 2), HasDerivAt bendMass (bendMassDeriv y) y :=
    fun y _ => bendMass_hasDerivAt y
  obtain ⟨c, hc, hslope⟩ := exists_hasDerivAt_eq_slope bendMass bendMassDeriv hlt hcont hff'
  have hderiv : 0 < bendMassDeriv c :=
    bendMass_deriv_pos_of_lt_half (by linarith [hc.1, hx]) hc.2
  have hden : 0 < (1 : ℝ) / 2 - x := by linarith
  have hmul : 0 < bendMassDeriv c * ((1 : ℝ) / 2 - x) := mul_pos hderiv hden
  rw [hslope, div_mul_cancel₀ _ hden.ne'] at hmul
  linarith

theorem bendMass_lt_of_gt_half {x : ℝ} (hx : 1 / 2 < x) :
    bendMass x < bendMass (1 / 2) := by
  have hcont : ContinuousOn bendMass (Set.Icc (1 / 2) x) :=
    (continuous_iff_continuousAt.mpr fun y => (bendMass_hasDerivAt y).continuousAt).continuousOn
  have hff' : ∀ y ∈ Set.Ioo (1 / 2) x, HasDerivAt bendMass (bendMassDeriv y) y :=
    fun y _ => bendMass_hasDerivAt y
  obtain ⟨c, hc, hslope⟩ := exists_hasDerivAt_eq_slope bendMass bendMassDeriv hx hcont hff'
  have hderiv : bendMassDeriv c < 0 := bendMass_deriv_neg_of_gt_half hc.1
  have hden : 0 < x - (1 : ℝ) / 2 := by linarith
  have hmul : bendMassDeriv c * (x - (1 : ℝ) / 2) < 0 := mul_neg_of_neg_of_pos hderiv hden
  rw [hslope, div_mul_cancel₀ _ hden.ne'] at hmul
  linarith

theorem bendMass_lt_half {x : ℝ} (hx : 0 < x) (hne : x ≠ 1 / 2) :
    bendMass x < bendMass (1 / 2) := by
  by_cases hlt : x < 1 / 2
  · exact bendMass_lt_of_lt_half hx hlt
  · exact bendMass_lt_of_gt_half (lt_of_le_of_ne (not_lt.mp hlt) hne.symm)

/-- On `x ≥ 0`, `|μ''|` is three times the bend mass. -/
theorem abs_muStdDeriv2_eq {x : ℝ} (hx : 0 ≤ x) :
    |muStdDeriv2 x| = 3 * bendMass x := by
  have hden : 0 < Real.sqrt (1 + x ^ 2) ^ 5 := pow_pos (sqrt_one_add_sq_pos x) 5
  unfold muStdDeriv2 bendMass
  rw [abs_div, abs_of_pos hden, abs_mul, abs_neg, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 3),
    abs_of_nonneg hx]
  ring

/-- The absolute second derivative on the positive ray is strictly largest at `1/2`. -/
theorem abs_muStdDeriv2_lt_half {x : ℝ} (hx : 0 < x) (hne : x ≠ 1 / 2) :
    |muStdDeriv2 x| < |muStdDeriv2 (1 / 2)| := by
  rw [abs_muStdDeriv2_eq hx.le, abs_muStdDeriv2_eq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
  exact mul_lt_mul_of_pos_left (bendMass_lt_half hx hne) (by norm_num : (0 : ℝ) < 3)

theorem circleCelerity_pos : 0 < circleCelerity := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hden : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  unfold circleCelerity
  exact one_div_pos.mpr (sqrt_pos.mpr hden)

theorem circleCelerity_lt_half : circleCelerity < 1 / 2 := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hden : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : 0 < Real.sqrt (4 * Real.pi ^ 2 - 1) := sqrt_pos.mpr hden
  have htwo : (0 : ℝ) ≤ 2 := by norm_num
  have hlt : (2 : ℝ) < Real.sqrt (4 * Real.pi ^ 2 - 1) := by
    have hsqs : (2 : ℝ) ^ 2 < Real.sqrt (4 * Real.pi ^ 2 - 1) ^ 2 := by
      rw [sq_sqrt hden.le]
      nlinarith [hpi]
    have : |(2 : ℝ)| < |Real.sqrt (4 * Real.pi ^ 2 - 1)| := (sq_lt_sq).mp hsqs
    simpa [abs_of_nonneg htwo, abs_of_pos hsqrt] using this
  unfold circleCelerity
  rw [div_lt_div_iff₀ hsqrt (by norm_num : (0 : ℝ) < 2)]
  linarith

theorem half_ne_circle_celerity : (1 : ℝ) / 2 ≠ circleCelerity :=
  (ne_of_lt circleCelerity_lt_half).symm

theorem log_slope_at_circle :
    circleCelerity * muStdDeriv circleCelerity / mu_std circleCelerity =
      (4 * Real.pi ^ 2 - 1) / (4 * Real.pi ^ 2) := by
  have hne : circleCelerity ≠ 0 := circleCelerity_pos.ne'
  rw [log_slope_eq hne]
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hden : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : 0 < Real.sqrt (4 * Real.pi ^ 2 - 1) := sqrt_pos.mpr hden
  have hsq : Real.sqrt (4 * Real.pi ^ 2 - 1) ^ 2 = 4 * Real.pi ^ 2 - 1 := sq_sqrt hden.le
  unfold circleCelerity
  field_simp [hsqrt.ne']
  rw [hsq]
  ring

theorem circle_log_slope_gt_half :
    (1 : ℝ) / 2 < (4 * Real.pi ^ 2 - 1) / (4 * Real.pi ^ 2) := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 2) (by positivity)]
  nlinarith

theorem log_slope_at_circle_gt_half :
    1 / 2 < circleCelerity * muStdDeriv circleCelerity / mu_std circleCelerity := by
  rw [log_slope_at_circle]
  exact circle_log_slope_gt_half

theorem circle_log_slope_ne_fraction :
    (4 * Real.pi ^ 2 - 1) / (4 * Real.pi ^ 2) ≠ 1 / (2 * Real.pi) := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hp : 0 < Real.pi := by linarith
  have hquad : 0 < 8 * Real.pi ^ 2 - 4 * Real.pi - 2 := by nlinarith
  have hpoly : 0 < 8 * Real.pi ^ 3 - 4 * Real.pi ^ 2 - 2 * Real.pi := by
    calc
      0 < Real.pi * (8 * Real.pi ^ 2 - 4 * Real.pi - 2) := mul_pos hp hquad
      _ = 8 * Real.pi ^ 3 - 4 * Real.pi ^ 2 - 2 * Real.pi := by ring
  refine ne_of_gt ?_
  rw [div_lt_div_iff₀ (by positivity) (by positivity)]
  nlinarith [hpoly]

theorem bendMass_circle_lt_half : bendMass circleCelerity < bendMass (1 / 2) :=
  bendMass_lt_half circleCelerity_pos half_ne_circle_celerity.symm

/-- The unit mark, the bend mark, and the circle's own log slope all miss `1/(2π)`. -/
theorem oscillation_marks_miss_the_circle :
    (1 : ℝ) * muStdDeriv 1 / mu_std 1 ≠ 1 / (2 * Real.pi) ∧
      (1 : ℝ) / 2 ≠ circleCelerity ∧
      circleCelerity * muStdDeriv circleCelerity / mu_std circleCelerity ≠
        1 / (2 * Real.pi) := by
  refine ⟨?_, half_ne_circle_celerity, ?_⟩
  · rw [log_slope_at_unit]
    exact half_ne_circle_fraction
  · rw [log_slope_at_circle]
    exact circle_log_slope_ne_fraction

end

end ResNova.ResponseMarks

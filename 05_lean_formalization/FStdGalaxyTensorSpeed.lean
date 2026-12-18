import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.SpecialFunctions.Arsinh
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic
import SZStdEmbedding

/-!
# Galactic tensor speed for `F_std(Y)`

This module uses the Bekenstein–Milgrom argument `Y`, not the `SZStdEmbedding.Fstd`
argument `x = √Y`. The two functions are the same law:

`F_std(x²) = 2 · SZStdEmbedding.Fstd(x)` for `x ≥ 0`,

and `deriv F_std (x²) = μ_std(x)`. Differentiating `SZStdEmbedding.Fstd` itself
returns `x · μ_std(x)`, which is the other normalization. Do not mix them.

## Proved here (proved* once `lean_check` passes)

* `F_std_recovers_mu_std`: `deriv F_std (x²) = μ_std(x)` for `x ≥ 0`.
* `F_std_transverse_nonneg`: `0 ≤ deriv F_std Y` for `Y ≥ 0`.
* `F_std_longitudinal_nonneg`: `0 ≤ deriv F_std Y + 2 Y deriv (deriv F_std) Y` for `Y ≥ 0`.
* `F_std_aniso_pos`: both anisotropic remainders are positive for `Y > 0`.
* `F_std_disp_subluminal`: `k / √(k² + m²) < 1` for `k > 0`, `m² > 0`.

At `Y = 0` the first derivative is `0`. The classical second derivative blows up
like `Y^(−1/2)`, so `deriv (deriv F_std) 0` is Mathlib's junk value `0`. The
longitudinal combination still vanishes there because it is multiplied by `Y`.

## Recorded, not proved as a metric theorem

`Y = q^{μν} ∂_μ φ ∂_ν φ / a₀²` is algebraic in the metric: a scalar has
`∇_μ φ = ∂_μ φ`, so `Y` contains no derivative of `g_{αβ}`. The second variation
of `√(-g) F_std(Y)` therefore adds no second derivative of a metric perturbation
`h_{αβ}`, for every polarization and every direction. The high-frequency
principal symbol stays the Einstein–Hilbert symbol `g^{μν} k_μ k_ν = 0`, i.e.
`c_T = c`. The same algebraic count applies to the AeST Maxwell term
`-(K_B/2) F_{μν} F^{μν}`: the field strength of a 1-form has no Christoffel
symbols, and index raising is algebraic in `g`. Neither term moves the principal
symbol when `A_μ` tilts. Lower-order shifts and the on-shell Lichnerowicz
cancellation of the isotropic `−F/2` piece are outside this file.

## Not claimed

Uniqueness of `F_std` (O1), a redshift law for `a₀` (O2), Bullet lensing (O9),
and full AeST ghost-freedom in `K_B` and `K₂`.
-/

noncomputable section

namespace FStdGalaxyTensorSpeed

open Real Set Filter

/-- `μ_std(x) = x / √(1 + x²)`. -/
def mu_std (x : ℝ) : ℝ := x / Real.sqrt (1 + x ^ 2)

/-- `F_std(Y) = √(Y(1+Y)) − arsinh(√Y)`, with value `0` for `Y ∈ [-1, 0]`. -/
def F_std (Y : ℝ) : ℝ := Real.sqrt (Y * (1 + Y)) - Real.arsinh (Real.sqrt Y)

/-- Plus-polarization anisotropic remainder, `Y^(3/2) (Y + 5/4) / (1+Y)^(3/2)`. -/
def aniso_plus (Y : ℝ) : ℝ :=
  Y ^ (3 / 2 : ℝ) * (Y + 5 / 4) / (1 + Y) ^ (3 / 2 : ℝ)

/-- Cross-polarization anisotropic remainder, `Y^(3/2) / √(1+Y)`. -/
def aniso_cross (Y : ℝ) : ℝ := Y ^ (3 / 2 : ℝ) / Real.sqrt (1 + Y)

theorem F_std_zero : F_std 0 = 0 := by
  simp [F_std, Real.sqrt_zero, Real.arsinh_zero]

theorem F_std_of_nonpos {Y : ℝ} (hYlo : -1 ≤ Y) (hYhi : Y ≤ 0) : F_std Y = 0 := by
  have hprod : Y * (1 + Y) ≤ 0 := by nlinarith
  simp [F_std, Real.sqrt_eq_zero_of_nonpos hprod, Real.sqrt_eq_zero_of_nonpos hYhi,
    Real.arsinh_zero]

/-- The two normalizations are one function. -/
theorem F_std_eq_two_Fstd {x : ℝ} (hx : 0 ≤ x) :
    F_std (x ^ 2) = 2 * SZStdEmbedding.Fstd x := by
  unfold F_std SZStdEmbedding.Fstd
  have hsq : Real.sqrt (x ^ 2) = x := Real.sqrt_sq hx
  rw [Real.sqrt_mul (sq_nonneg x), hsq]
  field_simp

theorem hasDerivAt_F_std_pos {Y : ℝ} (hY : 0 < Y) :
    HasDerivAt F_std (Real.sqrt (Y / (1 + Y))) Y := by
  have hev : F_std =ᶠ[nhds Y] fun z => 2 * SZStdEmbedding.Jstd z := by
    filter_upwards [eventually_gt_nhds hY] with z hz
    have h := F_std_eq_two_Fstd (Real.sqrt_nonneg z)
    simpa [SZStdEmbedding.Jstd, Real.sq_sqrt hz.le] using h
  have hJ := (SZStdEmbedding.hasDerivAt_Jstd hY).const_mul 2
  refine (hJ.congr_of_eventuallyEq hev).congr_deriv ?_
  simp only [SZStdEmbedding.muStd]
  rw [Real.sq_sqrt hY.le, Real.sqrt_div hY.le]
  field_simp

theorem deriv_F_std_pos {Y : ℝ} (hY : 0 < Y) :
    deriv F_std Y = Real.sqrt (Y / (1 + Y)) :=
  (hasDerivAt_F_std_pos hY).deriv

/-- Closed form of `F_std''` on `Y > 0`: `√(1+Y) / (2 (1+Y)² √Y)`. -/
theorem hasDerivAt_sqrt_frac {Y : ℝ} (hY : 0 < Y) :
    HasDerivAt (fun z : ℝ => Real.sqrt (z / (1 + z)))
      (Real.sqrt (1 + Y) / (2 * (1 + Y) ^ 2 * Real.sqrt Y)) Y := by
  have hden0 : 1 + Y ≠ 0 := by linarith
  have hid : HasDerivAt (fun z : ℝ => z) 1 Y := hasDerivAt_id Y
  have hlin : HasDerivAt (fun z : ℝ => 1 + z) 1 Y := (hasDerivAt_id Y).const_add 1
  have hdiv : HasDerivAt (fun z : ℝ => z / (1 + z))
      ((1 * (1 + Y) - Y * 1) / (1 + Y) ^ 2) Y := hid.div hlin hden0
  have hdiv' : HasDerivAt (fun z : ℝ => z / (1 + z)) (1 / (1 + Y) ^ 2) Y :=
    hdiv.congr_deriv (by field_simp; ring)
  have harg : Y / (1 + Y) ≠ 0 := div_ne_zero hY.ne' hden0
  refine (hdiv'.sqrt harg).congr_deriv ?_
  rw [Real.sqrt_div hY.le]
  field_simp

theorem hasDerivAt_deriv_F_std {Y : ℝ} (hY : 0 < Y) :
    HasDerivAt (deriv F_std) (Real.sqrt (1 + Y) / (2 * (1 + Y) ^ 2 * Real.sqrt Y)) Y := by
  have hfp := hasDerivAt_sqrt_frac hY
  have hev : deriv F_std =ᶠ[nhds Y] fun z => Real.sqrt (z / (1 + z)) := by
    filter_upwards [eventually_gt_nhds hY] with z hz
    exact deriv_F_std_pos hz
  exact hfp.congr_of_eventuallyEq hev

theorem deriv_deriv_F_std_pos {Y : ℝ} (hY : 0 < Y) :
    deriv (deriv F_std) Y = Real.sqrt (1 + Y) / (2 * (1 + Y) ^ 2 * Real.sqrt Y) :=
  (hasDerivAt_deriv_F_std hY).deriv

/-! Bound used only to reach the derivative at `Y = 0`. -/

private theorem cube_sub_Fstd_nonneg {u : ℝ} (hu : 0 ≤ u) :
    0 ≤ u ^ 3 / 3 - SZStdEmbedding.Fstd u := by
  let cube : ℝ → ℝ := fun t => t ^ 3 / 3
  let f : ℝ → ℝ := cube - SZStdEmbedding.Fstd
  have hmono : MonotoneOn f (Ici 0) := by
    refine monotoneOn_of_deriv_nonneg (convex_Ici 0) ?_ ?_ ?_
    · have hcontF : Continuous SZStdEmbedding.Fstd :=
        continuous_iff_continuousAt.mpr fun x => (SZStdEmbedding.hasDerivAt_Fstd x).continuousAt
      exact (Continuous.sub ((continuous_id.pow 3).div_const 3) hcontF).continuousOn
    · intro x hx
      rw [interior_Ici] at hx
      have hpow : HasDerivAt (fun t : ℝ => t ^ 3) (3 * x ^ 2) x := by
        simpa using hasDerivAt_pow 3 x
      have hcube : HasDerivAt cube (x ^ 2) x :=
        (hpow.div_const 3).congr_deriv (by field_simp)
      exact (hcube.sub (SZStdEmbedding.hasDerivAt_Fstd x)).differentiableAt.differentiableWithinAt
    · intro x hx
      rw [interior_Ici] at hx
      have hpow : HasDerivAt (fun t : ℝ => t ^ 3) (3 * x ^ 2) x := by
        simpa using hasDerivAt_pow 3 x
      have hcube : HasDerivAt cube (x ^ 2) x :=
        (hpow.div_const 3).congr_deriv (by field_simp)
      rw [(hcube.sub (SZStdEmbedding.hasDerivAt_Fstd x)).deriv]
      have hsq : (1 : ℝ) ≤ 1 + x ^ 2 := by nlinarith [sq_nonneg x]
      have hs : (1 : ℝ) ≤ Real.sqrt (1 + x ^ 2) := by
        simpa [Real.sqrt_one] using Real.sqrt_le_sqrt hsq
      have hden : 0 < Real.sqrt (1 + x ^ 2) := Real.sqrt_pos.mpr (by positivity)
      have hinv : 1 / Real.sqrt (1 + x ^ 2) ≤ 1 := (div_le_one hden).mpr hs
      have hdiff : 0 ≤ 1 - 1 / Real.sqrt (1 + x ^ 2) := sub_nonneg.mpr hinv
      have hprod : 0 ≤ x ^ 2 * (1 - 1 / Real.sqrt (1 + x ^ 2)) :=
        mul_nonneg (sq_nonneg x) hdiff
      have hrewrite :
          x ^ 2 - x ^ 2 / Real.sqrt (1 + x ^ 2) =
            x ^ 2 * (1 - 1 / Real.sqrt (1 + x ^ 2)) := by
        field_simp
      rw [hrewrite]
      exact hprod
  have h0 : f 0 = 0 := by
    simp [f, cube, Pi.sub_apply, SZStdEmbedding.Fstd, Real.arsinh_zero]
  have hle : f 0 ≤ f u := hmono (by simp) (by simpa using hu) hu
  have hfu : 0 ≤ f u := by simpa [h0] using hle
  simpa [f, cube, Pi.sub_apply] using hfu

private theorem Fstd_nonneg_on_nonneg {u : ℝ} (hu : 0 ≤ u) : 0 ≤ SZStdEmbedding.Fstd u := by
  have hmono : MonotoneOn SZStdEmbedding.Fstd (Ici 0) := by
    refine monotoneOn_of_deriv_nonneg (convex_Ici 0) ?_ ?_ ?_
    · have hcontF : Continuous SZStdEmbedding.Fstd :=
        continuous_iff_continuousAt.mpr fun x => (SZStdEmbedding.hasDerivAt_Fstd x).continuousAt
      exact hcontF.continuousOn
    · intro x hx
      rw [interior_Ici] at hx
      exact (SZStdEmbedding.hasDerivAt_Fstd x).differentiableAt.differentiableWithinAt
    · intro x hx
      rw [interior_Ici] at hx
      rw [(SZStdEmbedding.hasDerivAt_Fstd x).deriv, SZStdEmbedding.Fstd_deriv_eq]
      unfold SZStdEmbedding.muStd
      exact mul_nonneg hx.le (div_nonneg hx.le (Real.sqrt_nonneg _))
  have h0 : SZStdEmbedding.Fstd 0 = 0 := by simp [SZStdEmbedding.Fstd, Real.arsinh_zero]
  simpa [h0] using hmono (by simp) (by simpa using hu) hu

private theorem F_std_slope_bound {Y : ℝ} (hY : 0 < Y) :
    |slope F_std 0 Y| ≤ (2 / 3) * Real.sqrt Y := by
  have hF : F_std Y = 2 * SZStdEmbedding.Fstd (Real.sqrt Y) := by
    simpa [Real.sq_sqrt hY.le] using F_std_eq_two_Fstd (Real.sqrt_nonneg Y)
  have hFstd : SZStdEmbedding.Fstd (Real.sqrt Y) ≤ (Real.sqrt Y) ^ 3 / 3 := by
    have h := cube_sub_Fstd_nonneg (Real.sqrt_nonneg Y)
    simpa [sub_nonneg] using h
  have hposF : 0 ≤ F_std Y := by
    rw [hF]
    exact mul_nonneg (by norm_num) (Fstd_nonneg_on_nonneg (Real.sqrt_nonneg Y))
  have hslope : slope F_std 0 Y = F_std Y / Y := by
    rw [slope_def_field, F_std_zero, sub_zero, sub_zero]
  rw [hslope, abs_of_nonneg (div_nonneg hposF hY.le), hF]
  have hcu : (Real.sqrt Y) ^ 3 = Y * Real.sqrt Y := by
    calc
      (Real.sqrt Y) ^ 3 = (Real.sqrt Y) ^ 2 * Real.sqrt Y := by ring
      _ = Y * Real.sqrt Y := by rw [Real.sq_sqrt hY.le]
  have hmul :=
    mul_le_mul_of_nonneg_left hFstd (by norm_num : (0 : ℝ) ≤ 2)
  have hdiv := div_le_div_of_nonneg_right hmul hY.le
  calc
    2 * SZStdEmbedding.Fstd (Real.sqrt Y) / Y ≤ (2 * ((Real.sqrt Y) ^ 3 / 3)) / Y := hdiv
    _ = (2 / 3) * (Y * Real.sqrt Y) / Y := by rw [hcu]; ring
    _ = (2 / 3) * Real.sqrt Y := by field_simp

theorem hasDerivAt_F_std_zero : HasDerivAt F_std 0 0 := by
  rw [hasDerivAt_iff_tendsto_slope_left_right]
  constructor
  · have hev :
        slope F_std 0 =ᶠ[nhdsWithin (0 : ℝ) (Iio 0)] fun _ => (0 : ℝ) := by
      filter_upwards [Ioo_mem_nhdsLT (show (-1 : ℝ) < 0 by norm_num)] with Y hY
      have hF : F_std Y = 0 := F_std_of_nonpos (le_of_lt hY.1) (le_of_lt hY.2)
      rw [slope_def_field, hF, F_std_zero]
      simp
    exact tendsto_const_nhds.congr' hev.symm
  · rw [tendsto_zero_iff_norm_tendsto_zero]
    have hbound : ∀ᶠ Y in nhdsWithin (0 : ℝ) (Ioi 0),
        ‖slope F_std 0 Y‖ ≤ (2 / 3) * Real.sqrt Y := by
      filter_upwards [self_mem_nhdsWithin] with Y hY
      have hY' : 0 < Y := by simpa using hY
      simpa [Real.norm_eq_abs] using F_std_slope_bound hY'
    have hsqrt : Tendsto (fun Y : ℝ => (2 / 3) * Real.sqrt Y)
        (nhdsWithin (0 : ℝ) (Ioi 0)) (nhds 0) := by
      have hsqrt0 : Tendsto (fun Y : ℝ => (2 / 3) * Real.sqrt Y) (nhds (0 : ℝ)) (nhds 0) := by
        have h := Real.continuous_sqrt.tendsto (0 : ℝ)
        simpa [Real.sqrt_zero] using tendsto_const_nhds.mul h
      exact hsqrt0.mono_left nhdsWithin_le_nhds
    exact squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) hbound hsqrt

theorem deriv_F_std_zero : deriv F_std 0 = 0 :=
  hasDerivAt_F_std_zero.deriv

theorem Y_mul_sqrt_eq_rpow {Y : ℝ} (hY : 0 < Y) :
    Y * Real.sqrt Y = Y ^ (3 / 2 : ℝ) := by
  rw [Real.sqrt_eq_rpow, mul_comm, ← Real.rpow_add_one hY.ne']
  congr 1
  norm_num

theorem aniso_cross_eq_Y_deriv {Y : ℝ} (hY : 0 < Y) :
    aniso_cross Y = Y * deriv F_std Y := by
  rw [deriv_F_std_pos hY, aniso_cross, Real.sqrt_div hY.le, ← Y_mul_sqrt_eq_rpow hY]
  field_simp

theorem aniso_plus_eq_quadratic {Y : ℝ} (hY : 0 < Y) :
    aniso_plus Y = Y * deriv F_std Y + Y ^ 2 * deriv (deriv F_std) Y / 2 := by
  have h1 : 0 < 1 + Y := by linarith
  rw [deriv_F_std_pos hY, deriv_deriv_F_std_pos hY, aniso_plus, Real.sqrt_div hY.le,
    ← Y_mul_sqrt_eq_rpow hY]
  have hden : (1 + Y) ^ (3 / 2 : ℝ) = (1 + Y) * Real.sqrt (1 + Y) := by
    rw [Real.sqrt_eq_rpow, mul_comm, ← Real.rpow_add_one h1.ne' (1 / 2)]
    congr 1
    norm_num
  rw [hden]
  field_simp
  rw [Real.sq_sqrt hY.le, Real.sq_sqrt h1.le]
  ring

/-- `deriv F_std` at `x²` is `μ_std(x)`. -/
theorem F_std_recovers_mu_std {x : ℝ} (hx : 0 ≤ x) :
    deriv F_std (x ^ 2) = mu_std x := by
  by_cases hx0 : x = 0
  · subst hx0
    simp [mu_std, deriv_F_std_zero]
  · have hxpos : 0 < x := lt_of_le_of_ne hx (Ne.symm hx0)
    have hY : 0 < x ^ 2 := by positivity
    rw [deriv_F_std_pos hY, mu_std, Real.sqrt_div (sq_nonneg x), Real.sqrt_sq hx]

/-- Transverse Hessian factor `F'`. -/
theorem F_std_transverse_nonneg {Y : ℝ} (hY : 0 ≤ Y) : 0 ≤ deriv F_std Y := by
  by_cases h0 : Y = 0
  · simp [h0, deriv_F_std_zero]
  · have hpos : 0 < Y := lt_of_le_of_ne hY (Ne.symm h0)
    rw [deriv_F_std_pos hpos]
    exact Real.sqrt_nonneg _

/-- Longitudinal factor `F' + 2 Y F''`. -/
theorem F_std_longitudinal_nonneg {Y : ℝ} (hY : 0 ≤ Y) :
    0 ≤ deriv F_std Y + 2 * Y * deriv (deriv F_std) Y := by
  by_cases h0 : Y = 0
  · simp [h0, deriv_F_std_zero, mul_zero, zero_mul]
  · have hpos : 0 < Y := lt_of_le_of_ne hY (Ne.symm h0)
    have h1 : 0 ≤ deriv F_std Y := F_std_transverse_nonneg hY
    have h2 : 0 ≤ deriv (deriv F_std) Y := by
      rw [deriv_deriv_F_std_pos hpos]
      exact div_nonneg (Real.sqrt_nonneg _) (by positivity)
    exact add_nonneg h1 (mul_nonneg (mul_nonneg (by norm_num) hY) h2)

theorem F_std_aniso_pos {Y : ℝ} (hY : 0 < Y) :
    0 < aniso_plus Y ∧ 0 < aniso_cross Y := by
  have hY32 : 0 < Y ^ (3 / 2 : ℝ) := Real.rpow_pos_of_pos hY _
  have h1 : 0 < 1 + Y := by linarith
  have h132 : 0 < (1 + Y) ^ (3 / 2 : ℝ) := Real.rpow_pos_of_pos h1 _
  have h5 : 0 < Y + 5 / 4 := by linarith
  have hsqrt : 0 < Real.sqrt (1 + Y) := Real.sqrt_pos.mpr h1
  constructor
  · unfold aniso_plus
    exact div_pos (mul_pos hY32 h5) h132
  · unfold aniso_cross
    exact div_pos hY32 hsqrt

/-- Massive dispersion stays strictly below the null phase speed. -/
theorem F_std_disp_subluminal {k m2 : ℝ} (hk : 0 < k) (hm : 0 < m2) :
    k / Real.sqrt (k ^ 2 + m2) < 1 := by
  have hsum : 0 < k ^ 2 + m2 := by positivity
  have hs : 0 < Real.sqrt (k ^ 2 + m2) := Real.sqrt_pos.mpr hsum
  rw [div_lt_one hs]
  have hlt : Real.sqrt (k ^ 2) < Real.sqrt (k ^ 2 + m2) :=
    Real.sqrt_lt_sqrt (sq_nonneg k) (by linarith)
  simpa [Real.sqrt_sq hk.le] using hlt

end FStdGalaxyTensorSpeed

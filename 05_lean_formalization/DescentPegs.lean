import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Artanh
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import HorizonCircle
import PoincareStep

/-!
# One radian and the circle fraction sit on opposite sides of the horizon

A candidate passes a peg only by a proved equality. A disagreement is a stop.
The angle is read first. A full turn is a later normalization, and it is not
allowed to select the latitude by being inserted at the start.

Two readings of one radian are checked against the named circle fraction
`1/(2π)` and against the KMS horizon `a_H = c H`.

* Rapidity one radian means `ψ = 1`. Its latitude is `tanh 1` and its celerity
  is `sinh 1`. That celerity is strictly above `1`, so `a_H * sinh 1` is
  strictly above `a_H`.
* Gudermannian one radian means `arcsin (tanh ψ) = 1`. Its latitude is `sin 1`
  and its celerity is `sinh (artanh (sin 1))`. That celerity is strictly above
  `1`, so this acceleration is also strictly above `a_H`.
* The named circle fraction has celerity `1/√(4π² − 1)`, which is strictly
  below `1`. Its acceleration is strictly below `a_H`.

`tanh 1`, `sin 1`, and `1/(2π)` are three different numbers. The two
one-radian readings do not agree with each other, and neither agrees with the
circle fraction. The one-radian accelerations and the circle acceleration sit
on opposite sides of `a_H`.

Nothing here selects a latitude. The locked statement remains the one in
`PoincareStep`: on a positive horizon scale the odds reading and the Unruh
temperature reading are `μ_std`. The rapidity stays an input, as
`RapidityNotForced` records. Matching any of these accelerations to a measured
galactic scale is not a theorem of this file.
-/

namespace ResNova.DescentPegs

open Real PoincareStep ResNova.HorizonCircle

theorem tanh_lt_tanh {x y : ℝ} (hxy : x < y) : tanh x < tanh y := by
  have hx : tanh x ∈ Set.Ioo (-1) 1 := ⟨neg_one_lt_tanh x, tanh_lt_one x⟩
  have hy : tanh y ∈ Set.Ioo (-1) 1 := ⟨neg_one_lt_tanh y, tanh_lt_one y⟩
  rw [← artanh_lt_artanh_iff hx hy, artanh_tanh, artanh_tanh]
  exact hxy

theorem circle_fraction_lt_half : (1 : ℝ) / (2 * Real.pi) < 1 / 2 := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  rw [div_lt_div_iff₀ (by positivity) (by norm_num : (0 : ℝ) < 2)]
  nlinarith

/-- `tanh` at rapidity one radian is strictly above one half. -/
theorem one_radian_tanh_gt_half : (1 : ℝ) / 2 < tanh 1 := by
  have hIcc : ((1 : ℝ) / 2) ∈ Set.Icc (-1) 1 := by constructor <;> norm_num
  have hIoo : ((1 : ℝ) / 2) ∈ Set.Ioo (-1) 1 := by constructor <;> norm_num
  have hform := artanh_eq_half_log hIcc
  have hratio : (1 + (1 : ℝ) / 2) / (1 - 1 / 2) = 3 := by norm_num
  have hart : artanh ((1 : ℝ) / 2) = 1 / 2 * log 3 := by rw [hform, hratio]
  have hgt : (2 : ℝ) < exp 1 := exp_one_gt_two
  have hsq : (4 : ℝ) < exp 1 ^ 2 := by nlinarith [hgt]
  have hpow : exp 1 ^ 2 = exp 2 := by
    rw [pow_two, ← exp_add]
    norm_num
  have hlog : log 3 < 2 := by
    rw [← log_exp 2]
    exact log_lt_log (by norm_num) (by linarith [hsq, hpow])
  have hrap : artanh ((1 : ℝ) / 2) < 1 := by
    rw [hart]
    linarith
  have hmono : tanh (artanh ((1 : ℝ) / 2)) < tanh 1 := tanh_lt_tanh hrap
  rwa [tanh_artanh hIoo] at hmono

theorem one_radian_tanh_ne_circle : tanh (1 : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) := by
  exact ne_of_gt (lt_trans circle_fraction_lt_half one_radian_tanh_gt_half)

theorem one_radian_sin_gt_half : (1 : ℝ) / 2 < sin 1 := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hpi4 : Real.pi < 4 := pi_lt_four
  have hsin := sin_lt_sin_of_lt_of_le_pi_div_two
    (show -(Real.pi / 2) ≤ Real.pi / 6 by linarith)
    (show (1 : ℝ) ≤ Real.pi / 2 by linarith)
    (show Real.pi / 6 < 1 by linarith)
  simpa [sin_pi_div_six] using hsin

theorem gudermannian_one_ne_circle : sin (1 : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) := by
  exact ne_of_gt (lt_trans circle_fraction_lt_half one_radian_sin_gt_half)

theorem tanh_one_lt_four_fifths : tanh 1 < 4 / 5 := by
  rw [tanh_eq]
  have hpos : 0 < exp 1 := exp_pos 1
  have hE : exp 1 < 3 := exp_one_lt_three
  have hsq : exp 1 * exp 1 < 9 := by
    have hmul := mul_lt_mul hE hE.le hpos (by norm_num : (0 : ℝ) ≤ 3)
    norm_num at hmul
    exact hmul
  have he2 : exp 2 = exp 1 * exp 1 := by
    rw [← exp_add]
    norm_num
  have hneg : exp (-1) * exp 1 = 1 := by
    rw [← exp_add]
    norm_num
  rw [← mul_div_mul_right (exp 1 - exp (-1)) (exp 1 + exp (-1)) hpos.ne']
  have hL : (exp 1 - exp (-1)) * exp 1 = exp 2 - 1 := by
    rw [sub_mul, hneg, ← he2]
  have hR : (exp 1 + exp (-1)) * exp 1 = exp 2 + 1 := by
    rw [add_mul, hneg, ← he2]
  rw [hL, hR]
  have hden : 0 < exp 2 + 1 := by positivity
  rw [div_lt_div_iff₀ hden (by norm_num : (0 : ℝ) < 5)]
  have h9 : exp 2 < 9 := by rwa [← he2] at hsq
  nlinarith [h9]

/-- The two one-radian latitudes are different numbers. -/
theorem tanh_one_lt_sin_one : tanh 1 < sin 1 := by
  have hsin : 5 / 6 < sin 1 := by
    have h := sin_gt_sub_cube (by norm_num : (0 : ℝ) < 1)
    norm_num at h
    exact h
  linarith [tanh_one_lt_four_fifths, hsin]

theorem one_radian_celerity_gt_one : (1 : ℝ) < sinh 1 :=
  (self_lt_sinh_iff).mpr (by norm_num)

/-- Rapidity whose gudermannian is one radian. -/
noncomputable def gudermannianOneRapidity : ℝ := artanh (sin 1)

theorem gudermannian_one_is_one_radian :
    arcsin (tanh gudermannianOneRapidity) = 1 := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hsin_pos : 0 < sin 1 := sin_pos_of_pos_of_lt_pi (by norm_num) (by linarith)
  have hsin_lt_one : sin 1 < 1 := by
    have h := sin_lt_sin_of_lt_of_le_pi_div_two
      (show -(Real.pi / 2) ≤ (1 : ℝ) by linarith)
      (le_refl (Real.pi / 2))
      (show (1 : ℝ) < Real.pi / 2 by linarith)
    simpa [sin_pi_div_two] using h
  unfold gudermannianOneRapidity
  rw [tanh_artanh (⟨by linarith, hsin_lt_one⟩ : sin 1 ∈ Set.Ioo (-1) 1)]
  exact arcsin_sin (by linarith : -(Real.pi / 2) ≤ 1) (by linarith : (1 : ℝ) ≤ Real.pi / 2)

theorem gudermannian_one_celerity_gt_one :
    (1 : ℝ) < sinh gudermannianOneRapidity := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hpi4 : Real.pi < 4 := pi_lt_four
  have hsin_pos : 0 < sin 1 := sin_pos_of_pos_of_lt_pi (by norm_num) (by linarith)
  have hsin_lt_one : sin 1 < 1 := by
    have h := sin_lt_sin_of_lt_of_le_pi_div_two
      (show -(Real.pi / 2) ≤ (1 : ℝ) by linarith)
      (le_refl (Real.pi / 2))
      (show (1 : ℝ) < Real.pi / 2 by linarith)
    simpa [sin_pi_div_two] using h
  unfold gudermannianOneRapidity
  rw [sinh_artanh (⟨by linarith, hsin_lt_one⟩ : sin 1 ∈ Set.Ioo (-1) 1)]
  have hcos : 0 < cos 1 :=
    cos_pos_of_mem_Ioo (⟨by linarith, by linarith⟩ : (1 : ℝ) ∈ Set.Ioo (-(Real.pi / 2)) (Real.pi / 2))
  have hsq : 1 - sin 1 ^ 2 = cos 1 ^ 2 := by
    have h := sin_sq_add_cos_sq (1 : ℝ)
    linarith
  have hsqrt : sqrt (1 - sin 1 ^ 2) = cos 1 := by
    rw [hsq, sqrt_sq hcos.le]
  rw [hsqrt, ← tan_eq_sin_div_cos]
  have htan := tan_lt_tan_of_nonneg_of_lt_pi_div_two
    (show 0 ≤ Real.pi / 4 by linarith [hpi])
    (show (1 : ℝ) < Real.pi / 2 by linarith)
    (show Real.pi / 4 < 1 by linarith [hpi4])
  simpa [tan_pi_div_four] using htan

theorem circle_celerity_lt_one : sinh thermalRapidity < 1 := by
  rw [thermalRapidity_sinh]
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hrad : (1 : ℝ) < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt : (1 : ℝ) < sqrt (4 * Real.pi ^ 2 - 1) := by
    have hlt := sqrt_lt_sqrt (by norm_num : (0 : ℝ) ≤ 1) hrad
    simpa using hlt
  exact (div_lt_one (sqrt_pos.mpr (by nlinarith [hpi]))).mpr hsqrt

/-- Acceleration at rapidity one radian on the KMS horizon. -/
noncomputable def oneRadianAcceleration (c H : ℝ) : ℝ :=
  kmsAcceleration c H * sinh 1

/-- Acceleration at gudermannian one radian on the KMS horizon. -/
noncomputable def gudermannianOneAcceleration (c H : ℝ) : ℝ :=
  kmsAcceleration c H * sinh gudermannianOneRapidity

theorem one_radian_above_horizon {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    kmsAcceleration c H < oneRadianAcceleration c H := by
  unfold oneRadianAcceleration kmsAcceleration
  exact lt_mul_of_one_lt_right (mul_pos hc hH) one_radian_celerity_gt_one

theorem gudermannian_one_above_horizon {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    kmsAcceleration c H < gudermannianOneAcceleration c H := by
  unfold gudermannianOneAcceleration kmsAcceleration
  exact lt_mul_of_one_lt_right (mul_pos hc hH) gudermannian_one_celerity_gt_one

theorem circle_below_horizon {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    circleAcceleration c H < kmsAcceleration c H := by
  unfold circleAcceleration
  have hpos : 0 < kmsAcceleration c H := by
    unfold kmsAcceleration
    exact mul_pos hc hH
  have hmul := mul_lt_mul_of_pos_left circle_celerity_lt_one hpos
  simpa using hmul

/-- The one-radian discs and the circle disc do not meet on the horizon. -/
theorem readings_split_across_horizon {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    circleAcceleration c H < kmsAcceleration c H ∧
      kmsAcceleration c H < oneRadianAcceleration c H ∧
      kmsAcceleration c H < gudermannianOneAcceleration c H ∧
      tanh (1 : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) ∧
      sin (1 : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) ∧
      tanh (1 : ℝ) < sin 1 :=
  ⟨circle_below_horizon hc hH, one_radian_above_horizon hc hH,
    gudermannian_one_above_horizon hc hH, one_radian_tanh_ne_circle,
    gudermannian_one_ne_circle, tanh_one_lt_sin_one⟩

end ResNova.DescentPegs

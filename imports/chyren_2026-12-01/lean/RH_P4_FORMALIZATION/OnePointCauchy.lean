import Mathlib.Analysis.Calculus.DSlope
import Mathlib.Analysis.Calculus.FDeriv.Pow
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# One-point Cauchy formula on a rectangle

If `a` lies in the interior of a rectangle and `f` is complex-differentiable on the closed
rectangle, the counterclockwise boundary integral of `f(s) / (s - a)` equals `2 π i f(a)`.

The kernel `1/(s - a)` is the Cauchy kernel. Its integral over a square is computed by four real
arctangent integrals, not by a residue library. Rectangles between that square and the outer
boundary avoid `a`, so their integrals vanish. The slope `(f(s) - f(a)) / (s - a)` extends by
`deriv f a`, and Goursat kills the extension.

The polynomial check is `s ^ 2`: the integral of `s ^ 2 / (s - a)` is `2 π i a ^ 2`.
This file does not mention `ζ`, primes, or the explicit formula.
-/

open Complex intervalIntegral MeasureTheory Set Filter
open scoped Interval Topology

namespace Rebuild.OnePointCauchy

/-- Counterclockwise boundary integral of the rectangle with opposite corners `z` and `w`.
This is Mathlib's formula: bottom left to right, minus top left to right, plus the upward right
side, minus the upward left side. -/
noncomputable def rectIntegral (f : ℂ → ℂ) (z w : ℂ) : ℂ :=
  (∫ x : ℝ in z.re..w.re, f (x + z.im * I)) -
    (∫ x : ℝ in z.re..w.re, f (x + w.im * I)) +
    I • (∫ y : ℝ in z.im..w.im, f (w.re + y * I)) -
    I • ∫ y : ℝ in z.im..w.im, f (z.re + y * I)

@[simp] theorem corner_re (x y : ℝ) : ((x : ℂ) + (y : ℂ) * I).re = x := by
  simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

@[simp] theorem corner_im (x y : ℝ) : ((x : ℂ) + (y : ℂ) * I).im = y := by
  simp [add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem rectIntegral_eq_zero_of_differentiableOn {f : ℂ → ℂ} {z w : ℂ}
    (H : DifferentiableOn ℂ f (Rectangle z w)) : rectIntegral f z w = 0 := by
  have hzero := integral_boundary_rect_eq_zero_of_differentiableOn f z w
    (by simpa [Rectangle] using H)
  simpa [rectIntegral] using hzero

theorem rectIntegral_eq_zero_off_countable {f : ℂ → ℂ} {z w : ℂ} {s : Set ℂ} (hs : s.Countable)
    (Hc : ContinuousOn f (Rectangle z w))
    (Hd : ∀ x ∈ Ioo (min z.re w.re) (max z.re w.re) ×ℂ
        Ioo (min z.im w.im) (max z.im w.im) \ s, DifferentiableAt ℂ f x) :
    rectIntegral f z w = 0 := by
  have hzero := integral_boundary_rect_eq_zero_of_differentiable_on_off_countable f z w s hs
    (by simpa [Rectangle] using Hc) Hd
  simpa [rectIntegral] using hzero

/-- Split a rectangle along a vertical line. The shared side cancels. -/
theorem rectIntegral_split_re {f : ℂ → ℂ} {L M R B T : ℝ}
    (hbot₁ : IntervalIntegrable (fun x : ℝ => f (↑x + ↑B * I)) volume L M)
    (hbot₂ : IntervalIntegrable (fun x : ℝ => f (↑x + ↑B * I)) volume M R)
    (htop₁ : IntervalIntegrable (fun x : ℝ => f (↑x + ↑T * I)) volume L M)
    (htop₂ : IntervalIntegrable (fun x : ℝ => f (↑x + ↑T * I)) volume M R) :
    rectIntegral f (↑L + ↑B * I) (↑R + ↑T * I) =
      rectIntegral f (↑L + ↑B * I) (↑M + ↑T * I) +
        rectIntegral f (↑M + ↑B * I) (↑R + ↑T * I) := by
  simp only [rectIntegral, corner_re, corner_im, smul_eq_mul]
  rw [← integral_add_adjacent_intervals hbot₁ hbot₂, ← integral_add_adjacent_intervals htop₁ htop₂]
  ring

/-- Split a rectangle along a horizontal line. The shared side cancels. -/
theorem rectIntegral_split_im {f : ℂ → ℂ} {L R B P T : ℝ}
    (hR₁ : IntervalIntegrable (fun y : ℝ => f (↑R + ↑y * I)) volume B P)
    (hR₂ : IntervalIntegrable (fun y : ℝ => f (↑R + ↑y * I)) volume P T)
    (hL₁ : IntervalIntegrable (fun y : ℝ => f (↑L + ↑y * I)) volume B P)
    (hL₂ : IntervalIntegrable (fun y : ℝ => f (↑L + ↑y * I)) volume P T) :
    rectIntegral f (↑L + ↑B * I) (↑R + ↑T * I) =
      rectIntegral f (↑L + ↑B * I) (↑R + ↑P * I) +
        rectIntegral f (↑L + ↑P * I) (↑R + ↑T * I) := by
  simp only [rectIntegral, corner_re, corner_im, smul_eq_mul]
  rw [← integral_add_adjacent_intervals hR₁ hR₂, ← integral_add_adjacent_intervals hL₁ hL₂]
  ring

theorem rectIntegral_const_mul (c : ℂ) (f : ℂ → ℂ) (z w : ℂ) :
    rectIntegral (fun s => c * f s) z w = c * rectIntegral f z w := by
  unfold rectIntegral
  simp only [smul_eq_mul]
  rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
  ring

/-! ## The integral of `1/s` around the square of half-width `d` -/

theorem integral_odd_zero {d : ℝ} (hd : d ≠ 0) :
    ∫ x in (-d)..d, x / (x ^ 2 + d ^ 2) = (0 : ℝ) := by
  set f := fun x : ℝ => x / (x ^ 2 + d ^ 2)
  have hden : ∀ x : ℝ, x ^ 2 + d ^ 2 ≠ 0 := fun x => by
    nlinarith [sq_nonneg x, sq_pos_of_ne_zero hd]
  have hcont : Continuous f :=
    Continuous.div continuous_id ((continuous_id.pow 2).add continuous_const) hden
  have hint0 : IntervalIntegrable f volume (-d) 0 := hcont.intervalIntegrable _ _
  have hint1 : IntervalIntegrable f volume 0 d := hcont.intervalIntegrable _ _
  have hodd : ∀ x, f (-x) = -f x := by
    intro x
    simp only [f, neg_sq, neg_div]
  have hflip : ∫ x in (-d)..0, f x = -∫ x in 0..d, f x := by
    have hcomp := (integral_comp_neg (f := f) (a := 0) (b := d)).symm
    simp only [neg_zero] at hcomp
    rw [hcomp]
    simp_rw [hodd]
    rw [intervalIntegral.integral_neg]
  rw [← integral_add_adjacent_intervals hint0 hint1, hflip]
  ring

theorem integral_even_div {d : ℝ} (hd : 0 < d) :
    ∫ x in (-d)..d, d / (d ^ 2 + x ^ 2) = Real.pi / 2 := by
  rw [integral_div_sq_add_sq]
  have hd0 : d ≠ 0 := hd.ne'
  rw [div_self hd0]
  have hneg : (-d) / d = -1 := by rw [neg_div, div_self hd0]
  rw [hneg, Real.arctan_neg, Real.arctan_one]
  ring

lemma inv_ofReal_sub_I {x c : ℝ} (hc : c ≠ 0) :
    ((x : ℂ) - (c : ℂ) * I)⁻¹ =
      ((x / (x ^ 2 + c ^ 2) : ℝ) : ℂ) + ((c / (x ^ 2 + c ^ 2) : ℝ) : ℂ) * I := by
  have _hc := hc
  have hns : normSq ((x : ℂ) - (c : ℂ) * I) = x ^ 2 + c ^ 2 := by
    simp only [normSq_apply, sub_re, sub_im, mul_re, mul_im, I_re, I_im, ofReal_re, ofReal_im]
    ring
  apply Complex.ext
  · simp only [inv_re, hns, sub_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, add_re]
    ring
  · simp only [inv_im, hns, sub_im, mul_im, I_re, I_im, ofReal_re, ofReal_im, add_im]
    ring

lemma inv_ofReal_add_I {y c : ℝ} (hc : c ≠ 0) :
    ((c : ℂ) + (y : ℂ) * I)⁻¹ =
      ((c / (c ^ 2 + y ^ 2) : ℝ) : ℂ) + ((-y / (c ^ 2 + y ^ 2) : ℝ) : ℂ) * I := by
  have _hc := hc
  have hns : normSq ((c : ℂ) + (y : ℂ) * I) = c ^ 2 + y ^ 2 := by
    simp only [normSq_apply, add_re, add_im, mul_re, mul_im, I_re, I_im, ofReal_re, ofReal_im]
    ring
  apply Complex.ext
  · simp only [inv_re, hns, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
    ring
  · simp only [inv_im, hns, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]
    ring

theorem integral_inv_horizontal {d : ℝ} (hd : 0 < d) :
    ∫ x in (-d)..d, ((x : ℂ) - (d : ℂ) * I)⁻¹ = I * ((Real.pi / 2 : ℝ) : ℂ) := by
  have hd0 : d ≠ 0 := hd.ne'
  have hpt : ∀ x : ℝ, ((x : ℂ) - (d : ℂ) * I)⁻¹ =
      ((x / (x ^ 2 + d ^ 2) : ℝ) : ℂ) + ((d / (x ^ 2 + d ^ 2) : ℝ) : ℂ) * I :=
    fun x => inv_ofReal_sub_I (c := d) hd0
  simp_rw [hpt]
  have hcontA : Continuous fun x : ℝ => ((x / (x ^ 2 + d ^ 2) : ℝ) : ℂ) :=
    continuous_ofReal.comp
      (Continuous.div continuous_id ((continuous_id.pow 2).add continuous_const)
        (fun x => by nlinarith [sq_nonneg x, sq_pos_of_ne_zero hd0]))
  have hcontB : Continuous fun x : ℝ => ((d / (x ^ 2 + d ^ 2) : ℝ) : ℂ) :=
    continuous_ofReal.comp
      (Continuous.div continuous_const ((continuous_id.pow 2).add continuous_const)
        (fun x => by nlinarith [sq_nonneg x, sq_pos_of_ne_zero hd0]))
  have hcontBI : Continuous fun x : ℝ => ((d / (x ^ 2 + d ^ 2) : ℝ) : ℂ) * I :=
    hcontB.mul continuous_const
  rw [intervalIntegral.integral_add (hcontA.intervalIntegrable (-d) d)
    (hcontBI.intervalIntegrable (-d) d)]
  have hA : ∫ x in (-d)..d, ((x / (x ^ 2 + d ^ 2) : ℝ) : ℂ) = 0 := by
    rw [intervalIntegral.integral_ofReal, integral_odd_zero hd0, ofReal_zero]
  have hswap : ∫ x in (-d)..d, d / (x ^ 2 + d ^ 2) = ∫ x in (-d)..d, d / (d ^ 2 + x ^ 2) := by
    refine intervalIntegral.integral_congr fun x _ => ?_
    exact congrArg (fun t : ℝ => d / t) (add_comm (x ^ 2) (d ^ 2))
  have hB : ∫ x in (-d)..d, ((d / (x ^ 2 + d ^ 2) : ℝ) : ℂ) * I =
      I * ((Real.pi / 2 : ℝ) : ℂ) := by
    rw [intervalIntegral.integral_mul_const, intervalIntegral.integral_ofReal, hswap, integral_even_div hd]
    simp [mul_comm]
  rw [hA, hB, zero_add]

theorem integral_inv_horizontal_top {d : ℝ} (hd : 0 < d) :
    ∫ x in (-d)..d, ((x : ℂ) + (d : ℂ) * I)⁻¹ = -(I * ((Real.pi / 2 : ℝ) : ℂ)) := by
  have hd0 : -(d : ℝ) ≠ 0 := by linarith
  have hpt : ∀ x : ℝ, ((x : ℂ) + (d : ℂ) * I)⁻¹ =
      ((x / (x ^ 2 + (-d) ^ 2) : ℝ) : ℂ) + (((-d) / (x ^ 2 + (-d) ^ 2) : ℝ) : ℂ) * I := by
    intro x
    have h := inv_ofReal_sub_I (x := x) (c := -d) hd0
    simpa [sub_eq_add_neg, neg_sq] using h
  simp_rw [hpt]
  have hden : ∀ x : ℝ, x ^ 2 + (-d) ^ 2 ≠ 0 := fun x => by
    nlinarith [sq_nonneg x, sq_pos_of_ne_zero hd0]
  have hcontA : Continuous fun x : ℝ => ((x / (x ^ 2 + (-d) ^ 2) : ℝ) : ℂ) :=
    continuous_ofReal.comp (Continuous.div continuous_id ((continuous_id.pow 2).add continuous_const) hden)
  have hcontB : Continuous fun x : ℝ => (((-d) / (x ^ 2 + (-d) ^ 2) : ℝ) : ℂ) :=
    continuous_ofReal.comp (Continuous.div continuous_const ((continuous_id.pow 2).add continuous_const) hden)
  have hcontBI : Continuous fun x : ℝ => (((-d) / (x ^ 2 + (-d) ^ 2) : ℝ) : ℂ) * I :=
    hcontB.mul continuous_const
  rw [intervalIntegral.integral_add (hcontA.intervalIntegrable (-d) d)
    (hcontBI.intervalIntegrable (-d) d)]
  have hA : ∫ x in (-d)..d, ((x / (x ^ 2 + (-d) ^ 2) : ℝ) : ℂ) = 0 := by
    have hfun : (fun x : ℝ => x / (x ^ 2 + (-d) ^ 2)) = fun x => x / (x ^ 2 + d ^ 2) := by
      funext x; rw [neg_sq]
    rw [intervalIntegral.integral_ofReal, hfun, integral_odd_zero (by linarith : (d : ℝ) ≠ 0), ofReal_zero]
  have hBreal : ∫ x in (-d)..d, (-d) / (x ^ 2 + (-d) ^ 2) = -(Real.pi / 2) := by
    have hfun : (fun x : ℝ => (-d) / (x ^ 2 + (-d) ^ 2)) =
        fun x => -(d / (d ^ 2 + x ^ 2)) := by
      funext x
      rw [neg_sq, neg_div, add_comm]
    rw [hfun, intervalIntegral.integral_neg, integral_even_div hd]
  have hB : ∫ x in (-d)..d, (((-d) / (x ^ 2 + (-d) ^ 2) : ℝ) : ℂ) * I =
      -(I * ((Real.pi / 2 : ℝ) : ℂ)) := by
    rw [intervalIntegral.integral_mul_const, intervalIntegral.integral_ofReal, hBreal]
    simp [ofReal_neg, mul_comm]
  rw [hA, hB, zero_add]

theorem integral_inv_vertical {c : ℝ} (hc : c ≠ 0) {d : ℝ} (hd : 0 < d) (hcd : c = d ∨ c = -d) :
    ∫ y in (-d)..d, ((c : ℂ) + (y : ℂ) * I)⁻¹ =
      ((c / |c| : ℝ) : ℂ) * ((Real.pi / 2 : ℝ) : ℂ) := by
  have hpt : ∀ y : ℝ, ((c : ℂ) + (y : ℂ) * I)⁻¹ =
      ((c / (c ^ 2 + y ^ 2) : ℝ) : ℂ) + ((-y / (c ^ 2 + y ^ 2) : ℝ) : ℂ) * I :=
    fun y => inv_ofReal_add_I hc
  simp_rw [hpt]
  have hden : ∀ y : ℝ, c ^ 2 + y ^ 2 ≠ 0 := fun y => by
    nlinarith [sq_nonneg y, sq_pos_of_ne_zero hc]
  have hcontA : Continuous fun y : ℝ => ((c / (c ^ 2 + y ^ 2) : ℝ) : ℂ) :=
    continuous_ofReal.comp (Continuous.div continuous_const ((continuous_const.pow 2).add (continuous_id.pow 2)) hden)
  have hcontB : Continuous fun y : ℝ => ((-y / (c ^ 2 + y ^ 2) : ℝ) : ℂ) :=
    continuous_ofReal.comp
      (Continuous.div continuous_id.neg ((continuous_const.pow 2).add (continuous_id.pow 2)) hden)
  have hcontBI : Continuous fun y : ℝ => ((-y / (c ^ 2 + y ^ 2) : ℝ) : ℂ) * I :=
    hcontB.mul continuous_const
  rw [intervalIntegral.integral_add (hcontA.intervalIntegrable (-d) d)
    (hcontBI.intervalIntegrable (-d) d)]
  have hodd : ∫ y in (-d)..d, -y / (c ^ 2 + y ^ 2) = (0 : ℝ) := by
    have hfun : (fun y : ℝ => -y / (c ^ 2 + y ^ 2)) = fun y => -(y / (y ^ 2 + c ^ 2)) := by
      funext y; rw [neg_div, add_comm]
    have hsq : c ^ 2 = d ^ 2 := by rcases hcd with rfl | rfl <;> ring
    rw [hfun, intervalIntegral.integral_neg, hsq, integral_odd_zero hd.ne']
    simp
  have hB : ∫ y in (-d)..d, ((-y / (c ^ 2 + y ^ 2) : ℝ) : ℂ) * I = 0 := by
    rw [intervalIntegral.integral_mul_const, intervalIntegral.integral_ofReal, hodd, ofReal_zero, zero_mul]
  have heven : ∫ y in (-d)..d, c / (c ^ 2 + y ^ 2) = c / |c| * (Real.pi / 2) := by
    rcases hcd with rfl | rfl
    · rw [abs_of_pos hd, div_self hd.ne', one_mul, integral_even_div hd]
    · have habs : |(-d : ℝ)| = d := by rw [abs_neg, abs_of_pos hd]
      have hfun : (fun y : ℝ => (-d) / ((-d) ^ 2 + y ^ 2)) =
          fun y => -(d / (d ^ 2 + y ^ 2)) := by
        funext y
        rw [neg_sq, neg_div]
      rw [hfun, intervalIntegral.integral_neg, integral_even_div hd, habs, neg_div, div_self hd.ne']
      ring
  have hA : ∫ y in (-d)..d, ((c / (c ^ 2 + y ^ 2) : ℝ) : ℂ) =
      ((c / |c| : ℝ) : ℂ) * ((Real.pi / 2 : ℝ) : ℂ) := by
    rw [intervalIntegral.integral_ofReal, heven, ofReal_mul]
  rw [hA, hB, add_zero]

/-- `∮_{|Re|=|Im|=d} ds/s = 2 π i`. Each side contributes `i π / 2`. -/
theorem rectIntegral_inv_center {d : ℝ} (hd : 0 < d) :
    rectIntegral (fun s : ℂ => s⁻¹) ((-d : ℂ) + (-d : ℂ) * I) ((d : ℂ) + (d : ℂ) * I) =
      2 * (Real.pi : ℂ) * I := by
  have hreL : ((-d : ℂ) + (-d : ℂ) * I).re = -d := by simp only [← ofReal_neg, corner_re]
  have himL : ((-d : ℂ) + (-d : ℂ) * I).im = -d := by simp only [← ofReal_neg, corner_im]
  have hreR : ((d : ℂ) + (d : ℂ) * I).re = d := by simp only [corner_re]
  have himR : ((d : ℂ) + (d : ℂ) * I).im = d := by simp only [corner_im]
  simp only [rectIntegral, smul_eq_mul, hreL, himL, hreR, himR]
  have hbot := integral_inv_horizontal hd
  have htop := integral_inv_horizontal_top hd
  have hright := integral_inv_vertical (c := d) (by linarith) hd (Or.inl rfl)
  have hleft := integral_inv_vertical (c := -d) (by linarith) hd (Or.inr rfl)
  have hbotPath : ∀ x : ℝ, (x : ℂ) + ((-d : ℝ) : ℂ) * I = (x : ℂ) - (d : ℂ) * I := by
    intro x
    rw [ofReal_neg, neg_mul, ← sub_eq_add_neg]
  simp_rw [hbotPath]
  rw [hbot, htop, hright, hleft]
  have habs : |(-d : ℝ)| = d := by rw [abs_neg, abs_of_pos hd]
  rw [abs_of_pos hd, habs, div_self (by linarith : (d : ℝ) ≠ 0), neg_div, div_self (by linarith)]
  push_cast
  ring

lemma sub_corner {a : ℂ} {x y : ℝ} :
    (x : ℂ) + (y : ℂ) * I - a = ((x - a.re : ℝ) : ℂ) + ((y - a.im : ℝ) : ℂ) * I := by
  apply Complex.ext <;>
    simp [add_re, add_im, sub_re, sub_im, mul_re, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem rectIntegral_inv_sub_square {a : ℂ} {d : ℝ} (hd : 0 < d) :
    rectIntegral (fun s => (s - a)⁻¹) (a + ((-d : ℂ) + (-d : ℂ) * I))
        (a + ((d : ℂ) + (d : ℂ) * I)) =
      2 * (Real.pi : ℂ) * I := by
  have hneg : (-d : ℂ) = ((-d : ℝ) : ℂ) := (ofReal_neg d).symm
  have hzre : (a + ((-d : ℂ) + (-d : ℂ) * I)).re = a.re - d := by
    rw [hneg, add_re, corner_re, sub_eq_add_neg]
  have hzim : (a + ((-d : ℂ) + (-d : ℂ) * I)).im = a.im - d := by
    rw [hneg, add_im, corner_im, sub_eq_add_neg]
  have hwre : (a + ((d : ℂ) + (d : ℂ) * I)).re = a.re + d := by
    rw [add_re, corner_re]
  have hwim : (a + ((d : ℂ) + (d : ℂ) * I)).im = a.im + d := by
    rw [add_im, corner_im]
  have hreL : ((-d : ℂ) + (-d : ℂ) * I).re = -d := by simp only [← ofReal_neg, corner_re]
  have himL : ((-d : ℂ) + (-d : ℂ) * I).im = -d := by simp only [← ofReal_neg, corner_im]
  have hreR : ((d : ℂ) + (d : ℂ) * I).re = d := by simp only [corner_re]
  have himR : ((d : ℂ) + (d : ℂ) * I).im = d := by simp only [corner_im]
  have htrans :
      rectIntegral (fun s => (s - a)⁻¹) (a + ((-d : ℂ) + (-d : ℂ) * I))
          (a + ((d : ℂ) + (d : ℂ) * I)) =
        rectIntegral (fun s => s⁻¹) ((-d : ℂ) + (-d : ℂ) * I) ((d : ℂ) + (d : ℂ) * I) := by
    simp only [rectIntegral, smul_eq_mul, hzre, hzim, hwre, hwim, hreL, himL, hreR, himR]
    have hbot : ∫ x in (a.re - d)..(a.re + d),
        ((x : ℂ) + ((a.im - d : ℝ) : ℂ) * I - a)⁻¹ =
        ∫ u in (-d)..d, ((u : ℂ) + (-d : ℂ) * I)⁻¹ := by
      have hcoe : ((a.im - d) - a.im : ℝ) = -d := by ring
      have hint : ∀ x : ℝ,
          ((x : ℂ) + ((a.im - d : ℝ) : ℂ) * I - a)⁻¹ =
            (((x - a.re : ℝ) : ℂ) + (-d : ℂ) * I)⁻¹ := by
        intro x
        congr 1
        simpa [hcoe, ofReal_neg] using sub_corner (a := a) (x := x) (y := a.im - d)
      simp_rw [hint]
      simpa using integral_comp_sub_right
        (f := fun u : ℝ => ((u : ℂ) + (-d : ℂ) * I)⁻¹) (d := a.re)
        (a := a.re - d) (b := a.re + d)
    have htop : ∫ x in (a.re - d)..(a.re + d),
        ((x : ℂ) + ((a.im + d : ℝ) : ℂ) * I - a)⁻¹ =
        ∫ u in (-d)..d, ((u : ℂ) + (d : ℂ) * I)⁻¹ := by
      have hcoe : ((a.im + d) - a.im : ℝ) = d := by ring
      have hint : ∀ x : ℝ,
          ((x : ℂ) + ((a.im + d : ℝ) : ℂ) * I - a)⁻¹ =
            (((x - a.re : ℝ) : ℂ) + (d : ℂ) * I)⁻¹ := by
        intro x
        congr 1
        simpa [hcoe] using sub_corner (a := a) (x := x) (y := a.im + d)
      simp_rw [hint]
      simpa using integral_comp_sub_right
        (f := fun u : ℝ => ((u : ℂ) + (d : ℂ) * I)⁻¹) (d := a.re)
        (a := a.re - d) (b := a.re + d)
    have hright : ∫ y in (a.im - d)..(a.im + d),
        (((a.re + d : ℝ) : ℂ) + (y : ℂ) * I - a)⁻¹ =
        ∫ v in (-d)..d, ((d : ℂ) + (v : ℂ) * I)⁻¹ := by
      have hcoe : ((a.re + d) - a.re : ℝ) = d := by ring
      have hint : ∀ y : ℝ,
          (((a.re + d : ℝ) : ℂ) + (y : ℂ) * I - a)⁻¹ =
            ((d : ℂ) + ((y - a.im : ℝ) : ℂ) * I)⁻¹ := by
        intro y
        congr 1
        simpa [hcoe] using sub_corner (a := a) (x := a.re + d) (y := y)
      simp_rw [hint]
      simpa using integral_comp_sub_right
        (f := fun v : ℝ => ((d : ℂ) + (v : ℂ) * I)⁻¹) (d := a.im)
        (a := a.im - d) (b := a.im + d)
    have hleft : ∫ y in (a.im - d)..(a.im + d),
        (((a.re - d : ℝ) : ℂ) + (y : ℂ) * I - a)⁻¹ =
        ∫ v in (-d)..d, ((-d : ℂ) + (v : ℂ) * I)⁻¹ := by
      have hcoe : ((a.re - d) - a.re : ℝ) = -d := by ring
      have hint : ∀ y : ℝ,
          (((a.re - d : ℝ) : ℂ) + (y : ℂ) * I - a)⁻¹ =
            ((-d : ℂ) + ((y - a.im : ℝ) : ℂ) * I)⁻¹ := by
        intro y
        congr 1
        simpa [hcoe, ofReal_neg] using sub_corner (a := a) (x := a.re - d) (y := y)
      simp_rw [hint]
      simpa using integral_comp_sub_right
        (f := fun v : ℝ => ((-d : ℂ) + (v : ℂ) * I)⁻¹) (d := a.im)
        (a := a.im - d) (b := a.im + d)
    rw [hbot, htop, hright, hleft]
    simp only [ofReal_neg]
  rw [htrans, rectIntegral_inv_center hd]

/-! ## A square about an interior point captures the whole rectangle -/

lemma continuous_inv_sub_horizontal {a : ℂ} {y : ℝ} (hy : y ≠ a.im) :
    Continuous fun x : ℝ => ((x : ℂ) + (y : ℂ) * I - a)⁻¹ := by
  refine ((continuous_ofReal.add continuous_const).sub continuous_const).inv₀ ?_
  intro x hx
  apply_fun im at hx
  simp [sub_im, add_im, mul_im, I_re, I_im, ofReal_im, ofReal_re, zero_im, sub_eq_zero] at hx
  exact hy hx

lemma continuous_inv_sub_vertical {a : ℂ} {x : ℝ} (hx : x ≠ a.re) :
    Continuous fun y : ℝ => ((x : ℂ) + (y : ℂ) * I - a)⁻¹ := by
  refine ((continuous_const.add (continuous_ofReal.mul continuous_const)).sub continuous_const).inv₀ ?_
  intro y hy
  apply_fun re at hy
  simp [sub_re, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, zero_re, sub_eq_zero] at hy
  exact hx hy

lemma horiz_inv_integrable {a : ℂ} {y A B : ℝ} (hy : y ≠ a.im) :
    IntervalIntegrable (fun x : ℝ => ((x : ℂ) + (y : ℂ) * I - a)⁻¹) volume A B :=
  (continuous_inv_sub_horizontal hy).intervalIntegrable A B

lemma vert_inv_integrable {a : ℂ} {x A B : ℝ} (hx : x ≠ a.re) :
    IntervalIntegrable (fun y : ℝ => ((x : ℂ) + (y : ℂ) * I - a)⁻¹) volume A B :=
  (continuous_inv_sub_vertical hx).intervalIntegrable A B

theorem rectIntegral_inv_sub_of_not_mem {a z w : ℂ}
    (ha : a ∉ Rectangle z w) : rectIntegral (fun s => (s - a)⁻¹) z w = 0 := by
  refine rectIntegral_eq_zero_of_differentiableOn ?_
  refine ((differentiableOn_id.sub_const a).inv ?_)
  intro s hs
  exact sub_ne_zero.mpr fun hsa => ha (hsa ▸ hs)

/-- Half the distance from `a` to the boundary of the rectangle, so the square stays inside. -/
noncomputable def punchRadius (z w a : ℂ) : ℝ :=
  min (min (a.re - z.re) (w.re - a.re)) (min (a.im - z.im) (w.im - a.im)) / 2

theorem punchRadius_pos {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) : 0 < punchRadius z w a := by
  unfold punchRadius
  refine div_pos ?_ (by norm_num)
  exact lt_min (lt_min (by linarith) (by linarith)) (lt_min (by linarith) (by linarith))

theorem punchRadius_re_left {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) : z.re ≤ a.re - punchRadius z w a := by
  have hd : punchRadius z w a ≤ (a.re - z.re) / 2 := by
    unfold punchRadius
    refine div_le_div_of_nonneg_right ((min_le_left _ _).trans (min_le_left _ _)) (by norm_num)
  linarith

theorem punchRadius_re_right {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) : a.re + punchRadius z w a ≤ w.re := by
  have hd : punchRadius z w a ≤ (w.re - a.re) / 2 := by
    unfold punchRadius
    refine div_le_div_of_nonneg_right ((min_le_left _ _).trans (min_le_right _ _)) (by norm_num)
  linarith

theorem punchRadius_im_bot {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) : z.im ≤ a.im - punchRadius z w a := by
  have hd : punchRadius z w a ≤ (a.im - z.im) / 2 := by
    unfold punchRadius
    refine div_le_div_of_nonneg_right ((min_le_right _ _).trans (min_le_left _ _)) (by norm_num)
  linarith

theorem punchRadius_im_top {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) : a.im + punchRadius z w a ≤ w.im := by
  have hd : punchRadius z w a ≤ (w.im - a.im) / 2 := by
    unfold punchRadius
    refine div_le_div_of_nonneg_right ((min_le_right _ _).trans (min_le_right _ _)) (by norm_num)
  linarith

theorem rectIntegral_inv_sub {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) :
    rectIntegral (fun s => (s - a)⁻¹) z w = 2 * (Real.pi : ℂ) * I := by
  set d : ℝ := punchRadius z w a
  have hd : 0 < d := punchRadius_pos haL haR haB haT
  have hZL : z.re ≤ a.re - d := punchRadius_re_left haL haR haB haT
  have hZR : a.re + d ≤ w.re := punchRadius_re_right haL haR haB haT
  have hZB : z.im ≤ a.im - d := punchRadius_im_bot haL haR haB haT
  have hZT : a.im + d ≤ w.im := punchRadius_im_top haL haR haB haT
  have hmid : a.re - d ≤ a.re + d := by linarith
  have hmidI : a.im - d ≤ a.im + d := by linarith
  have hneL : z.re ≠ a.re := ne_of_lt haL
  have hneR : w.re ≠ a.re := ne_of_gt haR
  have hneB : z.im ≠ a.im := ne_of_lt haB
  have hneT : w.im ≠ a.im := ne_of_gt haT
  have hneML : a.re - d ≠ a.re := by linarith
  have hneMR : a.re + d ≠ a.re := by linarith
  have hneMB : a.im - d ≠ a.im := by linarith
  have hneMT : a.im + d ≠ a.im := by linarith
  have hcorners : z = ↑z.re + ↑z.im * I ∧ w = ↑w.re + ↑w.im * I := by
    constructor <;> exact (re_add_im _).symm
  have hsplitV := rectIntegral_split_re (f := fun s => (s - a)⁻¹)
    (L := z.re) (M := a.re - d) (R := w.re) (B := z.im) (T := w.im)
    (horiz_inv_integrable hneB) (horiz_inv_integrable hneB)
    (horiz_inv_integrable hneT) (horiz_inv_integrable hneT)
  have hsplitV2 := rectIntegral_split_re (f := fun s => (s - a)⁻¹)
    (L := a.re - d) (M := a.re + d) (R := w.re) (B := z.im) (T := w.im)
    (horiz_inv_integrable hneB) (horiz_inv_integrable hneB)
    (horiz_inv_integrable hneT) (horiz_inv_integrable hneT)
  have hsplitH := rectIntegral_split_im (f := fun s => (s - a)⁻¹)
    (L := a.re - d) (R := a.re + d) (B := z.im) (P := a.im - d) (T := w.im)
    (vert_inv_integrable hneMR) (vert_inv_integrable hneMR)
    (vert_inv_integrable hneML) (vert_inv_integrable hneML)
  have hsplitH2 := rectIntegral_split_im (f := fun s => (s - a)⁻¹)
    (L := a.re - d) (R := a.re + d) (B := a.im - d) (P := a.im + d) (T := w.im)
    (vert_inv_integrable hneMR) (vert_inv_integrable hneMR)
    (vert_inv_integrable hneML) (vert_inv_integrable hneML)
  have hleft : rectIntegral (fun s => (s - a)⁻¹) (↑z.re + ↑z.im * I) (↑(a.re - d) + ↑w.im * I) = 0 := by
    refine rectIntegral_inv_sub_of_not_mem ?_
    intro hmem
    simp only [Rectangle, corner_re, corner_im] at hmem
    rw [uIcc_of_le hZL, uIcc_of_le (hZB.trans (by linarith : a.im - d ≤ w.im)), mem_reProdIm] at hmem
    have : a.re ≤ a.re - d := hmem.1.2
    linarith
  have hright : rectIntegral (fun s => (s - a)⁻¹) (↑(a.re + d) + ↑z.im * I) (↑w.re + ↑w.im * I) = 0 := by
    refine rectIntegral_inv_sub_of_not_mem ?_
    intro hmem
    simp only [Rectangle, corner_re, corner_im] at hmem
    rw [uIcc_of_le (by linarith : a.re + d ≤ w.re),
      uIcc_of_le (hZB.trans (by linarith : a.im - d ≤ w.im)), mem_reProdIm] at hmem
    have : a.re + d ≤ a.re := hmem.1.1
    linarith
  have hbot : rectIntegral (fun s => (s - a)⁻¹) (↑(a.re - d) + ↑z.im * I)
      (↑(a.re + d) + ↑(a.im - d) * I) = 0 := by
    refine rectIntegral_inv_sub_of_not_mem ?_
    intro hmem
    simp only [Rectangle, corner_re, corner_im] at hmem
    rw [uIcc_of_le hmid, uIcc_of_le hZB, mem_reProdIm] at hmem
    have : a.im ≤ a.im - d := hmem.2.2
    linarith
  have htop : rectIntegral (fun s => (s - a)⁻¹) (↑(a.re - d) + ↑(a.im + d) * I)
      (↑(a.re + d) + ↑w.im * I) = 0 := by
    refine rectIntegral_inv_sub_of_not_mem ?_
    intro hmem
    simp only [Rectangle, corner_re, corner_im] at hmem
    rw [uIcc_of_le hmid, uIcc_of_le hZT, mem_reProdIm] at hmem
    have : a.im + d ≤ a.im := hmem.2.1
    linarith
  have hinner : rectIntegral (fun s => (s - a)⁻¹) (↑(a.re - d) + ↑(a.im - d) * I)
      (↑(a.re + d) + ↑(a.im + d) * I) = 2 * (Real.pi : ℂ) * I := by
    have hneg : (-d : ℂ) = ((-d : ℝ) : ℂ) := (ofReal_neg d).symm
    have hlow : a + ((-d : ℂ) + (-d : ℂ) * I) = ↑(a.re - d) + ↑(a.im - d) * I := by
      rw [hneg]
      apply Complex.ext <;>
        simp [add_re, add_im, mul_re, mul_im, I_re, I_im, ofReal_re, ofReal_im, corner_re,
          corner_im, sub_eq_add_neg]
    have hup : a + ((d : ℂ) + (d : ℂ) * I) = ↑(a.re + d) + ↑(a.im + d) * I := by
      apply Complex.ext <;>
        simp [add_re, add_im, mul_re, mul_im, I_re, I_im, ofReal_re, ofReal_im, corner_re, corner_im]
    rw [← hlow, ← hup]
    exact rectIntegral_inv_sub_square hd
  rw [hcorners.1, hcorners.2, hsplitV, hsplitV2, hleft, hright, zero_add, add_zero, hsplitH,
    hsplitH2, hbot, htop, zero_add, add_zero, hinner]

/-! ## The holomorphic remainder has boundary integral zero -/

theorem rectangle_mem_nhds {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) : Rectangle z w ∈ 𝓝 a := by
  have hmem : a ∈ Ioo z.re w.re ×ℂ Ioo z.im w.im := by
    rw [mem_reProdIm]
    exact ⟨⟨haL, haR⟩, ⟨haB, haT⟩⟩
  refine mem_of_superset ((isOpen_Ioo.reProdIm isOpen_Ioo).mem_nhds hmem) ?_
  intro y hy
  rw [mem_reProdIm] at hy
  rw [Rectangle, uIcc_of_le (haL.le.trans haR.le), uIcc_of_le (haB.le.trans haT.le), mem_reProdIm]
  exact ⟨Ioo_subset_Icc_self hy.1, Ioo_subset_Icc_self hy.2⟩

theorem rectIntegral_dslope {z w a : ℂ} {f : ℂ → ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) (hf : DifferentiableOn ℂ f (Rectangle z w)) :
    rectIntegral (dslope f a) z w = 0 := by
  refine rectIntegral_eq_zero_off_countable (s := {a}) (countable_singleton a) ?_ ?_
  · rw [continuousOn_dslope (rectangle_mem_nhds haL haR haB haT)]
    refine ⟨hf.continuousOn, ?_⟩
    exact (hf a (by
      rw [Rectangle, uIcc_of_le (haL.le.trans haR.le), uIcc_of_le (haB.le.trans haT.le), mem_reProdIm]
      exact ⟨⟨haL.le, haR.le⟩, ⟨haB.le, haT.le⟩⟩)).differentiableAt
      (rectangle_mem_nhds haL haR haB haT)
  · intro x hx
    have hxne : x ≠ a := by
      intro h
      exact hx.2 (by simpa [h] using rfl)
    have hre : z.re ≤ w.re := haL.le.trans haR.le
    have him : z.im ≤ w.im := haB.le.trans haT.le
    have hxopen : x ∈ Ioo z.re w.re ×ℂ Ioo z.im w.im := by
      have hxopen0 := hx.1
      rw [min_eq_left hre, max_eq_right hre, min_eq_left him, max_eq_right him] at hxopen0
      exact hxopen0
    have hxmem : x ∈ Rectangle z w := by
      rw [Rectangle, uIcc_of_le hre, uIcc_of_le him, mem_reProdIm]
      rw [mem_reProdIm] at hxopen
      exact ⟨Ioo_subset_Icc_self hxopen.1, Ioo_subset_Icc_self hxopen.2⟩
    have hnhds : Rectangle z w ∈ 𝓝 x := by
      refine mem_of_superset ((isOpen_Ioo.reProdIm isOpen_Ioo).mem_nhds hxopen) ?_
      intro y hy
      rw [mem_reProdIm] at hy
      rw [Rectangle, uIcc_of_le hre, uIcc_of_le him, mem_reProdIm]
      exact ⟨Ioo_subset_Icc_self hy.1, Ioo_subset_Icc_self hy.2⟩
    exact (differentiableAt_dslope_of_ne hxne).mpr ((hf x hxmem).differentiableAt hnhds)

lemma quot_eq_dslope {f : ℂ → ℂ} {a b : ℂ} (h : b ≠ a) :
    (f b - f a) / (b - a) = dslope f a b := by
  rw [← slope_def_field, ← dslope_of_ne f h]

theorem rectIntegral_slope {z w a : ℂ} {f : ℂ → ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) (hf : DifferentiableOn ℂ f (Rectangle z w)) :
    rectIntegral (fun s => (f s - f a) / (s - a)) z w = 0 := by
  have hbot : ∫ x in z.re..w.re, (f (↑x + ↑z.im * I) - f a) / (↑x + ↑z.im * I - a) =
      ∫ x in z.re..w.re, dslope f a (↑x + ↑z.im * I) := by
    refine intervalIntegral.integral_congr ?_
    intro x _
    have hne : (x : ℂ) + z.im * I ≠ a := by
      intro h
      apply_fun im at h
      simp [add_im, mul_im, I_re, I_im, ofReal_im, ofReal_re] at h
      exact ne_of_lt haB h
    exact quot_eq_dslope hne
  have htop : ∫ x in z.re..w.re, (f (↑x + ↑w.im * I) - f a) / (↑x + ↑w.im * I - a) =
      ∫ x in z.re..w.re, dslope f a (↑x + ↑w.im * I) := by
    refine intervalIntegral.integral_congr ?_
    intro x _
    have hne : (x : ℂ) + w.im * I ≠ a := by
      intro h
      apply_fun im at h
      simp [add_im, mul_im, I_re, I_im, ofReal_im, ofReal_re] at h
      exact ne_of_gt haT h
    exact quot_eq_dslope hne
  have hright : ∫ y in z.im..w.im, (f (↑w.re + ↑y * I) - f a) / (↑w.re + ↑y * I - a) =
      ∫ y in z.im..w.im, dslope f a (↑w.re + ↑y * I) := by
    refine intervalIntegral.integral_congr ?_
    intro y _
    have hne : (w.re : ℂ) + y * I ≠ a := by
      intro h
      apply_fun re at h
      simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im] at h
      exact ne_of_gt haR h
    exact quot_eq_dslope hne
  have hleft : ∫ y in z.im..w.im, (f (↑z.re + ↑y * I) - f a) / (↑z.re + ↑y * I - a) =
      ∫ y in z.im..w.im, dslope f a (↑z.re + ↑y * I) := by
    refine intervalIntegral.integral_congr ?_
    intro y _
    have hne : (z.re : ℂ) + y * I ≠ a := by
      intro h
      apply_fun re at h
      simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im] at h
      exact ne_of_lt haL h
    exact quot_eq_dslope hne
  simp only [rectIntegral, smul_eq_mul, hbot, htop, hright, hleft]
  simpa [rectIntegral, smul_eq_mul] using rectIntegral_dslope haL haR haB haT hf

theorem div_eq_const_mul_inv_add_slope (f : ℂ → ℂ) (a s : ℂ) :
    f s / (s - a) = f a * (s - a)⁻¹ + (f s - f a) / (s - a) := by
  by_cases hs : s = a
  · simp [hs]
  · rw [← div_eq_mul_inv, ← add_div]
    congr 1
    ring

lemma slope_horizontal_integrable {z w a : ℂ} {f : ℂ → ℂ} {y : ℝ} (haL : z.re < a.re)
    (haR : a.re < w.re) (haB : z.im < a.im) (haT : a.im < w.im) (hy : z.im ≤ y) (hy' : y ≤ w.im)
    (hne : y ≠ a.im) (hf : ContinuousOn f (Rectangle z w)) :
    IntervalIntegrable (fun x : ℝ => (f (↑x + ↑y * I) - f a) / (↑x + ↑y * I - a))
      volume z.re w.re := by
  have hle : z.re ≤ w.re := haL.le.trans haR.le
  have him : z.im ≤ w.im := haB.le.trans haT.le
  have hpath : ContinuousOn (fun x : ℝ => f (↑x + ↑y * I)) (Icc z.re w.re) := by
    refine hf.comp (continuous_ofReal.add continuous_const).continuousOn ?_
    intro x hx
    have hpt : (x : ℂ) + (y : ℂ) * I ∈ Rectangle z w := by
      rw [Rectangle, uIcc_of_le hle, uIcc_of_le him, mem_reProdIm, corner_re, corner_im]
      exact ⟨hx, ⟨hy, hy'⟩⟩
    exact hpt
  have hquot : ContinuousOn (fun x : ℝ => (f (↑x + ↑y * I) - f a) / (↑x + ↑y * I - a))
      (Icc z.re w.re) := by
    refine ContinuousOn.div (hpath.sub continuousOn_const)
      (((continuous_ofReal.add continuous_const).sub continuous_const).continuousOn) ?_
    intro x _ hx
    apply_fun im at hx
    simp [sub_im, add_im, mul_im, I_re, I_im, ofReal_im, ofReal_re, zero_im, sub_eq_zero] at hx
    exact hne hx
  exact hquot.intervalIntegrable_of_Icc hle

lemma slope_vertical_integrable {z w a : ℂ} {f : ℂ → ℂ} {x : ℝ} (haL : z.re < a.re)
    (haR : a.re < w.re) (haB : z.im < a.im) (haT : a.im < w.im) (hx : z.re ≤ x) (hx' : x ≤ w.re)
    (hne : x ≠ a.re) (hf : ContinuousOn f (Rectangle z w)) :
    IntervalIntegrable (fun y : ℝ => (f (↑x + ↑y * I) - f a) / (↑x + ↑y * I - a))
      volume z.im w.im := by
  have hle : z.re ≤ w.re := haL.le.trans haR.le
  have him : z.im ≤ w.im := haB.le.trans haT.le
  have hpath : ContinuousOn (fun y : ℝ => f (↑x + ↑y * I)) (Icc z.im w.im) := by
    refine hf.comp (continuous_const.add (continuous_ofReal.mul continuous_const)).continuousOn ?_
    intro y hy
    have hpt : (x : ℂ) + (y : ℂ) * I ∈ Rectangle z w := by
      rw [Rectangle, uIcc_of_le hle, uIcc_of_le him, mem_reProdIm, corner_re, corner_im]
      exact ⟨⟨hx, hx'⟩, hy⟩
    exact hpt
  have hquot : ContinuousOn (fun y : ℝ => (f (↑x + ↑y * I) - f a) / (↑x + ↑y * I - a))
      (Icc z.im w.im) := by
    refine ContinuousOn.div (hpath.sub continuousOn_const)
      ((continuous_const.add (continuous_ofReal.mul continuous_const) |>.sub continuous_const).continuousOn) ?_
    intro y _ hy
    apply_fun re at hy
    simp [sub_re, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, zero_re, sub_eq_zero] at hy
    exact hne hy
  exact hquot.intervalIntegrable_of_Icc him

/-- If `a` is interior and `f` is holomorphic on the closed rectangle,
`∮ f(s)/(s-a) ds = 2 π i f(a)`. -/
theorem rectIntegral_one_point {z w a : ℂ} {f : ℂ → ℂ} (haL : z.re < a.re) (haR : a.re < w.re)
    (haB : z.im < a.im) (haT : a.im < w.im) (hf : DifferentiableOn ℂ f (Rectangle z w)) :
    rectIntegral (fun s => f s / (s - a)) z w = 2 * (Real.pi : ℂ) * I * f a := by
  have hcont : ContinuousOn f (Rectangle z w) := hf.continuousOn
  have hfun : (fun s => f s / (s - a)) =
      fun s => f a * (s - a)⁻¹ + (f s - f a) / (s - a) := by
    funext s
    exact div_eq_const_mul_inv_add_slope f a s
  have hbotInv : IntervalIntegrable (fun x : ℝ => f a * ((x : ℂ) + z.im * I - a)⁻¹) volume z.re w.re :=
    (continuous_const.mul (continuous_inv_sub_horizontal (ne_of_lt haB))).intervalIntegrable _ _
  have htopInv : IntervalIntegrable (fun x : ℝ => f a * ((x : ℂ) + w.im * I - a)⁻¹) volume z.re w.re :=
    (continuous_const.mul (continuous_inv_sub_horizontal (ne_of_gt haT))).intervalIntegrable _ _
  have hrightInv : IntervalIntegrable (fun y : ℝ => f a * ((w.re : ℂ) + y * I - a)⁻¹) volume z.im w.im :=
    (continuous_const.mul (continuous_inv_sub_vertical (ne_of_gt haR))).intervalIntegrable _ _
  have hleftInv : IntervalIntegrable (fun y : ℝ => f a * ((z.re : ℂ) + y * I - a)⁻¹) volume z.im w.im :=
    (continuous_const.mul (continuous_inv_sub_vertical (ne_of_lt haL))).intervalIntegrable _ _
  have hbotS := slope_horizontal_integrable haL haR haB haT le_rfl (haB.le.trans haT.le)
    (ne_of_lt haB) hcont
  have htopS := slope_horizontal_integrable haL haR haB haT (haB.le.trans haT.le) le_rfl
    (ne_of_gt haT) hcont
  have hrightS := slope_vertical_integrable haL haR haB haT (haL.le.trans haR.le) le_rfl
    (ne_of_gt haR) hcont
  have hleftS := slope_vertical_integrable haL haR haB haT le_rfl (haL.le.trans haR.le)
    (ne_of_lt haL) hcont
  have hsum : rectIntegral (fun s => f a * (s - a)⁻¹ + (f s - f a) / (s - a)) z w =
      rectIntegral (fun s => f a * (s - a)⁻¹) z w +
        rectIntegral (fun s => (f s - f a) / (s - a)) z w := by
    simp only [rectIntegral, smul_eq_mul]
    rw [intervalIntegral.integral_add hbotInv hbotS, intervalIntegral.integral_add htopInv htopS,
      intervalIntegral.integral_add hrightInv hrightS, intervalIntegral.integral_add hleftInv hleftS]
    ring
  rw [hfun, hsum, rectIntegral_const_mul, rectIntegral_inv_sub haL haR haB haT,
    rectIntegral_slope haL haR haB haT hf, add_zero]
  ring

/-- The quadratic check, with no zeta function: `∮ s^2 / (s - a) ds = 2 π i a^2`. -/
theorem rectIntegral_sq {z w a : ℂ} (haL : z.re < a.re) (haR : a.re < w.re) (haB : z.im < a.im)
    (haT : a.im < w.im) :
    rectIntegral (fun s => s ^ 2 / (s - a)) z w = 2 * (Real.pi : ℂ) * I * a ^ 2 := by
  simpa using rectIntegral_one_point (f := fun s => s ^ 2) haL haR haB haT
    ((differentiable_id.pow 2).differentiableOn)

end Rebuild.OnePointCauchy

import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.DSlope
import Mathlib.Analysis.Calculus.FDeriv.Pow
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.ZetaZeros

/-!
# Rectangle integral of φ · ξ′/ξ

If `a` lies in the interior of a rectangle and `f` is complex-differentiable on the closed
rectangle, the counterclockwise boundary integral of `f(s) / (s - a)` equals `2 π i f(a)`.

The kernel `1/(s - a)` is the Cauchy kernel. Its integral over a square is computed by four real
arctangent integrals, not by a residue library. Rectangles between that square and the outer
boundary avoid `a`, so their integrals vanish. The slope `(f(s) - f(a)) / (s - a)` extends by
`deriv f a`, and Goursat kills the extension.

The polynomial check is `s ^ 2`: the integral of `s ^ 2 / (s - a)` is `2 π i a ^ 2`.
The one-point formula is then summed over the zeros of `ξ` inside the rectangle.
A good height keeps those zeros off the horizontal sides. The vertical sides sit at
real parts `-1` and `2`. This file does not mention a Weil functional.
-/

open Complex intervalIntegral MeasureTheory Set Filter
open scoped Interval Topology

namespace Rebuild.DivisorIntegral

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

/-!
## The divisor sum

The one-point formula is applied to `φ`, once for each zero. Subtracting the principal part
`m / (s - ρ)` leaves a holomorphic integrand, so the rectangle integral of `φ · ξ′/ξ` equals
`2 π i` times the sum of `(order of ξ at ρ) * φ ρ`. This file does not mention a Weil
functional and does not identify the sum with a prime side.
-/

noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem analyticAt_riemannXi (z : ℂ) : AnalyticAt ℂ riemannXi z :=
  differentiable_riemannXi.analyticAt z

/-- Sum of `order(ρ) * φ(ρ)` over a finite set of zeros. -/
noncomputable def divisorSideSum (φ : ℂ → ℂ) (zeros : Finset ℂ) (order : ℂ → ℕ) : ℂ :=
  ∑ ρ ∈ zeros, (order ρ : ℂ) * φ ρ

theorem rectIntegral_add {f g : ℂ → ℂ} {z w : ℂ}
    (hfbot : IntervalIntegrable (fun x : ℝ => f (x + z.im * I)) volume z.re w.re)
    (hgbot : IntervalIntegrable (fun x : ℝ => g (x + z.im * I)) volume z.re w.re)
    (hftop : IntervalIntegrable (fun x : ℝ => f (x + w.im * I)) volume z.re w.re)
    (hgtop : IntervalIntegrable (fun x : ℝ => g (x + w.im * I)) volume z.re w.re)
    (hfright : IntervalIntegrable (fun y : ℝ => f (w.re + y * I)) volume z.im w.im)
    (hgright : IntervalIntegrable (fun y : ℝ => g (w.re + y * I)) volume z.im w.im)
    (hfleft : IntervalIntegrable (fun y : ℝ => f (z.re + y * I)) volume z.im w.im)
    (hgleft : IntervalIntegrable (fun y : ℝ => g (z.re + y * I)) volume z.im w.im) :
    rectIntegral (fun s => f s + g s) z w = rectIntegral f z w + rectIntegral g z w := by
  simp only [rectIntegral, smul_eq_mul]
  rw [intervalIntegral.integral_add hfbot hgbot, intervalIntegral.integral_add hftop hgtop,
    intervalIntegral.integral_add hfright hgright, intervalIntegral.integral_add hfleft hgleft]
  ring

/-- Iterated slope of an entire function stays entire. -/
theorem dslopeIter_differentiable {f : ℂ → ℂ} (hf : Differentiable ℂ f) (c : ℂ) (n : ℕ) :
    Differentiable ℂ ((Function.swap dslope c)^[n] f) := by
  induction n with
  | zero => simpa using hf
  | succ n ih =>
    rw [Function.iterate_succ_apply']
    intro z
    by_cases hz : z = c
    · rw [hz]
      rcases ih.analyticAt c with ⟨p, hp⟩
      exact hp.has_fpower_series_dslope_fslope.analyticAt.differentiableAt
    · exact (differentiableAt_dslope_of_ne hz).2 (ih z)

/-- A non-zero value at one point keeps the analytic order finite everywhere. -/
theorem analyticOrderAt_ne_top_of_ne_zero {f : ℂ → ℂ} (hf : Differentiable ℂ f)
    {s : ℂ} (hs : f s ≠ 0) (z : ℂ) : analyticOrderAt f z ≠ ⊤ := by
  have hsord : analyticOrderAt f s ≠ ⊤ := by
    intro htop
    rw [analyticOrderAt_eq_top] at htop
    exact hs htop.self_of_nhds
  exact AnalyticOnNhd.analyticOrderAt_ne_top_of_isPreconnected
    (hf.differentiableOn.analyticOnNhd isOpen_univ) isPreconnected_univ (mem_univ s) (mem_univ z)
    hsord

/-- Globally, `f = (· - ρ) ^ m * g` with `g` the iterated slope and `g ρ ≠ 0`.
The integer `m` is the residue of `f′/f` at `ρ`. -/
theorem eq_pow_mul_dslopeIter {f : ℂ → ℂ} (hf : Differentiable ℂ f) {ρ : ℂ}
    (htop : analyticOrderAt f ρ ≠ ⊤) :
    let m := analyticOrderNatAt f ρ
    let g := (Function.swap dslope ρ)^[m] f
    Differentiable ℂ g ∧ g ρ ≠ 0 ∧ ∀ t, f t = (t - ρ) ^ m * g t := by
  intro m g
  rcases hf.analyticAt ρ with ⟨p, hp⟩
  have hpne : p ≠ 0 := by
    intro hp0
    exact htop ((analyticOrderAt_eq_top).2 (hp.locally_zero_iff.2 hp0))
  have hloc := hp.eq_pow_order_mul_iterate_dslope
  have hgan : AnalyticAt ℂ ((Function.swap dslope ρ)^[p.order] f) ρ :=
    (hp.has_fpower_series_iterate_dslope_fslope p.order).analyticAt
  have hord : analyticOrderAt f ρ = p.order := by
    rw [(hf.analyticAt ρ).analyticOrderAt_eq_natCast]
    exact ⟨_, hgan, hp.iterate_dslope_fslope_ne_zero hpne, hloc⟩
  have hpo : p.order = m := by
    apply Nat.cast_injective (R := ℕ∞)
    rw [← hord, ← Nat.cast_analyticOrderNatAt htop]
  have hg : Differentiable ℂ g := dslopeIter_differentiable hf ρ m
  have hgρ : g ρ ≠ 0 := by
    simpa [g, hpo] using hp.iterate_dslope_fslope_ne_zero hpne
  have hfun : ∀ t, f t = (t - ρ) ^ m * g t := by
    have hleft : AnalyticOnNhd ℂ f univ := fun t _ => hf.analyticAt t
    have hright : AnalyticOnNhd ℂ (fun t => (t - ρ) ^ m * g t) univ := fun t _ =>
      (((analyticAt_id.sub analyticAt_const).pow m).mul (hg.analyticAt t))
    have hfg : f =ᶠ[𝓝 ρ] (fun t => (t - ρ) ^ m * g t) := by
      filter_upwards [hloc] with t ht
      rw [hpo] at ht
      simpa [g, smul_eq_mul] using ht
    exact congrFun (AnalyticOnNhd.eq_of_eventuallyEq hleft hright hfg)
  exact ⟨hg, hgρ, hfun⟩

/-- Off a zero of order `m`, `f′/f = m / (· - ρ) + g′/g`. -/
theorem logDeriv_eq_order_div_add {f g : ℂ → ℂ} {ρ : ℂ} {m : ℕ}
    (hg : Differentiable ℂ g) (hm : 0 < m)
    (hfac : ∀ t, f t = (t - ρ) ^ m * g t) {s : ℂ} (hs : f s ≠ 0) :
    logDeriv f s = (m : ℂ) / (s - ρ) + logDeriv g s := by
  have hsρ : s ≠ ρ := by
    intro hsp
    apply hs
    rw [hsp, hfac, sub_self, zero_pow hm.ne', zero_mul]
  have hpow : (s - ρ) ^ m ≠ 0 := pow_ne_zero m (sub_ne_zero.mpr hsρ)
  have hgs : g s ≠ 0 := by
    intro h0
    apply hs
    rw [hfac, h0, mul_zero]
  have hfun : f = fun t => (t - ρ) ^ m * g t := funext hfac
  rw [hfun, logDeriv_mul s hpow hgs (by fun_prop) (hg s)]
  have hd : deriv (fun t => t - ρ) s = 1 := ((hasDerivAt_id s).sub_const ρ).deriv
  have hterm : logDeriv (fun t => (t - ρ) ^ m) s = (m : ℂ) / (s - ρ) := by
    rw [show (fun t => (t - ρ) ^ m) = (fun w : ℂ => w ^ m) ∘ fun t => t - ρ by rfl,
      logDeriv_comp (f := fun w : ℂ => w ^ m) (g := fun t => t - ρ) (by fun_prop) (by fun_prop),
      logDeriv_pow, hd, mul_one]
  rw [hterm]

theorem rectIntegral_congr {f g : ℂ → ℂ} {z w : ℂ}
    (hbot : EqOn (fun x : ℝ => f (x + z.im * I)) (fun x : ℝ => g (x + z.im * I)) (uIcc z.re w.re))
    (htop : EqOn (fun x : ℝ => f (x + w.im * I)) (fun x : ℝ => g (x + w.im * I)) (uIcc z.re w.re))
    (hright : EqOn (fun y : ℝ => f (w.re + y * I)) (fun y : ℝ => g (w.re + y * I)) (uIcc z.im w.im))
    (hleft : EqOn (fun y : ℝ => f (z.re + y * I)) (fun y : ℝ => g (z.re + y * I)) (uIcc z.im w.im)) :
    rectIntegral f z w = rectIntegral g z w := by
  simp only [rectIntegral, smul_eq_mul]
  rw [intervalIntegral.integral_congr hbot, intervalIntegral.integral_congr htop,
    intervalIntegral.integral_congr hright, intervalIntegral.integral_congr hleft]

lemma continuousOn_phi_horizontal {z w : ℂ} {φ : ℂ → ℂ} {b : ℝ}
    (hzwr : z.re ≤ w.re) (hzwim : z.im ≤ w.im)
    (hφ : DifferentiableOn ℂ φ (Rectangle z w)) (hb : b = z.im ∨ b = w.im) :
    ContinuousOn (fun x : ℝ => φ ((x : ℂ) + (b : ℂ) * I)) (uIcc z.re w.re) := by
  refine hφ.continuousOn.comp ((continuous_ofReal.add continuous_const).continuousOn) ?_
  intro x hx
  rw [Rectangle, mem_reProdIm]
  refine ⟨?_, ?_⟩
  · rw [uIcc_of_le hzwr, mem_Icc]
    have hre : ((x : ℂ) + (b : ℂ) * I).re = x := by simp
    rw [hre]
    rwa [uIcc_of_le hzwr, mem_Icc] at hx
  · rw [uIcc_of_le hzwim, mem_Icc]
    have him : ((x : ℂ) + (b : ℂ) * I).im = b := by simp
    rcases hb with rfl | rfl
    · rw [him]; exact ⟨le_rfl, hzwim⟩
    · rw [him]; exact ⟨hzwim, le_rfl⟩

lemma continuousOn_phi_vertical {z w : ℂ} {φ : ℂ → ℂ} {a : ℝ}
    (hzwr : z.re ≤ w.re) (hzwim : z.im ≤ w.im)
    (hφ : DifferentiableOn ℂ φ (Rectangle z w)) (ha : a = z.re ∨ a = w.re) :
    ContinuousOn (fun y : ℝ => φ ((a : ℂ) + (y : ℂ) * I)) (uIcc z.im w.im) := by
  refine hφ.continuousOn.comp
    ((continuous_const.add (continuous_ofReal.mul continuous_const)).continuousOn) ?_
  intro y hy
  rw [Rectangle, mem_reProdIm]
  refine ⟨?_, ?_⟩
  · rw [uIcc_of_le hzwr, mem_Icc]
    have hre : ((a : ℂ) + (y : ℂ) * I).re = a := by simp
    rcases ha with rfl | rfl
    · rw [hre]; exact ⟨le_rfl, hzwr⟩
    · rw [hre]; exact ⟨hzwr, le_rfl⟩
  · rw [uIcc_of_le hzwim, mem_Icc]
    have him : ((a : ℂ) + (y : ℂ) * I).im = y := by simp
    rw [him]
    rwa [uIcc_of_le hzwim, mem_Icc] at hy

lemma continuousOn_logDeriv_horizontal {f : ℂ → ℂ} (hf : Differentiable ℂ f) {z w : ℂ} {b : ℝ}
    (hne : ∀ x ∈ uIcc z.re w.re, f ((x : ℂ) + (b : ℂ) * I) ≠ 0) :
    ContinuousOn (fun x : ℝ => logDeriv f ((x : ℂ) + (b : ℂ) * I)) (uIcc z.re w.re) := by
  intro x hx
  have hpath : ContinuousAt (fun t : ℝ => (t : ℂ) + (b : ℂ) * I) x := by fun_prop
  have hcomp : ContinuousAt (logDeriv f ∘ fun t : ℝ => (t : ℂ) + (b : ℂ) * I) x :=
    ContinuousAt.comp
      ((hf.analyticAt _).deriv.div (hf.analyticAt _) (hne x hx)).continuousAt hpath
  exact hcomp.continuousWithinAt

lemma continuousOn_logDeriv_vertical {f : ℂ → ℂ} (hf : Differentiable ℂ f) {z w : ℂ} {a : ℝ}
    (hne : ∀ y ∈ uIcc z.im w.im, f ((a : ℂ) + (y : ℂ) * I) ≠ 0) :
    ContinuousOn (fun y : ℝ => logDeriv f ((a : ℂ) + (y : ℂ) * I)) (uIcc z.im w.im) := by
  intro y hy
  have hpath : ContinuousAt (fun t : ℝ => (a : ℂ) + (t : ℂ) * I) y := by fun_prop
  have hcomp : ContinuousAt (logDeriv f ∘ fun t : ℝ => (a : ℂ) + (t : ℂ) * I) y :=
    ContinuousAt.comp
      ((hf.analyticAt _).deriv.div (hf.analyticAt _) (hne y hy)).continuousAt hpath
  exact hcomp.continuousWithinAt

/-- Rectangle integral of `φ · f′/f`, summed over the zeros inside.
Each residue of `f′/f` equals the vanishing order. -/
theorem rectIntegral_logDeriv_sum {z w : ℂ} (hzwr : z.re < w.re) (hzwim : z.im < w.im)
    {φ : ℂ → ℂ} (hφ : DifferentiableOn ℂ φ (Rectangle z w)) (f : ℂ → ℂ)
    (hf : Differentiable ℂ f) (zeros : Finset ℂ)
    (hiff : ∀ ρ, ρ ∈ zeros ↔
      f ρ = 0 ∧ z.re < ρ.re ∧ ρ.re < w.re ∧ z.im < ρ.im ∧ ρ.im < w.im)
    (hno : ∀ s, z.re ≤ s.re → s.re ≤ w.re → z.im ≤ s.im → s.im ≤ w.im →
      f s = 0 → z.re < s.re ∧ s.re < w.re ∧ z.im < s.im ∧ s.im < w.im) :
    rectIntegral (fun s => φ s * logDeriv f s) z w =
      2 * (Real.pi : ℂ) * I *
        divisorSideSum φ zeros (fun ρ => analyticOrderNatAt f ρ) := by
  suffices ∀ n (f : ℂ → ℂ) (zeros : Finset ℂ), zeros.card = n → Differentiable ℂ f →
      (∀ ρ, ρ ∈ zeros ↔ f ρ = 0 ∧ z.re < ρ.re ∧ ρ.re < w.re ∧ z.im < ρ.im ∧ ρ.im < w.im) →
      (∀ s, z.re ≤ s.re → s.re ≤ w.re → z.im ≤ s.im → s.im ≤ w.im → f s = 0 →
        z.re < s.re ∧ s.re < w.re ∧ z.im < s.im ∧ s.im < w.im) →
      rectIntegral (fun s => φ s * logDeriv f s) z w =
        2 * (Real.pi : ℂ) * I * divisorSideSum φ zeros (fun ρ => analyticOrderNatAt f ρ) by
    exact this zeros.card f zeros rfl hf hiff hno
  intro n
  induction n with
  | zero =>
    intro f zeros hcard hf hiff hno
    have hempty : zeros = ∅ := Finset.card_eq_zero.mp hcard
    subst hempty
    have hclosed : ∀ s, z.re ≤ s.re → s.re ≤ w.re → z.im ≤ s.im → s.im ≤ w.im → f s ≠ 0 := by
      intro s hre1 hre2 him1 him2 hzero
      have hint := hno s hre1 hre2 him1 him2 hzero
      have hmem : s ∈ (∅ : Finset ℂ) := (hiff s).2 ⟨hzero, hint.1, hint.2.1, hint.2.2.1, hint.2.2.2⟩
      exact absurd hmem (Finset.notMem_empty s)
    have Hdiff : DifferentiableOn ℂ (fun s => φ s * logDeriv f s) (Rectangle z w) := by
      intro s hs
      rw [Rectangle, mem_reProdIm] at hs
      rw [uIcc_of_le hzwr.le, mem_Icc] at hs
      rw [uIcc_of_le hzwim.le, mem_Icc] at hs
      have hfs : f s ≠ 0 := hclosed s hs.1.1 hs.1.2 hs.2.1 hs.2.2
      have hlog : AnalyticAt ℂ (logDeriv f) s :=
        ((hf.analyticAt s).deriv.div (hf.analyticAt s) hfs)
      exact (hφ s (by
        rw [Rectangle, mem_reProdIm, uIcc_of_le hzwr.le, uIcc_of_le hzwim.le, mem_Icc, mem_Icc]
        exact hs)).mul hlog.differentiableAt.differentiableWithinAt
    rw [rectIntegral_eq_zero_of_differentiableOn Hdiff]
    simp [divisorSideSum]
  | succ n ih =>
    intro f zeros hcard hf hiff hno
    have hpos : 0 < zeros.card := by rw [hcard]; exact Nat.succ_pos _
    rcases Finset.card_pos.mp hpos with ⟨ρ, hρ⟩
    have hρspec := (hiff ρ).1 hρ
    have hcorner : f z ≠ 0 := by
      intro hz
      have hint := hno z le_rfl hzwr.le le_rfl hzwim.le hz
      exact lt_irrefl _ hint.1
    have htop : analyticOrderAt f ρ ≠ ⊤ := analyticOrderAt_ne_top_of_ne_zero hf hcorner ρ
    let m := analyticOrderNatAt f ρ
    obtain ⟨hg, hgρ, hfac⟩ := eq_pow_mul_dslopeIter hf htop
    have hm0 : m ≠ 0 := by
      intro hm0
      have hord0 : analyticOrderAt f ρ ≠ 0 := by
        intro h0
        exact (((hf.analyticAt ρ).analyticOrderAt_eq_zero).1 h0) hρspec.1
      apply hord0
      rw [← Nat.cast_analyticOrderNatAt htop, show analyticOrderNatAt f ρ = 0 from hm0]
      simp
    have hmpos : 0 < m := Nat.pos_of_ne_zero hm0
    let g := (Function.swap dslope ρ)^[m] f
    let side : ℂ → Prop := fun s =>
      (s.re ∈ uIcc z.re w.re ∧ (s.im = z.im ∨ s.im = w.im)) ∨
        (s.im ∈ uIcc z.im w.im ∧ (s.re = z.re ∨ s.re = w.re))
    have hbounds : ∀ s, side s → z.re ≤ s.re ∧ s.re ≤ w.re ∧ z.im ≤ s.im ∧ s.im ≤ w.im := by
      intro s hs
      rcases hs with ⟨hre, him⟩ | ⟨him, hre⟩
      · rw [uIcc_of_le hzwr.le, mem_Icc] at hre
        rcases him with him | him
        · rw [him]
          exact ⟨hre.1, hre.2, le_rfl, hzwim.le⟩
        · rw [him]
          exact ⟨hre.1, hre.2, hzwim.le, le_rfl⟩
      · rw [uIcc_of_le hzwim.le, mem_Icc] at him
        rcases hre with hre | hre
        · rw [hre]
          exact ⟨le_rfl, hzwr.le, him.1, him.2⟩
        · rw [hre]
          exact ⟨hzwr.le, le_rfl, him.1, him.2⟩
    have hside : ∀ s, side s → f s ≠ 0 := by
      intro s hs hzero
      have hb := hbounds s hs
      have hint := hno s hb.1 hb.2.1 hb.2.2.1 hb.2.2.2 hzero
      rcases hs with ⟨_, him⟩ | ⟨_, hre⟩
      · rcases him with him | him
        · rw [him] at hint
          exact lt_irrefl _ hint.2.2.1
        · rw [him] at hint
          exact lt_irrefl _ hint.2.2.2
      · rcases hre with hre | hre
        · rw [hre] at hint
          exact lt_irrefl _ hint.1
        · rw [hre] at hint
          exact lt_irrefl _ hint.2.1
    have hsplit : ∀ s, side s →
        φ s * logDeriv f s = (m : ℂ) * (φ s / (s - ρ)) + φ s * logDeriv g s := by
      intro s hs
      have hfd := logDeriv_eq_order_div_add hg hmpos hfac (hside s hs)
      rw [hfd]
      ring
    have hord_eq : ∀ σ ∈ zeros.erase ρ, analyticOrderNatAt g σ = analyticOrderNatAt f σ := by
      intro σ hσ
      have hσρ : σ ≠ ρ := (Finset.mem_erase.mp hσ).1
      have hfing := analyticOrderAt_ne_top_of_ne_zero hg hgρ σ
      have hfinf := analyticOrderAt_ne_top_of_ne_zero hf hcorner σ
      have hpow0 : analyticOrderAt (fun t => (t - ρ) ^ m) σ = 0 := by
        rw [AnalyticAt.analyticOrderAt_eq_zero (by fun_prop)]
        exact pow_ne_zero _ (sub_ne_zero.mpr hσρ)
      have hsmul := analyticOrderAt_smul (f := fun t => (t - ρ) ^ m)
        (by fun_prop) (hg.analyticAt σ)
      have hfun : (fun t => (t - ρ) ^ m) • g = f := by
        funext t
        simp [Pi.smul_apply, smul_eq_mul, hfac, g, m]
      rw [hfun, hpow0, zero_add] at hsmul
      apply Nat.cast_injective (R := ℕ∞)
      rw [Nat.cast_analyticOrderNatAt hfing, Nat.cast_analyticOrderNatAt hfinf, hsmul]
    have hiffg : ∀ σ, σ ∈ zeros.erase ρ ↔
        g σ = 0 ∧ z.re < σ.re ∧ σ.re < w.re ∧ z.im < σ.im ∧ σ.im < w.im := by
      intro σ
      constructor
      · intro hσ
        have hmem : σ ∈ zeros := (Finset.mem_erase.mp hσ).2
        have hspec := (hiff σ).1 hmem
        have hσρ : σ ≠ ρ := (Finset.mem_erase.mp hσ).1
        have hpow : (σ - ρ) ^ m ≠ 0 := pow_ne_zero _ (sub_ne_zero.mpr hσρ)
        have hgz : g σ = 0 := by
          have hprod : (σ - ρ) ^ analyticOrderNatAt f ρ *
              (Function.swap dslope ρ)^[analyticOrderNatAt f ρ] f σ = 0 := by
            rw [← hfac σ]; exact hspec.1
          have hgz0 : (Function.swap dslope ρ)^[analyticOrderNatAt f ρ] f σ = 0 :=
            (mul_eq_zero.mp hprod).resolve_left (by simpa [m] using hpow)
          simpa [g, m] using hgz0
        exact ⟨hgz, hspec.2.1, hspec.2.2.1, hspec.2.2.2.1, hspec.2.2.2.2⟩
      · intro hσ
        have hfσ : f σ = 0 := by simp [hfac, g, m, hσ.1]
        have hmem : σ ∈ zeros := (hiff σ).2 ⟨hfσ, hσ.2.1, hσ.2.2.1, hσ.2.2.2.1, hσ.2.2.2.2⟩
        have hσρ : σ ≠ ρ := by
          intro h
          apply hgρ
          simpa [h] using hσ.1
        exact Finset.mem_erase.mpr ⟨hσρ, hmem⟩
    have hnog : ∀ s, z.re ≤ s.re → s.re ≤ w.re → z.im ≤ s.im → s.im ≤ w.im →
        g s = 0 → z.re < s.re ∧ s.re < w.re ∧ z.im < s.im ∧ s.im < w.im := by
      intro s hre1 hre2 him1 him2 hgs
      exact hno s hre1 hre2 him1 him2 (by simp [hfac, g, m, hgs])
    have hcard' : (zeros.erase ρ).card = n := by
      rw [Finset.card_erase_of_mem hρ, hcard, Nat.succ_sub_one]
    have ihg := ih g (zeros.erase ρ) hcard' hg hiffg hnog
    have hgne_h (b : ℝ) (hb : b = z.im ∨ b = w.im) :
        ∀ x ∈ uIcc z.re w.re, g ((x : ℂ) + (b : ℂ) * I) ≠ 0 := by
      intro x hx h0
      have hs : side ((x : ℂ) + (b : ℂ) * I) := by
        refine Or.inl ⟨?_, ?_⟩
        · have hre : ((x : ℂ) + (b : ℂ) * I).re = x := by simp [corner_re]
          simpa [hre] using hx
        · rcases hb with rfl | rfl
          · exact Or.inl (by simp [corner_im])
          · exact Or.inr (by simp [corner_im])
      exact hside _ hs (by simp [hfac, g, m, h0])
    have hgne_v (a : ℝ) (ha : a = z.re ∨ a = w.re) :
        ∀ y ∈ uIcc z.im w.im, g ((a : ℂ) + (y : ℂ) * I) ≠ 0 := by
      intro y hy h0
      have hs : side ((a : ℂ) + (y : ℂ) * I) := by
        refine Or.inr ⟨?_, ?_⟩
        · have him : ((a : ℂ) + (y : ℂ) * I).im = y := by simp [corner_im]
          simpa [him] using hy
        · rcases ha with rfl | rfl
          · exact Or.inl (by simp [corner_re])
          · exact Or.inr (by simp [corner_re])
      exact hside _ hs (by simp [hfac, g, m, h0])
    have hfne_h (b : ℝ) (hb : b = z.im ∨ b = w.im) :
        ∀ x ∈ uIcc z.re w.re, f ((x : ℂ) + (b : ℂ) * I) ≠ 0 := by
      intro x hx
      have hs : side ((x : ℂ) + (b : ℂ) * I) := by
        refine Or.inl ⟨by simpa [corner_re] using hx, ?_⟩
        rcases hb with rfl | rfl
        · exact Or.inl (by simp [corner_im])
        · exact Or.inr (by simp [corner_im])
      exact hside _ hs
    have hfne_v (a : ℝ) (ha : a = z.re ∨ a = w.re) :
        ∀ y ∈ uIcc z.im w.im, f ((a : ℂ) + (y : ℂ) * I) ≠ 0 := by
      intro y hy
      have hs : side ((a : ℂ) + (y : ℂ) * I) := by
        refine Or.inr ⟨by simpa [corner_im] using hy, ?_⟩
        rcases ha with rfl | rfl
        · exact Or.inl (by simp [corner_re])
        · exact Or.inr (by simp [corner_re])
      exact hside _ hs
    have hdiv_h (b : ℝ) (hb : b = z.im ∨ b = w.im) :
        ∀ x ∈ uIcc z.re w.re, ((x : ℂ) + (b : ℂ) * I - ρ) ≠ 0 := by
      intro x hx hden
      exact hfne_h b hb x hx (by
        have : (x : ℂ) + (b : ℂ) * I = ρ := sub_eq_zero.mp hden
        rw [this]; exact hρspec.1)
    have hdiv_v (a : ℝ) (ha : a = z.re ∨ a = w.re) :
        ∀ y ∈ uIcc z.im w.im, ((a : ℂ) + (y : ℂ) * I - ρ) ≠ 0 := by
      intro y hy hden
      exact hfne_v a ha y hy (by
        have : (a : ℂ) + (y : ℂ) * I = ρ := sub_eq_zero.mp hden
        rw [this]; exact hρspec.1)
    let A : ℂ → ℂ := fun s => (m : ℂ) * (φ s / (s - ρ))
    let B : ℂ → ℂ := fun s => φ s * logDeriv g s
    have hden_h (b : ℝ) : ContinuousOn (fun x : ℝ => (x : ℂ) + (b : ℂ) * I - ρ) (uIcc z.re w.re) :=
      ((continuous_ofReal.add continuous_const).sub continuous_const).continuousOn.mono
        (Set.subset_univ _)
    have hden_v (a : ℝ) : ContinuousOn (fun y : ℝ => (a : ℂ) + (y : ℂ) * I - ρ) (uIcc z.im w.im) :=
      ((continuous_const.add (continuous_ofReal.mul continuous_const)).sub continuous_const).continuousOn.mono
        (Set.subset_univ _)
    have hA_bot : IntervalIntegrable (fun x : ℝ => A (x + z.im * I)) volume z.re w.re :=
      ((ContinuousOn.div (continuousOn_phi_horizontal hzwr.le hzwim.le hφ (Or.inl rfl))
        (hden_h z.im) (hdiv_h z.im (Or.inl rfl))).intervalIntegrable).const_mul (m : ℂ)
    have hA_top : IntervalIntegrable (fun x : ℝ => A (x + w.im * I)) volume z.re w.re :=
      ((ContinuousOn.div (continuousOn_phi_horizontal hzwr.le hzwim.le hφ (Or.inr rfl))
        (hden_h w.im) (hdiv_h w.im (Or.inr rfl))).intervalIntegrable).const_mul (m : ℂ)
    have hA_right : IntervalIntegrable (fun y : ℝ => A (w.re + y * I)) volume z.im w.im :=
      ((ContinuousOn.div (continuousOn_phi_vertical hzwr.le hzwim.le hφ (Or.inr rfl))
        (hden_v w.re) (hdiv_v w.re (Or.inr rfl))).intervalIntegrable).const_mul (m : ℂ)
    have hA_left : IntervalIntegrable (fun y : ℝ => A (z.re + y * I)) volume z.im w.im :=
      ((ContinuousOn.div (continuousOn_phi_vertical hzwr.le hzwim.le hφ (Or.inl rfl))
        (hden_v z.re) (hdiv_v z.re (Or.inl rfl))).intervalIntegrable).const_mul (m : ℂ)
    have hB_bot : IntervalIntegrable (fun x : ℝ => B (x + z.im * I)) volume z.re w.re :=
      ((continuousOn_phi_horizontal hzwr.le hzwim.le hφ (Or.inl rfl)).mul
        (continuousOn_logDeriv_horizontal hg (hgne_h z.im (Or.inl rfl)))).intervalIntegrable
    have hB_top : IntervalIntegrable (fun x : ℝ => B (x + w.im * I)) volume z.re w.re :=
      ((continuousOn_phi_horizontal hzwr.le hzwim.le hφ (Or.inr rfl)).mul
        (continuousOn_logDeriv_horizontal hg (hgne_h w.im (Or.inr rfl)))).intervalIntegrable
    have hB_right : IntervalIntegrable (fun y : ℝ => B (w.re + y * I)) volume z.im w.im :=
      ((continuousOn_phi_vertical hzwr.le hzwim.le hφ (Or.inr rfl)).mul
        (continuousOn_logDeriv_vertical hg (hgne_v w.re (Or.inr rfl)))).intervalIntegrable
    have hB_left : IntervalIntegrable (fun y : ℝ => B (z.re + y * I)) volume z.im w.im :=
      ((continuousOn_phi_vertical hzwr.le hzwim.le hφ (Or.inl rfl)).mul
        (continuousOn_logDeriv_vertical hg (hgne_v z.re (Or.inl rfl)))).intervalIntegrable
    have hAB : rectIntegral (fun s => A s + B s) z w = rectIntegral A z w + rectIntegral B z w :=
      rectIntegral_add hA_bot hB_bot hA_top hB_top hA_right hB_right hA_left hB_left
    have hFA : rectIntegral (fun s => φ s * logDeriv f s) z w =
        rectIntegral (fun s => A s + B s) z w := by
      refine rectIntegral_congr ?_ ?_ ?_ ?_
      · intro x hx
        have hre : ((x : ℂ) + z.im * I).re = x := by simp
        have him : ((x : ℂ) + z.im * I).im = z.im := by simp
        exact hsplit _ (Or.inl ⟨by simpa [hre] using hx, Or.inl him⟩)
      · intro x hx
        have hre : ((x : ℂ) + w.im * I).re = x := by simp
        have him : ((x : ℂ) + w.im * I).im = w.im := by simp
        exact hsplit _ (Or.inl ⟨by simpa [hre] using hx, Or.inr him⟩)
      · intro y hy
        have hre : (w.re + (y : ℂ) * I).re = w.re := by simp
        have him : (w.re + (y : ℂ) * I).im = y := by simp
        exact hsplit _ (Or.inr ⟨by simpa [him] using hy, Or.inr hre⟩)
      · intro y hy
        have hre : (z.re + (y : ℂ) * I).re = z.re := by simp
        have him : (z.re + (y : ℂ) * I).im = y := by simp
        exact hsplit _ (Or.inr ⟨by simpa [him] using hy, Or.inl hre⟩)
    have hAval : rectIntegral A z w = (m : ℂ) * (2 * (Real.pi : ℂ) * I * φ ρ) := by
      rw [show A = fun s => (m : ℂ) * (φ s / (s - ρ)) from rfl, rectIntegral_const_mul,
        rectIntegral_one_point hρspec.2.1 hρspec.2.2.1 hρspec.2.2.2.1 hρspec.2.2.2.2 hφ]
    have hsum : divisorSideSum φ zeros (fun σ => analyticOrderNatAt f σ) =
        (m : ℂ) * φ ρ + divisorSideSum φ (zeros.erase ρ) (fun σ => analyticOrderNatAt g σ) := by
      have hcut := zeros.sum_erase_add (fun σ => (analyticOrderNatAt f σ : ℂ) * φ σ) hρ
      simp only [divisorSideSum]
      have hcong : ∑ σ ∈ zeros.erase ρ, (analyticOrderNatAt f σ : ℂ) * φ σ =
          ∑ σ ∈ zeros.erase ρ, (analyticOrderNatAt g σ : ℂ) * φ σ := by
        refine Finset.sum_congr rfl ?_
        intro σ hσ
        rw [hord_eq σ hσ]
      rw [← hcut, hcong]
      ring
    rw [hFA, hAB, hAval, ihg, hsum]
    ring

/-- Off `{0, 1}`, `ξ(s) = s(s-1)Λ(s)`. -/
theorem riemannXi_eq_mul_completed {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1) :
    riemannXi s = s * (s - 1) * completedRiemannZeta s := by
  rw [riemannXi, completedRiemannZeta_eq]
  have hs1' : s - 1 ≠ 0 := sub_ne_zero.mpr hs1
  have hA : s * (s - 1) * (1 / s) = s - 1 := by
    calc
      s * (s - 1) * (1 / s) = (s * (1 / s)) * (s - 1) := by ring
      _ = (s * s⁻¹) * (s - 1) := by rw [one_div]
      _ = 1 * (s - 1) := by rw [mul_inv_cancel₀ hs0]
      _ = s - 1 := by ring
  have hB : s * (s - 1) * (1 / (1 - s)) = -s := by
    calc
      s * (s - 1) * (1 / (1 - s)) = s * ((s - 1) / (1 - s)) := by ring
      _ = s * ((s - 1) / -(s - 1)) := by
        congr 1
        rw [show (1 - s : ℂ) = -(s - 1) by ring]
      _ = s * -((s - 1) / (s - 1)) := by rw [div_neg]
      _ = s * -1 := by rw [div_self hs1']
      _ = -s := by ring
  have hdist :
      s * (s - 1) * (completedRiemannZeta₀ s - 1 / s - 1 / (1 - s)) =
        s * (s - 1) * completedRiemannZeta₀ s - s * (s - 1) * (1 / s) -
          s * (s - 1) * (1 / (1 - s)) := by ring
  rw [hdist, hA, hB]
  ring

theorem completed_eq_zeta_mul_gammaR {s : ℂ} (hs0 : s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    completedRiemannZeta s = riemannZeta s * Gammaℝ s := by
  rw [riemannZeta_def_of_ne_zero hs0, div_mul_cancel₀ _ hΓ]

theorem riemannXi_eq_zero_iff_zeta {z : ℂ} (hz0 : z ≠ 0) (hz1 : z ≠ 1) (hΓ : Gammaℝ z ≠ 0) :
    riemannXi z = 0 ↔ riemannZeta z = 0 := by
  constructor
  · intro hξ
    rw [riemannXi_eq_mul_completed hz0 hz1, completed_eq_zeta_mul_gammaR hz0 hΓ] at hξ
    have hprod : (z * (z - 1)) * (riemannZeta z * Gammaℝ z) = 0 := by simpa [mul_assoc] using hξ
    rcases mul_eq_zero.mp hprod with hpoly | hfac
    · exact absurd hpoly (mul_ne_zero hz0 (sub_ne_zero.mpr hz1))
    · rcases mul_eq_zero.mp hfac with hζ | hG
      · exact hζ
      · exact absurd hG hΓ
  · intro hζ
    rw [riemannXi_eq_mul_completed hz0 hz1, completed_eq_zeta_mul_gammaR hz0 hΓ, hζ]
    ring

theorem riemannXi_one_sub (s : ℂ) : riemannXi (1 - s) = riemannXi s := by
  unfold riemannXi
  rw [completedRiemannZeta₀_one_sub s]
  have hpoly : (1 - s) * (1 - s - 1) = s * (s - 1) := by ring
  rw [hpoly]

/-- The point at real part `σ` and imaginary part `T`. -/
def horizontalPoint (σ T : ℝ) : ℂ := (σ : ℂ) + (T : ℂ) * I

/-- `T` is good when `σ ∈ [-1, 2]` misses `s = 1` and the zeros of `ζ`. -/
def GoodHeight (T : ℝ) : Prop :=
  ∀ σ ∈ Icc (-1 : ℝ) 2, riemannZeta (horizontalPoint σ T) ≠ 0 ∧ horizontalPoint σ T ≠ 1

theorem goodHeight_ne_zero {T : ℝ} (hT : GoodHeight T) : T ≠ 0 := by
  intro h0
  have h := hT 1 (by simp [mem_Icc])
  simp [horizontalPoint, h0] at h

theorem gammaR_ne_zero_of_im {s : ℂ} (him : s.im ≠ 0) : Gammaℝ s ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  apply him
  rw [hn]
  simp

/-- On the vertical line `Re = 2`, `ζ` does not vanish, and neither does `ξ`. -/
theorem riemannXi_ne_zero_of_re_eq_two {s : ℂ} (hs : s.re = 2) : riemannXi s ≠ 0 := by
  have hs0 : s ≠ 0 := by
    intro h
    have : s.re = 0 := by rw [h]; simp
    linarith
  have hs1 : s ≠ 1 := by
    intro h
    have : s.re = 1 := by rw [h]; simp
    linarith
  have hΓ : Gammaℝ s ≠ 0 := by
    intro hΓ
    obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
    have : s.re = -((2 : ℝ) * n) := by rw [hn]; simp
    linarith
  have hζ : riemannZeta s ≠ 0 := riemannZeta_ne_zero_of_one_le_re (by rw [hs]; norm_num)
  exact (riemannXi_eq_zero_iff_zeta hs0 hs1 hΓ).not.mpr hζ

/-- On the vertical line `Re = -1`, reflection across `s ↦ 1 - s` lands on `Re = 2`. -/
theorem riemannXi_ne_zero_of_re_eq_neg_one {s : ℂ} (hs : s.re = -1) : riemannXi s ≠ 0 := by
  have hre : (1 - s).re = 2 := by rw [sub_re, one_re, hs]; norm_num
  rw [← riemannXi_one_sub s]
  exact riemannXi_ne_zero_of_re_eq_two hre

/-- A good height keeps `ξ` off the horizontal segment `σ ∈ [-1, 2]`. -/
theorem riemannXi_ne_zero_of_goodHeight {σ T : ℝ} (hT : GoodHeight T) (hσ : σ ∈ Icc (-1 : ℝ) 2) :
    riemannXi (horizontalPoint σ T) ≠ 0 := by
  have hT0 : T ≠ 0 := goodHeight_ne_zero hT
  set s := horizontalPoint σ T
  have him : s.im = T := by simp [s, horizontalPoint, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]
  have hre : s.re = σ := by simp [s, horizontalPoint, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  have hs1 : s ≠ 1 := (hT σ hσ).2
  have hs0 : s ≠ 0 := by
    intro h0
    have : s.im = 0 := by rw [h0]; simp
    exact hT0 (by linarith [him, this])
  have hΓ : Gammaℝ s ≠ 0 := gammaR_ne_zero_of_im (by rw [him]; exact hT0)
  have hζ : riemannZeta s ≠ 0 := (hT σ hσ).1
  exact (riemannXi_eq_zero_iff_zeta hs0 hs1 hΓ).not.mpr hζ

/-- At a pair of good heights the rectangle with vertical sides `Re = -1` and `Re = 2`
has no zero of `ξ` on its boundary. -/
theorem riemannXi_ne_zero_on_good_boundary {A B : ℝ}
    (hA : GoodHeight A) (hB : GoodHeight B) {s : ℂ}
    (hre1 : -1 ≤ s.re) (hre2 : s.re ≤ 2) (_him1 : A ≤ s.im) (_him2 : s.im ≤ B)
    (hside : s.re = -1 ∨ s.re = 2 ∨ s.im = A ∨ s.im = B) :
    riemannXi s ≠ 0 := by
  rcases hside with h | h | h | h
  · exact riemannXi_ne_zero_of_re_eq_neg_one h
  · exact riemannXi_ne_zero_of_re_eq_two h
  · have hs : s = horizontalPoint s.re A := by
      apply Complex.ext
      · simp [horizontalPoint]
      · simp [horizontalPoint, h]
    rw [hs]
    exact riemannXi_ne_zero_of_goodHeight hA ⟨hre1, hre2⟩
  · have hs : s = horizontalPoint s.re B := by
      apply Complex.ext
      · simp [horizontalPoint]
      · simp [horizontalPoint, h]
    rw [hs]
    exact riemannXi_ne_zero_of_goodHeight hB ⟨hre1, hre2⟩

/-- The rectangle integral of `φ · ξ′/ξ` equals `2 π i` times `divisorSideSum`.
The height hypotheses keep zeros off the contour; they are not a decay rate. -/
theorem rectIntegral_logDeriv_riemannXi {A B : ℝ} (hAB : A < B)
    (hA : GoodHeight A) (hB : GoodHeight B) {φ : ℂ → ℂ}
    (hφ : DifferentiableOn ℂ φ (Rectangle ((-1 : ℂ) + (A : ℂ) * I) ((2 : ℂ) + (B : ℂ) * I)))
    {zeros : Finset ℂ}
    (hiff : ∀ ρ, ρ ∈ zeros ↔ riemannXi ρ = 0 ∧
      -1 < ρ.re ∧ ρ.re < 2 ∧ A < ρ.im ∧ ρ.im < B) :
    rectIntegral (fun s => φ s * logDeriv riemannXi s)
        ((-1 : ℂ) + (A : ℂ) * I) ((2 : ℂ) + (B : ℂ) * I) =
      2 * (Real.pi : ℂ) * I *
        divisorSideSum φ zeros (fun ρ => analyticOrderNatAt riemannXi ρ) := by
  let zc := (-1 : ℂ) + (A : ℂ) * I
  let wc := (2 : ℂ) + (B : ℂ) * I
  have hreL : zc.re = -1 := by simp [zc, add_re, ofReal_re, mul_re, I_re, I_im]
  have hreR : wc.re = 2 := by simp [wc, add_re, ofReal_re, mul_re, I_re, I_im]
  have himA : zc.im = A := by simp [zc, add_im, ofReal_im, mul_im, I_re, I_im]
  have himB : wc.im = B := by simp [wc, add_im, ofReal_im, mul_im, I_re, I_im]
  have hzwr : zc.re < wc.re := by rw [hreL, hreR]; norm_num
  have hzwim : zc.im < wc.im := by rw [himA, himB]; exact hAB
  have hiff' : ∀ ρ, ρ ∈ zeros ↔ riemannXi ρ = 0 ∧ zc.re < ρ.re ∧ ρ.re < wc.re ∧
      zc.im < ρ.im ∧ ρ.im < wc.im := by
    intro ρ
    rw [hiff, hreL, hreR, himA, himB]
  have hφ' : DifferentiableOn ℂ φ (Rectangle zc wc) := by simpa [zc, wc] using hφ
  refine rectIntegral_logDeriv_sum hzwr hzwim hφ' riemannXi differentiable_riemannXi zeros hiff' ?_
  intro s hsre1 hsre2 hsim1 hsim2 hzero
  rw [hreL] at hsre1
  rw [hreR] at hsre2
  rw [himA] at hsim1
  rw [himB] at hsim2
  have hopen : -1 < s.re ∧ s.re < 2 ∧ A < s.im ∧ s.im < B := by
    by_contra hnot
    have hside : s.re = -1 ∨ s.re = 2 ∨ s.im = A ∨ s.im = B := by
      rcases eq_or_lt_of_le hsre1 with h | h
      · exact Or.inl h.symm
      rcases eq_or_lt_of_le hsre2 with h2 | h2
      · exact Or.inr (Or.inl h2)
      rcases eq_or_lt_of_le hsim1 with hi | hi
      · exact Or.inr (Or.inr (Or.inl hi.symm))
      · rcases lt_or_eq_of_le hsim2 with hlt | heq
        · exact absurd ⟨h, h2, hi, hlt⟩ hnot
        · exact Or.inr (Or.inr (Or.inr heq))
    exact riemannXi_ne_zero_on_good_boundary hA hB hsre1 hsre2 hsim1 hsim2 hside hzero
  rw [← hreL, ← hreR, ← himA, ← himB] at hopen
  exact hopen

end Rebuild.DivisorIntegral

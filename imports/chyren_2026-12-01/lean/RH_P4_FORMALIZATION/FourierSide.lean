import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic

/-!
# Fourier side of the explicit formula (increment 6)

`fourierHat h R ξ` is `∫_{-R}^{R} h(x) exp(i ξ x) dx`.

The explicit formula sums this transform over the zeros of `ζ`. This file does not
take that sum and does not claim the equality. It proves the transform sees `h`
only on `[-R, R]`, and writes the integrand as cosine plus `i` times sine.
-/

open intervalIntegral

namespace Rebuild.FourierSide

noncomputable def fourierIntegrand (h : ℝ → ℝ) (ξ x : ℝ) : ℂ :=
  (h x : ℂ) * Complex.exp (↑(ξ * x) * Complex.I)

theorem fourierIntegrand_cos_sin (h : ℝ → ℝ) (ξ x : ℝ) :
    fourierIntegrand h ξ x =
      (h x * Real.cos (ξ * x) : ℂ) + (h x * Real.sin (ξ * x) : ℂ) * Complex.I := by
  unfold fourierIntegrand
  rw [Complex.exp_mul_I]
  push_cast
  ring

/-- Fourier transform of `h` at frequency `ξ`, cut off to `[-R, R]`. -/
noncomputable def fourierHat (h : ℝ → ℝ) (R ξ : ℝ) : ℂ :=
  ∫ x in (-R)..R, fourierIntegrand h ξ x

theorem fourierHat_zero (R ξ : ℝ) : fourierHat (fun _ => (0 : ℝ)) R ξ = 0 := by
  unfold fourierHat
  simp only [fourierIntegrand, Complex.ofReal_zero, zero_mul]
  exact integral_zero

/-- Values of `h` outside the cutoff do not change the transform. -/
theorem fourierHat_congr {h g : ℝ → ℝ} {R ξ : ℝ}
    (heq : Set.EqOn h g (Set.uIcc (-R) R)) : fourierHat h R ξ = fourierHat g R ξ := by
  unfold fourierHat
  refine integral_congr ?_
  intro x hx
  simp [fourierIntegrand, heq hx]

/-- Sum of the Fourier transform over a list of ordinates. Repeats count separately,
so a later increment can pass the zeros with multiplicity. This list is not asserted
to be the set of zeros. -/
noncomputable def zeroSideSum (h : ℝ → ℝ) (R : ℝ) : List ℝ → ℂ
  | [] => 0
  | γ :: γs => fourierHat h R γ + zeroSideSum h R γs

theorem zeroSideSum_nil (h : ℝ → ℝ) (R : ℝ) : zeroSideSum h R [] = 0 := rfl

theorem zeroSideSum_cons (h : ℝ → ℝ) (R γ : ℝ) (γs : List ℝ) :
    zeroSideSum h R (γ :: γs) = fourierHat h R γ + zeroSideSum h R γs := rfl

theorem zeroSideSum_zero (R : ℝ) (γs : List ℝ) :
    zeroSideSum (fun _ => (0 : ℝ)) R γs = 0 := by
  induction γs with
  | nil => rfl
  | cons γ γs ih =>
    rw [zeroSideSum_cons, fourierHat_zero, ih, zero_add]

theorem zeroSideSum_congr {h g : ℝ → ℝ} {R : ℝ} (γs : List ℝ)
    (heq : Set.EqOn h g (Set.uIcc (-R) R)) :
    zeroSideSum h R γs = zeroSideSum g R γs := by
  induction γs with
  | nil => rfl
  | cons γ γs ih =>
    rw [zeroSideSum_cons, zeroSideSum_cons, fourierHat_congr heq, ih]

/-- `h(-x) = h(x)`. The explicit formula is applied to even test functions. -/
def EvenFn (h : ℝ → ℝ) : Prop :=
  ∀ x, h (-x) = h x

noncomputable def sinIntegrand (h : ℝ → ℝ) (ξ x : ℝ) : ℂ :=
  (h x * Real.sin (ξ * x) : ℂ)

theorem sinIntegrand_continuous {h : ℝ → ℝ} (hc : Continuous h) (ξ : ℝ) :
    Continuous (sinIntegrand h ξ) := by
  have hcomp : Continuous fun x => Complex.ofReal (h x * Real.sin (ξ * x)) :=
    Complex.continuous_ofReal.comp
      (hc.mul (Real.continuous_sin.comp (continuous_const_mul ξ)))
  refine Continuous.congr hcomp ?_
  intro x
  simp [sinIntegrand, Complex.ofReal_mul]

theorem sinIntegrand_odd {h : ℝ → ℝ} (he : EvenFn h) (ξ x : ℝ) :
    sinIntegrand h ξ (-x) = -sinIntegrand h ξ x := by
  unfold sinIntegrand EvenFn at *
  simp [he x, Real.sin_neg]

/-- The sine part of an even continuous test function integrates to zero on `[-R, R]`. -/
theorem sinIntegral_eq_zero {h : ℝ → ℝ} (_hc : Continuous h) (he : EvenFn h) (R ξ : ℝ) :
    ∫ x in (-R)..R, sinIntegrand h ξ x = 0 := by
  set I : ℂ := ∫ x in (-R)..R, sinIntegrand h ξ x
  have hflip : ∫ x in (-R)..R, sinIntegrand h ξ (-x) = I := by
    simp [I, integral_comp_neg]
  have hodd : ∫ x in (-R)..R, sinIntegrand h ξ (-x) =
      ∫ x in (-R)..R, -sinIntegrand h ξ x := by
    refine integral_congr ?_
    intro x _
    exact sinIntegrand_odd he ξ x
  have hneg : ∫ x in (-R)..R, -sinIntegrand h ξ x = -I := by
    simp [I, integral_neg]
  have hleft : ∫ x in (-R)..R, sinIntegrand h ξ (-x) = -I := by
    rw [hodd, hneg]
  have hII : I = -I := hflip.symm.trans hleft
  have hsum : I + I = 0 := by
    nth_rw 1 [hII]
    exact neg_add_cancel I
  have htwo : (2 : ℂ) * I = 0 := by
    simpa [two_mul] using hsum
  exact (mul_eq_zero.mp htwo).resolve_left (by norm_num)

noncomputable def cosIntegrand (h : ℝ → ℝ) (ξ x : ℝ) : ℂ :=
  (h x * Real.cos (ξ * x) : ℂ)

theorem cosIntegrand_continuous {h : ℝ → ℝ} (hc : Continuous h) (ξ : ℝ) :
    Continuous (cosIntegrand h ξ) := by
  have hcomp : Continuous fun x => Complex.ofReal (h x * Real.cos (ξ * x)) :=
    Complex.continuous_ofReal.comp
      (hc.mul (Real.continuous_cos.comp (continuous_const_mul ξ)))
  refine Continuous.congr hcomp ?_
  intro x
  simp [cosIntegrand, Complex.ofReal_mul]

/-- For continuous even `h`, the transform is the cosine integral. -/
theorem fourierHat_even {h : ℝ → ℝ} (hc : Continuous h) (he : EvenFn h) (R ξ : ℝ) :
    fourierHat h R ξ = ∫ x in (-R)..R, cosIntegrand h ξ x := by
  unfold fourierHat
  have hsplit : ∫ x in (-R)..R, fourierIntegrand h ξ x =
      ∫ x in (-R)..R, cosIntegrand h ξ x + sinIntegrand h ξ x * Complex.I := by
    refine integral_congr ?_
    intro x _
    simpa [cosIntegrand, sinIntegrand] using fourierIntegrand_cos_sin h ξ x
  have hcos : IntervalIntegrable (cosIntegrand h ξ) MeasureTheory.volume (-R) R :=
    (cosIntegrand_continuous hc ξ).intervalIntegrable (μ := MeasureTheory.volume) (a := -R) (b := R)
  have hsin : IntervalIntegrable (fun x => sinIntegrand h ξ x * Complex.I) MeasureTheory.volume (-R) R :=
    ((sinIntegrand_continuous hc ξ).mul continuous_const).intervalIntegrable
      (μ := MeasureTheory.volume) (a := -R) (b := R)
  rw [hsplit, integral_add hcos hsin, integral_mul_const, sinIntegral_eq_zero hc he R ξ,
    zero_mul, add_zero]

theorem cosIntegrand_even {h : ℝ → ℝ} (he : EvenFn h) (ξ x : ℝ) :
    cosIntegrand h ξ (-x) = cosIntegrand h ξ x := by
  unfold cosIntegrand EvenFn at *
  simp [he x, Real.cos_neg]

/-- Evenness folds the cosine integral from `[-R, R]` onto `[0, R]`. -/
theorem cosIntegral_eq_two_mul {h : ℝ → ℝ} (hc : Continuous h) (he : EvenFn h) (R ξ : ℝ) :
    ∫ x in (-R)..R, cosIntegrand h ξ x =
      2 * ∫ x in (0 : ℝ)..R, cosIntegrand h ξ x := by
  have hleft : IntervalIntegrable (cosIntegrand h ξ) MeasureTheory.volume (-R) 0 :=
    (cosIntegrand_continuous hc ξ).intervalIntegrable (μ := MeasureTheory.volume) (a := -R) (b := 0)
  have hright : IntervalIntegrable (cosIntegrand h ξ) MeasureTheory.volume 0 R :=
    (cosIntegrand_continuous hc ξ).intervalIntegrable (μ := MeasureTheory.volume) (a := 0) (b := R)
  have hadj :
      (∫ x in (-R)..0, cosIntegrand h ξ x) + ∫ x in (0 : ℝ)..R, cosIntegrand h ξ x =
        ∫ x in (-R)..R, cosIntegrand h ξ x :=
    integral_add_adjacent_intervals hleft hright
  have hsame :
      ∫ x in (-R)..0, cosIntegrand h ξ x = ∫ x in (-R)..0, cosIntegrand h ξ (-x) := by
    refine integral_congr ?_
    intro x _
    exact (cosIntegrand_even he ξ x).symm
  have hflip :
      ∫ x in (-R)..0, cosIntegrand h ξ (-x) = ∫ x in (0 : ℝ)..R, cosIntegrand h ξ x := by
    simp [integral_comp_neg]
  have hhalf :
      ∫ x in (-R)..0, cosIntegrand h ξ x = ∫ x in (0 : ℝ)..R, cosIntegrand h ξ x :=
    hsame.trans hflip
  rw [← hadj, hhalf, two_mul]

/-- For continuous even `h`, the cutoff transform is twice the cosine integral on `[0, R]`. -/
theorem fourierHat_even_fold {h : ℝ → ℝ} (hc : Continuous h) (he : EvenFn h) (R ξ : ℝ) :
    fourierHat h R ξ = 2 * ∫ x in (0 : ℝ)..R, cosIntegrand h ξ x := by
  rw [fourierHat_even hc he, cosIntegral_eq_two_mul hc he]

/-- The ordinate sum written on `[0, R]`. Repeats still count separately, and the
list is still not asserted to be the zeros. -/
noncomputable def cosineSideSum (h : ℝ → ℝ) (R : ℝ) : List ℝ → ℂ
  | [] => 0
  | γ :: γs =>
    (2 * ∫ x in (0 : ℝ)..R, cosIntegrand h γ x) + cosineSideSum h R γs

theorem cosineSideSum_nil (h : ℝ → ℝ) (R : ℝ) : cosineSideSum h R [] = 0 := rfl

theorem cosineSideSum_cons (h : ℝ → ℝ) (R γ : ℝ) (γs : List ℝ) :
    cosineSideSum h R (γ :: γs) =
      (2 * ∫ x in (0 : ℝ)..R, cosIntegrand h γ x) + cosineSideSum h R γs := rfl

/-- For continuous even `h`, every ordinate in the list uses the folded cosine integral. -/
theorem zeroSideSum_eq_cosineSideSum {h : ℝ → ℝ} (hc : Continuous h) (he : EvenFn h)
    (R : ℝ) (γs : List ℝ) :
    zeroSideSum h R γs = cosineSideSum h R γs := by
  induction γs with
  | nil => rfl
  | cons γ γs ih =>
    rw [zeroSideSum_cons, cosineSideSum_cons, fourierHat_even_fold hc he, ih]

end Rebuild.FourierSide

#print axioms Rebuild.FourierSide.fourierIntegrand_cos_sin
#print axioms Rebuild.FourierSide.fourierHat_zero
#print axioms Rebuild.FourierSide.fourierHat_congr
#print axioms Rebuild.FourierSide.zeroSideSum_zero
#print axioms Rebuild.FourierSide.zeroSideSum_congr
#print axioms Rebuild.FourierSide.sinIntegral_eq_zero
#print axioms Rebuild.FourierSide.fourierHat_even
#print axioms Rebuild.FourierSide.cosIntegral_eq_two_mul
#print axioms Rebuild.FourierSide.fourierHat_even_fold
#print axioms Rebuild.FourierSide.zeroSideSum_eq_cosineSideSum

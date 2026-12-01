import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Analytic.Constructions
import Mathlib.Analysis.Calculus.FDeriv.Analytic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic

/-!
# Archimedean side of the explicit formula (increment 3)

Bombieri's normalization, written next to `PrimeSide.primeSideSum` and not set equal to it.

For a test function `h`, the archimedean term at cutoff `R` is

  `h(0) * log π + (1 / (2π)) ∫_{-R}^{R} h(t) Re(ψ(1/4 + it/2)) dt`

where `ψ` is the digamma function, the logarithmic derivative of `Γ`.

This file proves that `1/4 + it/2` is never a pole of `Γ`, so the digamma value there really is
`Γ' / Γ`. It does not prove that the integral reproduces a sum over the zeros.
-/

open intervalIntegral

namespace Rebuild.Archimedean

/-- The point on the line Re(s) = 1/4 used by the archimedean factor. -/
noncomputable def archimedeanPoint (t : ℝ) : ℂ :=
  1 / 4 + (t : ℂ) * Complex.I / 2

theorem archimedeanPoint_re (t : ℝ) : (archimedeanPoint t).re = 1 / 4 := by
  simp only [archimedeanPoint, Complex.add_re, Complex.ofReal_re, Complex.div_ofNat_re,
    Complex.mul_re, Complex.I_re, Complex.I_im, Complex.ofReal_im, Complex.one_re]
  norm_num

theorem archimedeanPoint_ne_neg (t : ℝ) (m : ℕ) : archimedeanPoint t ≠ -(m : ℂ) := by
  intro h
  have hr : (archimedeanPoint t).re = (-(m : ℂ)).re := congr_arg Complex.re h
  rw [archimedeanPoint_re, Complex.neg_re] at hr
  have hm : (0 : ℝ) ≤ (m : ℝ) := by exact_mod_cast Nat.zero_le m
  have : (1 / 4 : ℝ) = -((m : ℝ)) := by simpa using hr
  linarith

theorem differentiableAt_Gamma_archimedean (t : ℝ) :
    DifferentiableAt ℂ Complex.Gamma (archimedeanPoint t) :=
  Complex.differentiableAt_Gamma _ (archimedeanPoint_ne_neg t)

theorem Gamma_ne_zero_archimedean (t : ℝ) : Complex.Gamma (archimedeanPoint t) ≠ 0 :=
  Complex.Gamma_ne_zero (archimedeanPoint_ne_neg t)

/-- On this line, digamma is the logarithmic derivative, not the junk value at a pole. -/
theorem digamma_archimedean (t : ℝ) :
    Complex.digamma (archimedeanPoint t) =
      deriv Complex.Gamma (archimedeanPoint t) / Complex.Gamma (archimedeanPoint t) := by
  simp [Complex.digamma_def, logDeriv_apply]

noncomputable def archimedeanDensity (t : ℝ) : ℝ :=
  (Complex.digamma (archimedeanPoint t)).re

theorem archimedeanDensity_eq (t : ℝ) :
    archimedeanDensity t =
      (deriv Complex.Gamma (archimedeanPoint t) / Complex.Gamma (archimedeanPoint t)).re := by
  simp [archimedeanDensity, digamma_archimedean]

/-- `{Re s > 0}` contains the archimedean line and avoids every pole of `Γ`. -/
theorem isOpen_re_pos : IsOpen {s : ℂ | 0 < s.re} :=
  isOpen_Ioi.preimage Complex.continuous_re

theorem differentiableOn_Gamma_of_re_pos :
    DifferentiableOn ℂ Complex.Gamma {s : ℂ | 0 < s.re} := by
  intro s hs
  refine (Complex.differentiableAt_Gamma s ?_).differentiableWithinAt
  intro m hsm
  have hr : s.re = (-(m : ℂ)).re := congr_arg Complex.re hsm
  rw [Complex.neg_re] at hr
  have hr' : s.re = -((m : ℝ)) := by simpa using hr
  have hm : (0 : ℝ) ≤ (m : ℝ) := by exact_mod_cast Nat.zero_le m
  have hpos : (0 : ℝ) < s.re := by simpa using hs
  linarith

theorem archimedeanPoint_re_pos (t : ℝ) : 0 < (archimedeanPoint t).re := by
  rw [archimedeanPoint_re]
  norm_num

theorem analyticAt_Gamma_archimedean (t : ℝ) :
    AnalyticAt ℂ Complex.Gamma (archimedeanPoint t) :=
  differentiableOn_Gamma_of_re_pos.analyticAt (isOpen_re_pos.mem_nhds (archimedeanPoint_re_pos t))

theorem analyticAt_deriv_Gamma_archimedean (t : ℝ) :
    AnalyticAt ℂ (deriv Complex.Gamma) (archimedeanPoint t) :=
  (differentiableOn_Gamma_of_re_pos.analyticOnNhd isOpen_re_pos).deriv
    (archimedeanPoint t) (archimedeanPoint_re_pos t)

theorem analyticAt_digamma_archimedean (t : ℝ) :
    AnalyticAt ℂ Complex.digamma (archimedeanPoint t) := by
  have hquot :
      AnalyticAt ℂ (fun s => deriv Complex.Gamma s / Complex.Gamma s) (archimedeanPoint t) :=
    (analyticAt_deriv_Gamma_archimedean t).div (analyticAt_Gamma_archimedean t)
      (Gamma_ne_zero_archimedean t)
  simpa [Complex.digamma_def, logDeriv_apply] using hquot

theorem continuous_archimedeanPoint : Continuous archimedeanPoint := by
  unfold archimedeanPoint
  exact continuous_const.add ((Complex.continuous_ofReal.mul continuous_const).div_const _)

theorem continuousAt_digamma_archimedean (t : ℝ) :
    ContinuousAt Complex.digamma (archimedeanPoint t) :=
  (analyticAt_digamma_archimedean t).continuousAt

theorem continuous_archimedeanDensity : Continuous archimedeanDensity := by
  refine continuous_iff_continuousAt.mpr ?_
  intro t
  unfold archimedeanDensity
  exact Complex.continuous_re.continuousAt.comp
    ((continuousAt_digamma_archimedean t).comp continuous_archimedeanPoint.continuousAt)

/-- Integrand of the archimedean term. Continuity of `h` makes this continuous. -/
noncomputable def archimedeanIntegrand (h : ℝ → ℝ) (t : ℝ) : ℝ :=
  h t * archimedeanDensity t

theorem continuous_archimedeanIntegrand {h : ℝ → ℝ} (hc : Continuous h) :
    Continuous (archimedeanIntegrand h) :=
  hc.mul continuous_archimedeanDensity

theorem archimedeanIntegrand_intervalIntegrable {h : ℝ → ℝ} (hc : Continuous h) (a b : ℝ) :
    IntervalIntegrable (archimedeanIntegrand h) MeasureTheory.volume a b :=
  (continuous_archimedeanIntegrand hc).intervalIntegrable
    (μ := MeasureTheory.volume) (a := a) (b := b)

/-- Archimedean term at a finite cutoff. The integral is the interval integral on `[-R, R]`. -/
noncomputable def archimedeanTerm (h : ℝ → ℝ) (R : ℝ) : ℝ :=
  h 0 * Real.log Real.pi +
    (1 / (2 * Real.pi)) * ∫ t in (-R)..R, archimedeanIntegrand h t

theorem archimedeanTerm_integrable {h : ℝ → ℝ} (hc : Continuous h) (R : ℝ) :
    IntervalIntegrable (archimedeanIntegrand h) MeasureTheory.volume (-R) R :=
  archimedeanIntegrand_intervalIntegrable hc (-R) R

end Rebuild.Archimedean

#print axioms Rebuild.Archimedean.archimedeanPoint_re
#print axioms Rebuild.Archimedean.archimedeanPoint_ne_neg
#print axioms Rebuild.Archimedean.differentiableAt_Gamma_archimedean
#print axioms Rebuild.Archimedean.Gamma_ne_zero_archimedean
#print axioms Rebuild.Archimedean.digamma_archimedean
#print axioms Rebuild.Archimedean.archimedeanDensity_eq
#print axioms Rebuild.Archimedean.analyticAt_digamma_archimedean
#print axioms Rebuild.Archimedean.continuous_archimedeanDensity
#print axioms Rebuild.Archimedean.continuous_archimedeanIntegrand
#print axioms Rebuild.Archimedean.archimedeanIntegrand_intervalIntegrable
#print axioms Rebuild.Archimedean.archimedeanTerm_integrable

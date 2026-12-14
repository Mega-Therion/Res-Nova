import SZStdEmbedding
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic

/-!
# Parameterized scalar normalization for the live AeST scalar channel (Res-Nova issue #217)

Formalization of obligation 1 of Res-Nova issue #217 ("[AeST formalization] Parameterized
scalar normalization and Noether identity checks"), picked up after Manus stopped (BLK-1437).

## What is proved

For `Y > 0`, `a > 0`, and arbitrary `lam : ℝ`:

* `hasDerivAt_Jparam`: `d/dY [2 * lam * a^2 * Fstd (√Y / a)] = lam * muStd (√Y / a)`.
* `deriv_Jparam`: the same identity in `deriv` form.
* `Jparam_deriv_pos`: for `lam > 0`, the derivative is strictly positive.
* `Jparam_half_one`: at `lam = 1/2`, `a = 1`, the parameterized function is exactly
  `SZStdEmbedding.Jstd`, recovering `hasDerivAt_Jstd` (`Jstd'(Y) = muStd(√Y)/2`).

The derivative identity is linear in `lam`, so `lam > 0` is not needed for it — the
theorem as stated is strictly stronger than the issue's request (`lam > 0` is used
only for the positivity corollary). The proof is the chain rule through
`SZStdEmbedding.hasDerivAt_Fstd` (`Fstd'(x) = x^2 / √(1+x^2) = x * muStd x`) and the
derivative of `fun Y => √Y / a`, as the issue's derivation prescribes.

## Scope (obligation 2 of issue #217) — read before citing

This is a **calculus/normalization result only**. It neither derives the covariant AeST
field equations nor selects the physical branch, and must not be described as a proof of
either. The normalization `lam` (`λ_s`) and scale `a` (`ã`) are inputs; nothing here
fixes them from physics. No evidence tier is promoted by this module.
-/

noncomputable section

namespace ResNova.AeSTParameterizedNormalization

open SZStdEmbedding

/-- The D7-scaled live scalar-channel function `J(Y) = 2 * λ_s * ã^2 * Fstd(√Y / ã)`. -/
def Jparam (lam a Y : ℝ) : ℝ := 2 * lam * a ^ 2 * Fstd (Real.sqrt Y / a)

/-- Issue #217, obligation 1: the parameterized scalar constitutive derivative, by the
chain rule through `hasDerivAt_Fstd`. Holds for arbitrary `lam`; `lam > 0` is needed
only for the positivity corollary below. -/
theorem hasDerivAt_Jparam {Y lam a : ℝ} (hY : 0 < Y) (ha : 0 < a) :
    HasDerivAt (Jparam lam a) (lam * muStd (Real.sqrt Y / a)) Y := by
  have hsY : 0 < Real.sqrt Y := Real.sqrt_pos.mpr hY
  have hsY' : Real.sqrt Y ≠ 0 := hsY.ne'
  have ha' : a ≠ 0 := ha.ne'
  have hS : 0 < Real.sqrt (1 + (Real.sqrt Y / a) ^ 2) :=
    Real.sqrt_pos.mpr (by positivity)
  have hS' : Real.sqrt (1 + (Real.sqrt Y / a) ^ 2) ≠ 0 := hS.ne'
  have hsqrt : HasDerivAt Real.sqrt (1 / (2 * Real.sqrt Y)) Y := by
    simpa using Real.hasDerivAt_sqrt hY.ne'
  have hinner : HasDerivAt (fun Y : ℝ => Real.sqrt Y / a) ((1 / (2 * Real.sqrt Y)) / a) Y :=
    hsqrt.div_const a
  have hF := hasDerivAt_Fstd (Real.sqrt Y / a)
  have hcomp := hF.comp Y hinner
  have hmul := hcomp.const_mul (2 * lam * a ^ 2)
  refine hmul.congr_deriv ?_
  simp only [muStd]
  field_simp

/-- The parameterized derivative in `deriv` form. -/
theorem deriv_Jparam {Y lam a : ℝ} (hY : 0 < Y) (ha : 0 < a) :
    deriv (Jparam lam a) Y = lam * muStd (Real.sqrt Y / a) :=
  (hasDerivAt_Jparam hY ha).deriv

/-- Positivity of the parameterized derivative: for `lam > 0`, `J'(Y) > 0` on `Y > 0`
(the first ghost condition, on the derived derivative). -/
theorem Jparam_deriv_pos {Y lam a : ℝ} (hY : 0 < Y) (hlam : 0 < lam) (ha : 0 < a) :
    0 < lam * muStd (Real.sqrt Y / a) := by
  have hsY : 0 < Real.sqrt Y := Real.sqrt_pos.mpr hY
  have hx : 0 < Real.sqrt Y / a := div_pos hsY ha
  have hS : 0 < Real.sqrt (1 + (Real.sqrt Y / a) ^ 2) :=
    Real.sqrt_pos.mpr (by positivity)
  unfold muStd
  exact mul_pos hlam (div_pos hx hS)

/-- Specialization: at `lam = 1/2`, `a = 1`, the parameterized function is `Jstd`,
recovering the unparameterized AQUAL reduction. -/
theorem Jparam_half_one (Y : ℝ) : Jparam (1 / 2) 1 Y = Jstd Y := by
  simp [Jparam, Jstd]

#print axioms hasDerivAt_Jparam
#print axioms deriv_Jparam
#print axioms Jparam_deriv_pos
#print axioms Jparam_half_one


/-! ## 2. Exact second-derivative and gradient-kinetic positivity


The symbolic D6 check records both conditions for the live scaled branch. The
following theorems formalize them for arbitrary positive tracking scale lam
and acceleration scale a; they do not select either parameter or settle
nonlinear/covariant stability.

For J(Y) = 2 lam a² Fstd(√Y/a):
  J''(Y) = lam a² / (2 √Y (√(a²+Y))³),
  J'(Y) + 2Y J''(Y) =
    lam √Y (Y + 2a²) / (√(a²+Y))³.
-/

/-- Rewrite the normalized live interpolator in a form convenient for
differentiating the parameterized AeST kinetic function. -/
theorem muStd_sqrt_div_eq {Y a : ℝ} (hY : 0 < Y) (ha : 0 < a) :
    muStd (Real.sqrt Y / a) =
      Real.sqrt Y / Real.sqrt (a ^ 2 + Y) := by
  unfold muStd
  have hleft : 0 < Real.sqrt (1 + (Real.sqrt Y / a) ^ 2) :=
    Real.sqrt_pos.mpr (by positivity)
  have hright : 0 < Real.sqrt (a ^ 2 + Y) / a :=
    div_pos (Real.sqrt_pos.mpr (by positivity)) ha
  have hsqLeft :
      (Real.sqrt (1 + (Real.sqrt Y / a) ^ 2)) ^ 2 =
        1 + (Real.sqrt Y / a) ^ 2 :=
    Real.sq_sqrt (by positivity)
  have hYroot : (Real.sqrt Y) ^ 2 = Y := Real.sq_sqrt hY.le
  have hratio :
      1 + (Real.sqrt Y / a) ^ 2 = (a ^ 2 + Y) / a ^ 2 := by
    field_simp [ne_of_gt ha]
    rw [hYroot]
  have hsqRight :
      (Real.sqrt (a ^ 2 + Y) / a) ^ 2 =
        (a ^ 2 + Y) / a ^ 2 := by
    rw [div_pow, Real.sq_sqrt (by positivity)]
  have hden :
      Real.sqrt (1 + (Real.sqrt Y / a) ^ 2) =
        Real.sqrt (a ^ 2 + Y) / a := by
    nlinarith [hsqLeft, hsqRight, hratio]
  rw [hden]
  field_simp [ne_of_gt ha]

/-- Closed form for the second derivative of the live AeST scalar-channel
potential. -/
def JparamSecondDeriv (lam a Y : ℝ) : ℝ :=
  lam * a ^ 2 /
    (2 * Real.sqrt Y * (Real.sqrt (a ^ 2 + Y)) ^ 3)

/-- The derivative of Jparam' is the exact analytic JparamSecondDeriv. -/
theorem hasDerivAt_Jparam_deriv {Y lam a : ℝ}
    (hY : 0 < Y) (ha : 0 < a) :
    HasDerivAt (fun y : ℝ => deriv (Jparam lam a) y)
      (JparamSecondDeriv lam a Y) Y := by
  have hsY : HasDerivAt Real.sqrt (1 / (2 * Real.sqrt Y)) Y := by
    simpa using Real.hasDerivAt_sqrt hY.ne'
  have hnum :
      HasDerivAt (fun y : ℝ => lam * Real.sqrt y)
        (lam * (1 / (2 * Real.sqrt Y))) Y :=
    hsY.const_mul lam
  have hlin : HasDerivAt (fun y : ℝ => a ^ 2 + y) 1 Y := by
    simpa using (hasDerivAt_id Y).const_add (a ^ 2)
  have hden :
      HasDerivAt (fun y : ℝ => Real.sqrt (a ^ 2 + y))
        (1 / (2 * Real.sqrt (a ^ 2 + Y))) Y := by
    simpa only [Function.comp_def, mul_one] using
      (Real.hasDerivAt_sqrt
        (ne_of_gt (show 0 < a ^ 2 + Y by positivity))).comp Y hlin
  have hquot :
      HasDerivAt (fun y : ℝ =>
        lam * Real.sqrt y / Real.sqrt (a ^ 2 + y))
        ((lam * (1 / (2 * Real.sqrt Y)) * Real.sqrt (a ^ 2 + Y) -
          lam * Real.sqrt Y * (1 / (2 * Real.sqrt (a ^ 2 + Y)))) /
          (Real.sqrt (a ^ 2 + Y)) ^ 2) Y :=
    hnum.div hden (Real.sqrt_pos.mpr (by positivity)).ne'
  have hroot : (Real.sqrt (a ^ 2 + Y)) ^ 2 = a ^ 2 + Y :=
    Real.sq_sqrt (by positivity)
  have hcalc :
      (lam * (1 / (2 * Real.sqrt Y)) * Real.sqrt (a ^ 2 + Y) -
        lam * Real.sqrt Y * (1 / (2 * Real.sqrt (a ^ 2 + Y)))) /
        (Real.sqrt (a ^ 2 + Y)) ^ 2 =
      JparamSecondDeriv lam a Y := by
    unfold JparamSecondDeriv
    have hsY : Real.sqrt Y ≠ 0 := (Real.sqrt_pos.mpr hY).ne'
    have hsA : Real.sqrt (a ^ 2 + Y) ≠ 0 :=
      (Real.sqrt_pos.mpr (by positivity)).ne'
    have hYroot : (Real.sqrt Y) ^ 2 = Y := Real.sq_sqrt hY.le
    field_simp [hsY, hsA]
    have hroot4 :
        (Real.sqrt (a ^ 2 + Y)) ^ 4 = (a ^ 2 + Y) ^ 2 := by
      calc
        (Real.sqrt (a ^ 2 + Y)) ^ 4 =
            ((Real.sqrt (a ^ 2 + Y)) ^ 2) ^ 2 := by ring
        _ = (a ^ 2 + Y) ^ 2 := by rw [hroot]
    rw [hroot, hroot4, hYroot]
    ring
  have hformula := hquot.congr_deriv hcalc
  have heq :
      (fun y : ℝ => deriv (Jparam lam a) y) =ᶠ[nhds Y]
        (fun y : ℝ => lam * Real.sqrt y / Real.sqrt (a ^ 2 + y)) := by
    filter_upwards [eventually_gt_nhds hY] with y hy
    rw [deriv_Jparam hy ha, muStd_sqrt_div_eq hy ha]
    ring
  exact hformula.congr_of_eventuallyEq heq

/-- Exact second derivative of the parameterized scalar-channel potential. -/
theorem deriv2_Jparam_eq {Y lam a : ℝ}
    (hY : 0 < Y) (ha : 0 < a) :
    deriv (fun y : ℝ => deriv (Jparam lam a) y) Y =
      JparamSecondDeriv lam a Y :=
  (hasDerivAt_Jparam_deriv hY ha).deriv

/-- The scalar-channel second-derivative/convexity condition is strictly
positive for every Y > 0, lam > 0, and a > 0. -/
theorem Jparam_second_deriv_pos {Y lam a : ℝ}
    (hY : 0 < Y) (hlam : 0 < lam) (ha : 0 < a) :
    0 < deriv (fun y : ℝ => deriv (Jparam lam a) y) Y := by
  rw [deriv2_Jparam_eq hY ha]
  unfold JparamSecondDeriv
  positivity

/-- The full AeST scalar-gradient coefficient J' + 2Y J'' is strictly
positive on the same parameter domain. -/
theorem Jparam_gradient_kinetic_pos {Y lam a : ℝ}
    (hY : 0 < Y) (hlam : 0 < lam) (ha : 0 < a) :
    0 < deriv (Jparam lam a) Y +
      2 * Y * deriv (fun y : ℝ => deriv (Jparam lam a) y) Y := by
  rw [deriv_Jparam hY ha, muStd_sqrt_div_eq hY ha, deriv2_Jparam_eq hY ha]
  unfold JparamSecondDeriv
  have hsY : 0 < Real.sqrt Y := Real.sqrt_pos.mpr hY
  have hsA : 0 < Real.sqrt (a ^ 2 + Y) := Real.sqrt_pos.mpr (by positivity)
  have hsYne : Real.sqrt Y ≠ 0 := hsY.ne'
  have hsAne : Real.sqrt (a ^ 2 + Y) ≠ 0 := hsA.ne'
  have hroot : (Real.sqrt (a ^ 2 + Y)) ^ 2 = a ^ 2 + Y :=
    Real.sq_sqrt (by positivity)
  have hcombine :
      lam * (Real.sqrt Y / Real.sqrt (a ^ 2 + Y)) +
        2 * Y * (lam * a ^ 2 /
          (2 * Real.sqrt Y * (Real.sqrt (a ^ 2 + Y)) ^ 3)) =
      lam * Real.sqrt Y * (Y + 2 * a ^ 2) /
        (Real.sqrt (a ^ 2 + Y)) ^ 3 := by
    have hYroot : (Real.sqrt Y) ^ 2 = Y := Real.sq_sqrt hY.le
    field_simp [hsYne, hsAne]
    have hroot4 :
        (Real.sqrt (a ^ 2 + Y)) ^ 4 = (a ^ 2 + Y) ^ 2 := by
      calc
        (Real.sqrt (a ^ 2 + Y)) ^ 4 =
            ((Real.sqrt (a ^ 2 + Y)) ^ 2) ^ 2 := by ring
        _ = (a ^ 2 + Y) ^ 2 := by rw [hroot]
    rw [hroot, hroot4, hYroot]
    ring
  rw [hcombine]
  positivity

#print axioms muStd_sqrt_div_eq
#print axioms hasDerivAt_Jparam_deriv
#print axioms deriv2_Jparam_eq
#print axioms Jparam_second_deriv_pos
#print axioms Jparam_gradient_kinetic_pos

end ResNova.AeSTParameterizedNormalization

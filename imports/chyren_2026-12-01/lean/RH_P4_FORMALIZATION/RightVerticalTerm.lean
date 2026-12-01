import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Pow.Complex
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.NumberTheory.LSeries.Dirichlet

/-!
# One prime-power term of `-ζ′/ζ` on the line `Re = 2`

For `Re s > 1`, Mathlib gives `-ζ′/ζ(s) = Σ Λ(n) n^{-s}`. On `s = 2 + it` the general
term is `Λ(n) n^{-(2+it)} = Λ(n) n^{-2} exp(-i t log n)`, and it vanishes unless `n` is
a prime power. For `n = p^m` the constant is `log p / (p^m)^2`.

The prime side of the explicit formula weights the same prime power by
`log p / (p^m)^{1/2}` and an even test function. Those two constants differ by
`(p^m)^{-3/2}`. This file does not equate them: the passage from the Dirichlet weight
`n^{-2}` to that square-root weight is a later contour shift. The amplitude `φ` is an
arbitrary function `ℝ → ℂ`. This file does not sum the series, does not sum zeros, and
does not prove the Riemann hypothesis.
-/

open Complex LSeries ArithmeticFunction intervalIntegral
open scoped LSeries.notation ArithmeticFunction Interval

namespace Rebuild.RightVerticalTerm

/-- The right vertical line `Re = 2`. -/
def rightEdge (t : ℝ) : ℂ := 2 + (t : ℂ) * I

theorem rightEdge_re (t : ℝ) : (rightEdge t).re = 2 := by
  simp [rightEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem one_lt_rightEdge_re (t : ℝ) : 1 < (rightEdge t).re := by
  rw [rightEdge_re]
  norm_num

/-- `-ζ′/ζ` on `Re = 2` is the von Mangoldt Dirichlet series. -/
theorem neg_logDeriv_eq_LSeries (t : ℝ) :
    -logDeriv riemannZeta (rightEdge t) = LSeries (↗Λ) (rightEdge t) := by
  rw [logDeriv_apply, neg_div']
  exact (LSeries_vonMangoldt_eq_deriv_riemannZeta_div (one_lt_rightEdge_re t)).symm

/-- One Dirichlet power on this line: `n^{-(2+it)} = n^{-2} exp(-i t log n)`. -/
theorem nat_cpow_neg_rightEdge {n : ℕ} (hn : n ≠ 0) (t : ℝ) :
    (n : ℂ) ^ (-rightEdge t) =
      ↑((n : ℝ) ^ (-2 : ℝ)) * exp (-(↑(t * Real.log (n : ℝ))) * I) := by
  have hnC : (n : ℂ) ≠ 0 := by exact_mod_cast hn
  have hnR : (0 : ℝ) < (n : ℝ) := by exact_mod_cast Nat.pos_of_ne_zero hn
  rw [cpow_def_of_ne_zero hnC]
  have hrpow : ↑((n : ℝ) ^ (-2 : ℝ)) = exp (↑(Real.log (n : ℝ) * (-2 : ℝ))) := by
    rw [Real.rpow_def_of_pos hnR, ofReal_exp]
  rw [hrpow, ← exp_add]
  congr 1
  rw [← natCast_log]
  simp only [rightEdge]
  rw [ofReal_mul (Real.log (n : ℝ)) (-2 : ℝ), ofReal_mul t (Real.log (n : ℝ)), ofReal_neg]
  push_cast
  ring

/-- `n^{-2} = 1 / n^2` as a real power. -/
theorem nat_rpow_neg_two (n : ℕ) : (n : ℝ) ^ (-2 : ℝ) = 1 / (n : ℝ) ^ 2 := by
  rw [Real.rpow_neg n.cast_nonneg, Real.rpow_two, inv_eq_one_div]

/-- The `n`th von Mangoldt term on `Re = 2`. It is zero at `n = 0` by `term`. -/
theorem term_vonMangoldt (t : ℝ) {n : ℕ} (hn : n ≠ 0) :
    LSeries.term (↗Λ) (rightEdge t) n =
      (Λ n : ℂ) * ↑((n : ℝ) ^ (-2 : ℝ)) *
        exp (-(↑(t * Real.log (n : ℝ))) * I) := by
  have h0 : (↗Λ) 0 = 0 := by
    change (Λ 0 : ℂ) = 0
    simp [ArithmeticFunction.map_zero]
  rw [term_def₀ h0, nat_cpow_neg_rightEdge hn t, ← mul_assoc]

/-- A non-prime-power contributes nothing. -/
theorem term_eq_zero_of_not_primePow (t : ℝ) {n : ℕ} (hn : ¬IsPrimePow n) :
    LSeries.term (↗Λ) (rightEdge t) n = 0 := by
  have h0 : (↗Λ) 0 = 0 := by
    change (Λ 0 : ℂ) = 0
    simp [ArithmeticFunction.map_zero]
  rw [term_def₀ h0]
  have hΛ : (Λ n : ℂ) = 0 := by
    rw [vonMangoldt_eq_zero_iff.mpr hn]
    exact ofReal_zero
  rw [hΛ, zero_mul]

/-- `log(p^m) = m log p`, so the frequency of a prime power is visible. -/
theorem log_nat_pow (p m : ℕ) :
    Real.log ((p ^ m : ℕ) : ℝ) = (m : ℝ) * Real.log (p : ℝ) := by
  rw [Nat.cast_pow, Real.log_pow]

/-- For `n = p^m`, the term is `(log p) · (p^m)^{-2} · exp(-i t log(p^m))`. -/
theorem term_prime_pow (t : ℝ) {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m) :
    LSeries.term (↗Λ) (rightEdge t) (p ^ m) =
      (Real.log p : ℂ) * ↑(((p ^ m : ℕ) : ℝ) ^ (-2 : ℝ)) *
        exp (-(↑(t * Real.log ((p ^ m : ℕ) : ℝ))) * I) := by
  have hn : p ^ m ≠ 0 := pow_ne_zero m hp.ne_zero
  rw [term_vonMangoldt t hn, vonMangoldt_apply_pow hm.ne', vonMangoldt_apply_prime hp]

/-- The same term with the constant written as `log p / (p^m)^2`. -/
theorem term_prime_pow_div (t : ℝ) {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m) :
    LSeries.term (↗Λ) (rightEdge t) (p ^ m) =
      ((Real.log p : ℂ) / ↑(((p ^ m : ℕ) : ℝ) ^ 2)) *
        exp (-(↑(t * Real.log ((p ^ m : ℕ) : ℝ))) * I) := by
  rw [term_prime_pow t hp hm, nat_rpow_neg_two (p ^ m), ofReal_div, ofReal_one]
  ring

/-- The same term with frequency `m log p`. -/
theorem term_prime_pow_freq (t : ℝ) {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m) :
    LSeries.term (↗Λ) (rightEdge t) (p ^ m) =
      (Real.log p : ℂ) * ↑(((p ^ m : ℕ) : ℝ) ^ (-2 : ℝ)) *
        exp (-(↑(t * ((m : ℝ) * Real.log (p : ℝ)))) * I) := by
  rw [term_prime_pow t hp hm, log_nat_pow]

/-- `(2 : ℝ)^{-2} = 1/4`, so the first prime power `2^1` has constant `(log 2) / 4`. -/
theorem two_rpow_neg_two : (2 : ℝ) ^ (-2 : ℝ) = 1 / 4 := by
  rw [Real.rpow_neg (by norm_num : (0 : ℝ) ≤ 2), Real.rpow_two]
  norm_num

theorem term_two (t : ℝ) :
    LSeries.term (↗Λ) (rightEdge t) 2 =
      ((Real.log 2 : ℂ) / 4) * exp (-(↑(t * Real.log (2 : ℝ))) * I) := by
  have h := term_prime_pow_div t (p := 2) (m := 1) Nat.prime_two (by norm_num)
  simp only [pow_one] at h
  have h2 : ((2 : ℕ) : ℝ) = 2 := by norm_num
  have h4 : (2 : ℝ) ^ 2 = 4 := by norm_num
  rw [h, h2, h4, ofReal_ofNat]

/-- The constant `log p / (p^m)^2` factors out of any interval integral against `φ`.
Both sides are the junk value `0` when the integrand is not interval-integrable. -/
theorem intervalIntegral_term_prime_pow {φ : ℝ → ℂ} {a b : ℝ} {p m : ℕ}
    (hp : Nat.Prime p) (hm : 0 < m) :
    ∫ t in a..b, φ t * LSeries.term (↗Λ) (rightEdge t) (p ^ m) =
      ((Real.log p : ℂ) * ↑(((p ^ m : ℕ) : ℝ) ^ (-2 : ℝ))) *
        ∫ t in a..b, φ t * exp (-(↑(t * Real.log ((p ^ m : ℕ) : ℝ))) * I) := by
  have hpt (t : ℝ) :
      φ t * LSeries.term (↗Λ) (rightEdge t) (p ^ m) =
        ((Real.log p : ℂ) * ↑(((p ^ m : ℕ) : ℝ) ^ (-2 : ℝ))) *
          (φ t * exp (-(↑(t * Real.log ((p ^ m : ℕ) : ℝ))) * I)) := by
    rw [term_prime_pow t hp hm]
    ring
  rw [intervalIntegral.integral_congr (fun t _ => hpt t)]
  exact intervalIntegral.integral_const_mul _ _

end Rebuild.RightVerticalTerm

#print axioms Rebuild.RightVerticalTerm.neg_logDeriv_eq_LSeries
#print axioms Rebuild.RightVerticalTerm.nat_cpow_neg_rightEdge
#print axioms Rebuild.RightVerticalTerm.term_vonMangoldt
#print axioms Rebuild.RightVerticalTerm.term_eq_zero_of_not_primePow
#print axioms Rebuild.RightVerticalTerm.term_prime_pow
#print axioms Rebuild.RightVerticalTerm.term_prime_pow_div
#print axioms Rebuild.RightVerticalTerm.term_prime_pow_freq
#print axioms Rebuild.RightVerticalTerm.term_two
#print axioms Rebuild.RightVerticalTerm.intervalIntegral_term_prime_pow

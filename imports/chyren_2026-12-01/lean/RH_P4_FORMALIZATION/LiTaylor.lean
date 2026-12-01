import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Analysis.Complex.Norm
import Mathlib.Analysis.Normed.Ring.Basic

/-!
# Li's Taylor weight on the critical line

The Cayley map `w(ρ) = 1 - 1/ρ` sends the line `Re ρ = 1/2` onto the unit circle.
The `n`th Li term of a point is `ℓₙ(ρ) = 1 - w(ρ)ⁿ`. Every point on that line, and
every finite list of such points, has `Re ℓₙ ≥ 0`. A symmetric pair sums to the
real number `2 - 2 Re(w(ρ)ⁿ)`.

These points are arbitrary complex numbers. They are not zeros of `ζ`. The sum is
not Li's criterion, not Weil's quadratic form, and not a proof of the Riemann
hypothesis. The identification of these terms with a prime-side form is not assumed.
-/

open Complex
open scoped ComplexConjugate

namespace Rebuild.LiTaylor

/-- Cayley map `w(ρ) = 1 - 1/ρ`. -/
noncomputable def cayley (ρ : ℂ) : ℂ :=
  1 - 1 / ρ

/-- The `n`th Li contribution of one point. -/
noncomputable def liTerm (ρ : ℂ) (n : ℕ) : ℂ :=
  1 - (cayley ρ) ^ n

theorem cayley_one_sub {ρ : ℂ} (h0 : ρ ≠ 0) (h1 : ρ ≠ 1) :
    cayley (1 - ρ) = (cayley ρ)⁻¹ := by
  have h1' : (1 - ρ : ℂ) ≠ 0 := sub_ne_zero.mpr h1.symm
  have hs : ρ - 1 ≠ 0 := sub_ne_zero.mpr h1
  have hA : (1 - 1 / ρ : ℂ) = (ρ - 1) / ρ := by
    calc
      (1 - 1 / ρ : ℂ) = ρ / ρ - 1 / ρ := by
        congr 1
        exact (div_self h0).symm
      _ = (ρ - 1) / ρ := by rw [div_sub_div_same]
  have hB : (1 - 1 / (1 - ρ) : ℂ) = (-ρ) / (1 - ρ) := by
    calc
      (1 - 1 / (1 - ρ) : ℂ) = (1 - ρ) / (1 - ρ) - 1 / (1 - ρ) := by
        congr 1
        exact (div_self h1').symm
      _ = ((1 - ρ) - 1) / (1 - ρ) := by rw [div_sub_div_same]
      _ = (-ρ) / (1 - ρ) := by
        congr 1
        ring
  have hmul : cayley ρ * cayley (1 - ρ) = 1 := by
    unfold cayley
    calc
      (1 - 1 / ρ) * (1 - 1 / (1 - ρ))
          = ((ρ - 1) / ρ) * ((-ρ) / (1 - ρ)) := by rw [hA, hB]
      _ = ((ρ - 1) / ρ) * (ρ / (ρ - 1)) := by
            congr 1
            rw [show (1 - ρ : ℂ) = -(ρ - 1) by ring, div_neg, neg_div, neg_neg]
      _ = ((ρ - 1) * ρ) / (ρ * (ρ - 1)) := by rw [div_mul_div_comm]
      _ = 1 := by
            rw [mul_comm (ρ - 1) ρ, div_self (mul_ne_zero h0 hs)]
  exact eq_inv_of_mul_eq_one_right hmul

/-- `|1 - 1/ρ| = 1` if and only if the point sits on the critical line. -/
theorem normSq_cayley_eq_one_iff {ρ : ℂ} (h0 : ρ ≠ 0) :
    normSq (cayley ρ) = 1 ↔ ρ.re = 1 / 2 := by
  have hrew : cayley ρ = (ρ - 1) / ρ := by
    unfold cayley
    calc
      (1 - 1 / ρ : ℂ) = ρ / ρ - 1 / ρ := by
        congr 1
        exact (div_self h0).symm
      _ = (ρ - 1) / ρ := by rw [div_sub_div_same]
  rw [hrew, normSq_div, div_eq_iff (normSq_eq_zero.not.mpr h0)]
  simp only [normSq_apply, sub_re, sub_im, one_re, one_im, sub_zero, one_mul]
  constructor <;> intro h <;> nlinarith

theorem re_eq_half_ne_zero {ρ : ℂ} (hre : ρ.re = 1 / 2) : ρ ≠ 0 := by
  intro hz
  simp [hz, zero_re] at hre

theorem re_eq_half_ne_one {ρ : ℂ} (hre : ρ.re = 1 / 2) : ρ ≠ 1 := by
  intro h1
  simp [h1, one_re] at hre

theorem one_sub_re_eq_half {ρ : ℂ} (hre : ρ.re = 1 / 2) : (1 - ρ).re = 1 / 2 := by
  rw [sub_re, one_re, hre]
  norm_num

theorem inv_eq_conj_of_normSq_eq_one {z : ℂ} (h : normSq z = 1) : z⁻¹ = conj z := by
  rw [inv_def, h]
  simp

theorem norm_cayley_of_re_eq_half {ρ : ℂ} (hre : ρ.re = 1 / 2) : ‖cayley ρ‖ = 1 := by
  have h0 : ρ ≠ 0 := re_eq_half_ne_zero hre
  have hns : normSq (cayley ρ) = 1 := (normSq_cayley_eq_one_iff h0).mpr hre
  calc
    ‖cayley ρ‖ = Real.sqrt (‖cayley ρ‖ ^ 2) := by rw [Real.sqrt_sq (norm_nonneg _)]
    _ = Real.sqrt (normSq (cayley ρ)) := by rw [← normSq_eq_norm_sq]
    _ = Real.sqrt 1 := by rw [hns]
    _ = 1 := Real.sqrt_one

/-- A point on the critical line contributes a nonnegative real part at every order. -/
theorem re_liTerm_nonneg_of_re_eq_half {ρ : ℂ} (hre : ρ.re = 1 / 2) (n : ℕ) :
    0 ≤ (liTerm ρ n).re := by
  have hnorm : ‖cayley ρ‖ = 1 := norm_cayley_of_re_eq_half hre
  have hpow : ((cayley ρ) ^ n).re ≤ 1 := by
    calc
      ((cayley ρ) ^ n).re ≤ ‖(cayley ρ) ^ n‖ := Complex.re_le_norm _
      _ = ‖cayley ρ‖ ^ n := by rw [Complex.norm_pow (cayley ρ) n]
      _ = 1 := by rw [hnorm, one_pow]
  unfold liTerm
  simp only [sub_re, one_re]
  linarith

lemma re_list_sum (l : List ℂ) : l.sum.re = (l.map re).sum := by
  induction l with
  | nil => simp
  | cons a t ih => simp [add_re, ih]

/-- A finite list of critical-line points keeps a nonnegative real part at every order. -/
theorem sum_re_liTerm_nonneg (l : List ℂ) (h : ∀ ρ ∈ l, ρ.re = 1 / 2) (n : ℕ) :
    0 ≤ ((l.map fun ρ => liTerm ρ n).sum).re := by
  rw [re_list_sum]
  refine List.sum_nonneg ?_
  intro x hx
  obtain ⟨z, hz, rfl⟩ := List.mem_map.mp hx
  obtain ⟨ρ, hρ, rfl⟩ := List.mem_map.mp hz
  exact re_liTerm_nonneg_of_re_eq_half (h ρ hρ) n

theorem liTerm_add_reflect {ρ : ℂ} (h0 : ρ ≠ 0) (h1 : ρ ≠ 1) (n : ℕ) :
    liTerm ρ n + liTerm (1 - ρ) n = 2 - (cayley ρ) ^ n - ((cayley ρ)⁻¹) ^ n := by
  unfold liTerm
  rw [cayley_one_sub h0 h1]
  ring

/-- A symmetric pair on the critical line sums to the real value `2 - 2 Re(wⁿ)`. -/
theorem liTerm_pair_eq {ρ : ℂ} (hre : ρ.re = 1 / 2) (n : ℕ) :
    liTerm ρ n + liTerm (1 - ρ) n =
      (2 - 2 * ((cayley ρ) ^ n).re : ℝ) := by
  have h0 : ρ ≠ 0 := re_eq_half_ne_zero hre
  have h1 : ρ ≠ 1 := re_eq_half_ne_one hre
  have hns : normSq (cayley ρ) = 1 := (normSq_cayley_eq_one_iff h0).mpr hre
  have hconj : conj ((cayley ρ) ^ n) = conj (cayley ρ) ^ n :=
    (starRingEnd ℂ).map_pow (cayley ρ) n
  calc
    liTerm ρ n + liTerm (1 - ρ) n
        = 2 - (cayley ρ) ^ n - ((cayley ρ)⁻¹) ^ n := liTerm_add_reflect h0 h1 n
    _ = 2 - (cayley ρ) ^ n - (conj (cayley ρ)) ^ n := by
          rw [inv_eq_conj_of_normSq_eq_one hns]
    _ = 2 - (cayley ρ) ^ n - conj ((cayley ρ) ^ n) := by rw [← hconj]
    _ = 2 - ((cayley ρ) ^ n + conj ((cayley ρ) ^ n)) := by ring
    _ = 2 - (2 * ((cayley ρ) ^ n).re : ℝ) := by rw [add_conj]
    _ = (2 - 2 * ((cayley ρ) ^ n).re : ℝ) := by
          simp [ofReal_sub, ofReal_mul, ofReal_ofNat]

theorem re_liTerm_pair_nonneg {ρ : ℂ} (hre : ρ.re = 1 / 2) (n : ℕ) :
    0 ≤ (liTerm ρ n + liTerm (1 - ρ) n).re := by
  rw [liTerm_pair_eq hre n, ofReal_re]
  have hnorm : ‖cayley ρ‖ = 1 := norm_cayley_of_re_eq_half hre
  have hpow : ((cayley ρ) ^ n).re ≤ 1 := by
    calc
      ((cayley ρ) ^ n).re ≤ ‖(cayley ρ) ^ n‖ := Complex.re_le_norm _
      _ = ‖cayley ρ‖ ^ n := by rw [Complex.norm_pow (cayley ρ) n]
      _ = 1 := by rw [hnorm, one_pow]
  linarith

end Rebuild.LiTaylor

#print axioms Rebuild.LiTaylor.cayley_one_sub
#print axioms Rebuild.LiTaylor.normSq_cayley_eq_one_iff
#print axioms Rebuild.LiTaylor.re_liTerm_nonneg_of_re_eq_half
#print axioms Rebuild.LiTaylor.sum_re_liTerm_nonneg
#print axioms Rebuild.LiTaylor.liTerm_pair_eq
#print axioms Rebuild.LiTaylor.re_liTerm_pair_nonneg

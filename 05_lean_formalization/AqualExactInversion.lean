import MuStdUniqueness
import Mathlib.Tactic

/-!
# Exact AQUAL inversion (BLK-3385, `a0_z_protocol_amendment_v2.md` §2)

For `μ_std(x) = x / √(1+x²)`, the AQUAL response law `x·μ_std(x) = y` with
`x = g/a₀`, `y = g_N/a₀` has the **unique positive** solution

    x(y) = √((y² + y√(y²+4)) / 2),    g = a₀·x(y).

Previously this formula lived only in the protocol document. Here it is
machine-checked: `inversion_solves` proves the stated `x(y)` satisfies the
response equation, and `inversion_unique` proves no other non-negative `x`
satisfies it — so the protocol's forward-model step `g_N ↦ g` is the
*only* positive solution, not a convenient branch.

Algebraic backbone: `1 + x(y)² = (y + √(y²+4))²/4` and
`x(y)² = y(y + √(y²+4))/2`, whose ratio is `y`.
-/

namespace AqualExactInversion

open ResNova.MuStdUniqueness (mu_std F_std)

/-- The protocol's inverse map `y ↦ x`. -/
noncomputable def xOfY (y : ℝ) : ℝ :=
  Real.sqrt ((y ^ 2 + y * Real.sqrt (y ^ 2 + 4)) / 2)

/-- Nonnegativity of the radicand for `y ≥ 0`. -/
lemma radicand_nonneg (y : ℝ) (hy : 0 ≤ y) :
    0 ≤ (y ^ 2 + y * Real.sqrt (y ^ 2 + 4)) / 2 := by
  have h2 : 0 ≤ y * Real.sqrt (y ^ 2 + 4) :=
    mul_nonneg hy (Real.sqrt_nonneg _)
  nlinarith [sq_nonneg y]

/-- `x(y)² = y·(y + √(y²+4))/2`. -/
lemma xOfY_sq (y : ℝ) (hy : 0 ≤ y) :
    (xOfY y) ^ 2 = y * (y + Real.sqrt (y ^ 2 + 4)) / 2 := by
  unfold xOfY
  rw [Real.sq_sqrt (radicand_nonneg y hy)]
  ring

/-- `1 + x(y)² = (y + √(y²+4))²/4`. -/
lemma one_add_xOfY_sq (y : ℝ) (hy : 0 ≤ y) :
    1 + (xOfY y) ^ 2 = (y + Real.sqrt (y ^ 2 + 4)) ^ 2 / 4 := by
  rw [xOfY_sq y hy]
  have hsq : (Real.sqrt (y ^ 2 + 4)) ^ 2 = y ^ 2 + 4 :=
    Real.sq_sqrt (by nlinarith [sq_nonneg y])
  nlinarith [Real.sqrt_nonneg (y ^ 2 + 4)]

/-- `y + √(y²+4) > 0` for `y > 0`. -/
lemma y_plus_sqrt_pos (y : ℝ) (hy : 0 < y) :
    0 < y + Real.sqrt (y ^ 2 + 4) := by
  have h : 0 < Real.sqrt (y ^ 2 + 4) :=
    Real.sqrt_pos.mpr (by nlinarith [sq_pos_of_pos hy])
  linarith

/-- **Inversion theorem:** `x(y)·μ_std(x(y)) = y` for `y > 0`. -/
theorem inversion_solves (y : ℝ) (hy : 0 < y) :
    (xOfY y) * mu_std (xOfY y) = y := by
  have hpos := y_plus_sqrt_pos y hy
  set s := (y ^ 2 + y * Real.sqrt (y ^ 2 + 4)) / 2 with hs
  have hs_eq : s = y * (y + Real.sqrt (y ^ 2 + 4)) / 2 := by rw [hs]; ring
  have hs_pos : 0 < s := by
    rw [hs_eq]
    have := mul_pos hy hpos
    linarith
  have h1 : 1 + s = (y + Real.sqrt (y ^ 2 + 4)) ^ 2 / 4 := by
    rw [hs_eq]
    have hsq : (Real.sqrt (y ^ 2 + 4)) ^ 2 = y ^ 2 + 4 :=
      Real.sq_sqrt (by nlinarith [sq_nonneg y])
    nlinarith
  have hsqrt1 : Real.sqrt (1 + s) = (y + Real.sqrt (y ^ 2 + 4)) / 2 := by
    rw [h1, show (y + Real.sqrt (y ^ 2 + 4)) ^ 2 / 4 =
        ((y + Real.sqrt (y ^ 2 + 4)) / 2) ^ 2 by ring,
      Real.sqrt_sq (by linarith)]
  have hxval : xOfY y = Real.sqrt s := rfl
  unfold mu_std
  rw [hxval, Real.sq_sqrt hs_pos.le]
  have hstep : Real.sqrt s * (Real.sqrt s / Real.sqrt (1 + s)) =
      s / Real.sqrt (1 + s) := by
    rw [← mul_div_assoc, ← pow_two, Real.sq_sqrt hs_pos.le]
  rw [hstep, hsqrt1, hs_eq]
  field_simp

/-- **Uniqueness:** any `x ≥ 0` with `x·μ_std(x) = y` equals `xOfY y`. -/
theorem inversion_unique (x y : ℝ) (hx : 0 ≤ x) (hy : 0 < y)
    (h : x * mu_std x = y) : x = xOfY y := by
  have h1 : 0 < 1 + x ^ 2 := by nlinarith [sq_nonneg x]
  have hmu : x * mu_std x = x ^ 2 / Real.sqrt (1 + x ^ 2) := by
    unfold mu_std
    rw [← mul_div_assoc, ← pow_two]
  rw [hmu] at h
  -- y² = x⁴/(1+x²)
  have hsq : y ^ 2 = x ^ 4 / (1 + x ^ 2) := by
    rw [← h, div_pow, Real.sq_sqrt h1.le]
    ring_nf
  have hquartic : x ^ 4 - y ^ 2 * x ^ 2 - y ^ 2 = 0 := by
    field_simp at hsq
    nlinarith
  -- hence x² > y² (in particular the positive root is selected)
  have hx2_gt : y ^ 2 < x ^ 2 := by
    have hy2 : 0 < y ^ 2 := sq_pos_of_pos hy
    have hprod : x ^ 2 * (x ^ 2 - y ^ 2) = y ^ 2 := by nlinarith
    by_contra hc
    push Not at hc
    nlinarith [mul_nonpos_of_nonneg_of_nonpos (sq_nonneg x) (by nlinarith : x ^ 2 - y ^ 2 ≤ 0)]
  -- x² = (y² + y√(y²+4))/2 : the quadratic root
  have hdisc_nn : 0 ≤ y ^ 4 + 4 * y ^ 2 := by
    nlinarith [sq_nonneg (y ^ 2), sq_nonneg y]
  have hsd : (Real.sqrt (y ^ 4 + 4 * y ^ 2)) ^ 2 = y ^ 4 + 4 * y ^ 2 :=
    Real.sq_sqrt hdisc_nn
  have hs_pos : 0 < Real.sqrt (y ^ 4 + 4 * y ^ 2) :=
    Real.sqrt_pos.mpr (by nlinarith [sq_pos_of_pos hy])
  have hroot : 2 * x ^ 2 - y ^ 2 = Real.sqrt (y ^ 4 + 4 * y ^ 2) := by
    have hsqeq : (2 * x ^ 2 - y ^ 2) ^ 2 =
        (Real.sqrt (y ^ 4 + 4 * y ^ 2)) ^ 2 := by
      rw [hsd]; nlinarith
    rcases (sq_eq_sq_iff_eq_or_eq_neg).mp hsqeq with h' | h'
    · exact h'
    · exfalso
      have : 2 * x ^ 2 - y ^ 2 < 0 := by linarith
      nlinarith [sq_pos_of_pos hy, hx2_gt]
  have hx2 : x ^ 2 = (y ^ 2 + Real.sqrt (y ^ 4 + 4 * y ^ 2)) / 2 := by linarith
  have hsqrt_y : Real.sqrt (y ^ 4 + 4 * y ^ 2) = y * Real.sqrt (y ^ 2 + 4) := by
    have hfact : y ^ 4 + 4 * y ^ 2 = y ^ 2 * (y ^ 2 + 4) := by ring
    rw [hfact, Real.sqrt_mul (sq_nonneg y), Real.sqrt_sq hy.le]
  rw [hsqrt_y] at hx2
  unfold xOfY
  rw [← Real.sqrt_sq hx]
  congr 1

/-- Corollary: `xOfY` inverts the response map `x ↦ x·μ_std(x)` on `x > 0`. -/
theorem xOfY_left_inverse (x : ℝ) (hx : 0 < x) :
    xOfY (x * mu_std x) = x := by
  have hy : 0 < x * mu_std x := by
    unfold mu_std
    exact mul_pos hx
      (div_pos hx (Real.sqrt_pos.mpr (by nlinarith [sq_pos_of_pos hx])))
  exact (inversion_unique x _ hx.le hy rfl).symm

#print axioms inversion_solves
#print axioms inversion_unique
#print axioms xOfY_left_inverse

end AqualExactInversion

import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Topology.Order.IntermediateValue
import ResponseMarks

/-!
# Graph curvature of μ_std

`μ_std(x) = x/√(1+x²)` is the response fixed in `MuStdUniqueness`, and its
first two derivatives are fixed in `ResponseMarks`. This file computes the
curvature of the graph,

`κ(x) = |μ''(x)| / (1 + (μ'(x))²)^{3/2}`.

For a positive quantity `a`, the power `a^{3/2}` is `a √a`. On the whole
line the closed form is

`κ(x) = 3 |x| (1+x²)² / ((1 + (1+x²)³) √(1 + (1+x²)³))`.

On the positive ray there is one critical point. With `u = 1 + x²`, it is
the unique root `u > 1` of `4u⁴ − 5u³ − 5u + 4 = 0`, and the celerity
`√(u − 1)` lies strictly between `1/2` and `1`. That point is a strict
maximum. It is therefore strictly above the bend-mass peak `1/2`, strictly
above the circle celerity `1/√(4π²−1)`, and strictly above the number
`1/(2π)`.

The latitude stays the input `artanh(1/(2π))` in `PoincareStep`. A match to
a measured galactic scale is not a theorem of this file.
-/

namespace ResNova.GraphCurvature

open Real ResNova.MuStdUniqueness ResNova.ResponseMarks

noncomputable section

/-- Stationarity polynomial in `u = 1 + x²`: `4u⁴ − 5u³ − 5u + 4`. -/
def curvaturePoly (u : ℝ) : ℝ := 4 * u ^ 4 - 5 * u ^ 3 - 5 * u + 4

/-- Derivative of `curvaturePoly`. -/
def curvaturePolyDeriv (u : ℝ) : ℝ := 16 * u ^ 3 - 15 * u ^ 2 - 5

/-- Second derivative of `curvaturePoly`. -/
def curvaturePolyDeriv2 (u : ℝ) : ℝ := 48 * u ^ 2 - 30 * u

/-- Graph curvature of `μ_std`, in the closed form `3|x|(1+x²)²/((1+(1+x²)³)√(1+(1+x²)³))`. -/
def graphCurvature (x : ℝ) : ℝ :=
  3 * |x| * (1 + x ^ 2) ^ 2 /
    ((1 + (1 + x ^ 2) ^ 3) * Real.sqrt (1 + (1 + x ^ 2) ^ 3))

/-- The same closed form on the signed ray, used to differentiate for `x > 0`. -/
def curvatureRaw (x : ℝ) : ℝ :=
  3 * x * (1 + x ^ 2) ^ 2 /
    ((1 + (1 + x ^ 2) ^ 3) * Real.sqrt (1 + (1 + x ^ 2) ^ 3))

/-- Derivative of the positive-ray curvature: `-3(1+x²) Q(1+x²) / ((1+(1+x²)³)² √(1+(1+x²)³))`. -/
def graphCurvatureDeriv (x : ℝ) : ℝ :=
  -3 * (1 + x ^ 2) * curvaturePoly (1 + x ^ 2) /
    ((1 + (1 + x ^ 2) ^ 3) ^ 2 * Real.sqrt (1 + (1 + x ^ 2) ^ 3))

private lemma curvaturePoly_hasDerivAt (u : ℝ) :
    HasDerivAt curvaturePoly (curvaturePolyDeriv u) u := by
  have hid : HasDerivAt (fun t : ℝ => t) (1 : ℝ) u := hasDerivAt_id u
  have h4 := (hid.fun_pow 4).congr_deriv (by norm_num : (4 : ℝ) * u ^ (4 - 1) * 1 = 4 * u ^ 3)
  have h3 := (hid.fun_pow 3).congr_deriv (by norm_num : (3 : ℝ) * u ^ (3 - 1) * 1 = 3 * u ^ 2)
  have h4c := (h4.const_mul 4).congr_deriv (by ring : (4 : ℝ) * (4 * u ^ 3) = 16 * u ^ 3)
  have h3c := (h3.const_mul 5).congr_deriv (by ring : (5 : ℝ) * (3 * u ^ 2) = 15 * u ^ 2)
  have hlin := (hid.const_mul 5).congr_deriv (by ring : (5 : ℝ) * 1 = 5)
  have hconst : HasDerivAt (fun _ : ℝ => (4 : ℝ)) 0 u := hasDerivAt_const u 4
  have hsub := (h4c.fun_sub h3c).fun_sub hlin
  have h := hsub.fun_add hconst
  have hval : 16 * u ^ 3 - 15 * u ^ 2 - 5 + 0 = curvaturePolyDeriv u := by
    unfold curvaturePolyDeriv
    ring
  have hpoly := h.congr_deriv hval
  unfold curvaturePoly
  exact hpoly

private lemma curvaturePolyDeriv_hasDerivAt (u : ℝ) :
    HasDerivAt curvaturePolyDeriv (curvaturePolyDeriv2 u) u := by
  have hid : HasDerivAt (fun t : ℝ => t) (1 : ℝ) u := hasDerivAt_id u
  have h3 := (hid.fun_pow 3).congr_deriv (by norm_num : (3 : ℝ) * u ^ (3 - 1) * 1 = 3 * u ^ 2)
  have h2 := (hid.fun_pow 2).congr_deriv (by norm_num : (2 : ℝ) * u ^ (2 - 1) * 1 = 2 * u)
  have h3c := (h3.const_mul 16).congr_deriv (by ring : (16 : ℝ) * (3 * u ^ 2) = 48 * u ^ 2)
  have h2c := (h2.const_mul 15).congr_deriv (by ring : (15 : ℝ) * (2 * u) = 30 * u)
  have hconst : HasDerivAt (fun _ : ℝ => (5 : ℝ)) 0 u := hasDerivAt_const u 5
  have h := (h3c.fun_sub h2c).fun_sub hconst
  have hval : 48 * u ^ 2 - 30 * u - 0 = curvaturePolyDeriv2 u := by
    unfold curvaturePolyDeriv2
    ring
  have hpoly := h.congr_deriv hval
  unfold curvaturePolyDeriv
  exact hpoly

private lemma curvaturePolyDeriv2_pos {u : ℝ} (hu : (5 : ℝ) / 8 < u) :
    0 < curvaturePolyDeriv2 u := by
  have hu0 : 0 < u := by linarith
  have h8 : 0 < 8 * u - 5 := by linarith
  have hmul : 0 < 6 * u * (8 * u - 5) := mul_pos (mul_pos (by norm_num) hu0) h8
  have hsplit : curvaturePolyDeriv2 u = 6 * u * (8 * u - 5) := by
    unfold curvaturePolyDeriv2
    ring
  linarith

private lemma curvaturePolyDeriv_lt {a b : ℝ} (ha : (5 : ℝ) / 4 ≤ a) (hab : a < b) :
    curvaturePolyDeriv a < curvaturePolyDeriv b := by
  have hcont : ContinuousOn curvaturePolyDeriv (Set.Icc a b) :=
    (continuous_iff_continuousAt.mpr fun t =>
      (curvaturePolyDeriv_hasDerivAt t).continuousAt).continuousOn
  have hff' : ∀ t ∈ Set.Ioo a b, HasDerivAt curvaturePolyDeriv (curvaturePolyDeriv2 t) t :=
    fun t _ => curvaturePolyDeriv_hasDerivAt t
  obtain ⟨c, hc, hslope⟩ :=
    exists_hasDerivAt_eq_slope curvaturePolyDeriv curvaturePolyDeriv2 hab hcont hff'
  have hderiv : 0 < curvaturePolyDeriv2 c :=
    curvaturePolyDeriv2_pos (by linarith [ha, hc.1])
  have hden : 0 < b - a := by linarith
  have hmul : 0 < curvaturePolyDeriv2 c * (b - a) := mul_pos hderiv hden
  rw [hslope, div_mul_cancel₀ _ hden.ne'] at hmul
  linarith

private lemma curvaturePolyDeriv_pos {u : ℝ} (hu : (5 : ℝ) / 4 ≤ u) :
    0 < curvaturePolyDeriv u := by
  have hbase : 0 < curvaturePolyDeriv ((5 : ℝ) / 4) := by
    unfold curvaturePolyDeriv
    norm_num
  by_cases heq : u = (5 : ℝ) / 4
  · simpa [heq] using hbase
  · have hlt : (5 : ℝ) / 4 < u := lt_of_le_of_ne hu (Ne.symm heq)
    exact lt_trans hbase (curvaturePolyDeriv_lt le_rfl hlt)

private lemma curvaturePoly_lt {a b : ℝ} (ha : (5 : ℝ) / 4 ≤ a) (hab : a < b) :
    curvaturePoly a < curvaturePoly b := by
  have hcont : ContinuousOn curvaturePoly (Set.Icc a b) :=
    (continuous_iff_continuousAt.mpr fun t =>
      (curvaturePoly_hasDerivAt t).continuousAt).continuousOn
  have hff' : ∀ t ∈ Set.Ioo a b, HasDerivAt curvaturePoly (curvaturePolyDeriv t) t :=
    fun t _ => curvaturePoly_hasDerivAt t
  obtain ⟨c, hc, hslope⟩ :=
    exists_hasDerivAt_eq_slope curvaturePoly curvaturePolyDeriv hab hcont hff'
  have hderiv : 0 < curvaturePolyDeriv c :=
    curvaturePolyDeriv_pos (by linarith [ha, hc.1])
  have hden : 0 < b - a := by linarith
  have hmul : 0 < curvaturePolyDeriv c * (b - a) := mul_pos hderiv hden
  rw [hslope, div_mul_cancel₀ _ hden.ne'] at hmul
  linarith

private lemma curvaturePoly_neg_of_le_five_quarters {u : ℝ}
    (hlo : 1 ≤ u) (hhi : u ≤ (5 : ℝ) / 4) : curvaturePoly u < 0 := by
  have hfirst : 4 * u ^ 4 - 5 * u ^ 3 ≤ 0 := by
    have hfac : 4 * u ^ 4 - 5 * u ^ 3 = u ^ 3 * (4 * u - 5) := by ring
    have hcu : 0 ≤ u ^ 3 := by
      have hu0 : 0 < u := by linarith
      exact (pow_pos hu0 3).le
    have hlin : 4 * u - 5 ≤ 0 := by linarith
    rw [hfac]
    exact mul_nonpos_of_nonneg_of_nonpos hcu hlin
  have hsecond : 4 - 5 * u < 0 := by linarith
  have hsplit : curvaturePoly u = (4 * u ^ 4 - 5 * u ^ 3) + (4 - 5 * u) := by
    unfold curvaturePoly
    ring
  linarith

private lemma curvaturePoly_pos_of_ge_two {u : ℝ} (hu : 2 ≤ u) : 0 < curvaturePoly u := by
  have h2 : 0 < curvaturePoly 2 := by
    unfold curvaturePoly
    norm_num
  by_cases heq : u = 2
  · simpa [heq] using h2
  · have hlt : 2 < u := lt_of_le_of_ne hu (Ne.symm heq)
    have hstep : curvaturePoly 2 < curvaturePoly u :=
      curvaturePoly_lt (by norm_num) hlt
    linarith

theorem exists_curvatureRoot :
    ∃ u : ℝ, (5 : ℝ) / 4 < u ∧ u < 2 ∧ curvaturePoly u = 0 := by
  have hneg : curvaturePoly ((5 : ℝ) / 4) < 0 :=
    curvaturePoly_neg_of_le_five_quarters (by norm_num) le_rfl
  have hpos : 0 < curvaturePoly 2 := by
    unfold curvaturePoly
    norm_num
  have hcont : ContinuousOn curvaturePoly (Set.Icc ((5 : ℝ) / 4) 2) :=
    (continuous_iff_continuousAt.mpr fun t =>
      (curvaturePoly_hasDerivAt t).continuousAt).continuousOn
  have hmem : (0 : ℝ) ∈ Set.Ioo (curvaturePoly ((5 : ℝ) / 4)) (curvaturePoly 2) := ⟨hneg, hpos⟩
  obtain ⟨u, hu, hu0⟩ :=
    intermediate_value_Ioo (by norm_num : (5 : ℝ) / 4 ≤ 2) hcont hmem
  exact ⟨u, hu.1, hu.2, hu0⟩

/-- The unique root above `1` of the stationarity polynomial. It lies in `(5/4, 2)`. -/
noncomputable def curvatureRoot : ℝ := Classical.choose exists_curvatureRoot

theorem curvatureRoot_spec :
    (5 : ℝ) / 4 < curvatureRoot ∧ curvatureRoot < 2 ∧ curvaturePoly curvatureRoot = 0 :=
  Classical.choose_spec exists_curvatureRoot

theorem curvatureRoot_unique {u : ℝ} (hu : 1 < u) (hpoly : curvaturePoly u = 0) :
    u = curvatureRoot := by
  have hspec := curvatureRoot_spec
  have hu_gt : (5 : ℝ) / 4 < u := by
    by_contra hle
    have hneg := curvaturePoly_neg_of_le_five_quarters (le_of_lt hu) (le_of_not_gt hle)
    linarith
  have hu_lt : u < 2 := by
    by_contra hge
    have hpos := curvaturePoly_pos_of_ge_two (le_of_not_gt hge)
    linarith
  by_cases hlt : u < curvatureRoot
  · have hstep := curvaturePoly_lt hu_gt.le hlt
    linarith [hpoly, hspec.2.2]
  · by_cases hgt : curvatureRoot < u
    · have hstep := curvaturePoly_lt (le_of_lt hspec.1) hgt
      linarith [hpoly, hspec.2.2]
    · linarith [hu_gt, hu_lt]

/-- Positive celerity at which the graph curvature is stationary. -/
noncomputable def curvatureCelerity : ℝ := Real.sqrt (curvatureRoot - 1)

theorem one_add_sq_celerity : 1 + curvatureCelerity ^ 2 = curvatureRoot := by
  unfold curvatureCelerity
  rw [sq_sqrt (by linarith [curvatureRoot_spec.1])]
  ring

theorem curvatureCelerity_mem : 1 / 2 < curvatureCelerity ∧ curvatureCelerity < 1 := by
  have hspec := curvatureRoot_spec
  have hlo : ((1 : ℝ) / 2) ^ 2 < curvatureRoot - 1 := by
    have : ((1 : ℝ) / 2) ^ 2 = 1 / 4 := by norm_num
    linarith
  have hhi : curvatureRoot - 1 < (1 : ℝ) ^ 2 := by
    have : (1 : ℝ) ^ 2 = 1 := by norm_num
    linarith
  have hpos : 0 ≤ curvatureRoot - 1 := by linarith
  have hlow : 1 / 2 < curvatureCelerity := by
    unfold curvatureCelerity
    rw [← sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    exact sqrt_lt_sqrt (by norm_num) hlo
  have hhigh : curvatureCelerity < 1 := by
    unfold curvatureCelerity
    have hsqrt : Real.sqrt (curvatureRoot - 1) < Real.sqrt ((1 : ℝ) ^ 2) :=
      sqrt_lt_sqrt hpos hhi
    rw [sqrt_sq (by norm_num : (0 : ℝ) ≤ 1)] at hsqrt
    exact hsqrt
  exact ⟨hlow, hhigh⟩

theorem curvatureCelerity_pos : 0 < curvatureCelerity := by linarith [curvatureCelerity_mem.1]

private lemma fraction_lt_circle : 1 / (2 * Real.pi) < circleCelerity := by
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hrad : 0 < 4 * Real.pi ^ 2 - 1 := by nlinarith
  have hsqrt_pos : 0 < Real.sqrt (4 * Real.pi ^ 2 - 1) := Real.sqrt_pos.mpr hrad
  have htwo : 0 < 2 * Real.pi := by linarith
  have hlt_sqrt : Real.sqrt (4 * Real.pi ^ 2 - 1) < 2 * Real.pi := by
    have hsq : Real.sqrt (4 * Real.pi ^ 2 - 1) ^ 2 < (2 * Real.pi) ^ 2 := by
      rw [sq_sqrt hrad.le]
      nlinarith
    have habs := (sq_lt_sq).mp hsq
    rwa [abs_of_pos hsqrt_pos, abs_of_pos htwo] at habs
  unfold circleCelerity
  exact one_div_lt_one_div_of_lt hsqrt_pos hlt_sqrt

private lemma curvature_inner_eq (x : ℝ) :
    (1 + 5 * x ^ 2) * (1 + (1 + x ^ 2) ^ 3) - 9 * x ^ 2 * (1 + x ^ 2) ^ 3 =
      -curvaturePoly (1 + x ^ 2) := by
  unfold curvaturePoly
  ring

private lemma curvatureRaw_deriv_value (x : ℝ) :
    (3 * (1 + 5 * x ^ 2) * (1 + x ^ 2) *
          ((1 + (1 + x ^ 2) ^ 3) * Real.sqrt (1 + (1 + x ^ 2) ^ 3)) -
        3 * x * (1 + x ^ 2) ^ 2 *
          (9 * x * (1 + x ^ 2) ^ 2 * Real.sqrt (1 + (1 + x ^ 2) ^ 3))) /
        ((1 + (1 + x ^ 2) ^ 3) * Real.sqrt (1 + (1 + x ^ 2) ^ 3)) ^ 2 =
      graphCurvatureDeriv x := by
  set u : ℝ := 1 + x ^ 2 with hu
  set b : ℝ := 1 + u ^ 3 with hb
  set sb : ℝ := Real.sqrt b with hsb
  have hu_pos : 0 < u := by
    rw [hu]
    positivity
  have hb_pos : 0 < b := by
    rw [hb]
    positivity
  have hsb_pos : 0 < sb := by
    rw [hsb]
    exact sqrt_pos.mpr hb_pos
  have hsb_sq : sb ^ 2 = b := by
    rw [hsb]
    exact sq_sqrt hb_pos.le
  have hinner : (1 + 5 * x ^ 2) * b - 9 * x ^ 2 * u ^ 3 = -curvaturePoly u := by
    simpa [hu, hb] using curvature_inner_eq x
  have hden_ne : b * sb ≠ 0 := mul_ne_zero hb_pos.ne' hsb_pos.ne'
  have hstep :
      (3 * (1 + 5 * x ^ 2) * u * (b * sb) - 3 * x * u ^ 2 * (9 * x * u ^ 2 * sb)) /
          (b * sb) ^ 2 =
        3 * u * (-curvaturePoly u) / (b ^ 2 * sb) := by
    have hfac :
        3 * (1 + 5 * x ^ 2) * u * (b * sb) - 3 * x * u ^ 2 * (9 * x * u ^ 2 * sb) =
          3 * u * sb * ((1 + 5 * x ^ 2) * b - 9 * x ^ 2 * u ^ 3) := by
      ring
    rw [hfac, hinner]
    have hden : (b * sb) ^ 2 = b ^ 3 := by
      calc
        (b * sb) ^ 2 = b ^ 2 * sb ^ 2 := by ring
        _ = b ^ 2 * b := by rw [hsb_sq]
        _ = b ^ 3 := by ring
    rw [hden]
    field_simp [hb_pos.ne', hsb_pos.ne']
    rw [hsb_sq]
    ring
  simpa [graphCurvatureDeriv, hu, hb, hsb] using hstep

private lemma den_deriv_value (x : ℝ) :
    (6 * x * (1 + x ^ 2) ^ 2) * Real.sqrt (1 + (1 + x ^ 2) ^ 3) +
        (1 + (1 + x ^ 2) ^ 3) *
          ((6 * x * (1 + x ^ 2) ^ 2) / (2 * Real.sqrt (1 + (1 + x ^ 2) ^ 3))) =
      9 * x * (1 + x ^ 2) ^ 2 * Real.sqrt (1 + (1 + x ^ 2) ^ 3) := by
  set u : ℝ := 1 + x ^ 2 with hu
  set b : ℝ := 1 + u ^ 3 with hb
  set sb : ℝ := Real.sqrt b with hsb
  have hb_pos : 0 < b := by
    rw [hb]
    positivity
  have hsb_pos : 0 < sb := by
    rw [hsb]
    exact sqrt_pos.mpr hb_pos
  have hsb_sq : sb ^ 2 = b := by
    rw [hsb]
    exact sq_sqrt hb_pos.le
  have hsqrt : (6 * x * u ^ 2) / (2 * sb) = 3 * x * u ^ 2 / sb := by
    field_simp [hsb_pos.ne']
    ring
  calc
    (6 * x * u ^ 2) * sb + b * ((6 * x * u ^ 2) / (2 * sb))
        = (6 * x * u ^ 2) * sb + b * (3 * x * u ^ 2 / sb) := by rw [hsqrt]
    _ = (6 * x * u ^ 2 * sb ^ 2 + 3 * x * u ^ 2 * b) / sb := by
          field_simp [hsb_pos.ne']
    _ = (6 * x * u ^ 2 * b + 3 * x * u ^ 2 * b) / sb := by rw [hsb_sq]
    _ = (9 * x * u ^ 2 * b) / sb := by ring
    _ = 9 * x * u ^ 2 * sb := by
          field_simp [hsb_pos.ne']
          rw [hsb_sq]

private lemma curvatureRaw_hasDerivAt (x : ℝ) :
    HasDerivAt curvatureRaw (graphCurvatureDeriv x) x := by
  have hid : HasDerivAt (fun y : ℝ => y) (1 : ℝ) x := hasDerivAt_id x
  have hy2 : HasDerivAt (fun y => y ^ 2) (2 * x) x :=
    (hid.fun_pow 2).congr_deriv <| by norm_num
  have hu : HasDerivAt (fun y => 1 + y ^ 2) (2 * x) x :=
    ((hasDerivAt_const x (1 : ℝ)).fun_add hy2).congr_deriv <| by ring
  have hu2 : HasDerivAt (fun y => (1 + y ^ 2) ^ 2) (4 * x * (1 + x ^ 2)) x :=
    (hu.fun_pow 2).congr_deriv <| by
      try rw [show (2 - 1 : ℕ) = 1 by decide, pow_one]
      ring
  have h3 : HasDerivAt (fun y => 3 * y) 3 x :=
    (hid.const_mul 3).congr_deriv <| by norm_num
  have hnum : HasDerivAt (fun y => 3 * y * (1 + y ^ 2) ^ 2)
      (3 * (1 + 5 * x ^ 2) * (1 + x ^ 2)) x :=
    (h3.fun_mul hu2).congr_deriv <| by ring
  have hu3 : HasDerivAt (fun y => (1 + y ^ 2) ^ 3) (6 * x * (1 + x ^ 2) ^ 2) x :=
    (hu.fun_pow 3).congr_deriv <| by
      try rw [show (3 - 1 : ℕ) = 2 by decide]
      ring
  have hb : HasDerivAt (fun y => 1 + (1 + y ^ 2) ^ 3) (6 * x * (1 + x ^ 2) ^ 2) x :=
    ((hasDerivAt_const x (1 : ℝ)).fun_add hu3).congr_deriv <| by ring
  have hbne : 1 + (1 + x ^ 2) ^ 3 ≠ 0 := by positivity
  have hsb := hb.sqrt hbne
  have hden0 := hb.fun_mul hsb
  have hden := hden0.congr_deriv (den_deriv_value x)
  have hden_ne : (1 + (1 + x ^ 2) ^ 3) * Real.sqrt (1 + (1 + x ^ 2) ^ 3) ≠ 0 := by
    positivity
  have hdiv := hnum.fun_div hden hden_ne
  have hmu := hdiv.congr_deriv (curvatureRaw_deriv_value x)
  unfold curvatureRaw
  exact hmu

theorem graphCurvature_eq_raw_of_pos {y : ℝ} (hy : 0 < y) :
    graphCurvature y = curvatureRaw y := by
  unfold graphCurvature curvatureRaw
  rw [abs_of_pos hy]

theorem graphCurvature_hasDerivAt {x : ℝ} (hx : 0 < x) :
    HasDerivAt graphCurvature (graphCurvatureDeriv x) x := by
  have hraw := curvatureRaw_hasDerivAt x
  have heq : graphCurvature =ᶠ[nhds x] curvatureRaw := by
    filter_upwards [eventually_gt_nhds hx] with y hy
    exact graphCurvature_eq_raw_of_pos hy
  exact hraw.congr_of_eventuallyEq heq

theorem graphCurvature_even (x : ℝ) : graphCurvature (-x) = graphCurvature x := by
  unfold graphCurvature
  simp [abs_neg]

theorem graphCurvature_pos {x : ℝ} (hx : x ≠ 0) : 0 < graphCurvature x := by
  unfold graphCurvature
  have hnum : 0 < 3 * |x| * (1 + x ^ 2) ^ 2 := by
    have : 0 < |x| := abs_pos.mpr hx
    positivity
  have hden : 0 < (1 + (1 + x ^ 2) ^ 3) * Real.sqrt (1 + (1 + x ^ 2) ^ 3) := by positivity
  exact div_pos hnum hden

/-- `|μ''| = κ (1+(μ')²) √(1+(μ')²)`, which is the graph-curvature equation with `a^{3/2} = a √a`. -/
theorem graphCurvature_shape (x : ℝ) :
    |muStdDeriv2 x| =
      graphCurvature x * (1 + muStdDeriv x ^ 2) * Real.sqrt (1 + muStdDeriv x ^ 2) := by
  set s : ℝ := Real.sqrt (1 + x ^ 2) with hsdef
  have hspos : 0 < s := by simpa [hsdef] using sqrt_one_add_sq_pos x
  have hsne : s ≠ 0 := hspos.ne'
  have hsq : s ^ 2 = 1 + x ^ 2 := by simpa [hsdef] using sq_sqrt_one_add_sq x
  have hs6 : s ^ 6 = (1 + x ^ 2) ^ 3 := by
    calc
      s ^ 6 = (s ^ 2) ^ 3 := by ring
      _ = (1 + x ^ 2) ^ 3 := by rw [hsq]
  have habs : |muStdDeriv2 x| = 3 * |x| / s ^ 5 := by
    have hden : 0 < s ^ 5 := pow_pos hspos 5
    rw [muStdDeriv2]
    rw [show Real.sqrt (1 + x ^ 2) = s from hsdef.symm]
    rw [abs_div, abs_mul, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 3), abs_of_pos hden]
  have hmu : muStdDeriv x = (s ^ 3)⁻¹ := by simp [muStdDeriv, hsdef]
  have hsq_inv : muStdDeriv x ^ 2 = (s ^ 6)⁻¹ := by
    rw [hmu]
    ring
  have hone : 1 + muStdDeriv x ^ 2 = (s ^ 6 + 1) / s ^ 6 := by
    rw [hsq_inv]
    field_simp [hsne]
  have hsqrt_pow : Real.sqrt (s ^ 6) = s ^ 3 := by
    rw [show s ^ 6 = (s ^ 3) ^ 2 by ring, sqrt_sq (pow_nonneg hspos.le 3)]
  have hsqrt : Real.sqrt (1 + muStdDeriv x ^ 2) = Real.sqrt (1 + s ^ 6) / s ^ 3 := by
    rw [hone, sqrt_div (by positivity) (s ^ 6), hsqrt_pow, add_comm]
  have hrhs :
      graphCurvature x * (1 + muStdDeriv x ^ 2) * Real.sqrt (1 + muStdDeriv x ^ 2) =
        3 * |x| / s ^ 5 := by
    unfold graphCurvature
    rw [hsqrt, hone, ← hs6, ← hsq]
    have hbpos : 0 < 1 + s ^ 6 := by positivity
    have hsbpos : 0 < Real.sqrt (1 + s ^ 6) := sqrt_pos.mpr hbpos
    field_simp [hsne, hbpos.ne', hsbpos.ne']
    ring
  rw [habs, hrhs]

private lemma curvaturePoly_neg_of_lt_root {u : ℝ} (hu : 1 ≤ u) (hlt : u < curvatureRoot) :
    curvaturePoly u < 0 := by
  by_cases hle : u ≤ (5 : ℝ) / 4
  · exact curvaturePoly_neg_of_le_five_quarters hu hle
  · have hgt : (5 : ℝ) / 4 < u := lt_of_not_ge hle
    have hstep := curvaturePoly_lt hgt.le hlt
    simpa [curvatureRoot_spec.2.2] using hstep

private lemma curvaturePoly_pos_of_gt_root {u : ℝ} (hgt : curvatureRoot < u) :
    0 < curvaturePoly u := by
  have hstep := curvaturePoly_lt (le_of_lt curvatureRoot_spec.1) hgt
  simpa [curvatureRoot_spec.2.2] using hstep

private lemma graphCurvatureDeriv_pos_of_lt {x : ℝ} (hx : 0 < x) (hlt : x < curvatureCelerity) :
    0 < graphCurvatureDeriv x := by
  have hpoly : curvaturePoly (1 + x ^ 2) < 0 := by
    have hu : 1 ≤ 1 + x ^ 2 := by nlinarith [sq_nonneg x]
    have hsq : x ^ 2 < curvatureCelerity ^ 2 := by
      have habs : |x| < |curvatureCelerity| := by
        rw [abs_of_pos hx, abs_of_pos curvatureCelerity_pos]
        exact hlt
      exact (sq_lt_sq).mpr habs
    have hlt_u : 1 + x ^ 2 < curvatureRoot := by linarith [one_add_sq_celerity, hsq]
    exact curvaturePoly_neg_of_lt_root hu hlt_u
  have hnum : 0 < -3 * (1 + x ^ 2) * curvaturePoly (1 + x ^ 2) := by
    have hcoef : -3 * (1 + x ^ 2) < 0 := by
      have : 0 < 1 + x ^ 2 := by positivity
      nlinarith
    exact mul_pos_of_neg_of_neg hcoef hpoly
  have hden :
      0 < (1 + (1 + x ^ 2) ^ 3) ^ 2 * Real.sqrt (1 + (1 + x ^ 2) ^ 3) := by positivity
  rw [graphCurvatureDeriv]
  exact div_pos hnum hden

private lemma graphCurvatureDeriv_neg_of_gt {x : ℝ} (hgt : curvatureCelerity < x) :
    graphCurvatureDeriv x < 0 := by
  have hx : 0 < x := by linarith [curvatureCelerity_pos, hgt]
  have hpoly : 0 < curvaturePoly (1 + x ^ 2) := by
    have hsq : curvatureCelerity ^ 2 < x ^ 2 := by
      have habs : |curvatureCelerity| < |x| := by
        rw [abs_of_pos curvatureCelerity_pos, abs_of_pos hx]
        exact hgt
      exact (sq_lt_sq).mpr habs
    have hgt_u : curvatureRoot < 1 + x ^ 2 := by linarith [one_add_sq_celerity, hsq]
    exact curvaturePoly_pos_of_gt_root hgt_u
  have hpos : 0 < 3 * (1 + x ^ 2) * curvaturePoly (1 + x ^ 2) := by
    have h3 : (0 : ℝ) < 3 := by norm_num
    have hu : 0 < 1 + x ^ 2 := by positivity
    exact mul_pos (mul_pos h3 hu) hpoly
  have hnum : -3 * (1 + x ^ 2) * curvaturePoly (1 + x ^ 2) < 0 := by
    have hneg : -3 * (1 + x ^ 2) * curvaturePoly (1 + x ^ 2) =
        -(3 * (1 + x ^ 2) * curvaturePoly (1 + x ^ 2)) := by ring
    rw [hneg]
    exact neg_lt_zero.mpr hpos
  have hden :
      0 < (1 + (1 + x ^ 2) ^ 3) ^ 2 * Real.sqrt (1 + (1 + x ^ 2) ^ 3) := by positivity
  rw [graphCurvatureDeriv]
  exact div_neg_of_neg_of_pos hnum hden

theorem graphCurvatureDeriv_eq_zero_iff {x : ℝ} (hx : 0 < x) :
    graphCurvatureDeriv x = 0 ↔ x = curvatureCelerity := by
  have hden :
      (1 + (1 + x ^ 2) ^ 3) ^ 2 * Real.sqrt (1 + (1 + x ^ 2) ^ 3) ≠ 0 := by positivity
  constructor
  · intro h
    rw [graphCurvatureDeriv] at h
    have hnum : -3 * (1 + x ^ 2) * curvaturePoly (1 + x ^ 2) = 0 :=
      (div_eq_zero_iff.mp h).resolve_right hden
    have hcoef : -3 * (1 + x ^ 2) ≠ 0 := by
      have : (0 : ℝ) < 1 + x ^ 2 := by positivity
      nlinarith
    have hpoly : curvaturePoly (1 + x ^ 2) = 0 := (mul_eq_zero.mp hnum).resolve_left hcoef
    have hu : 1 < 1 + x ^ 2 := by nlinarith [sq_pos_of_pos hx]
    have hroot : 1 + x ^ 2 = curvatureRoot := curvatureRoot_unique hu hpoly
    have hsq : x ^ 2 = curvatureCelerity ^ 2 := by linarith [hroot, one_add_sq_celerity]
    have hdisj : x = curvatureCelerity ∨ x = -curvatureCelerity :=
      sq_eq_sq_iff_eq_or_eq_neg.mp hsq
    exact hdisj.resolve_right (by linarith [hx, curvatureCelerity_pos])
  · rintro rfl
    rw [graphCurvatureDeriv, one_add_sq_celerity, curvatureRoot_spec.2.2, mul_zero, zero_div]

private lemma graphCurvature_lt_of_lt {x : ℝ} (hx : 0 < x) (hlt : x < curvatureCelerity) :
    graphCurvature x < graphCurvature curvatureCelerity := by
  have hcel : 0 < curvatureCelerity := curvatureCelerity_pos
  have hcont : ContinuousOn graphCurvature (Set.Icc x curvatureCelerity) :=
    fun y hy =>
      (graphCurvature_hasDerivAt (lt_of_lt_of_le hx hy.1)).continuousAt.continuousWithinAt
  have hff' : ∀ y ∈ Set.Ioo x curvatureCelerity,
      HasDerivAt graphCurvature (graphCurvatureDeriv y) y :=
    fun y hy => graphCurvature_hasDerivAt (by linarith [hx, hy.1])
  obtain ⟨c, hc, hslope⟩ :=
    exists_hasDerivAt_eq_slope graphCurvature graphCurvatureDeriv hlt hcont hff'
  have hderiv : 0 < graphCurvatureDeriv c :=
    graphCurvatureDeriv_pos_of_lt (by linarith [hx, hc.1]) hc.2
  have hden : 0 < curvatureCelerity - x := by linarith
  have hmul : 0 < graphCurvatureDeriv c * (curvatureCelerity - x) := mul_pos hderiv hden
  rw [hslope, div_mul_cancel₀ _ hden.ne'] at hmul
  linarith [hcel]

private lemma graphCurvature_lt_of_gt {x : ℝ} (hgt : curvatureCelerity < x) :
    graphCurvature x < graphCurvature curvatureCelerity := by
  have hcont : ContinuousOn graphCurvature (Set.Icc curvatureCelerity x) :=
    fun y hy =>
      (graphCurvature_hasDerivAt (lt_of_lt_of_le curvatureCelerity_pos hy.1)).continuousAt.continuousWithinAt
  have hff' : ∀ y ∈ Set.Ioo curvatureCelerity x,
      HasDerivAt graphCurvature (graphCurvatureDeriv y) y :=
    fun y hy => graphCurvature_hasDerivAt (by linarith [curvatureCelerity_pos, hy.1])
  obtain ⟨c, hc, hslope⟩ :=
    exists_hasDerivAt_eq_slope graphCurvature graphCurvatureDeriv hgt hcont hff'
  have hderiv : graphCurvatureDeriv c < 0 := graphCurvatureDeriv_neg_of_gt hc.1
  have hden : 0 < x - curvatureCelerity := by linarith
  have hmul : graphCurvatureDeriv c * (x - curvatureCelerity) < 0 := mul_neg_of_neg_of_pos hderiv hden
  rw [hslope, div_mul_cancel₀ _ hden.ne'] at hmul
  linarith

theorem graphCurvature_lt_ne {x : ℝ} (hx : 0 < x) (hne : x ≠ curvatureCelerity) :
    graphCurvature x < graphCurvature curvatureCelerity := by
  by_cases hlt : x < curvatureCelerity
  · exact graphCurvature_lt_of_lt hx hlt
  · exact graphCurvature_lt_of_gt (lt_of_le_of_ne (not_lt.mp hlt) hne.symm)

/-- The positive-ray curvature peak lies strictly above `1/2`, the circle celerity, and `1/(2π)`. -/
theorem graph_curvature_peaks_off_the_circle :
    1 / (2 * Real.pi) < circleCelerity ∧
      circleCelerity < 1 / 2 ∧
        1 / 2 < curvatureCelerity ∧
          curvatureCelerity < 1 ∧
            curvaturePoly (1 + curvatureCelerity ^ 2) = 0 ∧
              (∀ x : ℝ, 0 < x → x ≠ curvatureCelerity →
                graphCurvature x < graphCurvature curvatureCelerity) ∧
                curvatureCelerity ≠ 1 / (2 * Real.pi) ∧
                  curvatureCelerity ≠ circleCelerity := by
  have hfrac := fraction_lt_circle
  have hcircle := circleCelerity_lt_half
  have hmem := curvatureCelerity_mem
  have hpoly : curvaturePoly (1 + curvatureCelerity ^ 2) = 0 := by
    rw [one_add_sq_celerity, curvatureRoot_spec.2.2]
  refine ⟨hfrac, hcircle, hmem.1, hmem.2, hpoly, ?_, ?_, ?_⟩
  · intro x hx hne
    exact graphCurvature_lt_ne hx hne
  · exact (ne_of_lt (lt_trans hfrac (lt_trans hcircle hmem.1))).symm
  · exact (ne_of_lt (lt_trans hcircle hmem.1)).symm

end

end ResNova.GraphCurvature

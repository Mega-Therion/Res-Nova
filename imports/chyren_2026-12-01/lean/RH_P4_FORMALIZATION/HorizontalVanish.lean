import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# The horizontal tent integral tends to 0

On `σ ∈ [-1, 2]` and `|T| ≥ 1`, the Laplace transform of the centered tent is at most
`C(r) / |T|²`. The integral over a segment of length 3 is `O(1/|T|²)` and tends to `0`
as `T → +∞`.

A density bounded by `M(T)` keeps the limit when `M(T) / T² → 0`. A good-height bound
on `ξ′/ξ` is finite at each height and is not known to be `o(T²)`. This file does not
remove that factor and does not prove the Riemann hypothesis.
-/

open Complex MeasureTheory intervalIntegral Filter Set
open scoped Topology

namespace Rebuild.HorizontalVanish

noncomputable def laplace (g : ℝ → ℝ) (z : ℂ) : ℂ :=
  ∫ u, (g u : ℂ) * exp (z * (u : ℂ))

noncomputable def tent (c r : ℝ) : ℝ → ℝ := fun x => max (1 - |x - c| / r) 0

theorem continuous_tent (c r : ℝ) : Continuous (tent c r) := by
  unfold tent
  fun_prop

theorem hasCompactSupport_tent {c r : ℝ} (hr : 0 < r) : HasCompactSupport (tent c r) := by
  refine HasCompactSupport.of_support_subset_isCompact (isCompact_Icc (a := c - r) (b := c + r)) ?_
  intro x hx
  rw [Set.mem_Icc]
  by_contra hout
  have hzero : tent c r x = 0 := by
    unfold tent
    apply max_eq_right
    have habs : r ≤ |x - c| := by
      by_cases hle : x ≤ c + r
      · have : ¬(c - r ≤ x) := by
          intro hlow
          exact hout ⟨hlow, hle⟩
        have hlt : x < c - r := lt_of_not_ge this
        rw [abs_of_nonpos (by linarith)]
        linarith
      · rw [abs_of_nonneg (by linarith)]
        linarith
    rw [sub_nonpos]
    exact (one_le_div hr).2 habs
  simp [Function.mem_support, hzero] at hx

noncomputable def antiderivUp (r : ℝ) (z : ℂ) : ℝ → ℂ :=
  fun x => exp (z * (x : ℂ)) * (1 / z + 1 / ((r : ℂ) * z ^ 2) - (x : ℂ) / ((r : ℂ) * z))

noncomputable def antiderivDown (r : ℝ) (z : ℂ) : ℝ → ℂ :=
  fun x => exp (z * (x : ℂ)) * (1 / z - 1 / ((r : ℂ) * z ^ 2) + (x : ℂ) / ((r : ℂ) * z))

theorem hasDerivAt_antiderivUp {r : ℝ} {z : ℂ} (hz : z ≠ 0) (hr : r ≠ 0) (x : ℝ) :
    HasDerivAt (antiderivUp r z) (exp (z * (x : ℂ)) * (1 - (x : ℂ) / r)) x := by
  unfold antiderivUp
  set L : ℝ → ℂ := fun t => 1 / z + 1 / ((r : ℂ) * z ^ 2) - (t : ℂ) / ((r : ℂ) * z)
  set E : ℝ → ℂ := fun t => exp (z * (t : ℂ))
  have hexp : HasDerivAt E (exp (z * (x : ℂ)) * z) x := by
    have hinner : HasDerivAt (fun t : ℝ => z * (t : ℂ)) z x := by
      simpa [mul_comm] using ((hasDerivAt_id x).ofReal_comp.const_mul z)
    simpa [E, mul_comm] using (hasDerivAt_exp (z * (x : ℂ))).comp x hinner
  have hid : HasDerivAt (fun t : ℝ => (t : ℂ)) (1 : ℂ) x := by
    simpa using (hasDerivAt_id x).ofReal_comp
  have hcoeff : HasDerivAt (fun t : ℝ => (t : ℂ) / ((r : ℂ) * z)) (1 / ((r : ℂ) * z)) x := by
    have h := hid.const_mul (1 / ((r : ℂ) * z))
    have hf : (fun t : ℝ => (1 / ((r : ℂ) * z)) * (t : ℂ)) =
        fun t : ℝ => (t : ℂ) / ((r : ℂ) * z) := by
      funext t
      ring
    have hd : (1 / ((r : ℂ) * z)) * (1 : ℂ) = 1 / ((r : ℂ) * z) := by ring
    exact hd ▸ hf ▸ h
  have hconst : HasDerivAt (fun _ : ℝ => (1 / z + 1 / ((r : ℂ) * z ^ 2) : ℂ)) 0 x :=
    hasDerivAt_const x _
  have hlin : HasDerivAt L (-(1 / ((r : ℂ) * z))) x := by
    have h := hconst.sub hcoeff
    have hf : (fun t : ℝ => (1 / z + 1 / ((r : ℂ) * z ^ 2)) - (t : ℂ) / ((r : ℂ) * z)) = L := by
      funext t
      rfl
    have hd : (0 : ℂ) - 1 / ((r : ℂ) * z) = -(1 / ((r : ℂ) * z)) := by ring
    exact hd ▸ hf ▸ h
  have hprod := hexp.mul hlin
  have hd : exp (z * (x : ℂ)) * z * L x + exp (z * (x : ℂ)) * -(1 / ((r : ℂ) * z)) =
      exp (z * (x : ℂ)) * (1 - (x : ℂ) / r) := by
    simp only [L]
    field_simp [hz, hr]
    ring
  have hf : (fun t : ℝ => E t * L t) =
      fun t : ℝ => exp (z * (t : ℂ)) *
        (1 / z + 1 / ((r : ℂ) * z ^ 2) - (t : ℂ) / ((r : ℂ) * z)) := by
    funext t
    rfl
  exact hd ▸ hf ▸ hprod

theorem hasDerivAt_antiderivDown {r : ℝ} {z : ℂ} (hz : z ≠ 0) (hr : r ≠ 0) (x : ℝ) :
    HasDerivAt (antiderivDown r z) (exp (z * (x : ℂ)) * (1 + (x : ℂ) / r)) x := by
  unfold antiderivDown
  set L : ℝ → ℂ := fun t => 1 / z - 1 / ((r : ℂ) * z ^ 2) + (t : ℂ) / ((r : ℂ) * z)
  set E : ℝ → ℂ := fun t => exp (z * (t : ℂ))
  have hexp : HasDerivAt E (exp (z * (x : ℂ)) * z) x := by
    have hinner : HasDerivAt (fun t : ℝ => z * (t : ℂ)) z x := by
      simpa [mul_comm] using ((hasDerivAt_id x).ofReal_comp.const_mul z)
    simpa [E, mul_comm] using (hasDerivAt_exp (z * (x : ℂ))).comp x hinner
  have hid : HasDerivAt (fun t : ℝ => (t : ℂ)) (1 : ℂ) x := by
    simpa using (hasDerivAt_id x).ofReal_comp
  have hcoeff : HasDerivAt (fun t : ℝ => (t : ℂ) / ((r : ℂ) * z)) (1 / ((r : ℂ) * z)) x := by
    have h := hid.const_mul (1 / ((r : ℂ) * z))
    have hf : (fun t : ℝ => (1 / ((r : ℂ) * z)) * (t : ℂ)) =
        fun t : ℝ => (t : ℂ) / ((r : ℂ) * z) := by
      funext t
      ring
    have hd : (1 / ((r : ℂ) * z)) * (1 : ℂ) = 1 / ((r : ℂ) * z) := by ring
    exact hd ▸ hf ▸ h
  have hconst : HasDerivAt (fun _ : ℝ => (1 / z - 1 / ((r : ℂ) * z ^ 2) : ℂ)) 0 x :=
    hasDerivAt_const x _
  have hlin : HasDerivAt L (1 / ((r : ℂ) * z)) x := by
    have h := hconst.add hcoeff
    have hf : (fun t : ℝ => (1 / z - 1 / ((r : ℂ) * z ^ 2)) + (t : ℂ) / ((r : ℂ) * z)) = L := by
      funext t
      rfl
    have hd : (0 : ℂ) + 1 / ((r : ℂ) * z) = 1 / ((r : ℂ) * z) := by ring
    exact hd ▸ hf ▸ h
  have hprod := hexp.mul hlin
  have hd : exp (z * (x : ℂ)) * z * L x + exp (z * (x : ℂ)) * (1 / ((r : ℂ) * z)) =
      exp (z * (x : ℂ)) * (1 + (x : ℂ) / r) := by
    simp only [L]
    field_simp [hz, hr]
    ring
  have hf : (fun t : ℝ => E t * L t) =
      fun t : ℝ => exp (z * (t : ℂ)) *
        (1 / z - 1 / ((r : ℂ) * z ^ 2) + (t : ℂ) / ((r : ℂ) * z)) := by
    funext t
    rfl
  exact hd ▸ hf ▸ hprod

theorem tent_eq_right {r : ℝ} (hr : 0 < r) {x : ℝ} (hx0 : 0 ≤ x) (hxr : x ≤ r) :
    tent 0 r x = 1 - x / r := by
  unfold tent
  rw [sub_zero, abs_of_nonneg hx0, max_eq_left]
  rw [sub_nonneg]
  exact (div_le_one hr).2 hxr

theorem tent_eq_left {r : ℝ} (hr : 0 < r) {x : ℝ} (hxr : -r ≤ x) (hx0 : x ≤ 0) :
    tent 0 r x = 1 + x / r := by
  unfold tent
  rw [sub_zero, abs_of_nonpos hx0]
  have hlin : 1 - (-x) / r = 1 + x / r := by ring
  rw [hlin, max_eq_left]
  have hdiv : -1 ≤ x / r := by
    rw [le_div_iff₀ hr]
    linarith
  linarith

theorem laplace_tent_zero {r : ℝ} (hr : 0 < r) {z : ℂ} (hz : z ≠ 0) :
    laplace (tent 0 r) z = 2 * (cosh (z * (r : ℂ)) - 1) / ((r : ℂ) * z ^ 2) := by
  have hr0 : r ≠ 0 := ne_of_gt hr
  have hle0 : (-r) ≤ 0 := by linarith
  have hle : (-r) ≤ r := by linarith
  let f : ℝ → ℂ := fun x => (tent 0 r x : ℂ) * exp (z * (x : ℂ))
  have hup : ∀ x ∈ Set.uIcc (0 : ℝ) r, HasDerivAt (antiderivUp r z) (f x) x := by
    intro x hx
    rw [Set.uIcc_of_le hr.le, Set.mem_Icc] at hx
    have htent : (tent 0 r x : ℂ) = 1 - (x : ℂ) / r := by
      rw [tent_eq_right hr hx.1 hx.2]
      simp
    rw [show f x = exp (z * (x : ℂ)) * (1 - (x : ℂ) / r) by simp [f, htent, mul_comm]]
    exact hasDerivAt_antiderivUp hz hr0 x
  have hdown : ∀ x ∈ Set.uIcc (-r) (0 : ℝ), HasDerivAt (antiderivDown r z) (f x) x := by
    intro x hx
    rw [Set.uIcc_of_le hle0, Set.mem_Icc] at hx
    have htent : (tent 0 r x : ℂ) = 1 + (x : ℂ) / r := by
      rw [tent_eq_left hr hx.1 hx.2]
      simp
    rw [show f x = exp (z * (x : ℂ)) * (1 + (x : ℂ) / r) by simp [f, htent, mul_comm]]
    exact hasDerivAt_antiderivDown hz hr0 x
  have hint : IntervalIntegrable f volume (-r) r := by
    have hcont : Continuous f :=
      (Complex.continuous_ofReal.comp (continuous_tent 0 r)).mul (by fun_prop)
    exact hcont.intervalIntegrable (-r) r
  have hmem0 : (0 : ℝ) ∈ Set.uIcc (-r) r := by
    rw [Set.uIcc_of_le hle, Set.mem_Icc]
    exact ⟨hle0, hr.le⟩
  have hintL : IntervalIntegrable f volume (-r) 0 :=
    hint.mono_set (Set.uIcc_subset_uIcc_left hmem0)
  have hintR : IntervalIntegrable f volume 0 r :=
    hint.mono_set (Set.uIcc_subset_uIcc_right hmem0)
  have hleft : ∫ x in (-r)..(0 : ℝ), f x = antiderivDown r z 0 - antiderivDown r z (-r) :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt hdown hintL
  have hright : ∫ x in (0 : ℝ)..r, f x = antiderivUp r z r - antiderivUp r z 0 :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt hup hintR
  have hjoin := intervalIntegral.integral_add_adjacent_intervals hintL hintR
  have houtside : ∀ x, x ∉ Set.Icc (-r) r → f x = 0 := by
    intro x hx
    have htent : tent 0 r x = 0 := by
      unfold tent
      apply max_eq_right
      rw [sub_zero]
      simp only [Set.mem_Icc, not_and_or, not_le] at hx
      rcases hx with hx | hx
      · rw [abs_of_nonpos (by linarith), sub_nonpos, one_le_div hr]
        linarith
      · rw [abs_of_nonneg (by linarith), sub_nonpos, one_le_div hr]
        linarith
    simp [f, htent]
  have htail : ∫ x in Set.Icc (-r) r, f x = ∫ x, f x :=
    setIntegral_eq_integral_of_forall_compl_eq_zero houtside
  have hseg : ∫ x in Set.Icc (-r) r, f x = ∫ x in (-r)..r, f x := by
    rw [intervalIntegral.integral_of_le hle, integral_Icc_eq_integral_Ioc]
  unfold laplace
  rw [← htail, hseg, ← hjoin, hleft, hright]
  have hdiv : (r : ℂ) / ((r : ℂ) * z) = 1 / z := by
    field_simp [hr0, hz]
  set c : ℂ := 1 / ((r : ℂ) * z ^ 2)
  set a : ℂ := 1 / z
  set e : ℂ := exp (z * (r : ℂ))
  set en : ℂ := exp (-(z * (r : ℂ)))
  have hUr : antiderivUp r z r = e * c := by
    simp only [antiderivUp, e, c]
    have hcancel : a + c - (r : ℂ) / ((r : ℂ) * z) = c := by
      rw [show a = (r : ℂ) / ((r : ℂ) * z) by simpa [a] using hdiv.symm]
      abel
    rw [hcancel]
  have hU0 : antiderivUp r z 0 = a + c := by
    simp [antiderivUp, a, c]
  have hD0 : antiderivDown r z 0 = a - c := by
    simp [antiderivDown, a, c]
  have hDr : antiderivDown r z (-r) = en * (-c) := by
    simp only [antiderivDown, en, c]
    have harg : z * ((-r : ℝ) : ℂ) = -(z * (r : ℂ)) := by
      rw [Complex.ofReal_neg, mul_neg]
    have hnegdiv : ((-r : ℝ) : ℂ) / ((r : ℂ) * z) = -a := by
      have : ((-r : ℝ) : ℂ) = - (r : ℂ) := by norm_cast
      rw [this, neg_div, hdiv]
    have hcancel : a - c + ((-r : ℝ) : ℂ) / ((r : ℂ) * z) = -c := by
      rw [hnegdiv]
      abel
    rw [harg, hcancel]
  rw [hUr, hU0, hD0, hDr]
  have hsum : a - c - en * (-c) + (e * c - (a + c)) = (e + en - 2) * c := by
    ring
  have hcosh : cosh (z * (r : ℂ)) = (e + en) / 2 := by
    rw [cosh]
  have hcoshc : 2 * (cosh (z * (r : ℂ)) - 1) / ((r : ℂ) * z ^ 2) = (e + en - 2) * c := by
    rw [hcosh]
    have hc : 2 * ((e + en) / 2 - 1) / ((r : ℂ) * z ^ 2) = (e + en - 2) * c := by
      rw [div_eq_mul_inv]
      have hinv : ((r : ℂ) * z ^ 2)⁻¹ = c := by
        simp [c, div_eq_mul_inv]
      rw [hinv]
      ring
    exact hc
  rw [hcoshc, hsum]

theorem norm_cosh_le_cosh_re (w : ℂ) : ‖cosh w‖ ≤ Real.cosh |w.re| := by
  rw [Complex.cosh]
  have hdiv : ‖(exp w + exp (-w)) / 2‖ = ‖exp w + exp (-w)‖ / 2 := by
    rw [norm_div, Complex.norm_two]
  rw [hdiv]
  have hexp : ‖exp w‖ + ‖exp (-w)‖ = Real.exp w.re + Real.exp (-w.re) := by
    rw [Complex.norm_exp, Complex.norm_exp, neg_re]
  calc
    ‖exp w + exp (-w)‖ / 2 ≤ (‖exp w‖ + ‖exp (-w)‖) / 2 := by
      gcongr
      exact norm_add_le _ _
    _ = (Real.exp w.re + Real.exp (-w.re)) / 2 := by rw [hexp]
    _ = Real.cosh |w.re| := by
      rw [← Real.cosh_eq, Real.cosh_abs]

/-- On a bounded real part the centered tent decays like `1/T^2` in the height. -/
theorem norm_laplace_tent_height {r : ℝ} (hr : 0 < r) {z : ℂ}
    (hRe : |z.re| ≤ 2) (hIm : 1 ≤ |z.im|) :
    ‖laplace (tent 0 r) z‖ ≤ 2 * (Real.cosh (2 * r) + 1) / (r * |z.im| ^ 2) := by
  have hz : z ≠ 0 := by
    intro h
    have : z.im = 0 := by rw [h]; simp
    have : (1 : ℝ) ≤ 0 := by
      calc
        1 ≤ |z.im| := hIm
        _ = 0 := by rw [this, abs_zero]
    norm_num at this
  rw [laplace_tent_zero hr hz]
  set w : ℂ := z * (r : ℂ)
  have hwre : w.re = r * z.re := by
    simp [w, mul_re, ofReal_re, ofReal_im]
    ring
  have hcosh : ‖cosh w‖ ≤ Real.cosh (2 * r) := by
    have hle : abs (abs w.re) ≤ abs (2 * r) := by
      rw [hwre, abs_abs, abs_mul, abs_of_pos hr]
      rw [abs_of_pos (mul_pos (by norm_num) hr)]
      simpa [mul_comm] using mul_le_mul_of_nonneg_left hRe hr.le
    calc
      ‖cosh w‖ ≤ Real.cosh |w.re| := norm_cosh_le_cosh_re w
      _ ≤ Real.cosh (2 * r) := Real.cosh_le_cosh.mpr hle
  have hnum : ‖2 * (cosh w - 1)‖ ≤ 2 * (Real.cosh (2 * r) + 1) := by
    calc
      ‖2 * (cosh w - 1)‖ = 2 * ‖cosh w - 1‖ := by
        rw [norm_mul, Complex.norm_ofNat]
      _ ≤ 2 * (‖cosh w‖ + ‖(1 : ℂ)‖) := by
        gcongr
        exact norm_sub_le _ _
      _ = 2 * (‖cosh w‖ + 1) := by simp
      _ ≤ 2 * (Real.cosh (2 * r) + 1) := by gcongr
  have hden : ‖(r : ℂ) * z ^ 2‖ = r * ‖z‖ ^ 2 := by
    rw [norm_mul, norm_pow, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hr]
  have him : |z.im| ≤ ‖z‖ := by
    apply abs_le_of_sq_le_sq
    · rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply, pow_two]
      exact le_add_of_nonneg_left (mul_self_nonneg z.re)
    · exact norm_nonneg _
  have himpos : 0 < |z.im| := lt_of_lt_of_le (by norm_num) hIm
  have hsq : |z.im| ^ 2 ≤ ‖z‖ ^ 2 :=
    pow_le_pow_left₀ (abs_nonneg _) him 2
  have hposden : 0 < r * ‖z‖ ^ 2 := mul_pos hr (pow_pos (lt_of_lt_of_le himpos him) 2)
  have hfrac : ‖2 * (cosh w - 1) / ((r : ℂ) * z ^ 2)‖ ≤
      2 * (Real.cosh (2 * r) + 1) / (r * ‖z‖ ^ 2) := by
    rw [norm_div, hden]
    exact div_le_div_of_nonneg_right hnum (le_of_lt hposden)
  have hshrink : 2 * (Real.cosh (2 * r) + 1) / (r * ‖z‖ ^ 2) ≤
      2 * (Real.cosh (2 * r) + 1) / (r * |z.im| ^ 2) := by
    have hnumpos : 0 ≤ 2 * (Real.cosh (2 * r) + 1) := by
      have hc : 0 ≤ Real.cosh (2 * r) := le_of_lt (Real.cosh_pos _)
      linarith
    exact div_le_div_of_nonneg_left hnumpos (mul_pos hr (pow_pos himpos 2))
      (mul_le_mul_of_nonneg_left hsq hr.le)
  exact hfrac.trans hshrink

def horizontalPoint (σ T : ℝ) : ℂ :=
  (σ : ℂ) + (T : ℂ) * I

theorem horizontalPoint_re (σ T : ℝ) : (horizontalPoint σ T).re = σ := by
  simp [horizontalPoint, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem horizontalPoint_im (σ T : ℝ) : (horizontalPoint σ T).im = T := by
  simp [horizontalPoint, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem norm_laplace_horizontal {r : ℝ} (hr : 0 < r) {σ T : ℝ}
    (hσ : -1 ≤ σ) (hσ2 : σ ≤ 2) (hT : 1 ≤ |T|) :
    ‖laplace (tent 0 r) (horizontalPoint σ T)‖ ≤
      2 * (Real.cosh (2 * r) + 1) / (r * |T| ^ 2) := by
  have hle := norm_laplace_tent_height (z := horizontalPoint σ T) hr ?_ ?_
  · rw [horizontalPoint_im] at hle
    exact hle
  · rw [horizontalPoint_re, abs_le]
    constructor <;> linarith
  · rw [horizontalPoint_im]
    exact hT

theorem norm_horizontalIntegral_tent_le {r : ℝ} (hr : 0 < r) {T : ℝ} (hT : 1 ≤ |T|) :
    ‖∫ σ in (-1 : ℝ)..2, laplace (tent 0 r) (horizontalPoint σ T)‖ ≤
      (6 * (Real.cosh (2 * r) + 1) / r) / |T| ^ 2 := by
  refine (intervalIntegral.norm_integral_le_of_norm_le_const
      (C := 2 * (Real.cosh (2 * r) + 1) / (r * |T| ^ 2)) ?_).trans ?_
  · intro σ hσ
    have hmin : min (-1 : ℝ) 2 = -1 := by norm_num
    have hmax : max (-1 : ℝ) 2 = 2 := by norm_num
    rw [uIoc, hmin, hmax, mem_Ioc] at hσ
    exact norm_laplace_horizontal hr hσ.1.le hσ.2 hT
  · have habs : |2 - (-1 : ℝ)| = 3 := by norm_num
    rw [habs, mul_comm]
    have hr0 : r ≠ 0 := ne_of_gt hr
    have hTabs : |T| ≠ 0 := by linarith
    have :
        3 * (2 * (Real.cosh (2 * r) + 1) / (r * |T| ^ 2)) =
          (6 * (Real.cosh (2 * r) + 1) / r) / |T| ^ 2 := by
      field_simp [hr0, hTabs]
      norm_num
    exact le_of_eq this

/-- The integral of the centered tent across `σ ∈ [-1, 2]` tends to `0` as `T → +∞`. -/
theorem tendsto_horizontalIntegral_tent {r : ℝ} (hr : 0 < r) :
    Tendsto (fun T : ℝ => ∫ σ in (-1 : ℝ)..2, laplace (tent 0 r) (horizontalPoint σ T))
      atTop (𝓝 0) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  set K : ℝ := 6 * (Real.cosh (2 * r) + 1) / r
  have hK : 0 ≤ K := by
    have hc : 0 ≤ Real.cosh (2 * r) := le_of_lt (Real.cosh_pos _)
    positivity
  refine ⟨max 1 (K / ε + 1), fun T hT => ?_⟩
  have hT1 : 1 ≤ T := le_trans (le_max_left _ _) hT
  have hT0 : 0 ≤ T := le_trans (by norm_num) hT1
  have habs : 1 ≤ |T| := by rwa [abs_of_nonneg hT0]
  have hle := norm_horizontalIntegral_tent_le hr habs
  have hden : |T| ^ 2 = T ^ 2 := by rw [abs_of_nonneg hT0]
  rw [hden] at hle
  rw [dist_zero_right]
  have hsq : T ≤ T ^ 2 := by
    calc
      T = T * 1 := by ring
      _ ≤ T * T := mul_le_mul_of_nonneg_left hT1 hT0
      _ = T ^ 2 := by ring
  have hdiv : K / T ^ 2 ≤ K / T :=
    div_le_div_of_nonneg_left hK (by linarith) hsq
  have hTε : K / ε < T := by
    have hbig : K / ε + 1 ≤ T := le_trans (le_max_right _ _) hT
    linarith
  have hsmall : K / T < ε := by
    rw [div_lt_iff₀ (by linarith : (0 : ℝ) < T)]
    have hmul : K < T * ε := (div_lt_iff₀ hε).mp hTε
    simpa [mul_comm] using hmul
  have hKT : K / T ^ 2 < ε := lt_of_le_of_lt hdiv hsmall
  exact lt_of_le_of_lt (by simpa [K] using hle) hKT

/-- The tent times a density of size at most `B` is still `O(B / |T|²)` across the segment. -/
theorem norm_horizontalProduct_le {r B : ℝ} (hr : 0 < r) {T : ℝ}
    (hT : 1 ≤ |T|) {L : ℝ → ℂ} (hL : ∀ σ ∈ Icc (-1 : ℝ) 2, ‖L σ‖ ≤ B) :
    ‖∫ σ in (-1 : ℝ)..2, laplace (tent 0 r) (horizontalPoint σ T) * L σ‖ ≤
      ((6 * (Real.cosh (2 * r) + 1) / r) * B) / |T| ^ 2 := by
  refine (intervalIntegral.norm_integral_le_of_norm_le_const
      (C := (2 * (Real.cosh (2 * r) + 1) / (r * |T| ^ 2)) * B) ?_).trans ?_
  · intro σ hσ
    have hmin : min (-1 : ℝ) 2 = -1 := by norm_num
    have hmax : max (-1 : ℝ) 2 = 2 := by norm_num
    rw [uIoc, hmin, hmax, mem_Ioc] at hσ
    have hσI : σ ∈ Icc (-1 : ℝ) 2 := ⟨hσ.1.le, hσ.2⟩
    have hΦ := norm_laplace_horizontal hr hσI.1 hσI.2 hT
    have hnonneg : 0 ≤ 2 * (Real.cosh (2 * r) + 1) / (r * |T| ^ 2) := by positivity
    exact (norm_mul_le _ _).trans <|
      mul_le_mul hΦ (hL σ hσI) (norm_nonneg _) hnonneg
  · have habs : |2 - (-1 : ℝ)| = 3 := by norm_num
    rw [habs, mul_comm]
    have hr0 : r ≠ 0 := ne_of_gt hr
    have hTabs : |T| ≠ 0 := by linarith
    have :
        3 * ((2 * (Real.cosh (2 * r) + 1) / (r * |T| ^ 2)) * B) =
          ((6 * (Real.cosh (2 * r) + 1) / r) * B) / |T| ^ 2 := by
      field_simp [hr0, hTabs]
      ring
    exact le_of_eq this

/-- If the second factor grows at most linearly, the product integral tends to `0`. -/
theorem tendsto_horizontalProduct_linear {r C : ℝ} (hr : 0 < r) (hC : 0 ≤ C)
    {L : ℝ → ℝ → ℂ}
    (hL : ∀ T : ℝ, 1 ≤ |T| → ∀ σ ∈ Icc (-1 : ℝ) 2, ‖L T σ‖ ≤ C * |T|) :
    Tendsto (fun T : ℝ => ∫ σ in (-1 : ℝ)..2,
        laplace (tent 0 r) (horizontalPoint σ T) * L T σ) atTop (𝓝 0) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  set D : ℝ := (6 * (Real.cosh (2 * r) + 1) / r) * C
  have hD : 0 ≤ D := by
    have hc : 0 ≤ Real.cosh (2 * r) := le_of_lt (Real.cosh_pos _)
    positivity
  refine ⟨max 1 (D / ε + 1), fun T hT => ?_⟩
  have hT1 : 1 ≤ T := le_trans (le_max_left _ _) hT
  have hT0 : 0 ≤ T := le_trans (by norm_num) hT1
  have habs : 1 ≤ |T| := by rwa [abs_of_nonneg hT0]
  have hle := norm_horizontalProduct_le hr habs (hL T habs)
  have hden : |T| ^ 2 = T ^ 2 := by rw [abs_of_nonneg hT0]
  have hlin : |T| = T := abs_of_nonneg hT0
  rw [hden, hlin] at hle
  rw [dist_zero_right]
  have :
      (6 * (Real.cosh (2 * r) + 1) / r) * (C * T) / T ^ 2 = D / T := by
    have hTne : T ≠ 0 := by linarith
    have hr0 : r ≠ 0 := ne_of_gt hr
    have hD : D = 6 * (Real.cosh (2 * r) + 1) / r * C := rfl
    rw [hD]
    field_simp [hTne, hr0]
  rw [this] at hle
  have hTε : D / ε < T := by
    have hbig : D / ε + 1 ≤ T := le_trans (le_max_right _ _) hT
    linarith
  have hsmall : D / T < ε := by
    rw [div_lt_iff₀ (by linarith : (0 : ℝ) < T)]
    have hmul : D < T * ε := (div_lt_iff₀ hε).mp hTε
    simpa [mul_comm] using hmul
  exact lt_of_le_of_lt hle hsmall

#print axioms Rebuild.HorizontalVanish.tendsto_horizontalIntegral_tent
#print axioms Rebuild.HorizontalVanish.tendsto_horizontalProduct_linear

end Rebuild.HorizontalVanish

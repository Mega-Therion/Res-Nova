import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Analysis.Convolution
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Measure.Lebesgue.Integral
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# Off-line sign of one divisor pair

`u = t - x` sends `∫ g(t - x) exp(z x) dx` to `exp(z t) ∫ g(u) exp(-(z u)) du`.
The map `x ↦ t - x` preserves Lebesgue measure, so the sign from `dx = -du` cancels.
-/

open Convolution MeasureTheory Complex
open scoped BigOperators

namespace Rebuild.OffLineSign

theorem laplace_shift (t : ℝ) (z : ℂ) {g : ℝ → ℝ}
    (hg : Integrable fun u => (g u : ℂ) * exp (-(z * (u : ℂ)))) :
    ∫ x, (g (t - x) : ℂ) * exp (z * (x : ℂ)) =
      exp (z * (t : ℂ)) * ∫ u, (g u : ℂ) * exp (-(z * (u : ℂ))) := by
  let φ : ℝ → ℝ := fun x => t - x
  let f : ℝ → ℂ := fun u => (g u : ℂ) * exp (z * ((t - u : ℝ) : ℂ))
  have hφ : Measure.map φ volume = volume := by
    have hcomp : φ = (fun y : ℝ => y + t) ∘ fun x => -x := by
      funext x
      simp [φ, sub_eq_add_neg, add_comm]
    rw [hcomp, ← Measure.map_map (measurable_add_const t) measurable_neg,
      Measure.map_neg_eq_self (volume : Measure ℝ), map_add_right_eq_self]
  have hf : Integrable f := by
    have heq : f = fun u => exp (z * (t : ℂ)) * ((g u : ℂ) * exp (-(z * (u : ℂ)))) := by
      funext u
      simp only [f]
      have hsub : ((t - u : ℝ) : ℂ) = (t : ℂ) - (u : ℂ) := by simp
      rw [hsub, mul_sub, exp_sub, exp_neg]
      ring
    rw [heq]
    exact hg.fun_smul (exp (z * (t : ℂ)))
  have hfmap : AEStronglyMeasurable f (Measure.map φ volume) := by
    rw [hφ]
    exact hf.aestronglyMeasurable
  have hpull : ∫ x, f (φ x) = ∫ u, f u := by
    calc
      ∫ x, f (φ x) = ∫ u, f u ∂Measure.map φ volume :=
        (integral_map (measurable_const.sub measurable_id).aemeasurable hfmap).symm
      _ = ∫ u, f u := by rw [hφ]
  have hleft : ∀ x, f (φ x) = (g (t - x) : ℂ) * exp (z * (x : ℂ)) := by
    intro x
    simp only [f, φ]
    have : ((t - (t - x) : ℝ) : ℂ) = (x : ℂ) := by simp
    rw [this]
  have hL : ∫ x, (g (t - x) : ℂ) * exp (z * (x : ℂ)) = ∫ x, f (φ x) :=
    integral_congr_ae <| Filter.Eventually.of_forall fun x => (hleft x).symm
  rw [hL, hpull]
  have hfactor : ∀ u, f u = exp (z * (t : ℂ)) * ((g u : ℂ) * exp (-(z * (u : ℂ)))) := by
    intro u
    simp only [f]
    have hsub : ((t - u : ℝ) : ℂ) = (t : ℂ) - (u : ℂ) := by simp
    rw [hsub, mul_sub, exp_sub, exp_neg]
    ring
  rw [integral_congr_ae (Filter.Eventually.of_forall hfactor), integral_const_mul]

def reflected (g : ℝ → ℝ) : ℝ → ℝ := fun x => g (-x)

noncomputable def admissibleH (g : ℝ → ℝ) : ℝ → ℝ := g ⋆ reflected g

theorem admissibleH_apply (g : ℝ → ℝ) (x : ℝ) :
    admissibleH g x = ∫ t, g t * g (t - x) := by
  simp [admissibleH, convolution_lsmul, reflected, smul_eq_mul, sub_eq_add_neg]

noncomputable def laplace (g : ℝ → ℝ) (z : ℂ) : ℂ :=
  ∫ u, (g u : ℂ) * exp (z * (u : ℂ))

noncomputable def weilAmplitude (h : ℝ → ℝ) (s : ℂ) : ℂ :=
  ∫ x, (h x : ℂ) * exp ((s - 1 / 2) * (x : ℂ))

noncomputable def divisorSideSum (φ : ℂ → ℂ) (zeros : Finset ℂ) (order : ℂ → ℕ) : ℂ :=
  ∑ ρ ∈ zeros, (order ρ : ℂ) * φ ρ

theorem laplace_admissible {g : ℝ → ℝ} (hc : Continuous g) (hs : HasCompactSupport g) (z : ℂ) :
    weilAmplitude (admissibleH g) (z + 1 / 2) =
      laplace g z * laplace g (-z) := by
  have hint : Integrable fun u => (g u : ℂ) * exp (-(z * (u : ℂ))) := by
    have hcont : Continuous fun u => (g u : ℂ) * exp (-(z * (u : ℂ))) := by fun_prop
    refine hcont.integrable_of_hasCompactSupport ?_
    refine HasCompactSupport.of_support_subset_isCompact hs.isCompact ?_
    intro u hu
    have hgu : g u ≠ 0 := by
      intro h0
      simp [Function.mem_support, h0] at hu
    exact subset_tsupport g (by simpa [Function.mem_support] using hgu)
  have hH : Integrable (fun p : ℝ × ℝ =>
      (g p.1 : ℂ) * (g (p.1 - p.2) : ℂ) * exp (z * (p.2 : ℂ))) := by
    have hcont : Continuous (fun p : ℝ × ℝ =>
        (g p.1 : ℂ) * (g (p.1 - p.2) : ℂ) * exp (z * (p.2 : ℂ))) := by fun_prop
    refine hcont.integrable_of_hasCompactSupport ?_
    let K : Set (ℝ × ℝ) := (fun q : ℝ × ℝ => (q.1, q.1 - q.2)) '' (tsupport g ×ˢ tsupport g)
    have hK : IsCompact K := (hs.isCompact.prod hs.isCompact).image (by fun_prop)
    refine HasCompactSupport.of_support_subset_isCompact hK ?_
    intro p hp
    by_contra hout
    have hg1 : g p.1 ≠ 0 := by
      intro h0
      simp [Function.mem_support, h0] at hp
    have hg2 : g (p.1 - p.2) ≠ 0 := by
      intro h0
      simp [Function.mem_support, h0] at hp
    apply hout
    exact ⟨(p.1, p.1 - p.2),
      ⟨subset_tsupport g (by simpa [Function.mem_support] using hg1),
        subset_tsupport g (by simpa [Function.mem_support] using hg2)⟩, by simp⟩
  unfold weilAmplitude laplace
  have hpt : ∀ x, (admissibleH g x : ℂ) * exp (z * (x : ℂ)) =
      ∫ t, (g t : ℂ) * (g (t - x) : ℂ) * exp (z * (x : ℂ)) := by
    intro x
    rw [admissibleH_apply]
    have hcast :=
      (integral_ofReal (𝕜 := ℂ) (μ := (volume : Measure ℝ))
        (f := fun t : ℝ => g t * g (t - x))).symm
    have hcast' :
        Complex.ofReal (∫ t : ℝ, g t * g (t - x)) =
          ∫ t : ℝ, Complex.ofReal (g t * g (t - x)) := hcast
    rw [hcast']
    have hsplit : ∀ t, ((g t * g (t - x) : ℝ) : ℂ) = (g t : ℂ) * (g (t - x) : ℂ) := by
      intro t
      simp
    rw [integral_congr_ae (Filter.Eventually.of_forall hsplit)]
    rw [← integral_mul_const (exp (z * (x : ℂ))) (fun t => (g t : ℂ) * (g (t - x) : ℂ))]
  have hsub : ((z + 1 / 2) - 1 / 2 : ℂ) = z := by ring
  simp_rw [hsub]
  rw [integral_congr_ae (Filter.Eventually.of_forall hpt)]
  have hHprod : Integrable
      (Function.uncurry fun x t => (g t : ℂ) * (g (t - x) : ℂ) * exp (z * (x : ℂ)))
      ((volume : Measure ℝ).prod (volume : Measure ℝ)) := by
    have hswapf :
        (fun p : ℝ × ℝ => (g p.1 : ℂ) * (g (p.1 - p.2) : ℂ) * exp (z * (p.2 : ℂ))) ∘ Prod.swap =
          Function.uncurry fun x t => (g t : ℂ) * (g (t - x) : ℂ) * exp (z * (x : ℂ)) := by
      funext p
      rfl
    simpa [hswapf] using hH.swap
  rw [integral_integral_swap hHprod]
  have hinner : ∀ t, ∫ x, (g t : ℂ) * (g (t - x) : ℂ) * exp (z * (x : ℂ)) =
      ((g t : ℂ) * exp (z * (t : ℂ))) * ∫ u, (g u : ℂ) * exp (-(z * (u : ℂ))) := by
    intro t
    calc
      ∫ x, (g t : ℂ) * (g (t - x) : ℂ) * exp (z * (x : ℂ))
          = (g t : ℂ) * ∫ x, (g (t - x) : ℂ) * exp (z * (x : ℂ)) := by
            rw [← integral_const_mul]
            refine integral_congr_ae <| Filter.Eventually.of_forall fun x => ?_
            ring
      _ = (g t : ℂ) * (exp (z * (t : ℂ)) * ∫ u, (g u : ℂ) * exp (-(z * (u : ℂ)))) := by
            rw [laplace_shift t z hint]
      _ = ((g t : ℂ) * exp (z * (t : ℂ))) * ∫ u, (g u : ℂ) * exp (-(z * (u : ℂ))) := by
            ring
  rw [integral_congr_ae (Filter.Eventually.of_forall hinner), integral_mul_const]
  refine congrArg (fun w => (∫ t, (g t : ℂ) * exp (z * (t : ℂ))) * w) ?_
  refine integral_congr_ae <| Filter.Eventually.of_forall fun u => ?_
  ring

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

theorem laplace_translate (t : ℝ) (z : ℂ) {g : ℝ → ℝ}
    (hg : Integrable fun u => (g u : ℂ) * exp (z * (u : ℂ))) :
    ∫ x, (g (x - t) : ℂ) * exp (z * (x : ℂ)) =
      exp (z * (t : ℂ)) * ∫ u, (g u : ℂ) * exp (z * (u : ℂ)) := by
  let φ : ℝ → ℝ := fun x => x - t
  let f : ℝ → ℂ := fun u => (g u : ℂ) * exp (z * ((u + t : ℝ) : ℂ))
  have hφ : Measure.map φ volume = volume := by
    simpa [φ, sub_eq_add_neg] using
      (map_add_right_eq_self (μ := (volume : Measure ℝ)) (-t))
  have hf : Integrable f := by
    have heq : f = fun u => exp (z * (t : ℂ)) * ((g u : ℂ) * exp (z * (u : ℂ))) := by
      funext u
      simp only [f]
      have hadd : ((u + t : ℝ) : ℂ) = (u : ℂ) + (t : ℂ) := by simp
      rw [hadd, mul_add, exp_add]
      ring
    rw [heq]
    exact hg.fun_smul (exp (z * (t : ℂ)))
  have hfmap : AEStronglyMeasurable f (Measure.map φ volume) := by
    rw [hφ]
    exact hf.aestronglyMeasurable
  have hpull : ∫ x, f (φ x) = ∫ u, f u := by
    calc
      ∫ x, f (φ x) = ∫ u, f u ∂Measure.map φ volume :=
        (integral_map (measurable_id.sub measurable_const).aemeasurable hfmap).symm
      _ = ∫ u, f u := by rw [hφ]
  have hleft : ∀ x, f (φ x) = (g (x - t) : ℂ) * exp (z * (x : ℂ)) := by
    intro x
    simp only [f, φ]
    have : ((x - t + t : ℝ) : ℂ) = (x : ℂ) := by simp
    rw [this]
  have hL : ∫ x, (g (x - t) : ℂ) * exp (z * (x : ℂ)) = ∫ x, f (φ x) :=
    integral_congr_ae <| Filter.Eventually.of_forall fun x => (hleft x).symm
  rw [hL, hpull]
  have hfactor : ∀ u, f u = exp (z * (t : ℂ)) * ((g u : ℂ) * exp (z * (u : ℂ))) := by
    intro u
    simp only [f]
    have hadd : ((u + t : ℝ) : ℂ) = (u : ℂ) + (t : ℂ) := by simp
    rw [hadd, mul_add, exp_add]
    ring
  rw [integral_congr_ae (Filter.Eventually.of_forall hfactor), integral_const_mul]

theorem tent_sub_center (c r : ℝ) (x : ℝ) : tent c r x = tent 0 r (x - c) := by
  simp [tent, sub_zero]

theorem integrable_tent_exp {c r : ℝ} (hr : 0 < r) (z : ℂ) :
    Integrable fun x => ((tent c r x : ℝ) : ℂ) * exp (z * (x : ℂ)) := by
  have hcont : Continuous fun x => ((tent c r x : ℝ) : ℂ) * exp (z * (x : ℂ)) :=
    (Complex.continuous_ofReal.comp (continuous_tent c r)).mul (by fun_prop)
  refine hcont.integrable_of_hasCompactSupport ?_
  refine HasCompactSupport.of_support_subset_isCompact
      (hasCompactSupport_tent (c := c) hr).isCompact ?_
  intro u hu
  exact subset_tsupport (tent c r) (by simpa [Function.mem_support] using hu)

theorem laplace_tent_center {c r : ℝ} (hr : 0 < r) (z : ℂ) :
    laplace (tent c r) z = exp (z * (c : ℂ)) * laplace (tent 0 r) z := by
  have hg : Integrable fun u => ((tent 0 r u : ℝ) : ℂ) * exp (z * (u : ℂ)) :=
    integrable_tent_exp hr z
  unfold laplace
  simp_rw [tent_sub_center c r]
  exact laplace_translate c z hg

noncomputable def signedTent (δ r : ℝ) : ℝ → ℝ := fun x => tent δ r x - tent (-δ) r x

theorem continuous_signedTent (δ r : ℝ) : Continuous (signedTent δ r) := by
  unfold signedTent
  exact (continuous_tent _ _).sub (continuous_tent _ _)

theorem hasCompactSupport_signedTent {δ r : ℝ} (hr : 0 < r) :
    HasCompactSupport (signedTent δ r) := by
  unfold signedTent
  exact (hasCompactSupport_tent hr).sub (hasCompactSupport_tent hr)

theorem laplace_signedTent {δ r : ℝ} (hr : 0 < r) (z : ℂ) :
    laplace (signedTent δ r) z =
      (exp (z * (δ : ℂ)) - exp (-(z * (δ : ℂ)))) * laplace (tent 0 r) z := by
  unfold laplace signedTent
  have hsub : ∫ x, (((tent δ r x - tent (-δ) r x : ℝ) : ℂ) * exp (z * (x : ℂ))) =
      laplace (tent δ r) z - laplace (tent (-δ) r) z := by
    unfold laplace
    have hint1 : Integrable fun x => ((tent δ r x : ℝ) : ℂ) * exp (z * (x : ℂ)) :=
      integrable_tent_exp hr z
    have hint2 : Integrable fun x => ((tent (-δ) r x : ℝ) : ℂ) * exp (z * (x : ℂ)) :=
      integrable_tent_exp hr z
    rw [← integral_sub hint1 hint2]
    refine integral_congr_ae <| Filter.Eventually.of_forall fun x => ?_
    have hcast : ((tent δ r x - tent (-δ) r x : ℝ) : ℂ) * exp (z * (x : ℂ)) =
        (tent δ r x : ℂ) * exp (z * (x : ℂ)) - (tent (-δ) r x : ℂ) * exp (z * (x : ℂ)) := by
      rw [Complex.ofReal_sub, sub_mul]
    simpa using hcast
  rw [hsub, laplace_tent_center (c := δ) hr z, laplace_tent_center (c := -δ) hr z]
  have hexp : exp (z * ((-δ : ℝ) : ℂ)) = exp (-(z * (δ : ℂ))) := by
    rw [show ((-δ : ℝ) : ℂ) = -(δ : ℂ) by norm_cast, mul_neg]
  rw [hexp]
  unfold laplace
  ring

theorem laplace_tent_even {r : ℝ} (hr : 0 < r) {z : ℂ} (hz : z ≠ 0) :
    laplace (tent 0 r) (-z) = laplace (tent 0 r) z := by
  rw [laplace_tent_zero hr hz, laplace_tent_zero hr (neg_ne_zero.mpr hz)]
  have hcosh : cosh ((-z) * (r : ℂ)) = cosh (z * (r : ℂ)) := by
    rw [neg_mul, cosh_neg]
  have hsq : (-z) ^ 2 = z ^ 2 := by ring
  rw [hcosh, hsq]

/-- Separation that makes `sinh (δ z)` real: `1` on the real axis, `π / |Im z|` off it. -/
noncomputable def pairSep (z : ℂ) : ℝ :=
  if z.im = 0 then 1 else Real.pi / |z.im|

theorem pairSep_pos {z : ℂ} : 0 < pairSep z := by
  unfold pairSep
  split_ifs with him
  · norm_num
  · exact div_pos Real.pi_pos (abs_pos.mpr him)

theorem sinh_pairSep_real {z : ℂ} (_hzre : z.re ≠ 0) :
    sinh ((pairSep z : ℂ) * z) = -↑(Real.sinh (pairSep z * z.re)) ∨
      sinh ((pairSep z : ℂ) * z) = ↑(Real.sinh (pairSep z * z.re)) := by
  by_cases him : z.im = 0
  · right
    have hz : z = ↑z.re := by
      apply Complex.ext
      · simp
      · simpa using him
    rw [pairSep, if_pos him, hz]
    simp [ofReal_sinh]
  · left
    have hδ : pairSep z = Real.pi / |z.im| := by simp [pairSep, him]
    have hsplit : (pairSep z : ℂ) * z = ↑(pairSep z * z.re) + ↑(pairSep z * z.im) * I := by
      have hzsp : z = ↑z.re + ↑z.im * I := by
        apply Complex.ext <;> simp
      rw [hzsp]
      apply Complex.ext <;> simp [Complex.ofReal_mul]
    rw [hsplit, sinh_add, cosh_mul_I, sinh_mul_I]
    have hang : pairSep z * z.im = Real.pi ∨ pairSep z * z.im = -Real.pi := by
      rw [hδ]
      by_cases hpos : 0 ≤ z.im
      · left
        have himpos : 0 < z.im := lt_of_le_of_ne hpos (Ne.symm him)
        rw [abs_of_nonneg hpos]
        field_simp [himpos.ne']
      · right
        have himneg : z.im < 0 := lt_of_not_ge hpos
        rw [abs_of_neg himneg]
        field_simp [himneg.ne]
    rcases hang with hang | hang
    · rw [hang, ← ofReal_cos, ← ofReal_sin, ← ofReal_sinh, ← ofReal_cosh,
        Real.cos_pi, Real.sin_pi]
      rw [show (↑(-1 : ℝ) : ℂ) = -1 by norm_cast, mul_neg_one]
      simp
    · rw [hang, ← ofReal_cos, ← ofReal_sin, ← ofReal_sinh, ← ofReal_cosh,
        Real.cos_neg, Real.sin_neg, Real.cos_pi, Real.sin_pi]
      rw [show (↑(-1 : ℝ) : ℂ) = -1 by norm_cast, mul_neg_one]
      simp

theorem sinh_pairSep_sq {z : ℂ} (hzre : z.re ≠ 0) :
    sinh ((pairSep z : ℂ) * z) ^ 2 = ↑(Real.sinh (pairSep z * z.re) ^ 2) := by
  rcases sinh_pairSep_real hzre with h | h
  · rw [h, neg_sq, ← Complex.ofReal_pow]
  · rw [h, ← Complex.ofReal_pow]

theorem sinh_pairSep_ne_zero {z : ℂ} (hzre : z.re ≠ 0) :
    Real.sinh (pairSep z * z.re) ≠ 0 := by
  intro h0
  have harg : pairSep z * z.re = 0 := Real.sinh_eq_zero.mp h0
  exact hzre ((mul_eq_zero.mp harg).resolve_left pairSep_pos.ne')

theorem exp_tail3 {w : ℂ} (hw : ‖w‖ ≤ 1) :
    ‖exp w - (1 + w + w ^ 2 / 2)‖ ≤ ‖w‖ ^ 3 * (2 / 9) := by
  have h := exp_bound hw (n := 3) (by decide)
  simp [Finset.sum_range_succ, Nat.factorial, Nat.succ_eq_add_one] at h
  norm_num at h
  exact h

/-- For `‖w‖ ≤ 1/2`, `2 (cosh w - 1) / w ^ 2` is within `2/9` of `1`. -/
theorem norm_cosh_shape {w : ℂ} (hw : ‖w‖ ≤ 1 / 2) (hw0 : w ≠ 0) :
    ‖2 * (cosh w - 1) / w ^ 2 - 1‖ ≤ 2 / 9 := by
  have hw1 : ‖w‖ ≤ 1 := hw.trans (by norm_num)
  have hpos := exp_tail3 hw1
  have hneg := exp_tail3 (show ‖-w‖ ≤ 1 by simpa using hw1)
  have hsum : ‖(exp w - (1 + w + w ^ 2 / 2)) + (exp (-w) - (1 + -w + w ^ 2 / 2))‖ ≤
      (4 / 9) * ‖w‖ ^ 3 := by
    have hn : ‖-w‖ ^ 3 = ‖w‖ ^ 3 := by simp
    calc
      ‖(exp w - (1 + w + w ^ 2 / 2)) + (exp (-w) - (1 + -w + w ^ 2 / 2))‖
          ≤ ‖exp w - (1 + w + w ^ 2 / 2)‖ + ‖exp (-w) - (1 + -w + w ^ 2 / 2)‖ :=
            norm_add_le _ _
      _ ≤ ‖w‖ ^ 3 * (2 / 9) + ‖w‖ ^ 3 * (2 / 9) :=
            add_le_add hpos (by simpa [hn] using hneg)
      _ = (4 / 9) * ‖w‖ ^ 3 := by ring
  have hident : (exp w - (1 + w + w ^ 2 / 2)) + (exp (-w) - (1 + -w + w ^ 2 / 2)) =
      2 * (cosh w - 1) - w ^ 2 := by
    rw [cosh, exp_neg]
    ring
  rw [hident] at hsum
  have hdiv : ‖(2 * (cosh w - 1) - w ^ 2) / w ^ 2‖ ≤ 2 / 9 := by
    have hwpow : ‖w ^ 2‖ = ‖w‖ ^ 2 := by simp
    have hne : w ^ 2 ≠ 0 := pow_ne_zero 2 hw0
    calc
      ‖(2 * (cosh w - 1) - w ^ 2) / w ^ 2‖ = ‖2 * (cosh w - 1) - w ^ 2‖ / ‖w‖ ^ 2 := by
        rw [norm_div, hwpow]
      _ ≤ ((4 / 9) * ‖w‖ ^ 3) / ‖w‖ ^ 2 :=
            div_le_div_of_nonneg_right hsum (sq_nonneg ‖w‖)
      _ = (4 / 9) * ‖w‖ := by
            have hw0' : ‖w‖ ≠ 0 := norm_ne_zero_iff.mpr hw0
            field_simp [hw0']
      _ ≤ (4 / 9) * (1 / 2) := mul_le_mul_of_nonneg_left hw (by norm_num)
      _ = 2 / 9 := by ring
  have hrewrite : (2 * (cosh w - 1) - w ^ 2) / w ^ 2 = 2 * (cosh w - 1) / w ^ 2 - 1 := by
    field_simp
  rw [hrewrite] at hdiv
  exact hdiv

theorem re_sq_of_near_one {φ : ℂ} (hφ : ‖φ - 1‖ ≤ (2 : ℝ) / 9) :
    (41 : ℝ) / 81 ≤ (φ ^ 2).re := by
  set ε : ℂ := φ - 1
  have hεn : ‖ε‖ ≤ 2 / 9 := by simpa [ε] using hφ
  have hre : (φ ^ 2).re = 1 + 2 * ε.re + (ε ^ 2).re := by
    have hφ' : φ = 1 + ε := by simp [ε]
    rw [hφ']
    have : (1 + ε) ^ 2 = 1 + 2 * ε + ε ^ 2 := by ring
    rw [this, Complex.add_re, Complex.add_re, Complex.one_re]
    have htwo : ((2 : ℂ) * ε).re = 2 * ε.re := by
      rw [Complex.mul_re]
      simp
    rw [htwo]
  have hreε : -(2 * ‖ε‖) ≤ 2 * ε.re := by
    have hneg : -‖ε‖ ≤ ε.re := (abs_le.mp (Complex.abs_re_le_norm ε)).1
    have := mul_le_mul_of_nonneg_left hneg (show (0 : ℝ) ≤ 2 by norm_num)
    simpa [mul_neg] using this
  have hsqre : -‖ε‖ ^ 2 ≤ (ε ^ 2).re := by
    have h := (abs_le.mp (Complex.abs_re_le_norm (ε ^ 2))).1
    simpa [norm_pow] using h
  have hsq : ‖ε‖ ^ 2 ≤ (2 / 9) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) hεn 2
  have hlin : (41 : ℝ) / 81 ≤ 1 - 2 * ‖ε‖ - ‖ε‖ ^ 2 := by
    have h41 : (41 : ℝ) / 81 = 1 - 2 * (2 / 9) - (2 / 9) ^ 2 := by norm_num
    have hmul : 2 * ‖ε‖ ≤ 2 * (2 / 9) := by linarith [hεn]
    linarith [h41, hmul, hsq]
  linarith [hre, hreε, hsqre, hlin]

theorem divisorSideSum_offLine_re_neg {ρ : ℂ} (hρ : ρ.re ≠ 1 / 2) :
    ∃ g : ℝ → ℝ, Continuous g ∧ HasCompactSupport g ∧
      (divisorSideSum (fun s => weilAmplitude (admissibleH g) s) {ρ, 1 - ρ} (fun _ => 1)).re < 0 := by
  let z : ℂ := ρ - 1 / 2
  have hzre : z.re ≠ 0 := by
    intro hz
    apply hρ
    have : z.re = ρ.re - 1 / 2 := by simp [z, Complex.sub_re]
    linarith
  have hz0 : z ≠ 0 := by
    intro hz
    exact hzre (by simp [hz])
  let δ : ℝ := pairSep z
  let r : ℝ := 1 / (2 * (‖z‖ + 1))
  have hr : 0 < r := by
    have hden : 0 < ‖z‖ + 1 := by positivity
    exact div_pos one_pos (mul_pos two_pos hden)
  have hw : ‖(r : ℂ) * z‖ ≤ 1 / 2 := by
    rw [Complex.norm_mul, Complex.norm_real, Real.norm_of_nonneg hr.le]
    have hden : 0 < ‖z‖ + 1 := by positivity
    calc
      r * ‖z‖ = (1 / (2 * (‖z‖ + 1))) * ‖z‖ := rfl
      _ = ‖z‖ / (2 * (‖z‖ + 1)) := by field_simp
      _ ≤ (‖z‖ + 1) / (2 * (‖z‖ + 1)) := by
        gcongr
        exact le_add_of_nonneg_right zero_le_one
      _ = 1 / 2 := by field_simp [hden.ne']
  let g : ℝ → ℝ := signedTent δ r
  refine ⟨g, continuous_signedTent δ r, hasCompactSupport_signedTent hr, ?_⟩
  let φ : ℂ := 2 * (cosh ((r : ℂ) * z) - 1) / (((r : ℂ) * z) ^ 2)
  have hw0 : (r : ℂ) * z ≠ 0 := by
    simp [Complex.ofReal_eq_zero, hr.ne', hz0]
  have hφ : ‖φ - 1‖ ≤ 2 / 9 := by
    simpa [φ] using norm_cosh_shape hw hw0
  have hreφ : (41 : ℝ) / 81 ≤ (φ ^ 2).re := re_sq_of_near_one hφ
  have hL : laplace (tent 0 r) z = (r : ℂ) * φ := by
    rw [laplace_tent_zero hr hz0]
    have hcosh : cosh (z * (r : ℂ)) = cosh ((r : ℂ) * z) := by rw [mul_comm]
    rw [hcosh]
    simp only [φ, div_eq_mul_inv]
    field_simp [hw0]
  have hEvenL : laplace (tent 0 r) (-z) = laplace (tent 0 r) z := laplace_tent_even hr hz0
  have hAmp : weilAmplitude (admissibleH g) (z + 1 / 2) =
      -4 * sinh ((δ : ℂ) * z) ^ 2 * (laplace (tent 0 r) z) ^ 2 := by
    rw [laplace_admissible (continuous_signedTent δ r) (hasCompactSupport_signedTent hr) z,
      laplace_signedTent hr z, laplace_signedTent hr (-z), hEvenL]
    have ha : exp ((-z) * (δ : ℂ)) = exp (-((δ : ℂ) * z)) := by
      congr 1
      ring
    have hb : exp (-((-z) * (δ : ℂ))) = exp ((δ : ℂ) * z) := by
      congr 1
      ring
    rw [ha, hb, sinh]
    ring
  have hS : sinh ((δ : ℂ) * z) ^ 2 = ↑(Real.sinh (δ * z.re) ^ 2) := sinh_pairSep_sq hzre
  have hs0 : Real.sinh (δ * z.re) ≠ 0 := sinh_pairSep_ne_zero hzre
  have hW : weilAmplitude (admissibleH g) (z + 1 / 2) =
      ((-4 * Real.sinh (δ * z.re) ^ 2 * r ^ 2 : ℝ) : ℂ) * φ ^ 2 := by
    rw [hAmp, hS, hL, mul_pow]
    have hrpow : ((r : ℂ) ^ 2) = Complex.ofReal (r ^ 2) := by norm_cast
    have h4 : (-4 : ℂ) = (-4 : ℝ) := by norm_cast
    rw [hrpow, h4, ← Complex.ofReal_mul, ← mul_assoc, ← Complex.ofReal_mul]
  have hneg : (-4 * Real.sinh (δ * z.re) ^ 2 * r ^ 2) * (φ ^ 2).re < 0 := by
    have hspos : 0 < Real.sinh (δ * z.re) ^ 2 := sq_pos_of_ne_zero hs0
    have hrpos : 0 < r ^ 2 := sq_pos_of_pos hr
    have hφpos : 0 < (φ ^ 2).re := lt_of_lt_of_le (by norm_num) hreφ
    have hc : -4 * Real.sinh (δ * z.re) ^ 2 * r ^ 2 < 0 := by
      have hprod : 0 < 4 * (Real.sinh (δ * z.re) ^ 2 * r ^ 2) :=
        mul_pos (by norm_num) (mul_pos hspos hrpos)
      have hneg4 : -4 * Real.sinh (δ * z.re) ^ 2 * r ^ 2 =
          -(4 * (Real.sinh (δ * z.re) ^ 2 * r ^ 2)) := by ring
      rw [hneg4]
      exact neg_lt_zero.mpr hprod
    exact mul_neg_of_neg_of_pos hc hφpos
  have hpair : ρ ≠ 1 - ρ := by
    intro h
    apply hρ
    have hre : ρ.re = (1 - ρ).re := congrArg Complex.re h
    simp [Complex.sub_re, Complex.one_re] at hre
    linarith
  have hsum : divisorSideSum (fun s => weilAmplitude (admissibleH g) s) {ρ, 1 - ρ} (fun _ => 1) =
      2 * weilAmplitude (admissibleH g) (z + 1 / 2) := by
    have hρz : ρ = z + 1 / 2 := by simp [z]
    rw [divisorSideSum, Finset.sum_pair hpair, hρz]
    have hshift : 1 - (z + 1 / 2) = -z + 1 / 2 := by ring
    rw [hshift]
    have hsame : weilAmplitude (admissibleH g) ((-z) + 1 / 2) =
        weilAmplitude (admissibleH g) (z + 1 / 2) := by
      rw [laplace_admissible (continuous_signedTent δ r) (hasCompactSupport_signedTent hr) (-z),
        laplace_admissible (continuous_signedTent δ r) (hasCompactSupport_signedTent hr) z]
      ring
    rw [hsame]
    simp
    ring
  rw [hsum, hW, show (2 : ℂ) = ↑(2 : ℝ) by norm_cast, ← mul_assoc, ← Complex.ofReal_mul,
    re_ofReal_mul]
  have hc2 : 2 * (-4 * Real.sinh (δ * z.re) ^ 2 * r ^ 2) < 0 :=
    mul_neg_of_pos_of_neg (by norm_num) (by
      have hspos : 0 < Real.sinh (δ * z.re) ^ 2 := sq_pos_of_ne_zero hs0
      have hrpos : 0 < r ^ 2 := sq_pos_of_pos hr
      have hprod : 0 < 4 * (Real.sinh (δ * z.re) ^ 2 * r ^ 2) :=
        mul_pos (by norm_num) (mul_pos hspos hrpos)
      have hneg4 : -4 * Real.sinh (δ * z.re) ^ 2 * r ^ 2 =
          -(4 * (Real.sinh (δ * z.re) ^ 2 * r ^ 2)) := by ring
      rw [hneg4]
      exact neg_lt_zero.mpr hprod)
  exact mul_neg_of_neg_of_pos hc2 (lt_of_lt_of_le (by norm_num) hreφ)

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

#print axioms Rebuild.OffLineSign.norm_laplace_tent_height

end Rebuild.OffLineSign


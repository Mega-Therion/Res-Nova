import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.InnerProductSpace.Calculus
import AQUALWeakForm

/-!
# AQUAL first variation: directional derivative of the kinetic density

Companion to `AQUALWeakForm.lean`. The weak residual there is what a stationary point must satisfy; this
module verifies the first half of stationarity: the kinetic density is differentiable in the direction of a
test gradient, with the expected derivative `mu_std (‖p‖ / a0) * ⟪p, q⟫_ℝ`.

What is proved:

* `abs_mu_std_le_one` — `|mu_std x| ≤ 1`, the bound that controls the zero-gradient case.
* `F_std_nonneg`, `F_std_le_sq_div_two` — `0 ≤ F_std x ≤ x²/2` for `x ≥ 0`, by monotonicity on `Ici 0` with
  `F_std′(x) = x·mu_std(x) ∈ [0, x]`.
* `aqualKineticDensity_norm_hasDerivAt` — the exact directional derivative of `W(p + t•q)` at `t = 0`.
  For `p ≠ 0` it is the chain rule through `‖p + t•q‖²` and `√·`; for `p = 0` the difference quotient is
  squeezed by `|W(|t|‖q‖) − W(0)| ≤ (|t|‖q‖)²/2`, so the derivative vanishes, matching `mu_std 0 · ⟪0, q⟫ = 0`.
* `aqual_kinetic_first_variation_integrated` — differentiation under the integral sign via Mathlib's
  `hasDerivAt_integral_of_dominated_loc_of_deriv_le`, with integrability of the unperturbed density and of
  the dominating bound as explicit hypotheses.
* `aqual_first_variation_weakResidual`, `aqualTestAction`, `aqual_stationary_iff_weakSolution` — the
  variation of the full action difference (kinetic + linear source) equals `weakResidual`, so
  stationarity of the action under every admissible test function is *equivalent* to
  `IsWeakAQUALSolution`, under the same explicit continuity/integrability hypotheses.

What is not here: that `gradPhi` is an actual gradient, compact support of the test data (the
integrability bounds are hypotheses, not discharged), existence/uniqueness of weak solutions,
boundary terms, units.
-/

namespace MasterEquation.AQUAL

open MeasureTheory ResNova.MuStdUniqueness
open Set
open scoped InnerProductSpace


/-- `|mu_std x| ≤ 1` for all `x`: `x / √(1 + x²)` is bounded in absolute value by `1`. -/
theorem abs_mu_std_le_one (x : ℝ) : |mu_std x| ≤ 1 := by
  have hs : (0 : ℝ) < Real.sqrt (1 + x ^ 2) :=
    Real.sqrt_pos.2 (by positivity)
  rw [mu_std, abs_div, abs_of_nonneg (Real.sqrt_nonneg _), div_le_one hs]
  exact Real.abs_le_sqrt (by nlinarith [sq_nonneg x])

/-- `mu_std x ≤ 1` for all `x`. -/
theorem mu_std_le_one (x : ℝ) : mu_std x ≤ 1 :=
  le_trans (le_abs_self _) (abs_mu_std_le_one x)

/-- `F_std` is continuous everywhere (it is differentiable everywhere). -/
theorem continuous_F_std : Continuous F_std :=
  continuous_iff_continuousAt.2 fun x => (theorem_A_constitutive x).continuousAt

/-- `mu_std` is continuous everywhere: the denominator `√(1 + x²)` never vanishes. -/
theorem continuous_mu_std : Continuous mu_std := by
  change Continuous fun x : ℝ => x / Real.sqrt (1 + x ^ 2)
  exact continuous_id.div
    (Real.continuous_sqrt.comp (continuous_const.add (continuous_pow 2)))
    (fun x => (Real.sqrt_pos.2 (by positivity : (0 : ℝ) < 1 + x ^ 2)).ne')

/-- `F_std 0 = 0`. -/
theorem F_std_zero : F_std 0 = 0 := by
  simp [F_std, Real.arsinh_zero]

/-- `0 ≤ F_std x` for `0 ≤ x`: `F_std` starts at `0` and has non-negative derivative on `x ≥ 0`. -/
theorem F_std_nonneg {x : ℝ} (hx : 0 ≤ x) : 0 ≤ F_std x := by
  have hmono : MonotoneOn F_std (Ici (0 : ℝ)) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici (0 : ℝ))
    · exact continuous_F_std.continuousOn
    · intro y _
      exact (theorem_A_constitutive y).differentiableAt.differentiableWithinAt
    · intro y hy
      rw [deriv_F_std]
      have hyi : y ∈ Ioi (0 : ℝ) := by rwa [interior_Ici] at hy
      have hy0 : 0 ≤ y := le_of_lt hyi
      exact div_nonneg (sq_nonneg y) (Real.sqrt_nonneg _)
  have := hmono (mem_Ici.2 (le_refl 0)) (mem_Ici.2 hx) hx
  rwa [F_std_zero] at this

/-- `F_std x ≤ x²/2` for `0 ≤ x`: the function `x ↦ x²/2 − F_std x` starts at `0` and is non-decreasing on
`x ≥ 0` because `F_std′(x) = x·mu_std(x) ≤ x`. -/
theorem F_std_le_sq_div_two {x : ℝ} (hx : 0 ≤ x) : F_std x ≤ x ^ 2 / 2 := by
  have hmono : MonotoneOn (fun y : ℝ => y ^ 2 / 2 - F_std y) (Ici (0 : ℝ)) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici (0 : ℝ))
    · exact (((continuous_pow 2).div_const 2).sub continuous_F_std).continuousOn
    · intro y _
      exact (((hasDerivAt_pow 2 y).div_const 2).sub (theorem_A_constitutive y)).differentiableAt
        |>.differentiableWithinAt
    · intro y hy
      have hyi : y ∈ Ioi (0 : ℝ) := by rwa [interior_Ici] at hy
      have hy0 : 0 < y := Set.mem_Ioi.1 hyi
      have hd : HasDerivAt (fun y : ℝ => y ^ 2 / 2 - F_std y) (y - F_std_deriv y) y := by
        have hpow : HasDerivAt (fun y : ℝ => y ^ 2 / 2) y y :=
          ((hasDerivAt_pow 2 y).div_const 2).congr_deriv (by
            have e : (2 : ℕ) - 1 = 1 := rfl
            rw [e, pow_one]
            ring)
        exact hpow.sub (F_std_hasDerivAt y)
      rw [hd.deriv, ← x_mul_mu_std]
      have hle := mul_le_mul_of_nonneg_left (mu_std_le_one y) hy0.le
      linarith
  have h0 : (fun y : ℝ => y ^ 2 / 2 - F_std y) 0 = 0 := by simp [F_std_zero]
  have := hmono (mem_Ici.2 (le_refl 0)) (mem_Ici.2 hx) hx
  rw [h0] at this
  have hle : (0 : ℝ) ≤ x ^ 2 / 2 - F_std x := this
  linarith

/-- `0 ≤ aqualKineticDensity a0 g` for `0 < a0` and `0 ≤ g`. -/
theorem aqualKineticDensity_nonneg {a0 g : ℝ} (ha : 0 < a0) (hg : 0 ≤ g) :
    0 ≤ aqualKineticDensity a0 g := by
  unfold aqualKineticDensity
  exact mul_nonneg (sq_nonneg a0) (F_std_nonneg (div_nonneg hg ha.le))

/-- `aqualKineticDensity a0 0 = 0`. -/
theorem aqualKineticDensity_zero (a0 : ℝ) : aqualKineticDensity a0 0 = 0 := by
  simp [aqualKineticDensity, F_std_zero]

/-- Quadratic bound at the origin: `|aqualKineticDensity a0 g − aqualKineticDensity a0 0| ≤ g²/2` for
`0 ≤ g`. This is what makes the directional derivative vanish at a zero gradient. -/
theorem aqualKineticDensity_sub_bound {a0 g : ℝ} (ha : 0 < a0) (hg : 0 ≤ g) :
    |aqualKineticDensity a0 g - aqualKineticDensity a0 0| ≤ g ^ 2 / 2 := by
  rw [aqualKineticDensity_zero, sub_zero]
  have hg' : 0 ≤ g / a0 := div_nonneg hg ha.le
  have hF := F_std_le_sq_div_two hg'
  rw [abs_of_nonneg (aqualKineticDensity_nonneg ha hg)]
  unfold aqualKineticDensity
  calc a0 ^ 2 * F_std (g / a0) ≤ a0 ^ 2 * ((g / a0) ^ 2 / 2) :=
        mul_le_mul_of_nonneg_left hF (sq_nonneg a0)
    _ = g ^ 2 / 2 := by field_simp

/-- The directional derivative of the AQUAL kinetic density `W(p) = a0² F_std (‖p‖/a0)` at `p` in the
direction `q`: `DW(p)[q] = mu_std (‖p‖/a0) · ⟪p, q⟫`.

* `p ≠ 0`: chain rule `t ↦ ‖p + t•q‖` (via `‖·‖²` and `√·`) followed by `aqualKineticDensity_hasDerivAt`.
* `p = 0`: `‖t•q‖ = |t|‖q‖` and the quadratic bound `aqualKineticDensity_sub_bound` squeeze the
  difference quotient to `0`, which agrees with `mu_std 0 · ⟪0, q⟫ = 0`. -/
theorem aqualKineticDensity_norm_hasDerivAt {n : ℕ} {a0 : ℝ} (ha : 0 < a0)
    (p q : Point n) :
    HasDerivAt (fun t : ℝ => aqualKineticDensity a0 ‖p + t • q‖)
      (mu_std (‖p‖ / a0) * ⟪p, q⟫_ℝ) 0 := by
  by_cases hp : p = 0
  · subst p
    simp only [norm_zero, zero_div, inner_zero_left, mul_zero, zero_add]
    rw [hasDerivAt_iff_tendsto]
    have hbound : ∀ t : ℝ,
        ‖‖t - 0‖⁻¹ * ‖aqualKineticDensity a0 ‖t • q‖
            - aqualKineticDensity a0 ‖(0 : ℝ) • q‖ - (t - 0) • (0 : ℝ)‖‖
          ≤ |t| * (‖q‖ ^ 2 / 2) := by
      intro t
      have hsq : ∀ s : ℝ, ‖s • q‖ = |s| * ‖q‖ := fun s => by
        rw [norm_smul, Real.norm_eq_abs]
      by_cases ht : t = 0
      · simp [ht, aqualKineticDensity_zero]
      · have ht' : 0 < |t| := abs_pos.2 ht
        have h : |aqualKineticDensity a0 (|t| * ‖q‖)| ≤ (|t| * ‖q‖) ^ 2 / 2 := by
          simpa [aqualKineticDensity_zero] using
            aqualKineticDensity_sub_bound ha (g := |t| * ‖q‖)
              (mul_nonneg ht'.le (norm_nonneg _))
        have hnn : 0 ≤ ‖t - 0‖⁻¹ * ‖aqualKineticDensity a0 ‖t • q‖
            - aqualKineticDensity a0 ‖(0 : ℝ) • q‖ - (t - 0) • (0 : ℝ)‖ :=
          mul_nonneg (inv_nonneg.2 (norm_nonneg _)) (by
            rw [smul_zero, sub_zero]
            exact norm_nonneg _)
        rw [Real.norm_eq_abs, abs_of_nonneg hnn]
        simp only [smul_zero, sub_zero, Real.norm_eq_abs, hsq, abs_zero, zero_mul,
          aqualKineticDensity_zero]
        calc |t|⁻¹ * |aqualKineticDensity a0 (|t| * ‖q‖)|
            ≤ |t|⁻¹ * ((|t| * ‖q‖) ^ 2 / 2) :=
              mul_le_mul_of_nonneg_left h (inv_nonneg.2 ht'.le)
          _ = |t| * (‖q‖ ^ 2 / 2) := by field_simp
    exact squeeze_zero_norm hbound (by
      have h : Filter.Tendsto (fun t : ℝ => ‖t‖) (nhds 0) (nhds 0) := by
        simpa using (continuous_norm.tendsto (0 : ℝ))
      simpa [Real.norm_eq_abs] using h.mul_const (‖q‖ ^ 2 / 2))
  · have haff : HasDerivAt (fun t : ℝ => p + t • q) q 0 := by
      rw [hasDerivAt_iff_tendsto]
      have he : (fun t : ℝ =>
          ‖t - 0‖⁻¹ * ‖p + t • q - (p + (0 : ℝ) • q) - (t - 0) • q‖) = fun _ => 0 := by
        funext t
        simp only [zero_smul, add_zero, sub_zero]
        rw [show p + t • q - p - t • q = (0 : Point n) by abel, norm_zero, mul_zero]
      rw [he]
      exact tendsto_const_nhds
    have h2 : HasDerivAt (fun t : ℝ => ‖p + t • q‖ ^ 2) (2 * ⟪p, q⟫_ℝ) 0 := by
      have h := haff.norm_sq
      simpa using h
    have hp' : ‖p‖ ≠ 0 := norm_ne_zero_iff.2 hp
    have hn : HasDerivAt (fun t : ℝ => ‖p + t • q‖) (⟪p, q⟫_ℝ / ‖p‖) 0 := by
      have hsqrt := h2.sqrt (by simpa using pow_ne_zero 2 hp')
      rw [Real.sqrt_sq (norm_nonneg _)] at hsqrt
      have hfn : (fun t : ℝ => √(‖p + t • q‖ ^ 2)) = fun t => ‖p + t • q‖ := by
        funext t; exact Real.sqrt_sq (norm_nonneg _)
      rw [hfn] at hsqrt
      exact hsqrt.congr_deriv (by
        rw [show ‖p + (0 : ℝ) • q‖ = ‖p‖ by simp]
        field_simp)
    have hnormp : ‖p + (0 : ℝ) • q‖ = ‖p‖ := by simp
    have hW := (aqualKineticDensity_hasDerivAt ha.ne' ‖p + (0 : ℝ) • q‖).comp 0 hn
    rw [hnormp] at hW
    have hW' : HasDerivAt (fun t : ℝ => aqualKineticDensity a0 ‖p + t • q‖)
        ((‖p‖ * mu_std (‖p‖ / a0)) * (⟪p, q⟫_ℝ / ‖p‖)) 0 := hW
    exact hW'.congr_deriv (by field_simp [hp'])

/-- First variation of the integrated AQUAL kinetic term: under explicit integrability of the unperturbed
density and of the dominating bound `(‖gradPhi‖ + ‖gradV‖)·‖gradV‖`, differentiation passes under the
integral at `t = 0`, yielding `∫ mu_std (‖gradPhi‖/a0) ⟪gradPhi, gradV⟫`.

The bound is the locally uniform derivative estimate `|mu_std · ⟪p + t•q, q⟫| ≤ ‖p + t•q‖ ‖q‖ ≤
(‖p‖ + ‖q‖)‖q‖` on `|t| < 1`; its integrability (e.g. because `gradV` has compact support and both
gradients are bounded there) is the caller's hypothesis, not an assumption on the conclusion. -/
theorem aqual_kinetic_first_variation_integrated {n : ℕ} (a0 : ℝ) (ha : 0 < a0)
    {μ : Measure (Point n)} [SFinite μ]
    (gPhi gv : Point n → Point n)
    (hgPhi : Continuous gPhi) (hgv : Continuous gv)
    (hF_int : Integrable (fun x => aqualKineticDensity a0 ‖gPhi x‖) μ)
    (hb_int : Integrable (fun x => (‖gPhi x‖ + ‖gv x‖) * ‖gv x‖) μ) :
    Integrable (fun x => mu_std (‖gPhi x‖ / a0) * ⟪gPhi x, gv x⟫_ℝ) μ ∧
      HasDerivAt (fun t : ℝ => ∫ x, aqualKineticDensity a0 ‖gPhi x + t • gv x‖ ∂μ)
        (∫ x, mu_std (‖gPhi x‖ / a0) * ⟪gPhi x, gv x⟫_ℝ ∂μ) 0 := by
  have hWcont : Continuous (aqualKineticDensity a0) := by
    unfold aqualKineticDensity
    exact continuous_const.mul (continuous_F_std.comp (continuous_id.div_const a0))
  have hFt_cont : ∀ t : ℝ,
      Continuous (fun a => aqualKineticDensity a0 ‖gPhi a + t • gv a‖) := fun t =>
    hWcont.comp ((hgPhi.add (hgv.const_smul t)).norm)
  have hmu : ∀ t : ℝ, Continuous (fun a => mu_std (‖gPhi a + t • gv a‖ / a0)) := fun t =>
    continuous_mu_std.comp (((hgPhi.add (hgv.const_smul t)).norm).div_const a0)
  have hinner : ∀ t : ℝ, Continuous (fun a => ⟪gPhi a + t • gv a, gv a⟫_ℝ) := fun t =>
    Continuous.inner (hgPhi.add (hgv.const_smul t)) hgv
  have hdiff0 : ∀ (a : Point n) (x : ℝ),
      HasDerivAt (fun t => aqualKineticDensity a0 ‖gPhi a + t • gv a‖)
        (mu_std (‖gPhi a + x • gv a‖ / a0) * ⟪gPhi a + x • gv a, gv a⟫_ℝ) x := by
    intro a x
    have h := aqualKineticDensity_norm_hasDerivAt ha (gPhi a + x • gv a) (gv a)
    have hshift : HasDerivAt (fun t : ℝ => t - x) 1 x := by
      simpa using (hasDerivAt_id x).sub_const x
    have h' : HasDerivAt (fun u : ℝ => aqualKineticDensity a0 ‖gPhi a + x • gv a + u • gv a‖)
        (mu_std (‖gPhi a + x • gv a‖ / a0) * ⟪gPhi a + x • gv a, gv a⟫_ℝ) (x - x) := by
      simpa using h
    have hcomp : HasDerivAt
        ((fun u : ℝ => aqualKineticDensity a0 ‖gPhi a + x • gv a + u • gv a‖) ∘
          (fun t : ℝ => t - x))
        ((mu_std (‖gPhi a + x • gv a‖ / a0) * ⟪gPhi a + x • gv a, gv a⟫_ℝ) * 1) x := by
      apply HasDerivAt.comp
      · exact h'
      · exact hshift
    have hf : (fun u : ℝ => aqualKineticDensity a0 ‖gPhi a + x • gv a + u • gv a‖) ∘
        (fun t : ℝ => t - x)
        = fun t : ℝ => aqualKineticDensity a0 ‖gPhi a + t • gv a‖ := by
      funext t
      simp only [Function.comp_apply]
      have heq : gPhi a + x • gv a + (t - x) • gv a = gPhi a + t • gv a := by
        rw [add_assoc, ← add_smul, show x + (t - x) = t by ring]
      rw [heq]
    rw [← hf]
    exact hcomp.congr_deriv (mul_one _)
  have hbound' : ∀ (a : Point n), ∀ x ∈ Metric.ball (0 : ℝ) 1,
      ‖mu_std (‖gPhi a + x • gv a‖ / a0) * ⟪gPhi a + x • gv a, gv a⟫_ℝ‖
        ≤ (‖gPhi a‖ + ‖gv a‖) * ‖gv a‖ := by
    intro a x hx
    have hx1 : |x| < 1 := by simpa [Metric.mem_ball, Real.dist_eq] using hx
    have hnormp : ‖gPhi a + x • gv a‖ ≤ ‖gPhi a‖ + ‖gv a‖ := by
      calc ‖gPhi a + x • gv a‖ ≤ ‖gPhi a‖ + ‖x • gv a‖ := norm_add_le _ _
        _ = ‖gPhi a‖ + |x| * ‖gv a‖ := by rw [norm_smul, Real.norm_eq_abs]
        _ ≤ ‖gPhi a‖ + ‖gv a‖ := by
            have h := mul_le_of_le_one_left (norm_nonneg (gv a)) hx1.le
            linarith
    rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
    calc |mu_std (‖gPhi a + x • gv a‖ / a0)| * |⟪gPhi a + x • gv a, gv a⟫_ℝ|
        ≤ 1 * (‖gPhi a + x • gv a‖ * ‖gv a‖) :=
          mul_le_mul (abs_mu_std_le_one _) (abs_real_inner_le_norm _ _) (abs_nonneg _)
            zero_le_one
      _ = ‖gPhi a + x • gv a‖ * ‖gv a‖ := by ring
      _ ≤ (‖gPhi a‖ + ‖gv a‖) * ‖gv a‖ := mul_le_mul_of_nonneg_right hnormp (norm_nonneg _)
  have key := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (s := Metric.ball (0 : ℝ) 1)
    (F := fun t a => aqualKineticDensity a0 ‖gPhi a + t • gv a‖)
    (F' := fun t a => mu_std (‖gPhi a + t • gv a‖ / a0) * ⟪gPhi a + t • gv a, gv a⟫_ℝ)
    (bound := fun a => (‖gPhi a‖ + ‖gv a‖) * ‖gv a‖)
    (Metric.ball_mem_nhds (0 : ℝ) one_pos)
    (Filter.Eventually.of_forall (fun t => (hFt_cont t).aestronglyMeasurable))
    (by simpa using hF_int)
    (((hmu 0).mul (hinner 0)).aestronglyMeasurable)
    (Filter.Eventually.of_forall hbound')
    hb_int
    (Filter.Eventually.of_forall (fun a x _ => hdiff0 a x))
  exact ⟨by simpa using key.1, by simpa using key.2⟩

/-- First variation of the AQUAL action difference `S(t) = ∫ W‖∇Φ + t·∇v‖ + t·4πG∫ρv`:
at `t = 0` the derivative is the weak residual `∫ ⟪J(∇Φ), ∇v⟫ + 4πG∫ρv`. -/
theorem aqual_first_variation_weakResidual {n : ℕ} (Ω : Set (Point n)) (a0 G : ℝ) (ha : 0 < a0)
    (gPhi : Point n → Point n) (rhoMass : Point n → ℝ) (v : TestData n)
    (hgPhi : Continuous gPhi) (hgv : Continuous v.gradient)
    (hF_int : Integrable (fun x => aqualKineticDensity a0 ‖gPhi x‖) (volume.restrict Ω))
    (hb_int : Integrable (fun x => (‖gPhi x‖ + ‖v.gradient x‖) * ‖v.gradient x‖)
      (volume.restrict Ω))
    (_hsrc_int : Integrable (fun x => rhoMass x * v.value x) (volume.restrict Ω)) :
    HasDerivAt (fun t : ℝ =>
        (∫ x, aqualKineticDensity a0 ‖gPhi x + t • v.gradient x‖ ∂(volume.restrict Ω))
          + t * ((4 * Real.pi * G) * (∫ x, rhoMass x * v.value x ∂(volume.restrict Ω))))
      (weakResidual Ω a0 G gPhi rhoMass v) 0 := by
  have hkin := (aqual_kinetic_first_variation_integrated a0 ha gPhi v.gradient
      hgPhi hgv hF_int hb_int).2
  have hsrc : HasDerivAt (fun t : ℝ =>
      t * ((4 * Real.pi * G) * (∫ x, rhoMass x * v.value x ∂(volume.restrict Ω))))
      ((4 * Real.pi * G) * (∫ x, rhoMass x * v.value x ∂(volume.restrict Ω))) 0 :=
    (show HasDerivAt (fun t : ℝ =>
        t * ((4 * Real.pi * G) * (∫ x, rhoMass x * v.value x ∂(volume.restrict Ω))))
        (1 * ((4 * Real.pi * G) * (∫ x, rhoMass x * v.value x ∂(volume.restrict Ω)))) 0
      from (hasDerivAt_id (0 : ℝ)).mul_const _).congr_deriv (one_mul _)
  refine (hkin.add hsrc).congr_deriv ?_
  rw [weakResidual]
  congr 1
  apply MeasureTheory.integral_congr_ae
  filter_upwards with x
  rw [aqualFlux, real_inner_smul_left]

/-- The one-parameter action difference through a test function `v`: the integrated kinetic
density along `∇Φ + t • ∇v` plus the linear source term `t · 4πG ∫ρ v`. -/
noncomputable def aqualTestAction {n : ℕ} (Ω : Set (Point n)) (a0 G : ℝ)
    (gPhi : Point n → Point n) (rhoMass : Point n → ℝ) (v : TestData n) : ℝ → ℝ :=
  fun t => (∫ x, aqualKineticDensity a0 ‖gPhi x + t • v.gradient x‖ ∂(volume.restrict Ω))
    + t * ((4 * Real.pi * G) * (∫ x, rhoMass x * v.value x ∂(volume.restrict Ω)))

/-- Stationarity of `aqualTestAction` at `t = 0` for every admissible test function is exactly
the weak AQUAL solution: the derivative is `weakResidual`, and uniqueness forces it to vanish. -/
theorem aqual_stationary_iff_weakSolution {n : ℕ} (Ω : Set (Point n)) (a0 G : ℝ)
    (ha : 0 < a0) (hG : 0 < G)
    (gPhi : Point n → Point n) (rhoMass : Point n → ℝ)
    (hgPhi : Continuous gPhi)
    (hF_int : Integrable (fun x => aqualKineticDensity a0 ‖gPhi x‖) (volume.restrict Ω))
    (hadm : ∀ v : TestData n, v.admissibleOn Ω →
      Continuous v.gradient ∧
        Integrable (fun x => (‖gPhi x‖ + ‖v.gradient x‖) * ‖v.gradient x‖)
          (volume.restrict Ω) ∧
        Integrable (fun x => rhoMass x * v.value x) (volume.restrict Ω)) :
    (∀ v : TestData n, v.admissibleOn Ω →
        HasDerivAt (aqualTestAction Ω a0 G gPhi rhoMass v) 0 0)
      ↔ IsWeakAQUALSolution Ω a0 G gPhi rhoMass := by
  constructor
  · intro hstat
    refine ⟨ha, hG, fun v hadmv => ?_⟩
    obtain ⟨hgv, hb_int, hsrc_int⟩ := hadm v hadmv
    have h1 := aqual_first_variation_weakResidual Ω a0 G ha gPhi rhoMass v
      hgPhi hgv hF_int hb_int hsrc_int
    have hres : weakResidual Ω a0 G gPhi rhoMass v = 0 :=
      HasDerivAt.unique h1 (hstat v hadmv)
    have hFi := (aqual_kinetic_first_variation_integrated a0 ha gPhi v.gradient
      hgPhi hgv hF_int hb_int).1
    refine ⟨?_, hsrc_int, hres⟩
    exact hFi.congr (ae_of_all _ fun x => by
      unfold aqualFlux
      dsimp only
      rw [real_inner_smul_left])
  · intro hsol v hadmv
    obtain ⟨hgv, hb_int, hsrc_int⟩ := hadm v hadmv
    have h1 := aqual_first_variation_weakResidual Ω a0 G ha gPhi rhoMass v
      hgPhi hgv hF_int hb_int hsrc_int
    exact h1.congr_deriv (hsol.2.2 v hadmv).2.2


/-!
## G.O.D./AQUAL band pullback and local response coefficients

The physical identification of the chiral coordinate with mu_std(g/a0) remains
conditional. The results below prove the algebraic pullback and a conservative
ellipticity enclosure for the local flux-Jacobian eigenvalues only.
-/
namespace GODAQUALBandPullback

open ResNova.MuStdUniqueness
noncomputable section

def chiralBandKappa : ℝ := Real.sqrt (91 / 100)
def accelerationBandUpper : ℝ := Real.sqrt 91 / 3
def muStdLogSlope (x : ℝ) : ℝ := x * deriv mu_std x / mu_std x

theorem mu_std_deriv_explicit (x : ℝ) :
    deriv mu_std x = 1 / Real.sqrt (1 + x ^ 2) ^ 3 := by
  have hquot :=
    (hasDerivAt_id x).div (hasDerivAt_sqrt_one_add_sq x) (sqrt_one_add_sq_ne x)
  have hsq := sq_sqrt_one_add_sq x
  have hvalue :
      (1 * Real.sqrt (1 + x ^ 2) -
        x * (x / Real.sqrt (1 + x ^ 2))) / Real.sqrt (1 + x ^ 2) ^ 2 =
      1 / Real.sqrt (1 + x ^ 2) ^ 3 := by
    field_simp [sqrt_one_add_sq_ne x]
    rw [hsq]
    ring
  have h := hquot.congr_deriv hvalue
  exact h.deriv

theorem mu_std_log_slope_exact (x : ℝ) (hx : 0 < x) :
    muStdLogSlope x = 1 / (1 + x ^ 2) := by
  unfold muStdLogSlope
  rw [mu_std_deriv_explicit]
  unfold mu_std
  have hsquare := sq_sqrt_one_add_sq x
  field_simp [hx.ne', sqrt_one_add_sq_ne x]
  rw [hsquare]

theorem mu_std_at_unit :
    mu_std 1 = 1 / Real.sqrt 2 := by
  unfold mu_std
  norm_num

theorem chiralBandKappa_sq :
    chiralBandKappa ^ 2 = 91 / 100 := by
  unfold chiralBandKappa
  rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 91 / 100)]

theorem mu_std_at_band_upper :
    mu_std accelerationBandUpper = chiralBandKappa := by
  have hsqrt91 : (Real.sqrt 91) ^ 2 = 91 :=
    Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 91)
  have hrad :
      1 + (Real.sqrt 91 / 3) ^ 2 = (10 / 3 : ℝ) ^ 2 := by
    rw [div_pow, hsqrt91]
    norm_num
  have hroot :
      Real.sqrt (1 + (Real.sqrt 91 / 3) ^ 2) = (10 / 3 : ℝ) := by
    rw [hrad, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 10 / 3)]
  have hk : chiralBandKappa = Real.sqrt 91 / 10 := by
    unfold chiralBandKappa
    rw [show (91 / 100 : ℝ) = (Real.sqrt 91 / 10) ^ 2 by
      rw [div_pow, hsqrt91]; norm_num, Real.sqrt_sq (by positivity)]
  unfold mu_std accelerationBandUpper
  rw [hroot, hk]
  field_simp

def aqualTransverseEigenvalue (x : ℝ) : ℝ := mu_std x
def aqualParallelEigenvalue (x : ℝ) : ℝ :=
  mu_std x * (1 + 1 / (1 + x ^ 2))

lemma mu_std_bounds_on_unit_ray {x : ℝ} (hx : 1 ≤ x) :
    0 < mu_std x ∧ mu_std x ≤ 1 := by
  have hs : 0 < Real.sqrt (1 + x ^ 2) := sqrt_one_add_sq_pos x
  have hxpos : 0 < x := lt_of_lt_of_le zero_lt_one hx
  have habs : |mu_std x| ≤ 1 := by
    rw [mu_std, abs_div, abs_of_nonneg (Real.sqrt_nonneg _), div_le_one hs]
    exact Real.abs_le_sqrt (by nlinarith [sq_nonneg x])
  constructor
  · unfold mu_std
    positivity
  · exact le_trans (le_abs_self _) habs

lemma mu_std_lower_on_unit_ray {x : ℝ} (hx : 1 ≤ x) :
    1 / Real.sqrt 2 ≤ mu_std x := by
  have hx2 : 1 ≤ x ^ 2 := by nlinarith
  have hmu2 : mu_std x ^ 2 = x ^ 2 / (1 + x ^ 2) := by
    unfold mu_std
    rw [div_pow, sq_sqrt_one_add_sq]
  have hden : 0 < 1 + x ^ 2 := by positivity
  have hfrac : 1 / 2 ≤ x ^ 2 / (1 + x ^ 2) := by
    rw [le_div_iff₀ hden]
    nlinarith
  have htarget2 : (1 / Real.sqrt 2) ^ 2 = 1 / 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have htargetpos : 0 < 1 / Real.sqrt 2 := by positivity
  have hmupos : 0 < mu_std x := (mu_std_bounds_on_unit_ray hx).1
  by_contra hnot
  have hlt : mu_std x < 1 / Real.sqrt 2 := lt_of_not_ge hnot
  have hprod : 0 < (1 / Real.sqrt 2 - mu_std x) *
      (1 / Real.sqrt 2 + mu_std x) :=
    mul_pos (sub_pos.mpr hlt) (add_pos htargetpos hmupos)
  rw [show (1 / Real.sqrt 2 - mu_std x) *
      (1 / Real.sqrt 2 + mu_std x) =
      (1 / Real.sqrt 2) ^ 2 - mu_std x ^ 2 by ring] at hprod
  nlinarith [hmu2]

theorem aqual_eigenvalues_uniformly_elliptic {x : ℝ} (hx : 1 ≤ x) :
    (1 / Real.sqrt 2 ≤ aqualTransverseEigenvalue x ∧
      aqualTransverseEigenvalue x ≤ 3 / 2) ∧
    (1 / Real.sqrt 2 ≤ aqualParallelEigenvalue x ∧
      aqualParallelEigenvalue x ≤ 3 / 2) := by
  have hmu := mu_std_bounds_on_unit_ray hx
  have hmulower := mu_std_lower_on_unit_ray hx
  have hden : 0 < 1 + x ^ 2 := by positivity
  have hL0 : 0 ≤ 1 / (1 + x ^ 2) := by positivity
  have hparallel_lower :
      mu_std x ≤ mu_std x * (1 + 1 / (1 + x ^ 2)) := by
    nlinarith [hmu.1, hL0]
  have hparallel_upper :
      mu_std x * (1 + 1 / (1 + x ^ 2)) ≤ 3 / 2 := by
    calc
      mu_std x * (1 + 1 / (1 + x ^ 2))
          ≤ 1 * (1 + 1 / (1 + x ^ 2)) :=
            mul_le_mul_of_nonneg_right hmu.2 (by linarith)
      _ ≤ 1 * (3 / 2) := by
            apply mul_le_mul_of_nonneg_left
            · have hhalf : 1 / (1 + x ^ 2) ≤ 1 / 2 := by
                rw [div_le_iff₀ hden]
                nlinarith
              linarith
            · norm_num
      _ = 3 / 2 := by ring
  constructor
  · constructor
    · exact hmulower
    · exact le_trans hmu.2 (by norm_num)
  · constructor
    · exact le_trans hmulower hparallel_lower
    · exact hparallel_upper

#print axioms mu_std_deriv_explicit
#print axioms mu_std_log_slope_exact
#print axioms mu_std_at_unit
#print axioms mu_std_at_band_upper
#print axioms aqual_eigenvalues_uniformly_elliptic

end
end GODAQUALBandPullback

#print axioms MasterEquation.AQUAL.abs_mu_std_le_one
#print axioms MasterEquation.AQUAL.mu_std_le_one
#print axioms MasterEquation.AQUAL.continuous_F_std
#print axioms MasterEquation.AQUAL.continuous_mu_std
#print axioms MasterEquation.AQUAL.F_std_zero
#print axioms MasterEquation.AQUAL.F_std_nonneg
#print axioms MasterEquation.AQUAL.F_std_le_sq_div_two
#print axioms MasterEquation.AQUAL.aqualKineticDensity_nonneg
#print axioms MasterEquation.AQUAL.aqualKineticDensity_zero
#print axioms MasterEquation.AQUAL.aqualKineticDensity_sub_bound
#print axioms MasterEquation.AQUAL.aqualKineticDensity_norm_hasDerivAt
#print axioms MasterEquation.AQUAL.aqual_kinetic_first_variation_integrated
#print axioms MasterEquation.AQUAL.aqual_first_variation_weakResidual
#print axioms MasterEquation.AQUAL.aqualTestAction
#print axioms MasterEquation.AQUAL.aqual_stationary_iff_weakSolution

end MasterEquation.AQUAL

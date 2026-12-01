import Mathlib.Analysis.Calculus.ContDiff.Convolution
import Mathlib.Analysis.Calculus.Deriv.Support
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Convolution
import Mathlib.Analysis.Fourier.Convolution
import Mathlib.Analysis.Fourier.FourierTransformDeriv
import Mathlib.Analysis.Fourier.RiemannLebesgueLemma
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.MeasureTheory.Function.LocallyIntegrable

/-!
# Admissible test functions

For a real test function `g`, the reflected function is `g̃(x) = g(-x)`, and the
candidate Weil test function is the convolution `h = g ⋆ g̃`.

A continuous compactly supported `g` makes `h` continuous, compactly supported,
and integrable, with `h(x) = ∫ g(t) g(t - x) dt`.

Mathlib's Fourier transform `𝓕`, given by `∫ exp(-2 π i v ξ) f(v) dv`, sends the
complex lift of `h` to `|𝓕 g(ξ)|²`. The same integral in a complex frequency is
entire, so it continues to every horizontal strip, and it agrees with `𝓕` on
the real line. On each horizontal line the extension tends to `0` at infinity.
If `f` is smooth and compactly supported, the same line decays faster than
`|t| ^ (-n)` for every `n`. The transform is not the
cutoff `fourierHat`. The square identity is stated on the real line.
-/

open Convolution Filter MeasureTheory FourierTransform ComplexConjugate Real

namespace Rebuild.Admissible

/-- `g̃(x) = g(-x)`. -/
def reflected (g : ℝ → ℝ) : ℝ → ℝ :=
  fun x => g (-x)

theorem reflected_apply (g : ℝ → ℝ) (x : ℝ) : reflected g x = g (-x) := rfl

theorem continuous_reflected {g : ℝ → ℝ} (hc : Continuous g) : Continuous (reflected g) :=
  hc.comp continuous_neg

theorem reflected_reflected (g : ℝ → ℝ) : reflected (reflected g) = g := by
  funext x
  simp [reflected]

theorem reflected_eq_self_of_even {g : ℝ → ℝ} (he : ∀ x, g (-x) = g x) :
    reflected g = g := by
  funext x
  simpa [reflected] using he x

/-- `h = g ⋆ g̃`, with Mathlib's real convolution. -/
noncomputable def admissibleH (g : ℝ → ℝ) : ℝ → ℝ :=
  g ⋆ reflected g

theorem admissibleH_apply (g : ℝ → ℝ) (x : ℝ) :
    admissibleH g x = ∫ t, g t * g (t - x) := by
  simp [admissibleH, convolution_lsmul, reflected, smul_eq_mul, sub_eq_add_neg]

theorem hasCompactSupport_reflected {g : ℝ → ℝ} (h : HasCompactSupport g) :
    HasCompactSupport (reflected g) := by
  have hg : reflected g = g ∘ Neg.neg := by
    funext x
    rfl
  rw [hg]
  exact h.comp_isClosedEmbedding (Homeomorph.neg ℝ).isClosedEmbedding

theorem continuous_admissibleH {g : ℝ → ℝ} (hc : Continuous g) (hs : HasCompactSupport g) :
    Continuous (admissibleH g) :=
  (hasCompactSupport_reflected hs).continuous_convolution_right (ContinuousLinearMap.lsmul ℝ ℝ)
    hc.locallyIntegrable (continuous_reflected hc)

theorem hasCompactSupport_admissibleH {g : ℝ → ℝ} (hs : HasCompactSupport g) :
    HasCompactSupport (admissibleH g) :=
  hs.convolution (ContinuousLinearMap.lsmul ℝ ℝ) (hasCompactSupport_reflected hs)

theorem integrable_admissibleH {g : ℝ → ℝ} (hc : Continuous g) (hs : HasCompactSupport g) :
    Integrable (admissibleH g) :=
  (continuous_admissibleH hc hs).integrable_of_hasCompactSupport (hasCompactSupport_admissibleH hs)

/-- Complex lift of a real function. -/
noncomputable def complexLift (g : ℝ → ℝ) : ℝ → ℂ :=
  fun x => (g x : ℂ)

theorem continuous_complexLift {g : ℝ → ℝ} (hc : Continuous g) : Continuous (complexLift g) :=
  Complex.continuous_ofReal.comp hc

theorem fourier_complexLift_reflected (g : ℝ → ℝ) (ξ : ℝ) :
    𝓕 (complexLift (reflected g)) ξ = 𝓕 (complexLift g) (-ξ) := by
  have hfun : complexLift (reflected g) = fun x => complexLift g (-x) := by
    funext x
    simp [complexLift, reflected]
  rw [hfun]
  have hinv : 𝓕⁻ (complexLift g) = 𝓕 (fun x => complexLift g (-x)) :=
    fourierInv_eq_fourier_comp_neg (complexLift g)
  rw [← fourierInv_eq_fourier_neg (complexLift g) ξ]
  exact (congrFun hinv ξ).symm

theorem fourier_complexLift_conj (g : ℝ → ℝ) (ξ : ℝ) :
    conj (𝓕 (complexLift g) ξ) = 𝓕 (complexLift g) (-ξ) := by
  rw [fourier_real_eq_integral_exp_smul, fourier_real_eq_integral_exp_smul, ← integral_conj]
  refine integral_congr_ae <| Filter.Eventually.of_forall fun v => ?_
  simp only [complexLift, smul_eq_mul, map_mul, Complex.conj_ofReal]
  congr 1
  rw [← Complex.exp_conj]
  apply congrArg Complex.exp
  have hθ : ((-2 : ℝ) * π * v * -ξ) = -((-2) * π * v * ξ) := by ring
  rw [hθ, Complex.ofReal_neg, map_mul, Complex.conj_ofReal, Complex.conj_I]
  simp [mul_neg]

/-- Mathlib's Fourier transform of `h = g ⋆ g̃` is `|𝓕 g|²`. This is not `fourierHat`. -/
theorem fourier_admissibleH_eq_normSq {g : ℝ → ℝ} (hc : Continuous g) (hs : HasCompactSupport g)
    (ξ : ℝ) :
    𝓕 (complexLift (admissibleH g)) ξ =
      (Complex.normSq (𝓕 (complexLift g) ξ) : ℂ) := by
  have hpt : complexLift (admissibleH g) =
      complexLift g ⋆[ContinuousLinearMap.mul ℂ ℂ] complexLift (reflected g) := by
    funext x
    unfold complexLift
    rw [admissibleH_apply, convolution_mul]
    simp only [reflected, sub_eq_add_neg]
    rw [← integral_complex_ofReal]
    refine integral_congr_ae <| Filter.Eventually.of_forall fun t => ?_
    dsimp
    rw [← Complex.ofReal_mul]
    congr 1
    ring_nf
  rw [hpt]
  have hg : Integrable (complexLift g) :=
    (hc.integrable_of_hasCompactSupport hs).ofReal
  have hgr : Integrable (complexLift (reflected g)) :=
    ((continuous_reflected hc).integrable_of_hasCompactSupport
      (hasCompactSupport_reflected hs)).ofReal
  rw [fourier_mul_convolution_eq hg hgr (continuous_complexLift hc)
    ((continuous_complexLift (continuous_reflected hc))) ξ,
    fourier_complexLift_reflected, ← fourier_complexLift_conj]
  simpa using Complex.mul_conj (𝓕 (complexLift g) ξ)

/-- `exp(-2 π i v z)`, the Fourier phase at a complex frequency. -/
noncomputable def phase (v : ℝ) (z : ℂ) : ℂ :=
  Complex.exp ((↑(-2 * π * v) * Complex.I) * z)

/-- Fourier integral of `f` at a complex frequency. -/
noncomputable def fourierExtension (f : ℝ → ℂ) (z : ℂ) : ℂ :=
  ∫ v, phase v z * f v

theorem fourierExtension_eq_fourier (f : ℝ → ℂ) (ξ : ℝ) :
    fourierExtension f (ξ : ℂ) = 𝓕 f ξ := by
  rw [fourier_real_eq_integral_exp_smul]
  refine integral_congr_ae <| Filter.Eventually.of_forall fun v => ?_
  simp only [phase, smul_eq_mul]
  congr 1
  congr 1
  push_cast
  ring

theorem norm_phase_le {v : ℝ} {z z₀ : ℂ} (hz : ‖z - z₀‖ < 1) :
    ‖phase v z‖ ≤ Real.exp (2 * π * |v| * (|z₀.im| + 1)) := by
  unfold phase
  rw [Complex.norm_exp]
  have hre : ((↑(-2 * π * v) * Complex.I) * z).re = 2 * π * v * z.im := by
    simp [Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
      Complex.I_re, Complex.I_im]
  rw [hre]
  have hsub : |z.im - z₀.im| ≤ ‖z - z₀‖ := by
    simpa [Complex.sub_im] using Complex.abs_im_le_norm (z - z₀)
  have him : |z.im| ≤ |z₀.im| + 1 := by
    have htri : |z.im| ≤ |z₀.im| + |z.im - z₀.im| := by
      simpa [sub_eq_add_neg, add_comm, add_left_comm, add_assoc] using
        abs_add_le z₀.im (z.im - z₀.im)
    linarith [hsub, hz]
  have hmul : v * z.im ≤ |v| * |z.im| := by
    simpa [abs_mul] using le_abs_self (v * z.im)
  have hfin : 2 * π * v * z.im ≤ 2 * π * |v| * (|z₀.im| + 1) := by
    have hπ : 0 ≤ 2 * π := by positivity
    have hstep : v * z.im ≤ |v| * (|z₀.im| + 1) := by
      exact hmul.trans (mul_le_mul_of_nonneg_left him (abs_nonneg v))
    nlinarith
  exact Real.exp_le_exp.mpr hfin

theorem hasDerivAt_phase (v : ℝ) (z : ℂ) :
    HasDerivAt (phase v) ((↑(-2 * π * v) * Complex.I) * phase v z) z := by
  have hmul : HasDerivAt (fun w => (↑(-2 * π * v) * Complex.I) * w)
      (↑(-2 * π * v) * Complex.I) z := by
    simpa using (hasDerivAt_id z).const_mul (↑(-2 * π * v) * Complex.I)
  have hexp := (Complex.hasDerivAt_exp ((↑(-2 * π * v) * Complex.I) * z)).comp z hmul
  unfold phase
  convert hexp using 1
  ring

/-- A continuous compactly supported function has an entire Fourier extension. -/
theorem differentiable_fourierExtension {f : ℝ → ℂ} (hc : Continuous f)
    (hs : HasCompactSupport f) : Differentiable ℂ (fourierExtension f) := by
  intro z₀
  let bound : ℝ → ℝ := fun v =>
    (2 * π * |v|) * Real.exp (2 * π * |v| * (|z₀.im| + 1)) * ‖f v‖
  let F : ℂ → ℝ → ℂ := fun z v => phase v z * f v
  let F' : ℂ → ℝ → ℂ := fun z v => ((↑(-2 * π * v) * Complex.I) * phase v z) * f v
  have hlin : Continuous fun v : ℝ => (↑(-2 * π * v) : ℂ) :=
    Complex.continuous_ofReal.comp (continuous_const_mul (-2 * π))
  have hphase : ∀ z, Continuous (fun v => phase v z) := by
    intro z
    unfold phase
    exact Complex.continuous_exp.comp ((hlin.mul continuous_const).mul continuous_const)
  have hFcont : ∀ z, Continuous (F z) := fun z => (hphase z).mul hc
  have hF'cont : Continuous (F' z₀) := by
    unfold F'
    exact ((hlin.mul continuous_const).mul (hphase z₀)).mul hc
  have hbound_cont : Continuous bound := by
    unfold bound
    exact ((continuous_const.mul (continuous_abs.comp continuous_id)).mul
      (Real.continuous_exp.comp
        ((continuous_const.mul (continuous_abs.comp continuous_id)).mul continuous_const))).mul
      hc.norm
  have hsupport : HasCompactSupport bound := by
    refine hs.mono ?_
    intro v hv
    rw [Function.mem_support] at hv ⊢
    intro hf
    apply hv
    simp [bound, hf]
  have hFsupport : ∀ z, HasCompactSupport (F z) := by
    intro z
    refine hs.mono ?_
    intro v hv
    rw [Function.mem_support] at hv ⊢
    intro hf
    apply hv
    simp [F, hf]
  have hderiv := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (F := F) (F' := F') (bound := bound) (μ := volume) (x₀ := z₀)
    (s := Metric.ball z₀ 1) (Metric.ball_mem_nhds z₀ zero_lt_one)
    (Filter.Eventually.of_forall fun z => (hFcont z).aestronglyMeasurable)
    ((hFcont z₀).integrable_of_hasCompactSupport (hFsupport z₀))
    (hF'cont.aestronglyMeasurable)
    (Filter.Eventually.of_forall fun v => ?_)
    (hbound_cont.integrable_of_hasCompactSupport hsupport)
    (Filter.Eventually.of_forall fun v => ?_)
  · simpa [fourierExtension, F] using hderiv.2.differentiableAt
  · intro z hz
    have hnorm : ‖F' z v‖ = (2 * π * |v|) * ‖phase v z‖ * ‖f v‖ := by
      unfold F'
      rw [norm_mul, norm_mul, Complex.norm_mul, Complex.norm_I, Complex.norm_real, mul_one]
      have habs : |-2 * π * v| = 2 * π * |v| := by
        rw [show (-2) * π * v = -(2 * π * v) by ring, abs_neg, abs_mul, abs_mul,
          abs_of_pos two_pos, abs_of_pos Real.pi_pos]
      rw [Real.norm_eq_abs, habs]
    calc
      ‖F' z v‖ = (2 * π * |v|) * ‖phase v z‖ * ‖f v‖ := hnorm
      _ ≤ (2 * π * |v|) * Real.exp (2 * π * |v| * (|z₀.im| + 1)) * ‖f v‖ := by
        gcongr
        exact norm_phase_le (by simpa [dist_eq_norm] using Metric.mem_ball.mp hz)
  · intro z hz
    simpa [F, F'] using (hasDerivAt_phase v z).mul_const (f v)

/-- The Fourier extension is analytic on every horizontal strip. -/
theorem analyticOnNhd_fourierExtension_strip {f : ℝ → ℂ} (hc : Continuous f)
    (hs : HasCompactSupport f) (δ : ℝ) :
    AnalyticOnNhd ℂ (fourierExtension f) {z | |z.im| < δ} :=
  fun z _ => (differentiable_fourierExtension hc hs).analyticAt z

theorem analyticAt_fourierExtension_admissibleH {g : ℝ → ℝ} (hc : Continuous g)
    (hs : HasCompactSupport g) (z : ℂ) :
    AnalyticAt ℂ (fourierExtension (complexLift (admissibleH g))) z := by
  refine (differentiable_fourierExtension ?_ ?_).analyticAt z
  · exact continuous_complexLift (continuous_admissibleH hc hs)
  · exact (hasCompactSupport_admissibleH hs).comp_left (by simp)

theorem fourierExtension_admissibleH_real {g : ℝ → ℝ} (hc : Continuous g)
    (hs : HasCompactSupport g) (ξ : ℝ) :
    fourierExtension (complexLift (admissibleH g)) (ξ : ℂ) =
      (Complex.normSq (𝓕 (complexLift g) ξ) : ℂ) := by
  rw [fourierExtension_eq_fourier, fourier_admissibleH_eq_normSq hc hs]

/-- The extension on the line `Im = σ` is the real Fourier transform of `e^{2 π σ v} f(v)`. -/
theorem fourierExtension_horizontal (f : ℝ → ℂ) (t σ : ℝ) :
    fourierExtension f ((t : ℂ) + σ * Complex.I) =
      𝓕 (fun v => (Real.exp (2 * π * σ * v) : ℂ) * f v) t := by
  rw [← fourierExtension_eq_fourier]
  refine integral_congr_ae <| Filter.Eventually.of_forall fun v => ?_
  have hphase : phase v ((t : ℂ) + σ * Complex.I) =
      phase v (t : ℂ) * (Real.exp (2 * π * σ * v) : ℂ) := by
    unfold phase
    rw [Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    apply Complex.ext <;>
      simp [Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im,
        Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
    all_goals ring
  dsimp
  rw [hphase]
  ring

/-- On each horizontal line, the extension tends to `0` as `|t| → ∞`. -/
theorem tendsto_fourierExtension_horizontal (f : ℝ → ℂ) (σ : ℝ) :
    Tendsto (fun t : ℝ => fourierExtension f ((t : ℂ) + σ * Complex.I))
      (cocompact ℝ) (nhds 0) := by
  have hfun : (fun t : ℝ => fourierExtension f ((t : ℂ) + σ * Complex.I)) =
      𝓕 (fun v => (Real.exp (2 * π * σ * v) : ℂ) * f v) := by
    funext t
    exact fourierExtension_horizontal f t σ
  rw [hfun]
  exact Real.zero_at_infty_fourier _

theorem tendsto_fourierExtension_admissibleH (g : ℝ → ℝ) (σ : ℝ) :
    Tendsto (fun t : ℝ => fourierExtension (complexLift (admissibleH g))
      ((t : ℂ) + σ * Complex.I)) (cocompact ℝ) (nhds 0) :=
  tendsto_fourierExtension_horizontal _ σ

theorem hasCompactSupport_iteratedDeriv {f : ℝ → ℂ} (hs : HasCompactSupport f) (k : ℕ) :
    HasCompactSupport (iteratedDeriv k f) := by
  induction k with
  | zero => simpa [iteratedDeriv_zero] using hs
  | succ k ih =>
    rw [iteratedDeriv_succ]
    exact ih.deriv

/-- `|t| ^ n` times the Fourier transform is bounded by the `L¹` norm of the `n`th derivative. -/
theorem norm_fourier_mul_pow_le {n : ℕ} {f : ℝ → ℂ} (hf : ContDiff ℝ n f)
    (hs : HasCompactSupport f) (x : ℝ) :
    ‖𝓕 f x‖ * (2 * π * |x|) ^ n ≤ ∫ v, ‖iteratedDeriv n f v‖ := by
  have hInt : ∀ k : ℕ, k ≤ (n : ℕ∞) → Integrable (iteratedDeriv k f) := by
    intro k hk
    exact (hf.continuous_iteratedDeriv k (by exact_mod_cast hk)).integrable_of_hasCompactSupport
      (hasCompactSupport_iteratedDeriv hs k)
  have hEq : 𝓕 (iteratedDeriv n f) x = (2 * π * Complex.I * x) ^ n • 𝓕 f x :=
    congrFun (fourier_iteratedDeriv hf hInt (by simp)) x
  have hL1 : ‖𝓕 (iteratedDeriv n f) x‖ ≤ ∫ v, ‖iteratedDeriv n f v‖ := by
    rw [Real.fourier_eq]
    refine (norm_integral_le_integral_norm _).trans ?_
    refine le_of_eq ?_
    refine integral_congr_ae <| Filter.Eventually.of_forall fun v => ?_
    simp [Circle.norm_smul]
  rw [hEq, norm_smul, norm_pow] at hL1
  have hcoef : ‖(2 * π * Complex.I * (x : ℂ))‖ = 2 * π * |x| := by
    calc
      ‖(2 * π * Complex.I * (x : ℂ))‖
          = ‖(2 : ℂ)‖ * ‖(π : ℂ)‖ * ‖Complex.I‖ * ‖(x : ℂ)‖ := by
            simp only [norm_mul, mul_assoc]
      _ = 2 * π * 1 * |x| := by
            simp only [Complex.norm_ofNat, Complex.norm_real, Complex.norm_I, Real.norm_eq_abs,
              abs_of_pos Real.pi_pos]
      _ = 2 * π * |x| := by ring
  rw [hcoef] at hL1
  simpa [mul_comm] using hL1

theorem norm_fourier_le_div {n : ℕ} {f : ℝ → ℂ} (hf : ContDiff ℝ n f)
    (hs : HasCompactSupport f) {x : ℝ} (hx : x ≠ 0) :
    ‖𝓕 f x‖ ≤ (∫ v, ‖iteratedDeriv n f v‖) / (2 * π * |x|) ^ n := by
  rw [le_div_iff₀ (by positivity)]
  simpa [mul_comm] using norm_fourier_mul_pow_le hf hs x

theorem contDiff_horizontalWeight {n : ℕ∞} (σ : ℝ) :
    ContDiff ℝ n fun v : ℝ => (Real.exp (2 * π * σ * v) : ℂ) := by
  have hmul : ContDiff ℝ n fun v : ℝ => (2 * π * σ) * v :=
    contDiff_const.mul contDiff_id
  exact Complex.ofRealCLM.contDiff.comp (Real.contDiff_exp.comp hmul)

theorem hasCompactSupport_horizontalWeight {σ : ℝ} {f : ℝ → ℂ} (hs : HasCompactSupport f) :
    HasCompactSupport fun v => (Real.exp (2 * π * σ * v) : ℂ) * f v := by
  change HasCompactSupport ((fun v => (Real.exp (2 * π * σ * v) : ℂ)) * f)
  exact hs.mul_left

/-- On the line `Im = σ`, a smooth compactly supported function decays faster than every power. -/
theorem norm_fourierExtension_horizontal_le {f : ℝ → ℂ} (hf : ContDiff ℝ (⊤ : ℕ∞) f)
    (hs : HasCompactSupport f) (n : ℕ) (σ t : ℝ) :
    ‖fourierExtension f ((t : ℂ) + σ * Complex.I)‖ * (2 * π * |t|) ^ n ≤
      ∫ v, ‖iteratedDeriv n (fun v => (Real.exp (2 * π * σ * v) : ℂ) * f v) v‖ := by
  rw [fourierExtension_horizontal]
  have hw : ContDiff ℝ n (fun v : ℝ => (Real.exp (2 * π * σ * v) : ℂ)) :=
    contDiff_horizontalWeight σ
  have hf' : ContDiff ℝ n f := (contDiff_infty.mp hf) n
  exact norm_fourier_mul_pow_le (hw.mul hf') (hasCompactSupport_horizontalWeight hs) t

theorem contDiff_reflected {n : ℕ∞} {g : ℝ → ℝ} (hg : ContDiff ℝ n g) :
    ContDiff ℝ n (reflected g) :=
  hg.comp contDiff_neg

theorem contDiff_admissibleH {n : ℕ∞} {g : ℝ → ℝ} (hg : ContDiff ℝ n g)
    (hs : HasCompactSupport g) : ContDiff ℝ n (admissibleH g) :=
  (hasCompactSupport_reflected hs).contDiff_convolution_right (ContinuousLinearMap.lsmul ℝ ℝ)
    hg.continuous.locallyIntegrable (contDiff_reflected hg)

theorem contDiff_complexLift {n : ℕ∞} {g : ℝ → ℝ} (hg : ContDiff ℝ n g) :
    ContDiff ℝ n (complexLift g) :=
  Complex.ofRealCLM.contDiff.comp hg

theorem norm_fourierExtension_admissibleH_le {n : ℕ} {g : ℝ → ℝ} (hg : ContDiff ℝ (⊤ : ℕ∞) g)
    (hs : HasCompactSupport g) (σ t : ℝ) :
    ‖fourierExtension (complexLift (admissibleH g)) ((t : ℂ) + σ * Complex.I)‖ *
        (2 * π * |t|) ^ n ≤
      ∫ v, ‖iteratedDeriv n
        (fun v => (Real.exp (2 * π * σ * v) : ℂ) * complexLift (admissibleH g) v) v‖ := by
  refine norm_fourierExtension_horizontal_le ?_ ?_ n σ t
  · rw [contDiff_infty]
    intro k
    exact contDiff_complexLift (contDiff_admissibleH ((contDiff_infty.mp hg) k) hs)
  · exact (hasCompactSupport_admissibleH hs).comp_left (by simp)

end Rebuild.Admissible

#print axioms Rebuild.Admissible.continuous_reflected
#print axioms Rebuild.Admissible.continuous_admissibleH
#print axioms Rebuild.Admissible.integrable_admissibleH
#print axioms Rebuild.Admissible.hasCompactSupport_admissibleH
#print axioms Rebuild.Admissible.fourier_admissibleH_eq_normSq
#print axioms Rebuild.Admissible.analyticOnNhd_fourierExtension_strip
#print axioms Rebuild.Admissible.fourierExtension_admissibleH_real
#print axioms Rebuild.Admissible.tendsto_fourierExtension_admissibleH
#print axioms Rebuild.Admissible.norm_fourierExtension_horizontal_le
#print axioms Rebuild.Admissible.norm_fourierExtension_admissibleH_le

import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Complex.Convex
import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.Convex.Deriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
import Mathlib.Analysis.SpecialFunctions.Gamma.BohrMollerup
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.ZetaValues
import Mathlib.Topology.Algebra.InfiniteSum.ENNReal
import Mathlib.Topology.Algebra.InfiniteSum.NatInt

/-!
# Digamma on `Re = 2`, and what that gives the left edge

Mathlib has no Stirling series for `Γ`. It does have convexity of `log Γ` on the
positive reals, `H_n - log n → γ`, and the identity theorem. From those,

`ψ(s) = -γ + ∑_{n=0}^∞ (1/(n+1) - 1/(n+s))` for `Re s > 1`,

and therefore `‖ψ(2+it)‖ ≤ |γ| + (π²/6) √(1+t²)`. This is linear in `|t|`. It is
not an `O(log|t|)` bound.

On `|t| ≥ 1` the same estimate, plus the three recurrence corrections, bounds
digamma on `Re = -1`. Fed the differentiated functional equation already proved
in `FunctionalLogDeriv.lean`, the left edge of `ζ′/ζ` is then at most the von
Mangoldt series at `2`, plus `|log(2π)|`, plus this linear digamma bound, plus
`3`, plus the constant trigonometric term. The bare vertical integral of an
`O(|t|)` integrand over an interval of length `T` still grows. The horizontal
piece inside the strip, the residues, the prime side, and `P4_iff_RH` are not
reached.
-/

open Complex LSeries ArithmeticFunction intervalIntegral MeasureTheory Set Metric Filter
open scoped LSeries.notation ArithmeticFunction Real Topology

namespace Rebuild.DigammaReTwo

/-- Term of the series `1/(n+1) - 1/(n+s)`. -/
noncomputable def seriesTerm (s : ℂ) (n : ℕ) : ℂ :=
  (n + 1 : ℂ)⁻¹ - (s + n)⁻¹

private lemma summable_inv_sq_succ : Summable fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1) ^ 2 := by
  have hζ : Summable fun n : ℕ => (1 : ℝ) / (n : ℝ) ^ 2 := hasSum_zeta_two.summable
  have hshift : Summable fun n : ℕ => (1 : ℝ) / (↑(n + 1) : ℝ) ^ 2 :=
    (summable_nat_add_iff (f := fun n : ℕ => (1 : ℝ) / (n : ℝ) ^ 2) 1).2 hζ
  exact hshift.congr fun n => by simp [Nat.cast_add, Nat.cast_one]

private lemma tsum_inv_sq_succ :
    ∑' n : ℕ, (1 : ℝ) / ((n : ℝ) + 1) ^ 2 = Real.pi ^ 2 / 6 := by
  have hs : Summable fun n : ℕ => (1 : ℝ) / (n : ℝ) ^ 2 := hasSum_zeta_two.summable
  have h := hs.tsum_eq_zero_add
  rw [hasSum_zeta_two.tsum_eq] at h
  have h0 : (1 : ℝ) / (↑(0 : ℕ) : ℝ) ^ 2 = 0 := by
    rw [Nat.cast_zero, zero_pow (by decide : (2 : ℕ) ≠ 0)]
    exact div_zero (1 : ℝ)
  rw [h0, zero_add] at h
  have htail : ∑' n : ℕ, (1 : ℝ) / (↑(n + 1) : ℝ) ^ 2 = Real.pi ^ 2 / 6 := h.symm
  have hcast : ∑' n : ℕ, (1 : ℝ) / ((n : ℝ) + 1) ^ 2 =
      ∑' n : ℕ, (1 : ℝ) / (↑(n + 1) : ℝ) ^ 2 := by
    congr 1
    ext n
    simp [Nat.cast_add, Nat.cast_one]
  exact hcast.trans htail

private lemma norm_seriesTerm_le {s : ℂ} (hs : 1 < s.re) (n : ℕ) :
    ‖seriesTerm s n‖ ≤ ‖s - 1‖ / ((n : ℝ) + 1) ^ 2 := by
  have hn : (n + 1 : ℂ) ≠ 0 := by exact_mod_cast Nat.succ_ne_zero n
  have hsn : s + (n : ℂ) ≠ 0 := by
    intro h
    have hr := congr_arg re h
    simp only [add_re, natCast_re, zero_re] at hr
    have : (0 : ℝ) ≤ (n : ℝ) := Nat.cast_nonneg n
    linarith
  have hden : (n : ℝ) + 1 ≤ ‖s + (n : ℂ)‖ := by
    calc
      (n : ℝ) + 1 ≤ s.re + (n : ℝ) := by linarith
      _ = (s + (n : ℂ)).re := by simp [add_re, natCast_re]
      _ ≤ |(s + (n : ℂ)).re| := le_abs_self _
      _ ≤ ‖s + (n : ℂ)‖ := abs_re_le_norm _
  have hform : seriesTerm s n = (s - 1) / ((n + 1 : ℂ) * (s + n)) := by
    unfold seriesTerm
    field_simp
    ring
  rw [hform, norm_div, norm_mul]
  have hnrm : ‖(n + 1 : ℂ)‖ = (n : ℝ) + 1 := by
    rw [show (n + 1 : ℂ) = ((n + 1 : ℕ) : ℂ) by norm_cast, Complex.norm_natCast,
      Nat.cast_add, Nat.cast_one]
  rw [hnrm]
  have hpos : 0 < (n : ℝ) + 1 := by positivity
  calc
    ‖s - 1‖ / (((n : ℝ) + 1) * ‖s + (n : ℂ)‖) ≤
        ‖s - 1‖ / (((n : ℝ) + 1) * ((n : ℝ) + 1)) := by
      gcongr
    _ = ‖s - 1‖ / ((n : ℝ) + 1) ^ 2 := by ring

private lemma log_le_deriv_log_Gamma_add_one {y : ℝ} (hy : 0 < y) :
    Real.log y ≤ deriv (Real.log ∘ Real.Gamma) (y + 1) := by
  let f := Real.log ∘ Real.Gamma
  have hc : ConvexOn ℝ (Ioi 0) f := Real.convexOn_log_Gamma
  have h_rec : f (y + 1) = f y + Real.log y := by
    simp only [f, Function.comp_apply, Real.Gamma_add_one hy.ne',
      Real.log_mul hy.ne' (Real.Gamma_pos_of_pos hy).ne', add_comm]
  have hder : DifferentiableAt ℝ f (y + 1) := by
    refine ((Real.differentiableAt_Gamma ?_).log (Real.Gamma_ne_zero ?_))
    · intro m hm
      linarith [show y + 1 = -(m : ℝ) from hm]
    · intro m hm
      linarith [show y + 1 = -(m : ℝ) from hm]
  refine (le_of_eq ?_).trans <|
    hc.slope_le_deriv (mem_Ioi.mpr hy) (mem_Ioi.mpr (by linarith : 0 < y + 1)) (by linarith) hder
  rw [slope_def_field, show y + 1 - y = (1 : ℝ) by ring, div_one, h_rec, add_sub_cancel_left]

private lemma deriv_log_Gamma_add_one_le_log {y : ℝ} (hy : 0 < y) :
    deriv (Real.log ∘ Real.Gamma) (y + 1) ≤ Real.log (y + 1) := by
  let f := Real.log ∘ Real.Gamma
  have hc : ConvexOn ℝ (Ioi 0) f := Real.convexOn_log_Gamma
  have hy1 : 0 < y + 1 := by linarith
  have hder : DifferentiableAt ℝ f (y + 1) := by
    refine ((Real.differentiableAt_Gamma ?_).log (Real.Gamma_ne_zero ?_))
    · intro m hm
      linarith [show y + 1 = -(m : ℝ) from hm]
    · intro m hm
      linarith [show y + 1 = -(m : ℝ) from hm]
  have h_rec : f (y + 2) = f (y + 1) + Real.log (y + 1) := by
    have hy2 : y + 2 = (y + 1) + 1 := by ring
    rw [hy2]
    simp only [f, Function.comp_apply]
    rw [Real.Gamma_add_one hy1.ne']
    rw [Real.log_mul hy1.ne' (Real.Gamma_pos_of_pos hy1).ne']
    ring
  refine (hc.deriv_le_slope (mem_Ioi.mpr hy1) (mem_Ioi.mpr (by linarith : 0 < y + 2))
      (by linarith) hder).trans (le_of_eq ?_)
  rw [slope_def_field, show y + 2 - (y + 1) = (1 : ℝ) by ring, div_one, h_rec,
    add_sub_cancel_left]

private lemma digamma_ofReal {x : ℝ} (hx : 0 < x) :
    digamma (x : ℂ) = Complex.ofReal (deriv (Real.log ∘ Real.Gamma) x) := by
  have hneR : ∀ m : ℕ, x ≠ -m := by
    intro m hm
    linarith [show x = -(m : ℝ) from hm]
  have hneC : ∀ m : ℕ, (x : ℂ) ≠ -m := by
    intro m hm
    have hr := congr_arg re hm
    simp only [neg_re, natCast_re, ofReal_re] at hr
    exact hneR m hr
  have hC : HasDerivAt (fun y : ℝ => Complex.Gamma (y : ℂ)) (deriv Complex.Gamma (x : ℂ)) x :=
    (Complex.differentiableAt_Gamma (x : ℂ) hneC).hasDerivAt.comp_ofReal
  have hR : HasDerivAt (fun y : ℝ => (Real.Gamma y : ℂ))
      (Complex.ofReal (deriv Real.Gamma x)) x :=
    HasDerivAt.ofReal_comp (Real.differentiableAt_Gamma hneR).hasDerivAt
  have hfun : (fun y : ℝ => Complex.Gamma (y : ℂ)) = fun y : ℝ => (Real.Gamma y : ℂ) := by
    ext y
    exact Complex.Gamma_ofReal y
  have hderiv : deriv Complex.Gamma (x : ℂ) = Complex.ofReal (deriv Real.Gamma x) := by
    rw [hfun] at hC
    exact hC.deriv.symm.trans hR.deriv
  rw [digamma_def, logDeriv_apply, hderiv, Complex.Gamma_ofReal]
  have hG : Real.Gamma x ≠ 0 := Real.Gamma_ne_zero hneR
  have hquot : deriv (Real.log ∘ Real.Gamma) x = deriv Real.Gamma x / Real.Gamma x := by
    rw [deriv_comp x (Real.differentiableAt_log hG) (Real.differentiableAt_Gamma hneR),
      Real.deriv_log]
    field_simp
  rw [hquot]
  exact (Complex.ofReal_div (deriv Real.Gamma x) (Real.Gamma x)).symm

private lemma digamma_add_nat {x : ℝ} (hx : 0 < x) (n : ℕ) :
    digamma ((x : ℂ) + n) =
      digamma (x : ℂ) + ∑ k ∈ Finset.range n, ((x : ℂ) + k)⁻¹ := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hne : ∀ m : ℕ, (x : ℂ) + n ≠ -(m : ℂ) := by
      intro m hm
      have hr := congr_arg re hm
      simp only [add_re, natCast_re, neg_re, ofReal_re] at hr
      linarith
    have hstep := digamma_apply_add_one ((x : ℂ) + n) hne
    have hs : (x : ℂ) + n + 1 = (x : ℂ) + (n + 1 : ℕ) := by
      push_cast
      ring
    rw [hs] at hstep
    rw [hstep, ih, Finset.sum_range_succ]
    ring

private lemma tendsto_log_sub_log {a : ℝ} (ha : 0 < a) :
    Tendsto (fun n : ℕ => Real.log (a + n) - Real.log (n + 1)) atTop (𝓝 0) := by
  have hraw := tendsto_add_mul_div_add_mul_atTop_nhds a (1 : ℝ) (1 : ℝ) one_ne_zero
  simp only [div_self one_ne_zero] at hraw
  have hfun : ∀ n : ℕ, (a + 1 * (n : ℝ)) / (1 + 1 * (n : ℝ)) =
      (a + (n : ℝ)) / ((n : ℝ) + 1) := by
    intro n
    simp only [one_mul]
    congr 1
    ring
  have hdiv : Tendsto (fun n : ℕ => (a + (n : ℝ)) / ((n : ℝ) + 1)) atTop (𝓝 (1 : ℝ)) :=
    Tendsto.congr hfun hraw
  have hlog : Tendsto (fun n : ℕ => Real.log ((a + (n : ℝ)) / ((n : ℝ) + 1))) atTop (𝓝 0) := by
    have h := (Real.continuousAt_log one_ne_zero).tendsto.comp hdiv
    simpa [Real.log_one] using h
  exact Tendsto.congr (fun n => Real.log_div (by positivity) (by positivity)) hlog

private lemma tendsto_realDigamma_sub_log {x : ℝ} (hx : 1 < x) :
    Tendsto (fun n : ℕ => deriv (Real.log ∘ Real.Gamma) (x + n + 1) - Real.log (n + 1))
      atTop (𝓝 0) := by
  have hlow := tendsto_log_sub_log (by linarith : 0 < x)
  have hup := tendsto_log_sub_log (by linarith : 0 < x + 1)
  have hup' : Tendsto (fun n : ℕ => Real.log (x + (n : ℝ) + 1) - Real.log ((n : ℝ) + 1))
      atTop (𝓝 0) :=
    Tendsto.congr (fun n => by
      have : (x + 1) + (n : ℝ) = x + (n : ℝ) + 1 := by ring
      rw [this]) hup
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le hlow hup' ?_ ?_
  · intro n
    have hy : 0 < x + (n : ℝ) := by positivity
    have hle := log_le_deriv_log_Gamma_add_one hy
    linarith
  · intro n
    have hy : 0 < x + (n : ℝ) := by positivity
    have hle := deriv_log_Gamma_add_one_le_log hy
    linarith

private lemma ofReal_sum_inv (n : ℕ) :
    ∑ k ∈ Finset.range n, (k + 1 : ℂ)⁻¹ = Complex.ofReal (harmonic n : ℝ) := by
  induction n with
  | zero => simp [harmonic_zero]
  | succ n ih =>
    rw [Finset.sum_range_succ, ih, harmonic_succ]
    push_cast
    ring

private lemma digamma_eq_series_ofReal {x : ℝ} (hx : 1 < x) :
    digamma (x : ℂ) =
      -((Real.eulerMascheroniConstant : ℂ)) + ∑' n, seriesTerm (x : ℂ) n := by
  have hdom : Summable fun n : ℕ => ‖(x : ℂ) - 1‖ / ((n : ℝ) + 1) ^ 2 :=
    (summable_inv_sq_succ.mul_left ‖(x : ℂ) - 1‖).congr fun n => by ring
  have hsum : Summable fun n => seriesTerm (x : ℂ) n :=
    Summable.of_norm_bounded hdom fun n =>
      norm_seriesTerm_le (by simpa [Complex.ofReal_re] using hx) n
  have hH : Tendsto (fun n : ℕ => (harmonic (n + 1) : ℝ) - Real.log ((n : ℝ) + 1) -
      Real.eulerMascheroniConstant) atTop (𝓝 0) := by
    have hshift := Real.tendsto_harmonic_sub_log.comp (tendsto_add_atTop_nat 1)
    have hshift' : Tendsto (fun n : ℕ => (harmonic (n + 1) : ℝ) - Real.log ((n : ℝ) + 1))
        atTop (𝓝 Real.eulerMascheroniConstant) :=
      Tendsto.congr (fun n => by simp [Nat.cast_add, Nat.cast_one]) hshift
    simpa [sub_self] using hshift'.sub_const Real.eulerMascheroniConstant
  have hψ : Tendsto (fun n : ℕ => Complex.ofReal (Real.log ((n : ℝ) + 1)) -
      digamma ((x : ℂ) + (n + 1))) atTop (𝓝 0) := by
    have hneg := (tendsto_realDigamma_sub_log hx).neg
    simp only [neg_sub, neg_zero] at hneg
    refine ((Complex.continuous_ofReal.tendsto (0 : ℝ)).comp hneg).congr fun n => ?_
    have hy : 0 < x + (n : ℝ) + 1 := by positivity
    have hpt : ((x + (n : ℝ) + 1 : ℝ) : ℂ) = (x : ℂ) + ((n : ℂ) + 1) := by
      push_cast
      ring
    rw [Function.comp_apply, Complex.ofReal_sub, ← digamma_ofReal hy, hpt]
  have hS : ∀ n, ∑ k ∈ Finset.range (n + 1), seriesTerm (x : ℂ) k =
      digamma (x : ℂ) + (Real.eulerMascheroniConstant : ℂ) +
        Complex.ofReal ((harmonic (n + 1) : ℝ) - Real.log ((n : ℝ) + 1) -
          Real.eulerMascheroniConstant) +
        (Complex.ofReal (Real.log ((n : ℝ) + 1)) - digamma ((x : ℂ) + (n + 1))) := by
    intro n
    have hsplit : ∑ k ∈ Finset.range (n + 1), seriesTerm (x : ℂ) k =
        ∑ k ∈ Finset.range (n + 1), (k + 1 : ℂ)⁻¹ -
          ∑ k ∈ Finset.range (n + 1), ((x : ℂ) + k)⁻¹ := by
      rw [← Finset.sum_sub_distrib]
      rfl
    have hrec := digamma_add_nat (by linarith : 0 < x) (n + 1)
    have hpt : (x : ℂ) + (n + 1 : ℕ) = (x : ℂ) + ((n : ℂ) + 1) := by
      push_cast
      ring
    rw [hpt] at hrec
    have hsub : ∑ k ∈ Finset.range (n + 1), ((x : ℂ) + k)⁻¹ =
        digamma ((x : ℂ) + ((n : ℂ) + 1)) - digamma (x : ℂ) := by
      rw [hrec]
      ring
    rw [hsplit, ofReal_sum_inv (n + 1), hsub, Complex.ofReal_sub, Complex.ofReal_sub]
    ring
  have hdec : Tendsto (fun n : ℕ =>
      digamma (x : ℂ) + (Real.eulerMascheroniConstant : ℂ) +
        Complex.ofReal ((harmonic (n + 1) : ℝ) - Real.log ((n : ℝ) + 1) -
          Real.eulerMascheroniConstant) +
        (Complex.ofReal (Real.log ((n : ℝ) + 1)) - digamma ((x : ℂ) + (n + 1))))
      atTop (𝓝 (digamma (x : ℂ) + (Real.eulerMascheroniConstant : ℂ))) := by
    have hconst : Tendsto (fun _ : ℕ =>
        digamma (x : ℂ) + (Real.eulerMascheroniConstant : ℂ)) atTop
        (𝓝 (digamma (x : ℂ) + (Real.eulerMascheroniConstant : ℂ))) :=
      tendsto_const_nhds
    have hH0 : Tendsto (fun n : ℕ => Complex.ofReal ((harmonic (n + 1) : ℝ) -
        Real.log ((n : ℝ) + 1) - Real.eulerMascheroniConstant)) atTop (𝓝 0) :=
      (Complex.continuous_ofReal.tendsto (0 : ℝ)).comp hH
    simpa [add_zero] using (hconst.add hH0).add hψ
  have hpartial : Tendsto (fun n => ∑ k ∈ Finset.range (n + 1), seriesTerm (x : ℂ) k) atTop
      (𝓝 (digamma (x : ℂ) + (Real.eulerMascheroniConstant : ℂ))) :=
    Tendsto.congr (fun n => (hS n).symm) hdec
  have htsum : Tendsto (fun n => ∑ k ∈ Finset.range (n + 1), seriesTerm (x : ℂ) k) atTop
      (𝓝 (∑' n, seriesTerm (x : ℂ) n)) :=
    (hsum.hasSum.tendsto_sum_nat).comp (tendsto_add_atTop_nat 1)
  have heq := tendsto_nhds_unique hpartial htsum
  rw [← heq]
  ring

private lemma halfPlane_re {s : ℂ} (hs : s ∈ {z : ℂ | 1 < z.re}) : 1 < s.re := by
  simpa [Set.mem_setOf_eq] using hs

private lemma halfPlane_open : IsOpen {s : ℂ | 1 < s.re} := by
  have : {s : ℂ | 1 < s.re} = re ⁻¹' Ioi 1 := by
    ext s
    simp
  rw [this]
  exact isOpen_Ioi.preimage continuous_re

private lemma analyticOnNhd_digamma_re_gt_one :
    AnalyticOnNhd ℂ digamma {s : ℂ | 1 < s.re} := by
  have hG : DifferentiableOn ℂ Gamma {s : ℂ | 1 < s.re} := by
    intro s hs
    refine (Complex.differentiableAt_Gamma s ?_).differentiableWithinAt
    intro m hm
    have hr := congr_arg re hm
    simp only [neg_re, natCast_re] at hr
    have hre : 1 < s.re := halfPlane_re hs
    have hm0 : (0 : ℝ) ≤ (m : ℝ) := Nat.cast_nonneg m
    linarith
  have hGa : AnalyticOnNhd ℂ Gamma {s : ℂ | 1 < s.re} :=
    hG.analyticOnNhd halfPlane_open
  have hdiv : AnalyticOnNhd ℂ (fun s => deriv Gamma s / Gamma s) {s : ℂ | 1 < s.re} :=
    hGa.deriv.div hGa fun s hs => Gamma_ne_zero_of_re_pos (by linarith [halfPlane_re hs])
  intro s hs
  exact hdiv s hs

private lemma differentiableOn_seriesTerm (n : ℕ) :
    DifferentiableOn ℂ (fun s => seriesTerm s n) {s : ℂ | 1 < s.re} := by
  intro s hs
  unfold seriesTerm
  refine DifferentiableAt.differentiableWithinAt ?_
  refine DifferentiableAt.sub (differentiableAt_const _) ?_
  refine DifferentiableAt.inv (by fun_prop) ?_
  intro h
  have hr := congr_arg re h
  simp only [add_re, natCast_re, zero_re] at hr
  have hre : 1 < s.re := halfPlane_re hs
  have hn0 : (0 : ℝ) ≤ (n : ℝ) := Nat.cast_nonneg n
  linarith

private lemma analyticOnNhd_series :
    AnalyticOnNhd ℂ (fun s => ∑' n, seriesTerm s n) {s : ℂ | 1 < s.re} := by
  intro s hs
  have hsre : 1 < s.re := halfPlane_re hs
  let r : ℝ := (s.re - 1) / 2
  have hr : 0 < r := by dsimp [r]; linarith
  have hsub : ball s r ⊆ {z : ℂ | 1 < z.re} := by
    intro z hz
    rw [mem_ball_iff_norm] at hz
    have habs : |z.re - s.re| ≤ ‖z - s‖ := by
      simpa [sub_re] using abs_re_le_norm (z - s)
    have hlt : |z.re - s.re| < r := habs.trans_lt hz
    have hlow : s.re - r < z.re := by
      linarith [(abs_lt.mp hlt).1]
    dsimp [r] at hlow
    simp only [Set.mem_setOf_eq]
    linarith
  let M : ℝ := r + ‖s - 1‖
  have hM : ∀ z ∈ ball s r, ‖z - 1‖ ≤ M := by
    intro z hz
    rw [mem_ball_iff_norm] at hz
    have : ‖z - 1‖ ≤ ‖z - s‖ + ‖s - 1‖ := by
      simpa [sub_add_sub_cancel] using norm_add_le (z - s) (s - 1)
    dsimp [M]
    linarith
  have hu : Summable fun n : ℕ => M / ((n : ℝ) + 1) ^ 2 :=
    (summable_inv_sq_succ.mul_left M).congr fun n => by ring
  have hdiff : DifferentiableOn ℂ (fun z => ∑' n, seriesTerm z n) (ball s r) := by
    refine differentiableOn_tsum_of_summable_norm (F := fun n z => seriesTerm z n)
      (U := ball s r) hu ?_ isOpen_ball ?_
    · intro n
      exact (differentiableOn_seriesTerm n).mono hsub
    · intro n z hz
      have hre : 1 < z.re := halfPlane_re (hsub hz)
      calc
        ‖seriesTerm z n‖ ≤ ‖z - 1‖ / ((n : ℝ) + 1) ^ 2 := norm_seriesTerm_le hre n
        _ ≤ M / ((n : ℝ) + 1) ^ 2 := by
          gcongr
          exact hM z hz
  exact (hdiff.analyticOnNhd isOpen_ball) s (mem_ball_self hr)

/-- On `Re s > 1`, digamma is the convergent series `-γ + ∑ (1/(n+1) - 1/(n+s))`. -/
theorem digamma_eq_series_of_re_gt_one {s : ℂ} (hs : 1 < s.re) :
    digamma s = -((Real.eulerMascheroniConstant : ℂ)) + ∑' n, seriesTerm s n := by
  have hdig : AnalyticOnNhd ℂ
      (fun z => digamma z + (Real.eulerMascheroniConstant : ℂ)) {z : ℂ | 1 < z.re} :=
    analyticOnNhd_digamma_re_gt_one.add analyticOnNhd_const
  have hfreq : ∃ᶠ z in 𝓝[≠] (2 : ℂ),
      digamma z + (Real.eulerMascheroniConstant : ℂ) = ∑' n, seriesTerm z n := by
    rw [frequently_iff]
    intro U hU
    obtain ⟨ε, hε, hsub⟩ := Metric.mem_nhdsWithin_iff.mp hU
    let z : ℂ := ((2 + ε / 2 : ℝ) : ℂ)
    refine ⟨z, ?_, ?_⟩
    · apply hsub
      refine ⟨?_, ?_⟩
      · rw [mem_ball_iff_norm]
        have hz : ‖z - 2‖ = ε / 2 := by
          have : z - (2 : ℂ) = ((ε / 2 : ℝ) : ℂ) := by
            dsimp [z]
            push_cast
            ring
          rw [this, norm_real, Real.norm_eq_abs, abs_of_pos (by linarith)]
        linarith
      · intro hzmem
        simp only [Set.mem_singleton_iff] at hzmem
        dsimp [z] at hzmem
        have hreal : (2 + ε / 2 : ℝ) = 2 := by exact_mod_cast hzmem
        linarith
    · dsimp [z]
      rw [digamma_eq_series_ofReal (by linarith : 1 < 2 + ε / 2)]
      ring
  have h2 : (2 : ℂ) ∈ {z : ℂ | 1 < z.re} := by
    simp only [Set.mem_setOf_eq]
    norm_num
  have hEq := hdig.eqOn_of_preconnected_of_frequently_eq analyticOnNhd_series
    (convex_halfSpace_re_gt (1 : ℝ)).isPreconnected h2 hfreq
  have hsmem : s ∈ {z : ℂ | 1 < z.re} := by simpa [Set.mem_setOf_eq] using hs
  have h := hEq hsmem
  have h' : digamma s + (Real.eulerMascheroniConstant : ℂ) = ∑' n, seriesTerm s n := by
    simpa using h
  calc
    digamma s = (digamma s + (Real.eulerMascheroniConstant : ℂ)) -
        (Real.eulerMascheroniConstant : ℂ) := by ring
    _ = (∑' n, seriesTerm s n) - (Real.eulerMascheroniConstant : ℂ) := by rw [h']
    _ = -((Real.eulerMascheroniConstant : ℂ)) + ∑' n, seriesTerm s n := by ring

/-- Linear bound: `‖ψ(s)‖ ≤ |γ| + ‖s-1‖ π²/6` for `Re s > 1`. -/
theorem norm_digamma_le_of_re_gt_one {s : ℂ} (hs : 1 < s.re) :
    ‖digamma s‖ ≤
      |Real.eulerMascheroniConstant| + ‖s - 1‖ * (Real.pi ^ 2 / 6) := by
  rw [digamma_eq_series_of_re_gt_one hs]
  have hdom : Summable fun n : ℕ => ‖s - 1‖ / ((n : ℝ) + 1) ^ 2 :=
    (summable_inv_sq_succ.mul_left ‖s - 1‖).congr fun n => by ring
  have hsnorm : Summable fun n : ℕ => ‖seriesTerm s n‖ :=
    Summable.of_nonneg_of_le (fun n => norm_nonneg (seriesTerm s n))
      (fun n => norm_seriesTerm_le hs n) hdom
  have hterm : ∑' n : ℕ, ‖seriesTerm s n‖ ≤ ∑' n : ℕ, ‖s - 1‖ / ((n : ℝ) + 1) ^ 2 :=
    Summable.tsum_le_tsum (fun n => norm_seriesTerm_le hs n) hsnorm hdom
  have hscale : ∑' n : ℕ, ‖s - 1‖ / ((n : ℝ) + 1) ^ 2 =
      ‖s - 1‖ * ∑' n : ℕ, (1 : ℝ) / ((n : ℝ) + 1) ^ 2 := by
    calc
      ∑' n : ℕ, ‖s - 1‖ / ((n : ℝ) + 1) ^ 2
        = ∑' n : ℕ, ‖s - 1‖ * ((1 : ℝ) / ((n : ℝ) + 1) ^ 2) := by
          congr 1
          ext n
          ring
      _ = ‖s - 1‖ * ∑' n : ℕ, (1 : ℝ) / ((n : ℝ) + 1) ^ 2 := tsum_mul_left
  have hnormγ : ‖(Real.eulerMascheroniConstant : ℂ)‖ = |Real.eulerMascheroniConstant| := by
    rw [norm_real, Real.norm_eq_abs]
  calc
    ‖-((Real.eulerMascheroniConstant : ℂ)) + ∑' n, seriesTerm s n‖ ≤
        ‖(Real.eulerMascheroniConstant : ℂ)‖ + ‖∑' n, seriesTerm s n‖ := by
      simpa [norm_neg] using norm_add_le (-(Real.eulerMascheroniConstant : ℂ)) _
    _ ≤ |Real.eulerMascheroniConstant| + ∑' n : ℕ, ‖seriesTerm s n‖ := by
      rw [hnormγ]
      gcongr
      exact norm_tsum_le_tsum_norm hsnorm
    _ ≤ |Real.eulerMascheroniConstant| + ‖s - 1‖ * (Real.pi ^ 2 / 6) := by
      have h1 := hterm
      rw [hscale, tsum_inv_sq_succ] at h1
      linarith

/-- On the line `Re = 2`, digamma grows at most linearly in the height. -/
theorem norm_digamma_two_add_I_le (t : ℝ) :
    ‖digamma (2 + (t : ℂ) * I)‖ ≤
      |Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * Real.sqrt (1 + t ^ 2) := by
  set s : ℂ := 2 + (t : ℂ) * I
  have hs : 1 < s.re := by
    simp [s, add_re, mul_re, ofReal_re, ofReal_im, I_re, I_im]
  have h := norm_digamma_le_of_re_gt_one hs
  have hnorm : ‖s - 1‖ = Real.sqrt (1 + t ^ 2) := by
    have hsub : s - 1 = 1 + (t : ℂ) * I := by
      simp [s]
      ring
    rw [hsub, norm_eq_sqrt_sq_add_sq]
    have hre : (1 + (t : ℂ) * I).re = 1 := by
      simp [add_re, mul_re, ofReal_re, ofReal_im, I_re, I_im]
    have him : (1 + (t : ℂ) * I).im = t := by
      simp [add_im, mul_im, ofReal_re, ofReal_im, I_re, I_im]
    rw [hre, him]
    congr 1
    ring
  have hcomm : |Real.eulerMascheroniConstant| + Real.sqrt (1 + t ^ 2) * (Real.pi ^ 2 / 6) =
      |Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * Real.sqrt (1 + t ^ 2) := by
    ring
  rw [hnorm] at h
  rwa [hcomm] at h

private lemma im_neg_one_add_I (t : ℝ) : (-1 + (t : ℂ) * I).im = t := by
  simp [add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

private lemma im_mul_I (t : ℝ) : ((t : ℂ) * I).im = t := by
  simp [mul_im, I_re, I_im, ofReal_re, ofReal_im]

private lemma im_one_add_I (t : ℝ) : (1 + (t : ℂ) * I).im = t := by
  simp [add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

private lemma ne_neg_nat_of_im_ne_zero {s : ℂ} (hs : s.im ≠ 0) (m : ℕ) : s ≠ -(m : ℂ) := by
  intro h
  apply hs
  rw [h]
  simp

/-- Three recurrences carry digamma from `Re = -1` to `Re = 2`. -/
theorem digamma_neg_one_add_I {t : ℝ} (ht : t ≠ 0) :
    digamma (-1 + (t : ℂ) * I) =
      digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹ -
        (-1 + (t : ℂ) * I)⁻¹ := by
  have him : (-1 + (t : ℂ) * I).im ≠ 0 := by simpa [im_neg_one_add_I] using ht
  have him0 : ((t : ℂ) * I).im ≠ 0 := by simpa [im_mul_I] using ht
  have him1 : (1 + (t : ℂ) * I).im ≠ 0 := by simpa [im_one_add_I] using ht
  have h0 := digamma_apply_add_one (-1 + (t : ℂ) * I) (ne_neg_nat_of_im_ne_zero him)
  have h1 := digamma_apply_add_one ((t : ℂ) * I) (ne_neg_nat_of_im_ne_zero him0)
  have h2 := digamma_apply_add_one (1 + (t : ℂ) * I) (ne_neg_nat_of_im_ne_zero him1)
  have hs0 : (-1 + (t : ℂ) * I) + 1 = (t : ℂ) * I := by ring
  have hs1 : ((t : ℂ) * I) + 1 = 1 + (t : ℂ) * I := by ring
  have hs2 : (1 + (t : ℂ) * I) + 1 = 2 + (t : ℂ) * I := by ring
  rw [hs0] at h0
  rw [hs1] at h1
  rw [hs2] at h2
  have e0 : digamma (-1 + (t : ℂ) * I) =
      digamma ((t : ℂ) * I) - (-1 + (t : ℂ) * I)⁻¹ := eq_sub_of_add_eq h0.symm
  have e1 : digamma ((t : ℂ) * I) =
      digamma (1 + (t : ℂ) * I) - ((t : ℂ) * I)⁻¹ := eq_sub_of_add_eq h1.symm
  have e2 : digamma (1 + (t : ℂ) * I) =
      digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ := eq_sub_of_add_eq h2.symm
  rw [e0, e1, e2]

private lemma norm_inv_le_one {z : ℂ} (hz : 1 ≤ ‖z‖) : ‖z⁻¹‖ ≤ 1 := by
  simpa using inv_le_one_of_one_le₀ hz

private lemma norm_digamma_neg_one_shift_le {t : ℝ} (ht : 1 ≤ |t|) :
    ‖digamma (-1 + (t : ℂ) * I)‖ ≤ ‖digamma (2 + (t : ℂ) * I)‖ + 3 := by
  have ht0 : t ≠ 0 := by
    rintro rfl
    norm_num at ht
  rw [digamma_neg_one_add_I ht0]
  have hre1 : (1 + (t : ℂ) * I).re = 1 := by
    simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  have hreL : (-1 + (t : ℂ) * I).re = -1 := by
    simp [add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  have h1 : 1 ≤ ‖1 + (t : ℂ) * I‖ := by
    calc
      (1 : ℝ) = |(1 + (t : ℂ) * I).re| := by simp [hre1]
      _ ≤ ‖1 + (t : ℂ) * I‖ := abs_re_le_norm _
  have hL : 1 ≤ ‖-1 + (t : ℂ) * I‖ := by
    calc
      (1 : ℝ) = |(-1 + (t : ℂ) * I).re| := by simp [hreL]
      _ ≤ ‖-1 + (t : ℂ) * I‖ := abs_re_le_norm _
  have hI : 1 ≤ ‖(t : ℂ) * I‖ := by
    calc
      (1 : ℝ) ≤ |t| := ht
      _ = |((t : ℂ) * I).im| := by rw [im_mul_I]
      _ ≤ ‖(t : ℂ) * I‖ := abs_im_le_norm _
  have hsub1 : ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹‖ ≤
      ‖digamma (2 + (t : ℂ) * I)‖ + ‖(1 + (t : ℂ) * I)⁻¹‖ := norm_sub_le _ _
  have hsub2 : ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹‖ ≤
      ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹‖ + ‖((t : ℂ) * I)⁻¹‖ :=
    norm_sub_le _ _
  have hsub3 :
      ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹ -
          (-1 + (t : ℂ) * I)⁻¹‖ ≤
        ‖digamma (2 + (t : ℂ) * I) - (1 + (t : ℂ) * I)⁻¹ - ((t : ℂ) * I)⁻¹‖ +
          ‖(-1 + (t : ℂ) * I)⁻¹‖ := norm_sub_le _ _
  linarith [norm_inv_le_one h1, norm_inv_le_one hI, norm_inv_le_one hL]

/-- For `|t| ≥ 1`, digamma on `Re = -1` is the `Re = 2` value plus at most `3`. -/
theorem norm_digamma_neg_one_add_I_le {t : ℝ} (ht : 1 ≤ |t|) :
    ‖digamma (-1 + (t : ℂ) * I)‖ ≤
      |Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * Real.sqrt (1 + t ^ 2) + 3 := by
  linarith [norm_digamma_neg_one_shift_le ht, norm_digamma_two_add_I_le t]

/-- The integral of digamma along `Re = 2` from `-T` to `T` is `O(T √(1+T²))`. -/
theorem norm_integral_digamma_re_two_le {T : ℝ} (hT : 0 ≤ T) :
    ‖∫ y in (-T)..T, digamma (2 + (y : ℂ) * I)‖ ≤
      (|Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * Real.sqrt (1 + T ^ 2)) * (2 * T) := by
  let C : ℝ := |Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * Real.sqrt (1 + T ^ 2)
  have hpoint : ∀ y ∈ uIoc (-T) T, ‖digamma (2 + (y : ℂ) * I)‖ ≤ C := by
    intro y hy
    have horder : -T ≤ T := by linarith
    rw [uIoc, min_eq_left horder, max_eq_right horder, mem_Ioc] at hy
    have habs : |y| ≤ T := abs_le.mpr ⟨by linarith [hy.1], hy.2⟩
    have hyT : y ^ 2 ≤ T ^ 2 := by
      have habsT : |y| ≤ |T| := by rwa [abs_of_nonneg hT]
      exact sq_le_sq.mpr habsT
    have hsqrt : Real.sqrt (1 + y ^ 2) ≤ Real.sqrt (1 + T ^ 2) :=
      Real.sqrt_le_sqrt (by linarith)
    have hdig := norm_digamma_two_add_I_le y
    have hπ : (0 : ℝ) ≤ Real.pi ^ 2 / 6 := by positivity
    have hmul : (Real.pi ^ 2 / 6) * Real.sqrt (1 + y ^ 2) ≤
        (Real.pi ^ 2 / 6) * Real.sqrt (1 + T ^ 2) :=
      mul_le_mul_of_nonneg_left hsqrt hπ
    dsimp [C]
    linarith
  have hbound := intervalIntegral.norm_integral_le_of_norm_le_const (a := -T) (b := T) hpoint
  have hlen : |T - (-T)| = 2 * T := by
    rw [sub_neg_eq_add, abs_of_nonneg (by linarith : (0 : ℝ) ≤ T + T)]
    ring
  rw [hlen] at hbound
  simpa [C] using hbound


/-- `‖ζ′/ζ(s)‖` for `Re s ≥ 2` is at most the von Mangoldt series at `2`. -/
theorem norm_logDeriv_riemannZeta_le_of_re_ge_two {s : ℂ} (hs : 2 ≤ s.re) :
    ‖logDeriv riemannZeta s‖ ≤ ∑' n, ‖term (↗Λ) (2 : ℂ) n‖ := by
  have hs1 : 1 < s.re := by linarith
  have h2 : 1 < (2 : ℂ).re := by simp
  have hSumS : Summable fun n => ‖term (↗Λ) s n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt hs1)
  have hSum0 : Summable fun n => ‖term (↗Λ) (2 : ℂ) n‖ :=
    summable_norm_iff.mpr (LSeriesSummable_vonMangoldt h2)
  have hEq : LSeries (↗Λ) s = -deriv riemannZeta s / riemannZeta s :=
    LSeries_vonMangoldt_eq_deriv_riemannZeta_div hs1
  have hNorm : ‖logDeriv riemannZeta s‖ = ‖LSeries (↗Λ) s‖ := by
    rw [logDeriv_apply]
    calc
      ‖deriv riemannZeta s / riemannZeta s‖ = ‖-(deriv riemannZeta s / riemannZeta s)‖ := by
        rw [norm_neg]
      _ = ‖-deriv riemannZeta s / riemannZeta s‖ := by
        congr 1
        simp [neg_div]
      _ = ‖LSeries (↗Λ) s‖ := by rw [← hEq]
  rw [hNorm]
  refine (norm_tsum_le_tsum_norm hSumS).trans ?_
  refine Summable.tsum_le_tsum (fun n => ?_) hSumS hSum0
  exact norm_term_le_of_re_le_re (↗Λ) (by simpa [ofReal_re] using hs) n

/-- The left vertical line `Re = -1`. -/
def leftEdge (t : ℝ) : ℂ :=
  -1 + (t : ℂ) * I

theorem one_sub_leftEdge (t : ℝ) : 1 - leftEdge t = 2 - (t : ℂ) * I := by
  simp only [leftEdge]
  ring

private lemma halfPi_leftEdge (t : ℝ) :
    π * leftEdge t / 2 = ((-(π / 2) : ℝ) : ℂ) + ((π * t / 2 : ℝ) : ℂ) * I := by
  simp only [leftEdge]
  ring_nf
  push_cast
  ring

private lemma cos_leftEdge (t : ℝ) :
    cos (π * leftEdge t / 2) = I * (Real.sinh (π * t / 2) : ℂ) := by
  rw [halfPi_leftEdge, cos_add_mul_I]
  rw [← ofReal_cos, ← ofReal_sin, ← ofReal_cosh, ← ofReal_sinh]
  rw [Real.cos_neg, Real.sin_neg, Real.cos_pi_div_two, Real.sin_pi_div_two]
  simp only [ofReal_zero, ofReal_neg, ofReal_one, zero_mul]
  ring

private lemma sin_leftEdge (t : ℝ) :
    sin (π * leftEdge t / 2) = -((Real.cosh (π * t / 2) : ℂ)) := by
  rw [halfPi_leftEdge, sin_add_mul_I]
  rw [← ofReal_sin, ← ofReal_cos, ← ofReal_cosh, ← ofReal_sinh]
  rw [Real.sin_neg, Real.cos_neg, Real.sin_pi_div_two, Real.cos_pi_div_two]
  simp only [ofReal_neg, ofReal_one, ofReal_zero, zero_mul, add_zero, neg_one_mul]

theorem tan_leftEdge {t : ℝ} (ht : t ≠ 0) :
    tan (π * leftEdge t / 2) =
      I * ((Real.cosh (π * t / 2) : ℂ) / (Real.sinh (π * t / 2) : ℂ)) := by
  rw [tan_eq_sin_div_cos, sin_leftEdge, cos_leftEdge]
  have hs : (Real.sinh (π * t / 2) : ℂ) ≠ 0 := by
    rw [ofReal_ne_zero]
    exact (Real.sinh_eq_zero.not).mpr
      (div_ne_zero (mul_ne_zero Real.pi_ne_zero ht) two_ne_zero)
  field_simp [hs, I_ne_zero]
  rw [I_sq, mul_neg_one]

private lemma cosh_div_sinh_antitoneOn {a b : ℝ} (hb : 0 < b) (hab : b ≤ a) :
    Real.cosh a / Real.sinh a ≤ Real.cosh b / Real.sinh b := by
  have ha : 0 < a := hb.trans_le hab
  have hsa : 0 < Real.sinh a := Real.sinh_pos_iff.mpr ha
  have hsb : 0 < Real.sinh b := Real.sinh_pos_iff.mpr hb
  rw [div_le_div_iff₀ hsa hsb]
  have hs : 0 ≤ Real.sinh a * Real.cosh b - Real.cosh a * Real.sinh b := by
    rw [← Real.sinh_sub]
    exact Real.sinh_nonneg_iff.mpr (sub_nonneg.mpr hab)
  linarith

private lemma abs_cosh_div_sinh (x : ℝ) :
    |Real.cosh x / Real.sinh x| = Real.cosh |x| / Real.sinh |x| := by
  rw [abs_div, abs_of_pos (Real.cosh_pos x), Real.abs_sinh, ← Real.cosh_abs]

private lemma norm_tan_leftEdge {t : ℝ} (ht : t ≠ 0) :
    ‖tan (π * leftEdge t / 2)‖ = |Real.cosh (π * t / 2) / Real.sinh (π * t / 2)| := by
  rw [tan_leftEdge ht, norm_mul, norm_I, one_mul, norm_div, norm_real, norm_real,
    Real.norm_eq_abs, Real.norm_eq_abs, abs_div]

/-- For `|t| ≥ 1` the trigonometric term is bounded by a constant. -/
theorem norm_trigTerm_leftEdge {t : ℝ} (ht : 1 ≤ |t|) :
    ‖(π / 2) * tan (π * leftEdge t / 2)‖ ≤
      (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
  have ht0 : t ≠ 0 := by
    rintro rfl
    norm_num [abs_zero] at ht
  have hπ : 0 < π / 2 := div_pos Real.pi_pos two_pos
  have hcoe : (π : ℂ) / 2 = ↑(π / 2) := by
    rw [← ofReal_ofNat 2, ← ofReal_div]
  rw [hcoe, norm_mul, norm_real, Real.norm_eq_abs, abs_of_pos hπ]
  refine mul_le_mul_of_nonneg_left ?_ hπ.le
  rw [norm_tan_leftEdge ht0, abs_cosh_div_sinh]
  have hord : π / 2 ≤ |π * t / 2| := by
    calc
      π / 2 = π * 1 / 2 := by ring
      _ ≤ π * |t| / 2 := by gcongr
      _ = |π * t / 2| := by
        rw [abs_div, abs_mul, abs_of_pos Real.pi_pos, abs_of_pos (two_pos : (0 : ℝ) < 2)]
  exact cosh_div_sinh_antitoneOn hπ hord

/-- With the differentiated functional equation, `ζ′/ζ` on `Re = -1` is `O(|t|)`.

The hypothesis is `FunctionalLogDeriv.logDeriv_riemannZeta_leftEdge`. This file
does not differentiate the functional equation again. -/
theorem norm_logDeriv_riemannZeta_leftEdge_le {t : ℝ} (ht : 1 ≤ |t|)
    (hId : logDeriv riemannZeta (leftEdge t) =
      -logDeriv riemannZeta (1 - leftEdge t) + log (ofReal (2 * π)) - digamma (leftEdge t) +
        (π / 2) * tan (π * leftEdge t / 2)) :
    ‖logDeriv riemannZeta (leftEdge t)‖ ≤
      (∑' n, ‖term (↗Λ) (2 : ℂ) n‖) + ‖log (ofReal (2 * π))‖ +
        (|Real.eulerMascheroniConstant| + (Real.pi ^ 2 / 6) * Real.sqrt (1 + t ^ 2)) + 3 +
        (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
  set A : ℂ := -logDeriv riemannZeta (1 - leftEdge t)
  set B : ℂ := log (ofReal (2 * π))
  set C : ℂ := digamma (leftEdge t)
  set D : ℂ := (π / 2) * tan (π * leftEdge t / 2)
  have hsplit : logDeriv riemannZeta (leftEdge t) = A + B - C + D := by
    simpa [A, B, C, D] using hId
  have hnorm : ‖A + B - C + D‖ ≤ ‖A‖ + ‖B‖ + ‖C‖ + ‖D‖ := by
    calc
      ‖A + B - C + D‖ ≤ ‖A + B - C‖ + ‖D‖ := norm_add_le _ _
      _ ≤ ‖A + B‖ + ‖C‖ + ‖D‖ := by
        have hsub : ‖A + B - C‖ ≤ ‖A + B‖ + ‖C‖ := by
          simpa [norm_neg] using norm_sub_le (A + B) C
        linarith
      _ ≤ ‖A‖ + ‖B‖ + ‖C‖ + ‖D‖ := by
        have := norm_add_le A B
        linarith
  have hre : 2 ≤ (1 - leftEdge t).re := by
    rw [one_sub_leftEdge]
    simp [sub_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]
  have hA : ‖A‖ ≤ ∑' n, ‖term (↗Λ) (2 : ℂ) n‖ := by
    simpa [A, norm_neg] using norm_logDeriv_riemannZeta_le_of_re_ge_two hre
  have hC : ‖C‖ ≤ |Real.eulerMascheroniConstant| +
      (Real.pi ^ 2 / 6) * Real.sqrt (1 + t ^ 2) + 3 := by
    simpa [C, leftEdge] using norm_digamma_neg_one_add_I_le ht
  have hD : ‖D‖ ≤ (π / 2) * (Real.cosh (π / 2) / Real.sinh (π / 2)) := by
    simpa [D] using norm_trigTerm_leftEdge ht
  rw [hsplit]
  linarith

end Rebuild.DigammaReTwo

#print axioms Rebuild.DigammaReTwo.digamma_eq_series_of_re_gt_one
#print axioms Rebuild.DigammaReTwo.norm_digamma_two_add_I_le
#print axioms Rebuild.DigammaReTwo.norm_digamma_neg_one_add_I_le
#print axioms Rebuild.DigammaReTwo.norm_integral_digamma_re_two_le
#print axioms Rebuild.DigammaReTwo.norm_logDeriv_riemannZeta_leftEdge_le

import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# Left edge by reflection

`Λ(1 - s) = Λ(s)` sends `ζ′/ζ` on `Re = -1` to minus `ζ′/ζ` on `Re = 2`, plus the two
`Gammaℝ` logarithmic derivatives. The reflected zeta term is bounded by the same
von Mangoldt constant as the right edge. The archimedean summand stays explicit.
This file does not bound the open strip and does not prove the Riemann hypothesis.
-/

open Complex Filter LSeries ArithmeticFunction
open scoped LSeries.notation

namespace Rebuild.LeftEdgeReflect

def leftEdge (t : ℝ) : ℂ :=
  -1 + (t : ℂ) * I

theorem leftEdge_re (t : ℝ) : (leftEdge t).re = -1 := by
  simp [leftEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, neg_re]

theorem one_sub_leftEdge (t : ℝ) : 1 - leftEdge t = 2 - (t : ℂ) * I := by
  simp only [leftEdge]
  ring

theorem one_sub_leftEdge_re (t : ℝ) : (1 - leftEdge t).re = 2 := by
  rw [one_sub_leftEdge]
  simp [sub_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem leftEdge_ne_zero (t : ℝ) : leftEdge t ≠ 0 := by
  intro h
  have := congr_arg re h
  rw [leftEdge_re] at this
  norm_num at this

theorem leftEdge_ne_one (t : ℝ) : leftEdge t ≠ 1 := by
  intro h
  have := congr_arg re h
  rw [leftEdge_re] at this
  norm_num at this

theorem one_sub_leftEdge_ne_zero (t : ℝ) : 1 - leftEdge t ≠ 0 := by
  intro h
  have := congr_arg re h
  rw [one_sub_leftEdge_re] at this
  norm_num at this

theorem one_sub_leftEdge_ne_one (t : ℝ) : 1 - leftEdge t ≠ 1 := by
  intro h
  have := congr_arg re h
  rw [one_sub_leftEdge_re] at this
  norm_num at this

theorem gammaR_ne_zero_left (t : ℝ) : Gammaℝ (leftEdge t) ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  have hre : (leftEdge t).re = -((2 : ℝ) * n) := by
    rw [hn]
    simp [neg_re, mul_re, re_ofNat, natCast_re, natCast_im]
  rw [leftEdge_re] at hre
  exfalso
  have hmul : (2 : ℝ) * n = 1 := by linarith
  have heq : (2 : ℕ) * n = 1 := by
    exact_mod_cast (show ((2 * n : ℕ) : ℝ) = 1 by rw [Nat.cast_mul]; simpa using hmul)
  omega

theorem gammaR_ne_zero_reflected (t : ℝ) : Gammaℝ (1 - leftEdge t) ≠ 0 :=
  Gammaℝ_ne_zero_of_re_pos (by rw [one_sub_leftEdge_re]; norm_num)

theorem completed_eq_zeta_mul_gammaR {s : ℂ} (hs0 : s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    completedRiemannZeta s = riemannZeta s * Gammaℝ s := by
  rw [riemannZeta_def_of_ne_zero hs0, div_mul_cancel₀ _ hΓ]

theorem completed_ne_zero_reflected (t : ℝ) : completedRiemannZeta (1 - leftEdge t) ≠ 0 := by
  have hs0 := one_sub_leftEdge_ne_zero t
  have hΓ := gammaR_ne_zero_reflected t
  have hζ : riemannZeta (1 - leftEdge t) ≠ 0 :=
    riemannZeta_ne_zero_of_one_le_re (by rw [one_sub_leftEdge_re]; norm_num)
  rw [completed_eq_zeta_mul_gammaR hs0 hΓ]
  exact mul_ne_zero hζ hΓ

theorem completed_ne_zero_left (t : ℝ) : completedRiemannZeta (leftEdge t) ≠ 0 := by
  rw [← completedRiemannZeta_one_sub (leftEdge t)]
  exact completed_ne_zero_reflected t

theorem gamma_half_ne_zero {s : ℂ} (hΓ : Gammaℝ s ≠ 0) : Gamma (s / 2) ≠ 0 := by
  rw [Gammaℝ_def] at hΓ
  exact (mul_ne_zero_iff.mp hΓ).2

theorem s_div_two_ne_neg_nat {s : ℂ} (hΓ : Gammaℝ s ≠ 0) (m : ℕ) : s / 2 ≠ -(m : ℂ) := by
  intro hm
  apply hΓ
  rw [Gammaℝ_def, hm, Complex.Gamma_neg_nat_eq_zero, mul_zero]

theorem differentiableAt_Gammaℝ {s : ℂ} (hΓ : Gammaℝ s ≠ 0) : DifferentiableAt ℂ Gammaℝ s := by
  have hπ : (Real.pi : ℂ) ≠ 0 := ofReal_ne_zero.mpr Real.pi_ne_zero
  have hf : HasDerivAt (fun z : ℂ => -z / 2) ((-1 : ℂ) / 2) s :=
    (hasDerivAt_id s).neg.div_const 2
  have hdπ : DifferentiableAt ℂ (fun z : ℂ => (Real.pi : ℂ) ^ (-z / 2)) s :=
    (hf.const_cpow (Or.inl hπ)).differentiableAt
  have hdG : DifferentiableAt ℂ (fun z : ℂ => Gamma (z / 2)) s :=
    (differentiableAt_Gamma (s / 2) (s_div_two_ne_neg_nat hΓ)).comp s
      (differentiableAt_id.div_const 2)
  unfold Gammaℝ
  exact hdπ.mul hdG

theorem logDeriv_completed_split {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΛ : completedRiemannZeta s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    logDeriv completedRiemannZeta s = logDeriv riemannZeta s + logDeriv Gammaℝ s := by
  have hquot : (fun z => completedRiemannZeta z / Gammaℝ z) =ᶠ[nhds s] riemannZeta := by
    filter_upwards [isOpen_ne.mem_nhds hs0] with z hz
    exact (riemannZeta_def_of_ne_zero hz).symm
  have hder := hquot.deriv_eq
  have hval : completedRiemannZeta s / Gammaℝ s = riemannZeta s :=
    (riemannZeta_def_of_ne_zero hs0).symm
  have hsame : logDeriv (fun z => completedRiemannZeta z / Gammaℝ z) s = logDeriv riemannZeta s := by
    rw [logDeriv_apply, logDeriv_apply, hder, hval]
  have hsub : logDeriv (fun z => completedRiemannZeta z / Gammaℝ z) s =
      logDeriv completedRiemannZeta s - logDeriv Gammaℝ s :=
    logDeriv_div s hΛ hΓ (differentiableAt_completedZeta hs0 hs1) (differentiableAt_Gammaℝ hΓ)
  have hdiff : logDeriv riemannZeta s =
      logDeriv completedRiemannZeta s - logDeriv Gammaℝ s := hsame.symm.trans hsub
  exact (sub_eq_iff_eq_add.mp hdiff.symm)

theorem logDeriv_completed_reflect (t : ℝ) :
    logDeriv completedRiemannZeta (leftEdge t) =
      -logDeriv completedRiemannZeta (1 - leftEdge t) := by
  set s := leftEdge t
  have hfe : (fun z => completedRiemannZeta (1 - z)) =ᶠ[nhds s] completedRiemannZeta :=
    Eventually.of_forall fun z => completedRiemannZeta_one_sub z
  have hderivEq : deriv (fun z => completedRiemannZeta (1 - z)) s =
      deriv completedRiemannZeta s := hfe.deriv_eq
  have hfunLin : (fun z : ℂ => 1 - z) = (fun _ : ℂ => (1 : ℂ)) - _root_.id := by
    ext z
    simp
  have hlin : HasDerivAt (fun z : ℂ => 1 - z) (-1) s := by
    rw [hfunLin, show (-1 : ℂ) = 0 - 1 by ring]
    exact (hasDerivAt_const s (1 : ℂ)).sub (hasDerivAt_id s)
  have hcomp : deriv (completedRiemannZeta ∘ fun z : ℂ => 1 - z) s =
      deriv completedRiemannZeta (1 - s) * deriv (fun z : ℂ => 1 - z) s :=
    deriv_comp s (differentiableAt_completedZeta (one_sub_leftEdge_ne_zero t)
      (one_sub_leftEdge_ne_one t)) hlin.differentiableAt
  have hfun : (fun z => completedRiemannZeta (1 - z)) =
      completedRiemannZeta ∘ fun z : ℂ => 1 - z := rfl
  have hneg : deriv completedRiemannZeta s = -deriv completedRiemannZeta (1 - s) := by
    rw [← hderivEq, hfun, hcomp, hlin.deriv]
    ring
  have hsame : completedRiemannZeta s = completedRiemannZeta (1 - s) :=
    (completedRiemannZeta_one_sub s).symm
  rw [logDeriv_apply, logDeriv_apply, hneg, hsame, neg_div]

noncomputable def archimedeanSummand (t : ℝ) : ℂ :=
  -logDeriv Gammaℝ (leftEdge t) - logDeriv Gammaℝ (1 - leftEdge t)

theorem logDeriv_riemannZeta_left (t : ℝ) :
    logDeriv riemannZeta (leftEdge t) =
      -logDeriv riemannZeta (1 - leftEdge t) + archimedeanSummand t := by
  have hsplitL := logDeriv_completed_split (leftEdge_ne_zero t) (leftEdge_ne_one t)
    (completed_ne_zero_left t) (gammaR_ne_zero_left t)
  have hsplitR := logDeriv_completed_split (one_sub_leftEdge_ne_zero t) (one_sub_leftEdge_ne_one t)
    (completed_ne_zero_reflected t) (gammaR_ne_zero_reflected t)
  have href := logDeriv_completed_reflect t
  rw [hsplitL, hsplitR] at href
  unfold archimedeanSummand
  calc
    logDeriv riemannZeta (leftEdge t) =
        logDeriv riemannZeta (leftEdge t) + logDeriv Gammaℝ (leftEdge t) -
          logDeriv Gammaℝ (leftEdge t) := by ring
    _ = -(logDeriv riemannZeta (1 - leftEdge t) + logDeriv Gammaℝ (1 - leftEdge t)) -
          logDeriv Gammaℝ (leftEdge t) := by rw [href]
    _ = -logDeriv riemannZeta (1 - leftEdge t) - logDeriv Gammaℝ (1 - leftEdge t) -
          logDeriv Gammaℝ (leftEdge t) := by ring
    _ = -logDeriv riemannZeta (1 - leftEdge t) +
          (-logDeriv Gammaℝ (leftEdge t) - logDeriv Gammaℝ (1 - leftEdge t)) := by ring

theorem reflected_eq_neg_height (t : ℝ) : 1 - leftEdge t = 2 + (-(t : ℂ)) * I := by
  rw [one_sub_leftEdge, sub_eq_add_neg, neg_mul]

noncomputable def zetaLogDerivBound : ℝ :=
  ∑' n, ‖term (↗Λ) (2 : ℂ) n‖

theorem logDeriv_eq_neg_LSeries {s : ℂ} (hs : 1 < s.re) :
    logDeriv riemannZeta s = -LSeries (↗Λ) s := by
  rw [logDeriv_apply, LSeries_vonMangoldt_eq_deriv_riemannZeta_div hs]
  ring

theorem term_two_le {s : ℂ} (hs : (2 : ℝ) ≤ s.re) (n : ℕ) :
    ‖term (↗Λ) s n‖ ≤ ‖term (↗Λ) (2 : ℂ) n‖ :=
  norm_term_le_of_re_le_re (↗Λ) (by simpa using hs) n

theorem norm_logDeriv_riemannZeta_of_two_le {s : ℂ} (hs : (2 : ℝ) ≤ s.re) :
    ‖logDeriv riemannZeta s‖ ≤ zetaLogDerivBound := by
  have hs1 : 1 < s.re := by linarith
  have hsum : Summable fun n => ‖term (↗Λ) (2 : ℂ) n‖ := by
    have h2 : (1 : ℝ) < (2 : ℂ).re := by simp
    simpa [LSeriesSummable, summable_norm_iff] using LSeriesSummable_vonMangoldt h2
  rw [logDeriv_eq_neg_LSeries hs1, norm_neg, LSeries]
  exact tsum_of_norm_bounded hsum.hasSum fun n => term_two_le hs n

def rightEdge (t : ℝ) : ℂ :=
  2 + (t : ℂ) * I

theorem rightEdge_re (t : ℝ) : (rightEdge t).re = 2 := by
  simp [rightEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem norm_logDeriv_rightEdge (t : ℝ) :
    ‖logDeriv riemannZeta (rightEdge t)‖ ≤ zetaLogDerivBound :=
  norm_logDeriv_riemannZeta_of_two_le (by rw [rightEdge_re])

theorem one_sub_leftEdge_eq_rightEdge (t : ℝ) : 1 - leftEdge t = rightEdge (-t) := by
  rw [reflected_eq_neg_height, rightEdge]
  simp

theorem norm_logDeriv_riemannZeta_left (t : ℝ) :
    ‖logDeriv riemannZeta (leftEdge t)‖ ≤
      zetaLogDerivBound + ‖archimedeanSummand t‖ := by
  rw [logDeriv_riemannZeta_left, one_sub_leftEdge_eq_rightEdge]
  refine le_trans (norm_add_le _ _) ?_
  rw [norm_neg]
  exact add_le_add (norm_logDeriv_rightEdge (-t)) le_rfl

#print axioms Rebuild.LeftEdgeReflect.norm_logDeriv_riemannZeta_left
#print axioms Rebuild.LeftEdgeReflect.logDeriv_riemannZeta_left

end Rebuild.LeftEdgeReflect

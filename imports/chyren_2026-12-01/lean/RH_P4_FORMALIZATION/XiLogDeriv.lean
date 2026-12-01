import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# Logarithmic derivative of ξ off the polar set

Off `{0, 1}` and the zeros of `Gammaℝ`,

`ξ(s) = s (s - 1) Λ(s)` and `Λ(s) = ζ(s) Gammaℝ(s)`,

so

`ξ′/ξ(s) = ζ′/ζ(s) + 1/s + 1/(s - 1) + Gammaℝ′/Gammaℝ(s)`.

The identity is pointwise. On a rectangle whose horizontal sides lie at good heights,
the same identity is the integrand of the contour: `Φ · ξ′/ξ` and
`Φ · (ζ′/ζ + 1/s + 1/(s-1) + Gammaℝ′/Gammaℝ)` have the same four-side integral.
The horizontal remainder is not sent to a limit, and the Riemann hypothesis is not proved.
-/

open Complex Filter intervalIntegral Set

namespace Rebuild.XiLogDeriv

def rightEdge (t : ℝ) : ℂ := 2 + (t : ℂ) * I

def leftEdge (t : ℝ) : ℂ := -1 + (t : ℂ) * I

def horizontalPoint (σ T : ℝ) : ℂ := (σ : ℂ) + (T : ℂ) * I

/-- `T` is good when `σ ∈ [-1, 2]` at height `T` misses `s = 1` and the zeros of `ζ`. -/
def GoodHeight (T : ℝ) : Prop :=
  ∀ σ ∈ Icc (-1 : ℝ) 2, riemannZeta (horizontalPoint σ T) ≠ 0 ∧ horizontalPoint σ T ≠ 1

/-- `ξ(s) = s(s-1)Λ₀(s) + 1`, the entire function used in this corpus. -/
noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem riemannXi_eq_mul_completed {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1) :
    riemannXi s = s * (s - 1) * completedRiemannZeta s := by
  rw [riemannXi, completedRiemannZeta_eq]
  have hs1' : s - 1 ≠ 0 := sub_ne_zero.mpr hs1
  have hA : s * (s - 1) * (1 / s) = s - 1 := by
    calc
      s * (s - 1) * (1 / s) = (s * (1 / s)) * (s - 1) := by ring
      _ = (s * s⁻¹) * (s - 1) := by rw [one_div]
      _ = 1 * (s - 1) := by rw [mul_inv_cancel₀ hs0]
      _ = s - 1 := by ring
  have hB : s * (s - 1) * (1 / (1 - s)) = -s := by
    calc
      s * (s - 1) * (1 / (1 - s)) = s * ((s - 1) / (1 - s)) := by ring
      _ = s * ((s - 1) / -(s - 1)) := by
        congr 1
        rw [show (1 - s : ℂ) = -(s - 1) by ring]
      _ = s * -((s - 1) / (s - 1)) := by rw [div_neg]
      _ = s * -1 := by rw [div_self hs1']
      _ = -s := by ring
  have hdist :
      s * (s - 1) * (completedRiemannZeta₀ s - 1 / s - 1 / (1 - s)) =
        s * (s - 1) * completedRiemannZeta₀ s -
          s * (s - 1) * (1 / s) -
          s * (s - 1) * (1 / (1 - s)) := by ring
  rw [hdist, hA, hB]
  ring

theorem completed_eq_zeta_mul_gammaR {s : ℂ} (hs0 : s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    completedRiemannZeta s = riemannZeta s * Gammaℝ s := by
  rw [riemannZeta_def_of_ne_zero hs0, div_mul_cancel₀ _ hΓ]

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

theorem logDeriv_linearFactor {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1) :
    logDeriv (fun z : ℂ => z * (z - 1)) s = s⁻¹ + (s - 1)⁻¹ := by
  have h1 : s - 1 ≠ 0 := sub_ne_zero.mpr hs1
  have hderiv : HasDerivAt (fun z : ℂ => z * (z - 1)) ((s - 1) + s) s := by
    simpa using (hasDerivAt_id s).mul ((hasDerivAt_id s).sub_const 1)
  rw [logDeriv_apply, hderiv.deriv]
  have hden : s * (s - 1) ≠ 0 := mul_ne_zero hs0 h1
  field_simp [hden]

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

/-- Off `{0, 1}` and the zeros of `Λ` and `Gammaℝ`,
`ξ′/ξ = ζ′/ζ + 1/s + 1/(s-1) + Gammaℝ′/Gammaℝ`. -/
theorem logDeriv_riemannXi_split {s : ℂ} (hs0 : s ≠ 0) (hs1 : s ≠ 1)
    (hΛ : completedRiemannZeta s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    logDeriv riemannXi s =
      logDeriv riemannZeta s + s⁻¹ + (s - 1)⁻¹ + logDeriv Gammaℝ s := by
  have hlin : s * (s - 1) ≠ 0 := mul_ne_zero hs0 (sub_ne_zero.mpr hs1)
  have hnhd : (fun z => riemannXi z) =ᶠ[nhds s]
      fun z => z * (z - 1) * completedRiemannZeta z := by
    filter_upwards [isOpen_ne.mem_nhds hs0, isOpen_ne.mem_nhds hs1] with z hz0 hz1
    exact riemannXi_eq_mul_completed hz0 hz1
  have hder := hnhd.deriv_eq
  have hval : riemannXi s = s * (s - 1) * completedRiemannZeta s :=
    riemannXi_eq_mul_completed hs0 hs1
  have hsame : logDeriv riemannXi s =
      logDeriv (fun z => z * (z - 1) * completedRiemannZeta z) s := by
    rw [logDeriv_apply, logDeriv_apply, hder, hval]
  have hdlin : DifferentiableAt ℂ (fun z : ℂ => z * (z - 1)) s :=
    differentiableAt_id.mul (differentiableAt_id.sub_const 1)
  have hprod : logDeriv (fun z => z * (z - 1) * completedRiemannZeta z) s =
      logDeriv (fun z : ℂ => z * (z - 1)) s + logDeriv completedRiemannZeta s :=
    logDeriv_mul s hlin hΛ hdlin (differentiableAt_completedZeta hs0 hs1)
  rw [hsame, hprod, logDeriv_linearFactor hs0 hs1, logDeriv_completed_split hs0 hs1 hΛ hΓ]
  ring

theorem rightEdge_re (t : ℝ) : (rightEdge t).re = 2 := by
  simp [rightEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem leftEdge_re (t : ℝ) : (leftEdge t).re = -1 := by
  simp [leftEdge, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im, neg_re]

theorem horizontalPoint_re (σ T : ℝ) : (horizontalPoint σ T).re = σ := by
  simp [horizontalPoint, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem horizontalPoint_im (σ T : ℝ) : (horizontalPoint σ T).im = T := by
  simp [horizontalPoint, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem goodHeight_ne_zero {T : ℝ} (hT : GoodHeight T) : T ≠ 0 := by
  intro h0
  have h := hT 1 (by simp [mem_Icc])
  simp [horizontalPoint, h0] at h

theorem gammaR_ne_zero_of_re_eq_two {s : ℂ} (hs : s.re = 2) : Gammaℝ s ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  have hre : s.re = -((2 : ℝ) * n) := by
    rw [hn]
    simp
  rw [hs] at hre
  have hn0 : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  linarith

theorem gammaR_ne_zero_of_re_eq_neg_one {s : ℂ} (hs : s.re = -1) : Gammaℝ s ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  have hre : s.re = -((2 : ℝ) * n) := by
    rw [hn]
    simp
  rw [hs] at hre
  have hmul : (2 : ℝ) * n = 1 := by linarith
  have heq : (2 : ℕ) * n = 1 := by
    exact_mod_cast (show ((2 * n : ℕ) : ℝ) = 1 by rw [Nat.cast_mul]; simpa using hmul)
  omega

theorem gammaR_ne_zero_of_im {s : ℂ} (him : s.im ≠ 0) : Gammaℝ s ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  apply him
  rw [hn]
  simp

theorem completed_ne_zero_of_re_eq_two {s : ℂ} (hs : s.re = 2) : completedRiemannZeta s ≠ 0 := by
  have hs0 : s ≠ 0 := by
    intro h
    have : s.re = 0 := by rw [h]; simp
    linarith
  have hΓ : Gammaℝ s ≠ 0 := gammaR_ne_zero_of_re_eq_two hs
  have hζ : riemannZeta s ≠ 0 := riemannZeta_ne_zero_of_one_le_re (by rw [hs]; norm_num)
  rw [completed_eq_zeta_mul_gammaR hs0 hΓ]
  exact mul_ne_zero hζ hΓ

theorem completed_ne_zero_of_re_eq_neg_one {s : ℂ} (hs : s.re = -1) :
    completedRiemannZeta s ≠ 0 := by
  rw [← completedRiemannZeta_one_sub s]
  have hre : (1 - s).re = 2 := by
    rw [sub_re, one_re, hs]
    norm_num
  exact completed_ne_zero_of_re_eq_two hre

theorem logDeriv_riemannXi_split_right (t : ℝ) :
    logDeriv riemannXi (rightEdge t) =
      logDeriv riemannZeta (rightEdge t) + (rightEdge t)⁻¹ + ((rightEdge t) - 1)⁻¹ +
        logDeriv Gammaℝ (rightEdge t) := by
  have hs : (rightEdge t).re = 2 := rightEdge_re t
  have hs0 : rightEdge t ≠ 0 := by
    intro h
    have : (rightEdge t).re = 0 := by rw [h]; simp
    linarith
  have hs1 : rightEdge t ≠ 1 := by
    intro h
    have : (rightEdge t).re = 1 := by rw [h]; simp
    linarith
  exact logDeriv_riemannXi_split hs0 hs1 (completed_ne_zero_of_re_eq_two hs)
    (gammaR_ne_zero_of_re_eq_two hs)

theorem logDeriv_riemannXi_split_left (t : ℝ) :
    logDeriv riemannXi (leftEdge t) =
      logDeriv riemannZeta (leftEdge t) + (leftEdge t)⁻¹ + ((leftEdge t) - 1)⁻¹ +
        logDeriv Gammaℝ (leftEdge t) := by
  have hs : (leftEdge t).re = -1 := leftEdge_re t
  have hs0 : leftEdge t ≠ 0 := by
    intro h
    have : (leftEdge t).re = 0 := by rw [h]; simp
    linarith
  have hs1 : leftEdge t ≠ 1 := by
    intro h
    have : (leftEdge t).re = 1 := by rw [h]; simp
    linarith
  exact logDeriv_riemannXi_split hs0 hs1 (completed_ne_zero_of_re_eq_neg_one hs)
    (gammaR_ne_zero_of_re_eq_neg_one hs)

theorem logDeriv_riemannXi_split_horizontal {σ T : ℝ} (hT : GoodHeight T)
    (hσ : σ ∈ Icc (-1 : ℝ) 2) :
    logDeriv riemannXi (horizontalPoint σ T) =
      logDeriv riemannZeta (horizontalPoint σ T) + (horizontalPoint σ T)⁻¹ +
        ((horizontalPoint σ T) - 1)⁻¹ + logDeriv Gammaℝ (horizontalPoint σ T) := by
  set s := horizontalPoint σ T
  have hT0 : T ≠ 0 := goodHeight_ne_zero hT
  have him : s.im = T := horizontalPoint_im σ T
  have hs1 : s ≠ 1 := (hT σ hσ).2
  have hs0 : s ≠ 0 := by
    intro h0
    have : s.im = 0 := by rw [h0]; simp
    exact hT0 (him ▸ this)
  have hΓ : Gammaℝ s ≠ 0 := gammaR_ne_zero_of_im (him ▸ hT0)
  have hζ : riemannZeta s ≠ 0 := (hT σ hσ).1
  have hΛ : completedRiemannZeta s ≠ 0 := by
    rw [completed_eq_zeta_mul_gammaR hs0 hΓ]
    exact mul_ne_zero hζ hΓ
  exact logDeriv_riemannXi_split hs0 hs1 hΛ hΓ

/-- Counterclockwise contour on the rectangle with corners `-1 + A i` and `2 + B i`.
Bottom left to right, top right to left, right side upward, left side downward. -/
noncomputable def rectContour (f : ℂ → ℂ) (A B : ℝ) : ℂ :=
  ((∫ σ in (-1)..2, f (horizontalPoint σ A)) -
      (∫ σ in (-1)..2, f (horizontalPoint σ B))) +
    (I * (∫ t in A..B, f (rightEdge t))) -
    (I * (∫ t in A..B, f (leftEdge t)))

/-- At good heights `A` and `B`, `Φ · ξ′/ξ` and
`Φ · (ζ′/ζ + 1/s + 1/(s-1) + Gammaℝ′/Gammaℝ)` have the same rectangle contour. -/
theorem rectContour_riemannXi (Φ : ℂ → ℂ) {A B : ℝ} (hA : GoodHeight A) (hB : GoodHeight B) :
    rectContour (fun s => Φ s * logDeriv riemannXi s) A B =
      rectContour (fun s => Φ s * (logDeriv riemannZeta s + s⁻¹ + (s - 1)⁻¹ +
        logDeriv Gammaℝ s)) A B := by
  have hIcc : uIcc (-1 : ℝ) 2 = Icc (-1 : ℝ) 2 :=
    uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 2)
  have hbot : (∫ σ in (-1)..2, Φ (horizontalPoint σ A) * logDeriv riemannXi (horizontalPoint σ A)) =
      ∫ σ in (-1)..2, Φ (horizontalPoint σ A) * (logDeriv riemannZeta (horizontalPoint σ A) +
        (horizontalPoint σ A)⁻¹ + ((horizontalPoint σ A) - 1)⁻¹ +
        logDeriv Gammaℝ (horizontalPoint σ A)) := by
    refine intervalIntegral.integral_congr fun σ hσ => ?_
    rw [hIcc] at hσ
    rw [logDeriv_riemannXi_split_horizontal hA hσ]
  have htop : (∫ σ in (-1)..2, Φ (horizontalPoint σ B) * logDeriv riemannXi (horizontalPoint σ B)) =
      ∫ σ in (-1)..2, Φ (horizontalPoint σ B) * (logDeriv riemannZeta (horizontalPoint σ B) +
        (horizontalPoint σ B)⁻¹ + ((horizontalPoint σ B) - 1)⁻¹ +
        logDeriv Gammaℝ (horizontalPoint σ B)) := by
    refine intervalIntegral.integral_congr fun σ hσ => ?_
    rw [hIcc] at hσ
    rw [logDeriv_riemannXi_split_horizontal hB hσ]
  have hright : (∫ t in A..B, Φ (rightEdge t) * logDeriv riemannXi (rightEdge t)) =
      ∫ t in A..B, Φ (rightEdge t) * (logDeriv riemannZeta (rightEdge t) + (rightEdge t)⁻¹ +
        ((rightEdge t) - 1)⁻¹ + logDeriv Gammaℝ (rightEdge t)) := by
    refine intervalIntegral.integral_congr fun t _ => ?_
    rw [logDeriv_riemannXi_split_right t]
  have hleft : (∫ t in A..B, Φ (leftEdge t) * logDeriv riemannXi (leftEdge t)) =
      ∫ t in A..B, Φ (leftEdge t) * (logDeriv riemannZeta (leftEdge t) + (leftEdge t)⁻¹ +
        ((leftEdge t) - 1)⁻¹ + logDeriv Gammaℝ (leftEdge t)) := by
    refine intervalIntegral.integral_congr fun t _ => ?_
    rw [logDeriv_riemannXi_split_left t]
  unfold rectContour
  rw [hbot, htop, hright, hleft]

#print axioms Rebuild.XiLogDeriv.logDeriv_riemannXi_split
#print axioms Rebuild.XiLogDeriv.rectContour_riemannXi

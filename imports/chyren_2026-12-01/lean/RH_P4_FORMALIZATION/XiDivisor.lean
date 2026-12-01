import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Meromorphic.Divisor
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.NumberTheory.Harmonic.ZetaAsymp
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.ZetaZeros
import Mathlib.Topology.Order.Compact

/-!
# Divisor of the entire xi on a finite window

`ξ(s) = s(s-1)Λ₀(s) + 1` is entire. Its Mathlib divisor on `ℂ` is nonnegative, finite at every
point, and nonzero exactly at the zeros of `ξ`. Inside the closed window `0 ≤ Re ≤ 1`,
`|Im| ≤ T`, those zeros are exactly the zeros of `ζ`.

`zeroSideSum` is still an arbitrary list of real ordinates. This file does not sum a test
function over the divisor, does not mention `W`, and does not prove the Riemann hypothesis.
-/

open Complex Set MeromorphicOn

namespace Rebuild.XiDivisor

/-- `ξ(s) = s(s-1)Λ₀(s) + 1`, the same entire function as `Rebuild.EntireXi.riemannXi`. -/
noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem riemannXi_zero : riemannXi 0 = 1 := by
  simp [riemannXi]

theorem riemannXi_one : riemannXi 1 = 1 := by
  simp [riemannXi]

theorem analyticOnNhd_riemannXi : AnalyticOnNhd ℂ riemannXi univ :=
  differentiable_riemannXi.differentiableOn.analyticOnNhd isOpen_univ

/-- Off `{0, 1}`, `ξ(s) = s(s-1)Λ(s)`. -/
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

/-- The order is finite at every point, because `ξ(0) = 1`. -/
theorem analyticOrderAt_riemannXi_ne_top (z : ℂ) : analyticOrderAt riemannXi z ≠ ⊤ := by
  have h0 : analyticOrderAt riemannXi 0 = 0 := by
    rw [(differentiable_riemannXi.analyticAt 0).analyticOrderAt_eq_zero]
    simp [riemannXi_zero]
  exact analyticOnNhd_riemannXi.analyticOrderAt_ne_top_of_isPreconnected isPreconnected_univ
    (mem_univ 0) (mem_univ z) (by rw [h0]; exact ENat.zero_ne_top)

/-- The divisor is zero at `z` exactly when `ξ(z)` is not zero. -/
theorem divisor_eq_zero_iff (z : ℂ) :
    MeromorphicOn.divisor riemannXi univ z = 0 ↔ riemannXi z ≠ 0 := by
  rw [analyticOnNhd_riemannXi.divisor_apply (mem_univ z), WithTop.untop₀_eq_zero]
  have hord := (differentiable_riemannXi.analyticAt z).analyticOrderAt_eq_zero
  have hfin := analyticOrderAt_riemannXi_ne_top z
  constructor
  · intro h
    rcases h with h0 | htop
    · obtain ⟨n, hn⟩ := ENat.ne_top_iff_exists.mp hfin
      rw [← hn, ENat.map_coe] at h0
      have hn0 : n = 0 := by
        have hzn : (n : ℤ) = 0 := by
          simpa [WithTop.untop₀_coe, WithTop.untop₀_zero] using congrArg WithTop.untop₀ h0
        exact Nat.cast_eq_zero.mp hzn
      rw [hn0, ENat.coe_zero] at hn
      exact hord.mp hn.symm
    · exact absurd (ENat.map_eq_top_iff.mp htop) hfin
  · intro hne
    refine Or.inl ?_
    rw [hord.mpr hne, ENat.map_zero]
    rfl

theorem divisor_ne_zero_iff (z : ℂ) :
    MeromorphicOn.divisor riemannXi univ z ≠ 0 ↔ riemannXi z = 0 := by
  simpa using (divisor_eq_zero_iff z).not

/-- The closed window `0 ≤ Re ≤ 1`, `-T ≤ Im ≤ T`. -/
def closedStripWindow (T : ℝ) : Set ℂ :=
  {z | 0 ≤ z.re ∧ z.re ≤ 1 ∧ -T ≤ z.im ∧ z.im ≤ T}

theorem closedStripWindow_eq (T : ℝ) :
    closedStripWindow T =
      (fun p : ℝ × ℝ => (p.1 : ℂ) + (p.2 : ℂ) * I) '' (Icc 0 1 ×ˢ Icc (-T) T) := by
  ext z
  constructor
  · intro hz
    refine ⟨(z.re, z.im), ?_, z.re_add_im⟩
    exact ⟨⟨hz.1, hz.2.1⟩, ⟨hz.2.2.1, hz.2.2.2⟩⟩
  · rintro ⟨⟨x, y⟩, ⟨⟨hx0, hx1⟩, ⟨hy0, hy1⟩⟩, rfl⟩
    have hre : ((x : ℂ) + (y : ℂ) * I).re = x := by
      simp [add_re, ofReal_re, ofReal_im, mul_re, I_re, I_im]
    have him : ((x : ℂ) + (y : ℂ) * I).im = y := by
      simp [add_im, ofReal_re, ofReal_im, mul_im, I_re, I_im]
    simp [closedStripWindow, hre, him, hx0, hx1, hy0, hy1]

theorem isCompact_closedStripWindow (T : ℝ) : IsCompact (closedStripWindow T) := by
  rw [closedStripWindow_eq]
  refine IsCompact.image (isCompact_Icc.prod isCompact_Icc) ?_
  fun_prop

/-- `Γ_ℝ` has no zero in the closed window except possibly the origin, and the origin is not a
zero of `ξ`. -/
theorem gammaR_ne_zero_of_window {T : ℝ} {z : ℂ} (hz : z ∈ closedStripWindow T) (hz0 : z ≠ 0) :
    Gammaℝ z ≠ 0 := by
  intro hΓ
  obtain ⟨n, hn⟩ := Gammaℝ_eq_zero_iff.mp hΓ
  have hre : z.re = -((2 : ℝ) * n) := by
    rw [hn]
    simp [neg_re, mul_re, re_ofNat, natCast_re, natCast_im]
  have hle : (0 : ℝ) ≤ -((2 : ℝ) * n) := by simpa [hre] using hz.1
  have hnn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  have hmul : (2 : ℝ) * n = 0 := by nlinarith
  have hn0 : n = 0 := Nat.cast_eq_zero.mp ((mul_eq_zero.mp hmul).resolve_left (by norm_num))
  apply hz0
  rw [hn0] at hn
  simpa using hn

theorem completed_eq_zeta_mul_gammaR {s : ℂ} (hs0 : s ≠ 0) (hΓ : Gammaℝ s ≠ 0) :
    completedRiemannZeta s = riemannZeta s * Gammaℝ s := by
  rw [riemannZeta_def_of_ne_zero hs0, div_mul_cancel₀ _ hΓ]

theorem riemannXi_eq_zero_iff_zeta {z : ℂ} (hz0 : z ≠ 0) (hz1 : z ≠ 1) (hΓ : Gammaℝ z ≠ 0) :
    riemannXi z = 0 ↔ riemannZeta z = 0 := by
  constructor
  · intro hξ
    rw [riemannXi_eq_mul_completed hz0 hz1, completed_eq_zeta_mul_gammaR hz0 hΓ] at hξ
    have hprod : (z * (z - 1)) * (riemannZeta z * Gammaℝ z) = 0 := by
      simpa [mul_assoc] using hξ
    rcases mul_eq_zero.mp hprod with hpoly | hfac
    · exact absurd hpoly (mul_ne_zero hz0 (sub_ne_zero.mpr hz1))
    · rcases mul_eq_zero.mp hfac with hζ | hG
      · exact hζ
      · exact absurd hG hΓ
  · intro hζ
    rw [riemannXi_eq_mul_completed hz0 hz1, completed_eq_zeta_mul_gammaR hz0 hΓ, hζ]
    ring

/-- Inside the window, `ξ` and `ζ` vanish at the same points. -/
theorem riemannXi_eq_zero_iff_riemannZeta {T : ℝ} {z : ℂ} (hz : z ∈ closedStripWindow T) :
    riemannXi z = 0 ↔ riemannZeta z = 0 := by
  by_cases hz0 : z = 0
  · subst hz0
    constructor
    · intro h
      exfalso
      exact one_ne_zero (riemannXi_zero.symm.trans h)
    · intro h
      exfalso
      exact (by norm_num : (-1 / 2 : ℂ) ≠ 0) (riemannZeta_zero.symm.trans h)
  by_cases hz1 : z = 1
  · subst hz1
    constructor
    · intro h
      exfalso
      exact one_ne_zero (riemannXi_one.symm.trans h)
    · intro h
      exfalso
      exact riemannZeta_one_ne_zero h
  exact riemannXi_eq_zero_iff_zeta hz0 hz1 (gammaR_ne_zero_of_window hz hz0)

/-- The points of the window where the divisor of `ξ` is nonzero are the zeros of `ζ` there. -/
theorem divisor_support_inter_window (T : ℝ) :
    {z | z ∈ closedStripWindow T ∧ MeromorphicOn.divisor riemannXi univ z ≠ 0} =
      closedStripWindow T ∩ riemannZetaZeros := by
  ext z
  simp only [mem_setOf_eq, mem_inter_iff, mem_riemannZetaZeros]
  constructor
  · intro ⟨hz, hd⟩
    exact ⟨hz, (riemannXi_eq_zero_iff_riemannZeta hz).mp ((divisor_ne_zero_iff z).mp hd)⟩
  · intro ⟨hz, hζ⟩
    exact ⟨hz, (divisor_ne_zero_iff z).mpr ((riemannXi_eq_zero_iff_riemannZeta hz).mpr hζ)⟩

theorem finite_divisor_support_window (T : ℝ) :
    {z | z ∈ closedStripWindow T ∧ MeromorphicOn.divisor riemannXi univ z ≠ 0}.Finite := by
  rw [divisor_support_inter_window]
  exact (isCompact_closedStripWindow T).inter_riemannZetaZeros_finite

end Rebuild.XiDivisor

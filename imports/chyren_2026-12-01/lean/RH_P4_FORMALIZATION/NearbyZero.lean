import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Deligne
import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# A simple zero makes `ξ′/ξ` larger than every linear bound

If `ξ(ρ) = 0` and `ξ′(ρ) ≠ 0`, then near `ρ`

`ξ′/ξ(z) = 1/(z − ρ) + (regular term)`.

The regular term stays bounded, so `‖ξ′/ξ‖` exceeds every constant in every
neighborhood of `ρ`. Consequently there is no real `C` such that
`‖ξ′/ξ(z)‖ ≤ C (1 + ‖z‖)` at every point where `ξ` does not vanish.

The hypothesis is one simple zero. This file does not produce that zero, and
it does not prove the Riemann hypothesis.
-/

open Complex Metric Set Filter
open scoped Topology

namespace Rebuild.NearbyZero

noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem riemannXi_zero : riemannXi 0 = 1 := by
  simp [riemannXi]

private lemma norm_logDeriv_factor {ρ z : ℂ} {g : ℂ → ℂ}
    (hz : z ≠ ρ) (hg : g z ≠ 0)
    (hdg : DifferentiableAt ℂ g z) :
    logDeriv (fun w => (w - ρ) * g w) z = 1 / (z - ρ) + logDeriv g z := by
  have hsub : DifferentiableAt ℂ (fun w => w - ρ) z := differentiableAt_id.sub_const _
  have hsub_val : (z - ρ) ≠ 0 := sub_ne_zero.mpr hz
  rw [logDeriv_mul z hsub_val hg hsub hdg]
  congr 1
  simp [logDeriv_apply, deriv_id'']

/-- Near a simple zero, `‖ξ′/ξ‖` exceeds any prescribed real, at a point within
distance `1` of the zero. -/
theorem exists_logDeriv_gt_near_simple_zero {ρ : ℂ}
    (hρ : riemannXi ρ = 0) (hρ' : deriv riemannXi ρ ≠ 0) (K : ℝ) :
    ∃ z : ℂ, z ≠ ρ ∧ ‖z - ρ‖ < 1 ∧ riemannXi z ≠ 0 ∧
      K < ‖logDeriv riemannXi z‖ := by
  have ha : AnalyticAt ℂ riemannXi ρ := differentiable_riemannXi.analyticAt ρ
  have hord : analyticOrderAt riemannXi ρ = 1 :=
    ha.analyticOrderAt_eq_one_of_zero_deriv_ne_zero hρ hρ'
  obtain ⟨g, hg, hgρ, heq⟩ := (ha.analyticOrderAt_eq_natCast).mp hord
  have hg_an : ∀ᶠ w in 𝓝 ρ, AnalyticAt ℂ g w := hg.eventually_analyticAt
  have hcont_g : ContinuousAt g ρ := hg.continuousAt
  have hcont_dg : ContinuousAt (deriv g) ρ := hg.deriv.continuousAt
  have hgρ_pos : 0 < ‖g ρ‖ := norm_pos_iff.mpr hgρ
  have hhalf : ∀ᶠ w in 𝓝 ρ, ‖g ρ‖ / 2 ≤ ‖g w‖ := by
    rw [Metric.eventually_nhds_iff]
    obtain ⟨δ, hδ, hδ'⟩ := Metric.continuousAt_iff.mp hcont_g (‖g ρ‖ / 2) (by positivity)
    refine ⟨δ, hδ, fun w hw => ?_⟩
    have hdist : ‖g w - g ρ‖ < ‖g ρ‖ / 2 := by
      have := hδ' hw
      rwa [dist_eq_norm] at this
    have hlower : ‖g ρ‖ ≤ ‖g w‖ + ‖g w - g ρ‖ := by
      have hsum : g w + (g ρ - g w) = g ρ := by ring
      calc
        ‖g ρ‖ = ‖g w + (g ρ - g w)‖ := by rw [hsum]
        _ ≤ ‖g w‖ + ‖g ρ - g w‖ := norm_add_le _ _
        _ = ‖g w‖ + ‖g w - g ρ‖ := by rw [norm_sub_rev]
    linarith
  have hderiv_bdd : ∀ᶠ w in 𝓝 ρ, ‖deriv g w‖ ≤ ‖deriv g ρ‖ + 1 := by
    rw [Metric.eventually_nhds_iff]
    obtain ⟨δ, hδ, hδ'⟩ := Metric.continuousAt_iff.mp hcont_dg 1 (by norm_num)
    refine ⟨δ, hδ, fun w hw => ?_⟩
    have hdist : ‖deriv g w - deriv g ρ‖ < 1 := by
      simpa [dist_eq_norm, dist_comm] using hδ' hw
    have : ‖deriv g w‖ ≤ ‖deriv g ρ‖ + ‖deriv g w - deriv g ρ‖ := by
      simpa [add_sub_cancel] using norm_add_le (deriv g ρ) (deriv g w - deriv g ρ)
    linarith
  have hpack := hhalf.and (hderiv_bdd.and (heq.and hg_an))
  rw [_root_.eventually_nhds_iff] at hpack
  obtain ⟨U, hU, hUopen, hUρ⟩ := hpack
  obtain ⟨r, hr0, hrU⟩ := Metric.isOpen_iff.mp hUopen ρ hUρ
  set M : ℝ := 2 * (‖deriv g ρ‖ + 1) / ‖g ρ‖
  have hM : 0 ≤ M := by positivity
  set ε : ℝ := min (min (r / 2) (1 / 2)) (1 / (M + |K| + 1))
  have hεr : ε ≤ r / 2 := le_trans (min_le_left _ _) (min_le_left _ _)
  have hε1 : ε ≤ 1 / 2 := le_trans (min_le_left _ _) (min_le_right _ _)
  have hεK : ε ≤ 1 / (M + |K| + 1) := min_le_right _ _
  have hden : 0 < M + |K| + 1 := by positivity
  have hε : 0 < ε := by
    have h1 : 0 < r / 2 := by linarith
    have h2 : 0 < (1 : ℝ) / 2 := by norm_num
    have h3 : 0 < 1 / (M + |K| + 1) := one_div_pos.mpr hden
    exact lt_min (lt_min h1 h2) h3
  set z : ℂ := ρ + ε
  have hz_dist : ‖z - ρ‖ = ε := by simp [z, norm_real, abs_of_pos hε]
  have hz_ne : z ≠ ρ := by
    intro h
    have : ‖z - ρ‖ = 0 := by simp [h]
    linarith [hz_dist]
  have hz_ball : z ∈ ball ρ r := by
    rw [mem_ball, dist_eq_norm, hz_dist]
    linarith [hεr]
  have hzU : z ∈ U := hrU hz_ball
  have hgz_le : ‖g ρ‖ / 2 ≤ ‖g z‖ := (hU z hzU).1
  have hdg_le : ‖deriv g z‖ ≤ ‖deriv g ρ‖ + 1 := (hU z hzU).2.1
  have heq_z : ∀ w ∈ U, riemannXi w = (w - ρ) ^ 1 • g w := fun w hw => (hU w hw).2.2.1
  have hga : AnalyticAt ℂ g z := (hU z hzU).2.2.2
  have hdg : DifferentiableAt ℂ g z := hga.differentiableAt
  have hgz_pos : 0 < ‖g z‖ := lt_of_lt_of_le (by positivity : 0 < ‖g ρ‖ / 2) hgz_le
  have hgz : g z ≠ 0 := norm_pos_iff.mp hgz_pos
  have hξz : riemannXi z = (z - ρ) * g z := by
    simpa [pow_one, smul_eq_mul] using heq_z z hzU
  have hξ_ne : riemannXi z ≠ 0 := by
    rw [hξz]
    exact mul_ne_zero (sub_ne_zero.mpr hz_ne) hgz
  have hagree : riemannXi =ᶠ[𝓝 z] fun w => (w - ρ) * g w := by
    have hrad : 0 < r - ε := by linarith [hεr]
    filter_upwards [ball_mem_nhds z hrad] with w hw
    have hwU : w ∈ U := hrU <| by
      rw [mem_ball, dist_eq_norm] at hw ⊢
      calc
        ‖w - ρ‖ ≤ ‖w - z‖ + ‖z - ρ‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
        _ < (r - ε) + ε := by linarith [hw, hz_dist]
        _ = r := by ring
    simpa [pow_one, smul_eq_mul] using heq_z w hwU
  have hlog : logDeriv riemannXi z = 1 / (z - ρ) + logDeriv g z := by
    have hderiv := hagree.deriv_eq
    rw [logDeriv_apply, hderiv, hξz]
    have hprod := norm_logDeriv_factor hz_ne hgz hdg
    rw [logDeriv_apply] at hprod
    -- hprod equates the product's log deriv; unfold both sides
    simpa [logDeriv_apply] using hprod
  have hreg : ‖logDeriv g z‖ ≤ M := by
    rw [logDeriv_apply, norm_div]
    have hden' : 0 < ‖g ρ‖ / 2 := by positivity
    have hnum : ‖deriv g z‖ ≤ ‖deriv g ρ‖ + 1 := hdg_le
    have hfrac : ‖deriv g z‖ / ‖g z‖ ≤ (‖deriv g ρ‖ + 1) / (‖g ρ‖ / 2) := by
      have hnum0 : 0 ≤ ‖deriv g ρ‖ + 1 := by positivity
      calc
        ‖deriv g z‖ / ‖g z‖ ≤ (‖deriv g ρ‖ + 1) / ‖g z‖ := by
          gcongr
        _ ≤ (‖deriv g ρ‖ + 1) / (‖g ρ‖ / 2) := by
          gcongr
    have hM' : (‖deriv g ρ‖ + 1) / (‖g ρ‖ / 2) = M := by
      simp [M]
      field_simp [hgρ_pos.ne']
    linarith
  have hpole : ‖1 / (z - ρ)‖ = 1 / ε := by
    rw [norm_div, norm_one, hz_dist]
  have hlow : 1 / ε - M ≤ ‖logDeriv riemannXi z‖ := by
    rw [hlog]
    have htri : ‖1 / (z - ρ)‖ ≤ ‖1 / (z - ρ) + logDeriv g z‖ + ‖logDeriv g z‖ := by
      have hsum : (1 / (z - ρ) + logDeriv g z) + (-logDeriv g z) = 1 / (z - ρ) := by ring
      calc
        ‖1 / (z - ρ)‖ = ‖(1 / (z - ρ) + logDeriv g z) + (-logDeriv g z)‖ := by rw [hsum]
        _ ≤ ‖1 / (z - ρ) + logDeriv g z‖ + ‖-logDeriv g z‖ := norm_add_le _ _
        _ = ‖1 / (z - ρ) + logDeriv g z‖ + ‖logDeriv g z‖ := by rw [norm_neg]
    linarith [htri, hreg, hpole]
  have hbig : K < 1 / ε - M := by
    have hmul : ε * (M + |K| + 1) ≤ 1 := by rwa [le_div_iff₀ hden] at hεK
    have hinv : M + |K| + 1 ≤ 1 / ε := by rwa [le_div_iff₀ hε, mul_comm]
    have habs : K ≤ |K| := le_abs_self K
    linarith
  refine ⟨z, hz_ne, ?_, hξ_ne, lt_of_lt_of_le hbig hlow⟩
  rw [hz_dist]
  linarith

/-- One simple zero forbids a linear majorant of `ξ′/ξ` on the whole zero-free set. -/
theorem not_linear_bound_of_simple_zero {ρ : ℂ}
    (hρ : riemannXi ρ = 0) (hρ' : deriv riemannXi ρ ≠ 0) (C : ℝ) :
    ∃ z : ℂ, riemannXi z ≠ 0 ∧ C * (1 + ‖z‖) < ‖logDeriv riemannXi z‖ := by
  by_cases hC : C ≤ 0
  · obtain ⟨z, -, -, hξ, hgt⟩ := exists_logDeriv_gt_near_simple_zero hρ hρ' 0
    refine ⟨z, hξ, lt_of_le_of_lt ?_ hgt⟩
    have : C * (1 + ‖z‖) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg hC (by positivity)
    linarith
  · have hC0 : 0 < C := lt_of_not_ge hC
    obtain ⟨z, -, hdist, hξ, hgt⟩ :=
      exists_logDeriv_gt_near_simple_zero hρ hρ' (C * (1 + ‖ρ‖ + 1))
    refine ⟨z, hξ, lt_of_le_of_lt ?_ hgt⟩
    have hznorm : ‖z‖ < ‖ρ‖ + 1 := by
      calc
        ‖z‖ = ‖ρ + (z - ρ)‖ := by ring_nf
        _ ≤ ‖ρ‖ + ‖z - ρ‖ := norm_add_le _ _
        _ < ‖ρ‖ + 1 := by linarith
    have : C * (1 + ‖z‖) ≤ C * (1 + ‖ρ‖ + 1) := by
      apply mul_le_mul_of_nonneg_left _ hC0.le
      linarith
    exact this

#print axioms Rebuild.NearbyZero.exists_logDeriv_gt_near_simple_zero
#print axioms Rebuild.NearbyZero.not_linear_bound_of_simple_zero

end Rebuild.NearbyZero

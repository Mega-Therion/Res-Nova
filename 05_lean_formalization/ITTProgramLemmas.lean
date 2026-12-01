import Mathlib

/-!
# SM-from-ITT program: items 2, 3, 4 and 7 (2026-12-01)

* **Item 2, CP² generation count.** The Hirzebruch–Riemann–Roch polynomial for O(k) on CP² is
  χ = (k+1)(k+2)/2; at k = 1 it is 3. This proves the polynomial identity and its values, not HRR.
* **Item 3, two-channel model.** If the left and right channels are independent and each fires with
  probability θ, then P(L ∨ R) = θ + θ − θ·θ = 1 − (1−θ)² = θ(2−θ), and P(L ∧ R) = θ².
  So κ² = θ(2−θ) is exactly the independence assumption.
* **Item 4, trit no-go.** Take ω with ω³ = 1, ω ≠ 1. The states (1,1,1) and (1,ω,ω²) give identical
  outcome statistics in the computational basis (every |amplitude|² = 1). Their zeroth Fourier
  amplitudes differ (3 vs 0). So a single three-outcome measurement cannot fix a qutrit: the
  trit→Born bridge needs further measurement contexts, which is an extra axiom.
* **Item 7, μ_std as a Fisher angle.** μ_std(x) = x/√(1+x²) = sin(arctan x), and arcsin(μ_std x) =
  arctan x, whose derivative is 1/(1+x²). The Bernoulli–Fisher angle of the chirality m = μ is
  arcsin m, so μ_std is exactly the interpolation whose Fisher angle equals the slope angle
  arctan x. This is an equivalent statement of the selection, not a derivation of it.
-/

namespace ITTProgram

theorem cp2_hrr_polynomial (k : ℤ) : k ^ 2 + 3 * k + 2 = (k + 1) * (k + 2) := by ring
theorem cp2_three_generations : ((1 : ℤ) + 1) * (1 + 2) / 2 = 3 := by norm_num
theorem cp2_charge_minus_one_empty : ((-1 : ℤ) + 1) * (-1 + 2) / 2 = 0 := by norm_num

theorem two_channel_union (θ : ℝ) : θ + θ - θ * θ = θ * (2 - θ) := by ring
theorem two_channel_complement (θ : ℝ) : 1 - (1 - θ) ^ 2 = θ * (2 - θ) := by ring

theorem cube_root_sum {ω : ℂ} (h3 : ω ^ 3 = 1) (h1 : ω ≠ 1) : 1 + ω + ω ^ 2 = 0 := by
  have h : (ω - 1) * (ω ^ 2 + ω + 1) = 0 := by linear_combination h3
  rcases mul_eq_zero.mp h with h | h
  · exact absurd (sub_eq_zero.mp h) h1
  · linear_combination h

theorem cube_root_unit_normSq {ω : ℂ} (h3 : ω ^ 3 = 1) : Complex.normSq ω = 1 := by
  have h : Complex.normSq ω ^ 3 = 1 := by rw [← map_pow, h3, map_one]
  exact (pow_eq_one_iff_of_nonneg (Complex.normSq_nonneg ω) (by norm_num)).mp h

/-- Same computational-basis statistics, different Fourier statistics. -/
theorem trit_no_go {ω : ℂ} (h3 : ω ^ 3 = 1) (h1 : ω ≠ 1) :
    (Complex.normSq 1 = Complex.normSq ω ∧ Complex.normSq 1 = Complex.normSq (ω ^ 2)) ∧
    ((1 : ℂ) + 1 + 1 ≠ 1 + ω + ω ^ 2) := by
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · rw [map_one, cube_root_unit_normSq h3]
  · rw [map_one, map_pow, cube_root_unit_normSq h3, one_pow]
  · rw [cube_root_sum h3 h1]; norm_num

noncomputable def muStd (x : ℝ) : ℝ := x / Real.sqrt (1 + x ^ 2)

theorem muStd_eq_sin_arctan (x : ℝ) : muStd x = Real.sin (Real.arctan x) := by
  rw [Real.sin_arctan]; rfl

theorem fisher_angle_is_arctan (x : ℝ) : Real.arcsin (muStd x) = Real.arctan x := by
  rw [muStd_eq_sin_arctan]
  exact Real.arcsin_sin (Real.neg_pi_div_two_lt_arctan x).le (Real.arctan_lt_pi_div_two x).le

theorem fisher_angle_rate (x : ℝ) : HasDerivAt Real.arctan (1 / (1 + x ^ 2)) x :=
  Real.hasDerivAt_arctan x

end ITTProgram

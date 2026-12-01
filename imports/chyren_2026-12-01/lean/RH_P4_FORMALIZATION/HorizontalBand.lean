import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic

/-!
# A polynomial envelope is enough to kill a horizontal side

On the segment from real part `-1` to real part `2`, suppose a continuous density
`L` grows at most like `|T| ^ k` and a test amplitude `φ` decays at least like
`|T| ^ (-(k + 2))`. The product integrates to something `O(|T| ^ (-2))`.

`L` is any function with that bound. Specializing it to `ζ′/ζ(σ + iT)` requires a
separate proof that some sequence of heights obeys the envelope. This file does not
choose those heights and does not prove a `log²` bound.
-/

open Complex intervalIntegral MeasureTheory Set

namespace Rebuild.HorizontalBand

theorem norm_segmentIntegral_le {φ L : ℝ → ℂ} {M B : ℝ} (hM : 0 ≤ M)
    (hφ : ∀ σ ∈ Icc (-1 : ℝ) 2, ‖φ σ‖ ≤ M) (hL : ∀ σ ∈ Icc (-1 : ℝ) 2, ‖L σ‖ ≤ B) :
    ‖∫ σ in (-1 : ℝ)..2, φ σ * L σ‖ ≤ M * B * 3 := by
  refine (intervalIntegral.norm_integral_le_of_norm_le_const (C := M * B) ?_).trans ?_
  · intro σ hσ
    have hmin : min (-1 : ℝ) 2 = -1 := by norm_num
    have hmax : max (-1 : ℝ) 2 = 2 := by norm_num
    rw [uIoc, hmin, hmax, mem_Ioc] at hσ
    have hσ' : σ ∈ Icc (-1 : ℝ) 2 := ⟨hσ.1.le, hσ.2⟩
    exact (norm_mul_le _ _).trans <| mul_le_mul (hφ σ hσ') (hL σ hσ') (norm_nonneg _) hM
  · have habs : |2 - (-1 : ℝ)| = 3 := by norm_num
    rw [habs]

/-- Decay of order `k + 2` absorbs growth of order `k`, with two powers of `|T|` left over. -/
theorem norm_segmentIntegral_poly_le {T : ℝ} (hT : 1 ≤ |T|) {k : ℕ} {C K : ℝ}
    (hC : 0 ≤ C) (hK : 0 ≤ K) {φ L : ℝ → ℂ}
    (hφ : ∀ σ ∈ Icc (-1 : ℝ) 2, ‖φ σ‖ ≤ K / |T| ^ (k + 2))
    (hL : ∀ σ ∈ Icc (-1 : ℝ) 2, ‖L σ‖ ≤ C * |T| ^ k) :
    ‖∫ σ in (-1 : ℝ)..2, φ σ * L σ‖ ≤ 3 * K * C / |T| ^ 2 := by
  have hpow : 0 < |T| ^ (k + 2) := by positivity
  have hM : 0 ≤ K / |T| ^ (k + 2) := div_nonneg hK hpow.le
  have hB : 0 ≤ C * |T| ^ k := mul_nonneg hC (by positivity)
  have hInt := norm_segmentIntegral_le hM hφ hL
  have hprod :
      (K / |T| ^ (k + 2)) * (C * |T| ^ k) * 3 = 3 * K * C / |T| ^ 2 := by
    have hT0 : |T| ≠ 0 := by linarith
    field_simp [hT0]
    ring
  linarith [hprod ▸ hInt]

end Rebuild.HorizontalBand

#print axioms Rebuild.HorizontalBand.norm_segmentIntegral_le
#print axioms Rebuild.HorizontalBand.norm_segmentIntegral_poly_le

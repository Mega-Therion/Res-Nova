import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Complex
import Mathlib.NumberTheory.LSeries.HurwitzZetaValues
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Topology.MetricSpace.ProperSpace
import Mathlib.Topology.Order.Compact

/-!
# A disk majorant of `ξ` on `Re ≥ 1`

The closed disk of radius `1` about `2 + iT` lies in `Re ≥ 1`. It meets the line
`Re = 1` at the single point `1 + iT`, and it meets the pole of `ζ` only when
`T = 0`, at `s = 1`, where `ξ` takes the value `1`.

`ξ(s) = s(s-1)Λ₀(s) + 1` is entire, so `‖ξ‖` attains a finite maximum on this
disk. `xiDiskBound T` is that least upper bound. At `T = 0` the center is `2`
and `ξ(2) = π/3`, so the bound is at least `π/3`. The same disk makes the single
Dirichlet term `2^{-s}` at most `1/2`.

This file does not enter the open strip, does not sum residues, and does not
mention a Weil functional.
-/

open Complex Metric Set

namespace Rebuild.DiskMajorant

/-- The entire function `ξ(s) = s(s-1)Λ₀(s) + 1`. -/
noncomputable def riemannXi (s : ℂ) : ℂ :=
  s * (s - 1) * completedRiemannZeta₀ s + 1

theorem differentiable_riemannXi : Differentiable ℂ riemannXi := by
  unfold riemannXi
  exact (((differentiable_id.mul (differentiable_id.sub_const (1 : ℂ))).mul
    differentiable_completedZeta₀).add (differentiable_const (1 : ℂ)))

theorem continuous_riemannXi : Continuous riemannXi :=
  differentiable_riemannXi.continuous

theorem riemannXi_one : riemannXi 1 = 1 := by
  simp [riemannXi]

/-- Center `c(T) = 2 + iT`. -/
noncomputable def diskCenter (T : ℝ) : ℂ :=
  2 + (T : ℂ) * I

theorem diskCenter_re (T : ℝ) : (diskCenter T).re = 2 := by
  simp [diskCenter, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem diskCenter_zero : diskCenter 0 = 2 := by
  simp [diskCenter]

/-- Every point of the closed disk has real part at least `1`. -/
theorem closedDisk_re_ge {T : ℝ} {s : ℂ} (hs : ‖s - diskCenter T‖ ≤ 1) : 1 ≤ s.re := by
  have hre : -‖s - diskCenter T‖ ≤ (s - diskCenter T).re :=
    (neg_le_neg (abs_re_le_norm (s - diskCenter T))).trans (neg_abs_le _)
  have hsplit : s.re = (diskCenter T).re + (s - diskCenter T).re := by
    simp [sub_eq_add_neg, add_re]
  rw [hsplit, diskCenter_re]
  linarith

/-- The set of values `‖ξ‖` takes on the closed disk. -/
noncomputable def xiNormOnDisk (T : ℝ) : Set ℝ :=
  (fun s => ‖riemannXi s‖) '' closedBall (diskCenter T) 1

/-- Least upper bound of `‖ξ‖` on the closed disk. Finite because `ξ` is continuous. -/
noncomputable def xiDiskBound (T : ℝ) : ℝ :=
  sSup (xiNormOnDisk T)

theorem xiNormOnDisk_nonempty (T : ℝ) : (xiNormOnDisk T).Nonempty := by
  refine ⟨‖riemannXi (diskCenter T)‖, diskCenter T, ?_, rfl⟩
  simp [mem_closedBall, dist_self]

theorem bddAbove_xiNormOnDisk (T : ℝ) : BddAbove (xiNormOnDisk T) := by
  refine (isCompact_closedBall (diskCenter T) 1).bddAbove_image ?_
  exact (continuous_norm.comp continuous_riemannXi).continuousOn

theorem norm_riemannXi_le_xiDiskBound {T : ℝ} {s : ℂ} (hs : ‖s - diskCenter T‖ ≤ 1) :
    ‖riemannXi s‖ ≤ xiDiskBound T := by
  rw [← mem_closedBall_iff_norm] at hs
  exact le_csSup (bddAbove_xiNormOnDisk T) ⟨s, hs, rfl⟩

theorem norm_riemannXi_le_xiDiskBound_of_circle {T : ℝ} {s : ℂ} (hs : ‖s - diskCenter T‖ = 1) :
    ‖riemannXi s‖ ≤ xiDiskBound T :=
  norm_riemannXi_le_xiDiskBound (le_of_eq hs)

/-- At height `0` the center is `2`, and `ξ(2) = π/3`. -/
theorem riemannXi_two : riemannXi 2 = (Real.pi : ℂ) / 3 := by
  have hsub : completedRiemannZeta₀ 2 - 1 / (2 : ℂ) - 1 / (1 - 2) = completedRiemannZeta 2 :=
    (completedRiemannZeta_eq (2 : ℂ)).symm
  have h0 : completedRiemannZeta₀ 2 =
      completedRiemannZeta 2 + 1 / (1 - 2) + 1 / (2 : ℂ) :=
    eq_add_of_sub_eq (eq_add_of_sub_eq hsub)
  have hmul : riemannXi 2 = (2 : ℂ) * completedRiemannZeta 2 := by
    calc
      riemannXi 2 = (2 : ℂ) * (2 - 1) * completedRiemannZeta₀ 2 + 1 := by
        simp [riemannXi]
      _ = (2 : ℂ) * completedRiemannZeta₀ 2 + 1 := by ring
      _ = (2 : ℂ) * (completedRiemannZeta 2 + 1 / (1 - 2) + 1 / (2 : ℂ)) + 1 := by
        rw [h0]
      _ = (2 : ℂ) * completedRiemannZeta 2 := by
        have hden : (1 - 2 : ℂ) = -1 := by ring
        rw [hden]
        field_simp
        ring
  have hsum : completedRiemannZeta 2 =
      (Real.pi : ℂ) ^ (-(2 : ℂ) / 2) * Gamma ((2 : ℂ) / 2) *
        ∑' n : ℕ, 1 / (n : ℂ) ^ (2 : ℂ) :=
    completedZeta_eq_tsum_of_one_lt_re (by norm_num : (1 : ℝ) < (2 : ℂ).re)
  have hhalf : (2 : ℂ) / 2 = 1 := by ring
  have hneg : -(2 : ℂ) / 2 = -1 := by ring
  have hΓ : Gamma ((2 : ℂ) / 2) = 1 := by rw [hhalf, Gamma_one]
  have hπ : (Real.pi : ℂ) ^ (-(2 : ℂ) / 2) = (Real.pi : ℂ)⁻¹ := by
    rw [hneg, cpow_neg_one]
  have hζsum : (∑' n : ℕ, 1 / (n : ℂ) ^ (2 : ℂ)) = riemannZeta 2 :=
    (zeta_eq_tsum_one_div_nat_cpow (by norm_num : (1 : ℝ) < (2 : ℂ).re)).symm
  have hζ : riemannZeta 2 = (Real.pi : ℂ) ^ 2 / 6 := riemannZeta_two
  rw [hmul, hsum, hΓ, hπ, hζsum, hζ, pow_two]
  field_simp
  ring

/-- The bound at height `0` is at least `π/3`, so it is not the zero function. -/
theorem pi_div_three_le_xiDiskBound_zero : Real.pi / 3 ≤ xiDiskBound 0 := by
  have hmem : ‖(2 : ℂ) - diskCenter 0‖ ≤ 1 := by
    simp [diskCenter_zero]
  have hnorm : ‖riemannXi 2‖ = Real.pi / 3 := by
    rw [riemannXi_two, norm_div, norm_real, Real.norm_eq_abs, abs_of_pos Real.pi_pos]
    norm_num
  calc
    Real.pi / 3 = ‖riemannXi 2‖ := hnorm.symm
    _ ≤ xiDiskBound 0 := norm_riemannXi_le_xiDiskBound hmem

/-- On `Re ≥ 1`, the single term `n = 2` is at most `1/2`. -/
theorem norm_two_cpow_of_re_ge {s : ℂ} (hs : 1 ≤ s.re) :
    ‖((2 : ℕ) : ℂ) ^ (-s)‖ ≤ (1 : ℝ) / 2 := by
  have hpos : (0 : ℝ) < (2 : ℝ) := by norm_num
  rw [show ((2 : ℕ) : ℂ) = (2 : ℝ) by norm_num, norm_cpow_eq_rpow_re_of_pos hpos]
  have hexp : (-s).re = -s.re := by simp
  rw [hexp]
  have hle : -s.re ≤ (-1 : ℝ) := by linarith
  have hpow : (2 : ℝ) ^ (-s.re) ≤ (2 : ℝ) ^ (-1 : ℝ) :=
    Real.rpow_le_rpow_of_exponent_le (by norm_num : (1 : ℝ) ≤ 2) hle
  have hval : (2 : ℝ) ^ (-1 : ℝ) = 1 / 2 := by
    rw [Real.rpow_neg_one]
    norm_num
  exact hpow.trans (le_of_eq hval)

theorem norm_two_cpow_on_disk {T : ℝ} {s : ℂ} (hs : ‖s - diskCenter T‖ ≤ 1) :
    ‖((2 : ℕ) : ℂ) ^ (-s)‖ ≤ (1 : ℝ) / 2 :=
  norm_two_cpow_of_re_ge (closedDisk_re_ge hs)

#print axioms Rebuild.DiskMajorant.closedDisk_re_ge
#print axioms Rebuild.DiskMajorant.norm_riemannXi_le_xiDiskBound
#print axioms Rebuild.DiskMajorant.norm_riemannXi_le_xiDiskBound_of_circle
#print axioms Rebuild.DiskMajorant.riemannXi_two
#print axioms Rebuild.DiskMajorant.pi_div_three_le_xiDiskBound_zero
#print axioms Rebuild.DiskMajorant.norm_two_cpow_of_re_ge
#print axioms Rebuild.DiskMajorant.norm_two_cpow_on_disk

end Rebuild.DiskMajorant

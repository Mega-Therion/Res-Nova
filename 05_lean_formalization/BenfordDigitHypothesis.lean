import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Data.Finset.Basic

/-!
# The Benford sibling of the Mandelbrot note, named

The same corpus note hypothesizes that first digits of successive
eigenvalue ratios follow

`P(d) = log10(1 + 1/d)` for `d` from 1 to 9.

This file names that distribution. The nine masses sum to 1. A digit bin
holds more than one ratio, so the digit does not return the ratio.

No claim that any eigenvalue sequence has these digits.
-/

namespace BenfordDigitHypothesis

open Real Finset

/-- The Benford mass the note assigns to digit `d`. -/
noncomputable def benfordMass (d : ℕ) : ℝ :=
  logb 10 (1 + 1 / (d : ℝ))

theorem benford_masses_sum_to_one :
    ∑ d ∈ Icc 1 9, benfordMass d = 1 := by
  unfold benfordMass
  let f : ℕ → ℝ := fun i => logb 10 ((i + 1 : ℕ) : ℝ)
  have hterm : ∀ d ∈ Icc (1 : ℕ) 9, logb 10 (1 + 1 / (d : ℝ)) = f d - f (d - 1) := by
    intro d hd
    have hd1 : 1 ≤ d := (mem_Icc.mp hd).1
    have hd0 : (d : ℝ) ≠ 0 := by exact_mod_cast (show d ≠ 0 by omega)
    have hposd : (0 : ℝ) < d := by exact_mod_cast (show 0 < d by omega)
    have hpos1 : (0 : ℝ) < (d + 1 : ℕ) := by exact_mod_cast (Nat.succ_pos d)
    have hcast : ((d + 1 : ℕ) : ℝ) = (d : ℝ) + 1 := by norm_cast
    have hpred : ((d - 1 : ℕ) : ℝ) + 1 = (d : ℝ) := by
      have : d - 1 + 1 = d := Nat.sub_add_cancel hd1
      exact_mod_cast this
    rw [show (1 : ℝ) + 1 / (d : ℝ) = ((d + 1 : ℕ) : ℝ) / (d : ℝ) by
      rw [hcast]; field_simp]
    rw [logb_div (ne_of_gt hpos1) hd0]
    simp [f, hpred]
  have hI : Icc (1 : ℕ) 9 = (range 9).map (addRightEmbedding 1) := by
    ext n
    simp only [mem_Icc, mem_map, addRightEmbedding_apply, mem_range]
    constructor
    · rintro ⟨h1, h9⟩
      refine ⟨n - 1, ?_, Nat.sub_add_cancel h1⟩
      omega
    · rintro ⟨i, hi, rfl⟩
      omega
  have hsum : ∑ d ∈ Icc 1 9, (f d - f (d - 1)) = f 9 - f 0 := by
    rw [hI, sum_map]
    simp only [addRightEmbedding_apply]
    have hpred : ∀ i ∈ range 9, f (i + 1) - f (i + 1 - 1) = f (i + 1) - f i := by
      intro i _
      have : i + 1 - 1 = i := by omega
      rw [this]
    rw [sum_congr rfl hpred, sum_range_sub]
  have hf9 : f 9 = 1 := by
    show logb 10 ((9 + 1 : ℕ) : ℝ) = 1
    rw [show ((9 + 1 : ℕ) : ℝ) = 10 by norm_num]
    exact logb_self_eq_one (by norm_num)
  have hf0 : f 0 = 0 := by
    simp [f, logb_one]
  rw [sum_congr rfl hterm, hsum, hf9, hf0]
  ring

/-- Two ratios sit in the digit-1 bin. The bin does not return the ratio. -/
theorem same_digit_bin_two_ratios :
    (1.2 : ℝ) ≠ 1.5 ∧ 1 ≤ (1.2 : ℝ) ∧ (1.2 : ℝ) < 2 ∧ 1 ≤ (1.5 : ℝ) ∧ (1.5 : ℝ) < 2 := by
  norm_num

#print axioms benford_masses_sum_to_one
#print axioms same_digit_bin_two_ratios

end BenfordDigitHypothesis

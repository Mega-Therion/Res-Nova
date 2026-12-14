import Mathlib.Tactic.NormNum

/-!
# Arithmetic on the registered-fit endpoints of 2026-12-11

Each bound below is the three-decimal endpoint printed by the registered
forward fit and copied here as a ratio of integers over 1000. The proofs
check that 1 lies outside the printed interval, and that each lower endpoint
sits at or below its upper endpoint.

The scripts are `median_g_split.py`, `low_f_positive.py`, `leverage_twenty.py`,
`gap_sign_split.py`, `drop_gap.py`, `drop_gap_parts.py`, and `drop_quartile.py`.
The light-side line from `gap_sign_split.py` contributes its printed upper
endpoint only.
-/

namespace ResNova.RegisteredRatioReceipt

theorem full_sample_excludes_one :
    (1 : ℚ) < 2125 / 1000 ∧ (2125 : ℚ) / 1000 ≤ 2406 / 1000 := by
  norm_num

theorem drop_ninety_excludes_one :
    (1 : ℚ) < 1638 / 1000 ∧ (1638 : ℚ) / 1000 ≤ 1919 / 1000 := by
  norm_num

theorem drop_thirty_eight_excludes_one :
    (1 : ℚ) < 1726 / 1000 ∧ (1726 : ℚ) / 1000 ≤ 2014 / 1000 := by
  norm_num

theorem drop_fifty_two_excludes_one :
    (1 : ℚ) < 2263 / 1000 ∧ (2263 : ℚ) / 1000 ≤ 2719 / 1000 := by
  norm_num

theorem positive_gap_side_excludes_one :
    (1 : ℚ) < 5026 / 1000 ∧ (5026 : ℚ) / 1000 ≤ 6341 / 1000 := by
  norm_num

theorem light_side_upper_excludes_one :
    (549 : ℚ) / 1000 < 1 := by
  norm_num

theorem low_half_excludes_one :
    (1 : ℚ) < 2015 / 1000 ∧ (2015 : ℚ) / 1000 ≤ 2370 / 1000 := by
  norm_num

theorem high_half_excludes_one :
    (1 : ℚ) < 3910 / 1000 ∧ (3910 : ℚ) / 1000 ≤ 4831 / 1000 := by
  norm_num

theorem drop_top_twenty_excludes_one :
    (1 : ℚ) < 1765 / 1000 ∧ (1765 : ℚ) / 1000 ≤ 2067 / 1000 := by
  norm_num

theorem drop_top_fifty_excludes_one :
    (1 : ℚ) < 1450 / 1000 ∧ (1450 : ℚ) / 1000 ≤ 1737 / 1000 := by
  norm_num

theorem median_split_low_excludes_one :
    (1 : ℚ) < 1745 / 1000 ∧ (1745 : ℚ) / 1000 ≤ 2059 / 1000 := by
  norm_num

theorem median_split_high_excludes_one :
    (1 : ℚ) < 2791 / 1000 ∧ (2791 : ℚ) / 1000 ≤ 3383 / 1000 := by
  norm_num

theorem drop_quartile_excludes_one :
    (1 : ℚ) < 1001 / 1000 ∧ (1001 : ℚ) / 1000 ≤ 1231 / 1000 := by
  norm_num

end ResNova.RegisteredRatioReceipt

import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import PoincareStress

/-!
# The Poincaré stress does not select the circle latitude

`PoincareStress` books Abraham's factor `4/3` and the binding stress `-1/3`
onto `1`. That booked value is the high-acceleration end of `μ_std`: the
response is strictly below `1` at every finite celerity.

The circle latitude `1/(2π)` is a point on the response curve. It is not `1`,
not `4/3`, and not `-1/3`. Booking the electromagnetic momentum therefore
does not set `tanh ψ = 1/(2π)`.

The latitude stays the input in `PoincareStep`. No galactic scale is named.
-/

namespace ResNova.LatitudeNotTheStress

open Real ResNova.MuStdDuality ResNova.PoincareStress

theorem mu_std_lt_one (x : ℝ) : mu_std x < 1 := by
  unfold mu_std
  have hpos : 0 < 1 + x ^ 2 := by positivity
  have hr : 0 < Real.sqrt (1 + x ^ 2) := Real.sqrt_pos.mpr hpos
  rw [div_lt_one hr]
  have hsq : x ^ 2 < 1 + x ^ 2 := by linarith
  have hsqrt : |x| < Real.sqrt (1 + x ^ 2) := by
    rw [← sq_lt_sq₀, sq_sqrt hpos.le]
    · rw [sq_abs]
      exact hsq
    · exact abs_nonneg x
    · exact Real.sqrt_nonneg _
  exact lt_of_le_of_lt (le_abs_self x) hsqrt

theorem booked_factor_real : (bookedFactor : ℝ) = 1 := by
  exact_mod_cast booked_factor_eq_one

/-- No finite celerity reaches the booked factor. -/
theorem no_finite_celerity_is_booked (x : ℝ) :
    mu_std x < (bookedFactor : ℝ) := by
  rw [booked_factor_real]
  exact mu_std_lt_one x

theorem circle_latitude_ne_booked :
    (1 : ℝ) / (2 * Real.pi) ≠ (bookedFactor : ℝ) := by
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hlt : (1 : ℝ) / (2 * Real.pi) < 1 := by
    refine (div_lt_one (by positivity)).mpr ?_
    linarith
  rw [h, booked_factor_real] at hlt
  exact lt_irrefl _ hlt

theorem em_factor_ne_circle :
    (emFactor : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) := by
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hlt : (1 : ℝ) / (2 * Real.pi) < 1 := by
    refine (div_lt_one (by positivity)).mpr ?_
    linarith
  have hem : (1 : ℝ) < (emFactor : ℝ) := by
    exact_mod_cast (show (1 : ℚ) < emFactor by unfold emFactor; norm_num)
  linarith

theorem stress_factor_ne_circle :
    (stressFactor : ℝ) ≠ (1 : ℝ) / (2 * Real.pi) := by
  intro h
  have hpos : (0 : ℝ) < 1 / (2 * Real.pi) := by positivity
  have hneg : (stressFactor : ℝ) < 0 := by
    exact_mod_cast (show stressFactor < (0 : ℚ) by unfold stressFactor; norm_num)
  linarith

end ResNova.LatitudeNotTheStress

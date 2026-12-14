import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import ResponseMarks

/-!
# Gap sign selects the side of the matching scale

`μ_std` is the shape fixed in `MuStdUniqueness`. Its derivative is already
`muStdDeriv` in `ResponseMarks`. This file records two consequences.

* `μ_std` is strictly increasing on `ℝ`.
* For a fixed acceleration `g > 0`, the predicted dark fraction
  `1 - μ_std(g/a)` is strictly increasing in the scale `a > 0`.

So an observed fraction above the prediction at a reference scale `aRef`
stays above the prediction at every scale `a ≤ aRef`. An observed fraction
below the prediction at `aRef` stays below the prediction at every scale
`a ≥ aRef`. The matching scale, when one exists, lies on that side of `aRef`.

No sample, no grid, and no measured ratio enters this file.
-/

namespace ResNova.GapSignSelection

open Real ResNova.MuStdUniqueness ResNova.ResponseMarks

noncomputable section

theorem muStdDeriv_pos (x : ℝ) : 0 < muStdDeriv x := by
  unfold muStdDeriv
  have hsq : 0 < 1 + x ^ 2 := by positivity
  have hs : 0 < Real.sqrt (1 + x ^ 2) := Real.sqrt_pos.mpr hsq
  positivity

theorem mu_std_strictMono : StrictMono mu_std :=
  strictMono_of_deriv_pos fun x => by
    rw [deriv_mu_std]
    exact muStdDeriv_pos x

/-- Predicted dark fraction `1 - μ_std(g/a)` at acceleration `g` and scale `a`. -/
def predictedDark (g a : ℝ) : ℝ :=
  1 - mu_std (g / a)

theorem predictedDark_strictMono_scale {g a₁ a₂ : ℝ} (hg : 0 < g) (ha₁ : 0 < a₁)
    (hlt : a₁ < a₂) : predictedDark g a₁ < predictedDark g a₂ := by
  unfold predictedDark
  have ha₂ : 0 < a₂ := lt_trans ha₁ hlt
  have harg : g / a₂ < g / a₁ := by
    rw [div_lt_div_iff₀ ha₂ ha₁]
    exact mul_lt_mul_of_pos_left hlt hg
  have hμ : mu_std (g / a₂) < mu_std (g / a₁) := mu_std_strictMono harg
  linarith

/-- A fraction above the prediction at `aRef` stays above it at every smaller positive scale. -/
theorem positive_gap_stays_above {g a aRef f : ℝ} (hg : 0 < g) (ha : 0 < a)
    (haLe : a ≤ aRef) (hgap : predictedDark g aRef < f) : predictedDark g a < f := by
  rcases lt_or_eq_of_le haLe with hlt | heq
  · exact lt_trans (predictedDark_strictMono_scale hg ha hlt) hgap
  · simpa [heq] using hgap

/-- A fraction below the prediction at `aRef` stays below it at every larger scale. -/
theorem negative_gap_stays_below {g a aRef f : ℝ} (hg : 0 < g) (hr : 0 < aRef)
    (haGe : aRef ≤ a) (hgap : f < predictedDark g aRef) : f < predictedDark g a := by
  rcases lt_or_eq_of_le haGe with hlt | heq
  · exact lt_trans hgap (predictedDark_strictMono_scale hg hr hlt)
  · simpa [heq] using hgap

end

end ResNova.GapSignSelection

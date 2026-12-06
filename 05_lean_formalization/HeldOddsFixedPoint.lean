import HeldResolutionOdds
import MuStdDuality

/-!
# The two directions meet where the odds inversion is fixed

`x ↦ 1/x` fixes `x = 1`. For a lean in `(0,1)`, the up odds equal `1`
exactly at `p = 1/2`, and there the down odds are the same.
`mu_std 1 = 1/√2` is the corpus value at that fixed point.

No physical claim.
-/

namespace HeldOddsFixedPoint

open HeldResolutionOdds ResNova.MuStdDuality

theorem half_odds_is_one : odds (upLean (1 / 2)) = 1 := by
  unfold upLean odds
  norm_num

theorem directions_meet_at_half :
    odds (upLean (1 / 2)) = odds (downLean (1 / 2)) := by
  unfold upLean downLean odds
  norm_num

/-- At the meeting lean, the odds sit on the fixed point of `x ↦ 1/x`. -/
theorem half_odds_is_inv_fixed_point :
    odds (upLean (1 / 2)) = 1 ∧ odds (downLean (1 / 2)) = 1 / odds (upLean (1 / 2)) := by
  refine ⟨half_odds_is_one, ?_⟩
  rw [directions_meet_at_half]
  unfold downLean odds
  norm_num

theorem half_odds_mu_std :
    mu_std (odds (upLean (1 / 2))) = 1 / Real.sqrt 2 := by
  rw [half_odds_is_one]
  exact mu_std_fixed_point

#print axioms directions_meet_at_half
#print axioms half_odds_mu_std

end HeldOddsFixedPoint

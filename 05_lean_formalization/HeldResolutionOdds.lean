import BalancedArithmetic
import MuStdDuality

/-!
# The two directions through held

Joins `BalancedArithmetic.resUp` / `resDown` to `MuStdDuality.odds_one_sub`.

`resUp` and `resDown` are two directions through the same trit. On a pole
they publish the same bit. On `held` they publish complementary bits.
A lean `p ∈ (0,1)` toward the up bit has the down direction at `1 − p`,
and `odds(1 − p) = 1 / odds(p)`. Swapping direction inverts the odds.

No physical claim. The odds identity is imported, not re-proved.
-/

namespace HeldResolutionOdds

open FirstRung BalancedArithmetic ResNova.MuStdDuality

/-- Published bit as a weight in `{0, 1}`. -/
def bitVal : Bit → ℝ
  | .neg => 0
  | .pos => 1

/-- Up direction at lean `p`: the weight of reading held toward pos. -/
def upLean (p : ℝ) : ℝ := p

/-- Down direction: the complementary weight. -/
def downLean (p : ℝ) : ℝ := 1 - p

theorem directions_agree_on_neg :
    bitVal (resUp .neg) = bitVal (resDown .neg) := by
  simp [bitVal, resUp, resDown]

theorem directions_agree_on_pos :
    bitVal (resUp .pos) = bitVal (resDown .pos) := by
  simp [bitVal, resUp, resDown]

/-- On held the two directions are complements in the published bit. -/
theorem directions_complement_on_held :
    bitVal (resDown .held) = 1 - bitVal (resUp .held) := by
  simp [bitVal, resUp, resDown]

theorem up_held_is_one : bitVal (resUp .held) = 1 := by
  simp [bitVal, resUp]

theorem down_held_is_zero : bitVal (resDown .held) = 0 := by
  simp [bitVal, resDown]

/-- Swapping direction inverts the odds of the lean. -/
theorem directions_invert_odds (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    odds (downLean p) = 1 / odds (upLean p) := by
  simpa [upLean, downLean] using odds_one_sub hp0 hp1

/-- The two directions round-trip: their odds multiply to 1. -/
theorem directions_odds_round_trip (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    odds (upLean p) * odds (downLean p) = 1 := by
  have h := directions_invert_odds p hp0 hp1
  have hpos : odds (upLean p) ≠ 0 := by
    rw [upLean, odds]
    apply div_ne_zero
    · exact ne_of_gt hp0
    · linarith
  rw [h, mul_div_cancel₀ _ hpos]

/-- The published held bits are the endpoints of the two leans. -/
theorem held_bits_match_lean_ends :
    bitVal (resUp .held) = upLean 1 ∧ bitVal (resDown .held) = downLean 1 := by
  simp [bitVal, resUp, resDown, upLean, downLean]

#print axioms directions_agree_on_neg
#print axioms directions_agree_on_pos
#print axioms directions_complement_on_held
#print axioms directions_invert_odds
#print axioms directions_odds_round_trip

end HeldResolutionOdds

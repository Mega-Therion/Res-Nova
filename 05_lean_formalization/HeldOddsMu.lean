import HeldResolutionOdds
import DualChannelDerivation

/-!
# The odds round trip is the derived-μ inversion

Joins `HeldResolutionOdds` to `DualChannelDerivation.mu_derived_inversion`.

For a lean `p ∈ (0,1)` the up direction has odds `x = p / (1 − p)`.
The corpus map `mu_derived x = x / (1 + x)` sends that odds back to `p`,
and `mu_derived x * (1 + x) = x` is the same return.
The down direction has odds `1/x` and comes back as `1 − p`.

This does not identify `mu_derived` with `1/ζ`. Both round-trips
multiply back to an identity. They live on different objects.
No physical claim. `mu_derived` stays the retired constitutive ratio.
-/

namespace HeldOddsMu

open HeldResolutionOdds DualChannelDerivation ResNova.MuStdDuality

theorem up_odds_pos (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    0 < odds (upLean p) := by
  rw [upLean, odds]
  exact div_pos hp0 (by linarith)

theorem down_odds_pos (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    0 < odds (downLean p) := by
  rw [downLean, odds]
  have hnum : 0 < 1 - p := sub_pos.mpr hp1
  have hden : 0 < 1 - (1 - p) := by linarith
  exact div_pos hnum hden

/-- The derived ratio reads the up odds back as the lean. -/
theorem mu_reads_up_lean (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_derived (odds (upLean p)) = upLean p := by
  unfold mu_derived upLean odds
  have hden : (1 : ℝ) - p ≠ 0 := by linarith
  field_simp [hden]
  ring

/-- The derived ratio reads the down odds back as the complementary lean. -/
theorem mu_reads_down_lean (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_derived (odds (downLean p)) = downLean p := by
  have _pos := down_odds_pos p hp0 hp1
  unfold mu_derived downLean odds
  have hden : (1 : ℝ) - (1 - p) ≠ 0 := by
    have hrewrite : (1 : ℝ) - (1 - p) = p := by ring
    rw [hrewrite]
    exact ne_of_gt hp0
  field_simp [hden]
  ring

/-- Up odds, pushed through `mu_derived`, satisfy the corpus inversion identity. -/
theorem up_odds_is_mu_inversion (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_derived (odds (upLean p)) * (1 + odds (upLean p)) = odds (upLean p) := by
  exact mu_derived_inversion (odds (upLean p)) (up_odds_pos p hp0 hp1)

/-- Down odds satisfy the same inversion identity. -/
theorem down_odds_is_mu_inversion (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_derived (odds (downLean p)) * (1 + odds (downLean p)) = odds (downLean p) := by
  exact mu_derived_inversion (odds (downLean p)) (down_odds_pos p hp0 hp1)

#print axioms mu_reads_up_lean
#print axioms mu_reads_down_lean
#print axioms up_odds_is_mu_inversion
#print axioms down_odds_is_mu_inversion

end HeldOddsMu

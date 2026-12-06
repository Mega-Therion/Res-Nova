import HeldOddsMu

/-!
# Wall: these round trips are not the Riemann zeta function

`mu_derived x * (1 + x) = x` returns the odds.
`odds(up) * odds(down) = 1` returns the multiplicative identity of the odds.
`ζ(s) * (1/ζ(s)) = 1` for real part greater than 1 is the published twin
of that shape. It is not proved here, and it is not a consequence of the
theorems below.

Nothing in this module imports a zeta value, a zero, or a Dirichlet series.
-/

namespace ZetaRoundTripWall

open HeldOddsMu HeldResolutionOdds DualChannelDerivation ResNova.MuStdDuality

/-- The round trip that is actually proved stops at the odds. -/
theorem round_trip_stops_at_the_odds (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_derived (odds (upLean p)) * (1 + odds (upLean p)) = odds (upLean p) :=
  up_odds_is_mu_inversion p hp0 hp1

#print axioms round_trip_stops_at_the_odds

end ZetaRoundTripWall

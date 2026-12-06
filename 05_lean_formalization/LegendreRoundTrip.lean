import DualChannelDerivation
import Hamilgrangian
import BernoulliLegendreShell

/-!
# Two corpus inverses, on their own objects

`Hamilgrangian.legendre_quadratic` says `p_flux x * (1 + x) = x^2`.
`p_flux x = x * mu x` and `mu x = x / (1 + x)`, so this is the
`mu_derived` round trip multiplied by `x`. The object returned is `x^2`,
not the odds.

`bernoulli_laplace_desi_w0_wa_inversion_and_quadrant` returns the pair
`(f_B, f_gamma)` from `(w_0, w_a)`. That inverse is pair-valued. It is
not the odds reciprocal.

No physical claim is added. The DESI reading stays inside its own file.
-/

namespace LegendreRoundTrip

open DualChannelDerivation Hamilgrangian ResNova.BernoulliLegendreShell

theorem mu_agrees (x : ℝ) : Hamilgrangian.mu x = mu_derived x := by
  rfl

theorem h10_is_mu_round_trip_times_x (x : ℝ) (hx : 0 < x) :
    p_flux x = x * mu_derived x ∧ p_flux x * (1 + x) = x ^ 2 := by
  refine ⟨?_, legendre_quadratic x hx⟩
  unfold p_flux mu_derived
  have hden : (1 : ℝ) + x ≠ 0 := by linarith
  field_simp [hden]

/-- The DESI inverse returns the two inputs it was built from. -/
theorem desi_inverse_returns_the_pair (f_gamma f_B : ℝ) :
    (3 / 2 : ℝ) * ((1 + desiW0 f_gamma f_B) - desiWa f_gamma f_B
        - 3 * (1 + desiW0 f_gamma f_B) ^ 2) = f_B ∧
      6 * (1 + desiW0 f_gamma f_B) - 3 * desiWa f_gamma f_B
        - 9 * (1 + desiW0 f_gamma f_B) ^ 2 = f_gamma := by
  have h := bernoulli_laplace_desi_w0_wa_inversion_and_quadrant f_gamma f_B
  exact ⟨h.1, h.2.1⟩

#print axioms h10_is_mu_round_trip_times_x
#print axioms desi_inverse_returns_the_pair

end LegendreRoundTrip

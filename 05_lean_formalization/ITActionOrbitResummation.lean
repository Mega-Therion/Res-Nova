import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Common

/-!
# IT action — orbit resummation vs fixed-point resummation

Machine-checked fragment of the O15 capacity-relaxation analysis
(`02_galaxy_dynamics/O15_CAPACITY_RELAXATION.md`,
`publication/scale_control.tex`). The running kernel
`K_j = e^{−√y}(1 − e^{−λj})` produces an orbit (q-Pochhammer) resummation.
A fixed-point resummation replaces the depth-dependent factors by a single
constant ratio. This file proves the algebraic obstruction that makes the
two readings inequivalent, and the second-order discrepancy identity.

* `constant_ratio_obstruction` — a series whose first two coefficients are
  `1, a` cannot have third coefficient `a·a` once the true third coefficient
  is `a·b` with `b ≠ a`: the geometric (fixed-point) resummation mispredicts
  the orbit's third term unless the per-step ratio is actually constant.
* `orbit_gap_identity` — `(1−q)(1−q²) − (1−q)(1−q) = q(1−q)²`.
* `second_order_discrepancy_pos` — for `0 < q < 1` the discrepancy is
  strictly positive: no finite positive relaxation rate closes the gap.

NOT claimed: convergence of the infinite product, the value of `λ`, any
fit to SPARC data, or that the kernel is the adopted galaxy law (R16: the
adopted-law slot is vacant).
-/

namespace ITActionOrbitResummation

/-- **Constant-ratio obstruction.** In a multiplicative semigroup with
    injective left multiplication by `a`, if the second coefficient ratio
    is `b ≠ a`, no choice of "effective ratio" `r = a` can reproduce the
    orbit's third coefficient `a·b` as `r·r`. The fixed-point resummation
    and the orbit resummation are inequivalent whenever the per-step
    factor is not literally constant. -/
theorem constant_ratio_obstruction {A : Type} [Mul A]
    (a b : A) (cancel : Function.Injective (fun x : A => a * x))
    (different : b ≠ a) :
    ¬ ∃ r : A, r = a ∧ r * r = a * b := by
  rintro ⟨r, rfl, h⟩
  exact different (cancel h.symm)

/-- **Orbit gap identity.** The second-order difference between the
    depth-dependent and constant-factor resummations collapses to
    `q(1−q)²` exactly. -/
theorem orbit_gap_identity (q : ℝ) :
    (1 - q) * (1 - q * q) - (1 - q) * (1 - q) = q * (1 - q) * (1 - q) := by
  ring

/-- **Positive discrepancy.** For every finite positive relaxation rate
    (`0 < q < 1`, i.e. `λ > 0` finite) the second-order discrepancy is
    strictly positive: the orbit and fixed-point resummations never agree
    at second order. -/
theorem second_order_discrepancy_pos (q : ℝ) (hq0 : 0 < q) (hq1 : q < 1) :
    0 < q * (1 - q) ^ 2 := by
  have hsub : (0 : ℝ) < (1 - q) ^ 2 :=
    sq_pos_of_ne_zero (sub_ne_zero.mpr (ne_of_gt hq1))
  exact mul_pos hq0 hsub

end ITActionOrbitResummation

#print axioms ITActionOrbitResummation.constant_ratio_obstruction
#print axioms ITActionOrbitResummation.orbit_gap_identity
#print axioms ITActionOrbitResummation.second_order_discrepancy_pos

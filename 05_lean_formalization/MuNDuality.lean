import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic

/-!
# The `ℓⁿ` interpolating family and its duality

`μₙ(x) = x / (1 + xⁿ)^(1/n)`. This is the inverse of Hees et al. 2016's `νₙ` family
(the numerical check is in `02_galaxy_dynamics/mu_n_duality_band.py`). `μ₂` is `μ_std`,
and `μ₁` is the retired `μ_dual`.

## Current scope ruling (2026-12-01)

The 2026-09-27 creation note below was written while the Cassini external-field
quadrupole was being treated as a possible gate on the galaxy interpolation
function. That physical premise was superseded by the 2026-11-21 scope ruling
(E-16), `GALAXY_LAW_SCOPE_2026-11-21.md`, `OUTSIDE_GALAXIES.md`, and the
2026-11-25 observation-tier directive.

**Current application:** `mu_std) is the galaxy-domain constitutive law, scored
on galaxies. Ordinary Newtonian gravity and GR govern the high-acceleration
interior, including the solar system. Cassini (Q_2) is an out-of-domain
solar-system measurement and is not a selection gate on the galaxy law.
Do not cite the old Cassini (n\ge4.36) result as a rejection of `mu_std).

**What is proved here (mathematics only):**
1. `muN_pow`: (mu_n(x)^n=x^n/(1+x^n)) for (x\ge0).
2. `muN_dual`: (mu_n(x)^n+mu_n(1/x)^n=1) for every integer (n\ge1).
3. `muN_one_pow`: (mu_n(1)^n=1/2); in particular (mu_2(1)=1/\sqrt2).

These identities do **not** select (n=2). They contain no field equation,
data likelihood, or physical selection principle. The live (mu_{m std})
law remains the galaxy-domain axiom in `FRONT.md); the full covariant action
does not currently force it. The selection question remains open.

The September Cassini narrative is retained only as historical provenance and
is not part of the current interpretation.
-/

noncomputable section

namespace MuNDuality

open Real

/-- The `ℓⁿ` interpolating function `μₙ(x) = x / (1 + xⁿ)^(1/n)`. -/
def muN (n : ℕ) (x : ℝ) : ℝ := x / (1 + x ^ n) ^ ((n : ℝ)⁻¹)

theorem one_add_pow_pos (n : ℕ) {x : ℝ} (hx : 0 ≤ x) : 0 < 1 + x ^ n := by
  have := pow_nonneg hx n
  linarith

/-- `μₙ(x)ⁿ = xⁿ / (1 + xⁿ)`. -/
theorem muN_pow (n : ℕ) (hn : n ≠ 0) {x : ℝ} (hx : 0 ≤ x) :
    muN n x ^ n = x ^ n / (1 + x ^ n) := by
  unfold muN
  rw [div_pow, Real.rpow_inv_natCast_pow (one_add_pow_pos n hx).le hn]

/-- The `x ↦ 1/x` duality holds in `μⁿ` for every `n ≥ 1`. -/
theorem muN_dual (n : ℕ) (hn : n ≠ 0) {x : ℝ} (hx : 0 < x) :
    muN n x ^ n + muN n x⁻¹ ^ n = 1 := by
  rw [muN_pow n hn hx.le, muN_pow n hn (inv_nonneg.mpr hx.le), inv_pow]
  have hxn : 0 < x ^ n := pow_pos hx n
  field_simp
  ring

/-- At the transition point `x = 1`, `μₙ(1)ⁿ = 1/2`. -/
theorem muN_one_pow (n : ℕ) (hn : n ≠ 0) : muN n 1 ^ n = 1 / 2 := by
  rw [muN_pow n hn zero_le_one]
  norm_num

/-- `μ₂` is `μ_std`: `μ₂(x) = x / √(1 + x²)`. -/
theorem muN_two_eq_std (x : ℝ) : muN 2 x = x / Real.sqrt (1 + x ^ 2) := by
  unfold muN
  rw [Real.sqrt_eq_rpow]
  norm_num

/-- `μ₂(1) = 1/√2`, the chiral floor `θ`. -/
theorem muN_two_one : muN 2 1 = 1 / Real.sqrt 2 := by
  rw [muN_two_eq_std]
  norm_num

end MuNDuality

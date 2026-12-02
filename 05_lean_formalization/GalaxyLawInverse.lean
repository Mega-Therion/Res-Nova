import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic
import MuStdUniqueness

/-!
# The algebraic galaxy law has exactly one solution

The rotation-curve fits evaluate the algebraic relation `x * mu_std x = y`, where `x = g / a0` is the true
acceleration and `y = g_N / a0` the Newtonian one, both in units of `a0`. This file proves that for every
`y ≥ 0` the relation has exactly one solution `x ≥ 0`, and gives it in closed form:

  `x = sqrt ((y² + y * sqrt (y² + 4)) / 2)`.

What this binds: the map from Newtonian to true acceleration used in the fits is a well-defined function, with
no branch to choose. What it does not bind: that the algebraic relation follows from the field equation (true
only under symmetry assumptions), any value of `a0`, or any fit. Not a target of Res-Nova's proof gate.
-/

namespace MasterEquation.GalaxyLaw

open ResNova.MuStdUniqueness

/-- The closed-form solution of `x * mu_std x = y`. -/
noncomputable def solve (y : ℝ) : ℝ :=
  Real.sqrt ((y ^ 2 + y * Real.sqrt (y ^ 2 + 4)) / 2)

/-- Existence: for `y ≥ 0`, `solve y` is non-negative and satisfies the relation. -/
theorem solve_spec {y : ℝ} (hy : 0 ≤ y) : 0 ≤ solve y ∧ solve y * mu_std (solve y) = y := by
  obtain ⟨s, hs⟩ : ∃ s, s = Real.sqrt (y ^ 2 + 4) := ⟨_, rfl⟩
  have hs0 : 0 ≤ s := hs ▸ Real.sqrt_nonneg _
  have hs2 : s ^ 2 = y ^ 2 + 4 := by rw [hs]; exact Real.sq_sqrt (by positivity)
  have ht : 0 ≤ (y ^ 2 + y * s) / 2 := by positivity
  have hx2 : solve y ^ 2 = (y ^ 2 + y * s) / 2 := by
    unfold solve; rw [← hs]; exact Real.sq_sqrt ht
  have hpos : 0 < (y + s) / 2 := by nlinarith
  have hroot : Real.sqrt (1 + solve y ^ 2) = (y + s) / 2 := by
    rw [hx2, show 1 + (y ^ 2 + y * s) / 2 = ((y + s) / 2) ^ 2 by nlinarith]
    exact Real.sqrt_sq hpos.le
  refine ⟨Real.sqrt_nonneg _, ?_⟩
  have hxx : solve y * solve y = (y ^ 2 + y * s) / 2 := by rw [← sq]; exact hx2
  show solve y * (solve y / Real.sqrt (1 + solve y ^ 2)) = y
  rw [hroot, ← mul_div_assoc, hxx, div_eq_iff hpos.ne']
  ring

/-- Uniqueness: a non-negative solution of the relation is `solve y`. -/
theorem solve_unique {x y : ℝ} (hx : 0 ≤ x) (h : x * mu_std x = y) : x = solve y := by
  obtain ⟨r, hr⟩ : ∃ r, r = Real.sqrt (1 + x ^ 2) := ⟨_, rfl⟩
  have hrpos : 0 < r := hr ▸ sqrt_one_add_sq_pos x
  have hr2 : r ^ 2 = 1 + x ^ 2 := by rw [hr]; exact sq_sqrt_one_add_sq x
  have h1 : x ^ 2 = y * r := by
    have h' : x * (x / r) = y := by rw [hr]; exact h
    field_simp at h'
    nlinarith
  have hy : 0 ≤ y := nonneg_of_mul_nonneg_left (by rw [← h1]; positivity) hrpos
  obtain ⟨s, hs⟩ : ∃ s, s = Real.sqrt (y ^ 2 + 4) := ⟨_, rfl⟩
  have hs0 : 0 ≤ s := hs ▸ Real.sqrt_nonneg _
  have hs2 : s ^ 2 = y ^ 2 + 4 := by rw [hs]; exact Real.sq_sqrt (by positivity)
  have hsy : y < s := by nlinarith
  have hfac : (2 * r - y - s) * (2 * r - y + s) = 0 := by nlinarith
  have hreq : r = (y + s) / 2 := by
    rcases mul_eq_zero.mp hfac with h2 | h2
    · linarith
    · exfalso; linarith
  have hx2 : (y ^ 2 + y * s) / 2 = x ^ 2 := by rw [h1, hreq]; ring
  unfold solve
  rw [← hs, hx2]
  exact (Real.sqrt_sq hx).symm

/-- The relation `x * mu_std x = y` has exactly one non-negative solution for each `y ≥ 0`. -/
theorem galaxy_law_existsUnique {y : ℝ} (hy : 0 ≤ y) : ∃! x : ℝ, 0 ≤ x ∧ x * mu_std x = y :=
  ⟨solve y, solve_spec hy, fun _ hx => solve_unique hx.1 hx.2⟩

end MasterEquation.GalaxyLaw

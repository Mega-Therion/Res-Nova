import Mathlib.Analysis.Complex.Basic

/-!
# The outward Mandelbrot boundary, named

The corpus note writes `Zₖ₊₁ = Zₖ² + C` and the set of `C` whose iterates
stay finite. It does not fix the seed. This file completes that formula
with the classical seed `Z₀ = 0`. It does not claim vacuum stability,
hyperbolicity, or a tachyon bound.

The orbit map returns the whole sequence. Its inverse on the first step
is `C = Z₁`. The parameter set contains more than one point, so the set
itself does not return a single parameter. The boundary is the frontier
of that set.
-/

namespace MandelbrotBoundary

open Complex

/-- One step of the note's iteration. -/
def step (z c : ℂ) : ℂ :=
  z * z + c

/-- The orbit of the classical seed `0` under `z ↦ z² + c`. -/
def orbit (c : ℂ) : ℕ → ℂ
  | 0 => 0
  | k + 1 => step (orbit c k) c

/-- The parameter set: orbits that stay finite. -/
def orbitBounded (c : ℂ) : Prop :=
  ∃ B : ℝ, ∀ k, ‖orbit c k‖ ≤ B

def mandelbrotSet : Set ℂ :=
  {c | orbitBounded c}

/-- The boundary named by the note, once the seed is fixed at `0`. -/
def mandelbrotBoundary : Set ℂ :=
  frontier mandelbrotSet

theorem orbit_zero (k : ℕ) : orbit 0 k = 0 := by
  induction k with
  | zero => rfl
  | succ k ih => simp [orbit, step, ih]

theorem orbit_neg_one (k : ℕ) : orbit (-1) k = if Even k then 0 else -1 := by
  induction k with
  | zero => simp [orbit]
  | succ k ih =>
    by_cases hk : Even k
    · have hsucc : ¬ Even (k + 1) := by
        simpa [Nat.even_add_one] using hk
      simp [orbit, step, ih, hk, hsucc]
    · have hsucc : Even (k + 1) := by
        simpa [Nat.even_add_one] using hk
      simp [orbit, step, ih, hk, hsucc]

theorem zero_is_bounded : orbitBounded 0 :=
  ⟨0, fun k => by rw [orbit_zero]; simp⟩

theorem neg_one_is_bounded : orbitBounded (-1) :=
  ⟨1, fun k => by
    rw [orbit_neg_one]
    by_cases hk : Even k
    · simp [hk]
    · simp [hk]⟩

theorem parameter_set_holds_two_points :
    (0 : ℂ) ∈ mandelbrotSet ∧ (-1 : ℂ) ∈ mandelbrotSet ∧ (0 : ℂ) ≠ -1 := by
  refine ⟨zero_is_bounded, neg_one_is_bounded, ?_⟩
  norm_num

/-- Reading the first step returns the parameter. That is the inverse of the orbit map. -/
theorem orbit_inverse_is_the_parameter (c : ℂ) : orbit c 1 = c := by
  simp [orbit, step]

#print axioms orbit_inverse_is_the_parameter
#print axioms parameter_set_holds_two_points

end MandelbrotBoundary

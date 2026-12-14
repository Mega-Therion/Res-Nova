/-
  ScrewHolonomy.lean

  The translational holonomy of a screw identification, proved rather than asserted.

  CLAIM UNDER TEST:  in a screw recurrence the angular coordinate closes while
  the axial coordinate does not. The failure-to-close after n loops is exactly
  n pitches, is independent of the starting point, and exact closure is possible
  only in the degenerate cases (zero pitch or zero loops).

  This is the formal noun underneath the screw-dislocation analogy: a loop that
  closes in angle need not close in the extension coordinate. The model is the
  minimal arithmetic kernel

      (angle, axial)  →  (angle + 2π, axial + p)

  with the angular closure trivialised away, so that what remains is exactly
  the translational defect: the pitch.

  What this module does NOT establish:
    * no geometry — there is no angle coordinate here at all, only the axial
      defect it leaves behind; nothing about circles, cylinders, or spacetime
      is formalised;
    * no continuity or topology — the axial coordinate is an integer lattice,
      not a real line or a manifold;
    * no physical system — no screw dislocation, no cosmic string, no rotating
      mass is identified with this kernel;
    * no chirality classification — the sign of the pitch is present in the
      algebra but handedness as a structure is not yet a theorem here;
    * no connection to recurrence periods, the cosmic screw reading, or any
      numerical constant.

  Pure Lean 4 core. No Mathlib, no sorry.
-/

namespace ScrewHolonomy

/-- The return map of one loop of a screw recurrence with pitch `p`: after the
    angular coordinate closes, the axial coordinate is translated by `p`.
    Circular recurrence is the degenerate case `p = 0`. -/
def screwReturn (p : Int) (t : Int) : Int := t + p

/-- The return map of `n` consecutive loops, by iteration. -/
def loops (p : Int) : Nat → Int → Int
  | 0,     t => t
  | n + 1, t => screwReturn p (loops p n t)

/-- The closed form: after `n` loops the axial coordinate has advanced by
    exactly `n` pitches. Everything else in this module is a corollary. -/
theorem loops_eq_add (p : Int) (n : Nat) (t : Int) :
    loops p n t = t + n * p := by
  induction n with
  | zero =>
    simp only [loops]
    omega
  | succ k ih =>
    have hcast : ((k + 1 : Nat) : Int) = (k : Int) + 1 := by omega
    simp only [loops, screwReturn, ih]
    rw [hcast, Int.add_mul]
    omega

/-- Iterations compose additively: `m + n` loops are `n` loops then `m` more. -/
theorem loops_add (p : Int) (m n : Nat) (t : Int) :
    loops p (m + n) t = loops p m (loops p n t) := by
  have hcast : ((m + n : Nat) : Int) = (m : Int) + (n : Int) := by omega
  simp only [loops_eq_add]
  rw [hcast, Int.add_mul]
  omega

/-- The failure-to-close: how much the axial coordinate misses its starting
    value after `n` loops. -/
def nonclosure (p : Int) (n : Nat) (t : Int) : Int := loops p n t - t

/-- The nonclosure is exactly `n` pitches. -/
theorem nonclosure_eq (p : Int) (n : Nat) (t : Int) :
    nonclosure p n t = n * p := by
  simp only [nonclosure, loops_eq_add]
  omega

/-- **The holonomy property.** The failure-to-close does not depend on the
    starting point: two observers beginning at different axial positions
    measure the SAME defect. The nonclosure belongs to the loop structure
    itself, not to where you start on it. -/
theorem nonclosure_independent_of_start (p : Int) (n : Nat) (t₁ t₂ : Int) :
    nonclosure p n t₁ = nonclosure p n t₂ := by
  simp only [nonclosure_eq]

/-- Exact closure occurs only in the degenerate cases: no pitch, or no loops. -/
theorem closure_iff (p : Int) (n : Nat) (t : Int) :
    loops p n t = t ↔ p = 0 ∨ n = 0 := by
  constructor
  · intro h
    rw [loops_eq_add] at h
    have hz : (n : Int) * p = 0 := by omega
    have hz' := Int.mul_eq_zero.mp hz
    cases hz' with
    | inl hn0 =>
      right
      have : n = 0 := by omega
      exact this
    | inr hp0 => exact Or.inl hp0
  · intro h
    cases h with
    | inl hp =>
      subst hp
      simp only [loops_eq_add]
      omega
    | inr hn =>
      subst hn
      rfl

/-- Circular recurrence is the degenerate case: zero pitch closes exactly,
    however many loops are traversed. -/
theorem circular_recurrence_exact (n : Nat) (t : Int) : loops 0 n t = t := by
  rw [closure_iff]
  exact Or.inl rfl

/-- **The headline theorem.** A genuine screw never closes: for nonzero pitch,
    no positive number of loops ever returns the axial coordinate to itself.
    Recurrence in a screw recurrence is asymptotic at best, never exact. -/
theorem screw_never_closes (p : Int) (hp : p ≠ 0) (n : Nat) (hn : n ≠ 0) (t : Int) :
    loops p n t ≠ t := by
  intro h
  rw [closure_iff] at h
  cases h with
  | inl hp0 => exact hp hp0
  | inr hn0 => exact hn hn0

/-- Reversal undoes the screw exactly: traversing `n` loops and then `n` loops
    of the opposite pitch returns the axial coordinate precisely. Contrast
    with the Möbius kernel, where the flip is undone by a SECOND FORWARD loop,
    not by reversal — the two kernels undo their defects on different axes. -/
theorem reverse_pitch_undoes (p : Int) (n : Nat) (t : Int) :
    loops (-p) n (loops p n t) = t := by
  simp only [loops_eq_add]
  rw [Int.mul_neg]
  omega

end ScrewHolonomy

/-! ### Axiom budget (checked in-file; see the gate for the recorded output) -/
#print axioms ScrewHolonomy.loops_eq_add
#print axioms ScrewHolonomy.nonclosure_independent_of_start
#print axioms ScrewHolonomy.closure_iff
#print axioms ScrewHolonomy.screw_never_closes
#print axioms ScrewHolonomy.reverse_pitch_undoes

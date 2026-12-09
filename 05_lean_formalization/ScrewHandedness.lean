/-
  ScrewHandedness.lean

  The chirality structure of screw pitch, proved rather than asserted.

  CLAIM UNDER TEST:  the sign of the pitch is a genuine handedness. A screw
  and its mirror image are distinct recurrences; mirroring flips handedness
  exactly; the sign of the pitch determines the direction of axial drift —
  positive pitch advances, negative pitch retreats; and mirroring is itself
  an involution on the space of screws.

  Companion to ScrewHolonomy.lean, reusing its closed form. The undo-axis
  contrast with the Möbius kernel sharpens here: the Möbius flip is undone
  by a second forward loop, the screw is undone by reversed pitch, and the
  mirror operation on pitches is involutive like the flip — but acts on the
  SPACE OF SCREWS, not on the fiber.

  What this module does NOT establish:
    * no geometry of handedness — there is no orientation of space, no
      right-hand rule, no frame; "handedness" here is the algebra of the
      pitch sign, nothing more;
    * no physical chirality — no spinor, weak interaction, or crystal habit
      is identified with these signs;
    * no claim that either handedness is preferred by anything.

  Pure Lean 4 core. No Mathlib, no sorry. Imports ScrewHolonomy (pure core).
-/

import ScrewHolonomy

namespace ScrewHandedness

open ScrewHolonomy

/-- A screw is right-handed when its pitch is positive: forward loops advance
    the axial coordinate. -/
def rightHanded (p : Int) : Prop := p > 0

/-- A screw is left-handed when its pitch is negative: forward loops retreat. -/
def leftHanded (p : Int) : Prop := p < 0

/-- The mirror operation on screws: negate the pitch. -/
def mirror (p : Int) : Int := -p

/-- Mirroring is an involution on the space of screws: the mirror of the
    mirror is the original. Note the level — this involution acts on the
    space of recurrences, not on any fiber. -/
theorem mirror_involutive (p : Int) : mirror (mirror p) = p := by
  simp only [mirror]
  omega

/-- Mirroring flips handedness exactly: a right-handed screw mirrors to a
    left-handed one and conversely. -/
theorem mirror_flips_handedness (p : Int) :
    (rightHanded p → leftHanded (mirror p)) ∧
    (leftHanded p → rightHanded (mirror p)) := by
  constructor
  · intro h
    have hp : p > 0 := h
    exact show (-p < 0) by omega
  · intro h
    have hp : p < 0 := h
    exact show (-p > 0) by omega

/-- A nontrivial screw and its mirror are DIFFERENT recurrences: their return
    maps differ as functions. Handedness is not a relabeling — the two hands
    are distinguishable by what one loop does. -/
theorem screw_ne_mirror (p : Int) (hp : p ≠ 0) :
    screwReturn p ≠ screwReturn (mirror p) := by
  intro h
  have h1 : screwReturn p 0 = screwReturn (mirror p) 0 := congrFun h 0
  simp only [screwReturn, mirror] at h1
  omega

/-- **Advance.** A right-handed screw strictly advances the axial coordinate
    after any positive number of loops. The drift is monotone in loops, not
    merely nonzero — there is no oscillatory return hiding in the algebra. -/
theorem rightHanded_advances (p : Int) (hp : rightHanded p)
    (n : Nat) (hn : n ≠ 0) (t : Int) :
    loops p n t > t := by
  have hform := loops_eq_add p n t
  have hnpos : (n : Int) > 0 := by
    have : 0 < n := Nat.pos_of_ne_zero hn
    omega
  have hprod : (n : Int) * p > 0 := Int.mul_pos hnpos hp
  omega

/-- **Retreat.** A left-handed screw strictly retreats after any positive
    number of loops. -/
theorem leftHanded_retreats (p : Int) (hp : leftHanded p)
    (n : Nat) (hn : n ≠ 0) (t : Int) :
    loops p n t < t := by
  have hform := loops_eq_add p n t
  have hnpos : (n : Int) > 0 := by
    have : 0 < n := Nat.pos_of_ne_zero hn
    omega
  have hpm : p < 0 := hp
  have hprod : (n : Int) * p < 0 := by
    have hnn : (n : Int) * (-p) > 0 := Int.mul_pos hnpos (by omega)
    rw [Int.mul_neg] at hnn
    omega
  omega

/-- The two hands are exclusive and the degenerate case is neither:
    handedness trichotomy on the nose. -/
theorem handedness_trichotomy (p : Int) :
    (rightHanded p ∧ ¬ leftHanded p ∧ p ≠ 0) ∨
    (leftHanded p ∧ ¬ rightHanded p ∧ p ≠ 0) ∨
    (¬ rightHanded p ∧ ¬ leftHanded p ∧ p = 0) := by
  exact show (p > 0 ∧ ¬ p < 0 ∧ p ≠ 0) ∨ (p < 0 ∧ ¬ p > 0 ∧ p ≠ 0) ∨ (¬ p > 0 ∧ ¬ p < 0 ∧ p = 0) by omega

/-- Mirroring negates the nonclosure exactly: the mirror screw's failure-to-
    close is the negative of the original's, loop for loop. -/
theorem mirror_negates_nonclosure (p : Int) (n : Nat) (t : Int) :
    nonclosure (mirror p) n t = - nonclosure p n t := by
  simp only [nonclosure_eq, mirror]
  rw [Int.mul_neg]

/-- **The chirality theorem.** For nonzero pitch and positive loop count,
    the sign of the failure-to-close is the handedness of the screw: the
    defect not only never vanishes, it accumulates on one side — the hand
    of the screw decides which side. Combine with `screw_never_closes`: no
    return, and a definite direction of no-return. -/
theorem nonclosure_sign_is_handedness (p : Int) (n : Nat) (hn : n ≠ 0) (t : Int) :
    (rightHanded p → nonclosure p n t > 0) ∧
    (leftHanded p → nonclosure p n t < 0) := by
  constructor
  · intro hp
    have h := rightHanded_advances p hp n hn t
    simp only [nonclosure]
    omega
  · intro hp
    have h := leftHanded_retreats p hp n hn t
    simp only [nonclosure]
    omega

end ScrewHandedness

/-! ### Axiom budget (checked in-file; see the gate for the recorded output) -/
#print axioms ScrewHandedness.mirror_involutive
#print axioms ScrewHandedness.screw_ne_mirror
#print axioms ScrewHandedness.rightHanded_advances
#print axioms ScrewHandedness.leftHanded_retreats
#print axioms ScrewHandedness.nonclosure_sign_is_handedness

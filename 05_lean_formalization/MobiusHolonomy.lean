/-
  MobiusHolonomy.lean

  The involution kernel of Möbius-type holonomy, proved rather than asserted.

  CLAIM UNDER TEST:  an involutive holonomy can be NONTRIVIAL.
  Squaring to the identity is not being the identity.

  The Möbius sign flip is the minimal witness: one loop flips every fiber
  orientation, two loops restore exactly, and yet the reversed loop performs
  the SAME operation as the forward loop. Path-direction sensitivity and
  fiber-orientation reversal are independent properties of a loop holonomy,
  and this module proves the independence by exhibiting all four combinations
  on finite carriers.

  Companion to ChiralHolonomyOrientation.lean. That module proved the negative
  clause: an involution CANNOT carry path-direction sensitivity
  (`involution_destroys_orientation`). This module proves the positive
  counterweight: an involution CAN carry fixed-point-free fiber reversal, so
  the degenerate case for orientation is not the trivial case for holonomy.

  What this module does NOT establish:
    * no topology, continuity, or fiber-bundle structure — the fiber is a
      finite discrete type, not a vector space or a manifold fiber;
    * no screw/translational holonomy — there is no pitch here, only the flip;
    * no physical system — no Möbius strip, no spinor, no crystal dislocation
      is identified with these finite carriers;
    * no connection to the numerical constants of the chiral band.

  Pure Lean 4 core. No Mathlib, no sorry.
-/

namespace MobiusHolonomy

/-! ### The two axes, as predicates on an endomap of a finite carrier

    For a permutation-like self-map `f` of the fiber:

    * `DirectionBlind f` — `f` is an involution: applying it twice is the
      identity. For a permutation this is exactly `f = f⁻¹`, i.e. the reversed
      loop performs the same operation as the forward loop.
    * `FiberReversing f` — `f` is fixed-point-free: no fiber point returns to
      itself after one loop. On a two-sided fiber this is the orientation
      flip; on a larger fiber it is the strongest sense in which the fiber
      comes back changed. -/

def DirectionBlind {α : Type} (f : α → α) : Prop := ∀ x, f (f x) = x

def FiberReversing {α : Type} (f : α → α) : Prop := ∀ x, f x ≠ x

/-! ### Quadrant I: the Möbius kernel — blind AND reversing -/

/-- The two-sided fiber orientation. -/
inductive Ori where
  | plus
  | minus
deriving DecidableEq, Repr

open Ori

/-- The Möbius return map on the fiber: one loop exchanges the two sides. -/
def flip : Ori → Ori
  | plus  => minus
  | minus => plus

/-- Two loops restore exactly. The involution law. -/
theorem flip_involutive (x : Ori) : flip (flip x) = x := by
  cases x <;> rfl

/-- One loop moves EVERY fiber point. There is no fixed side of a Möbius
    loop: nothing on the fiber comes back unchanged. -/
theorem flip_moves_every_point (x : Ori) : flip x ≠ x := by
  cases x <;> decide

/-- The flip is not the identity. Nontriviality as a function. -/
theorem flip_ne_id : flip ≠ id := by
  intro h
  have h1 : flip plus = id plus := congrFun h plus
  exact absurd h1 (by decide)

/-- THE HEADLINE THEOREM, part one: involution is not triviality.
    The holonomy squares to the identity and is nonetheless not the identity. -/
theorem involution_is_not_triviality :
    (∀ x, flip (flip x) = x) ∧ flip ≠ id :=
  ⟨flip_involutive, flip_ne_id⟩

/-- The Möbius flip occupies the first quadrant: direction-blind yet
    fiber-reversing. -/
theorem mobius_quadrant : DirectionBlind flip ∧ FiberReversing flip :=
  ⟨flip_involutive, flip_moves_every_point⟩

/-! ### The C₂ holonomy group and its fiber action -/

/-- The return group of the Möbius kernel: C₂ = {e, s}. -/
inductive C2 where
  | e   -- identity:      no loop, or two loops
  | s   -- the flip:      one loop
deriving DecidableEq, Repr

open C2

/-- Composition of loop traversals. -/
def comp : C2 → C2 → C2
  | e, x => x
  | x, e => x
  | s, s => e

/-- The inverse traversal. In C₂ every element is self-inverse. -/
def invC2 : C2 → C2
  | e => e
  | s => s

/-- Holonomy of the reversed loop. -/
def holonomyReversed (u : C2) : C2 := invC2 u

/-- The action of the return group on the fiber orientation. -/
def act : C2 → Ori → Ori
  | e, x => x
  | s, x => flip x

/-- Composition of loops composes the fiber actions. -/
theorem act_comp (u v : C2) (x : Ori) :
    act (comp u v) x = act u (act v x) := by
  cases u <;> cases v <;> cases x <;> rfl

/-- One loop flips; one loop is not no loop. -/
theorem one_loop_is_real : act s ≠ act e := by
  intro h
  have h1 : act s plus = act e plus := congrFun h plus
  exact absurd h1 (by decide)

/-- THE HEADLINE THEOREM, part two, in group form. The Möbius holonomy
    squares to the identity (`comp s s = e`), is not the identity
    (`s ≠ e`), and moves every fiber point. An involution, and real. -/
theorem mobius_involution_real :
    comp s s = e ∧ s ≠ e ∧ (∀ x, act s x ≠ x) :=
  ⟨rfl, by decide, flip_moves_every_point⟩

/-- The reversed loop coincides with the forward loop — for the nontrivial
    element, exactly the degenerate case of ChiralHolonomyOrientation. -/
theorem mobius_direction_blind : holonomyReversed s = s := rfl

/-- Universal blindness of C₂: NO Möbius-type holonomy can ever be
    path-direction sensitive, because every element is self-inverse.
    Direction sensitivity is not a weakening of fiber reversal — it is a
    different axis entirely, which C₂ simply does not reach. -/
theorem c2_universally_direction_blind (u : C2) : holonomyReversed u = u := by
  cases u <;> rfl

/-! ### Quadrant II: blind without reversing — the partial flip -/

/-- A three-point fiber. -/
inductive Three where
  | a | b | c
deriving DecidableEq, Repr

open Three

/-- A transposition with a fixed point: blind, but one fiber point is
    untouched. This is the involution that ChiralCellularDuality-type
    degeneracy actually produces — direction-blind AND not fully reversing. -/
def partialFlip : Three → Three
  | a => b
  | b => a
  | c => c

theorem partialFlip_blind : DirectionBlind partialFlip := by
  intro x; cases x <;> rfl

theorem partialFlip_not_reversing : ¬ FiberReversing partialFlip := by
  intro h
  exact (h c) rfl

/-- Quadrant II is inhabited. -/
theorem partial_flip_quadrant :
    DirectionBlind partialFlip ∧ ¬ FiberReversing partialFlip :=
  ⟨partialFlip_blind, partialFlip_not_reversing⟩

/-! ### Quadrant III: reversing without blindness — the rotation -/

/-- The 3-cycle: fixed-point-free, but its inverse differs from itself, so
    the reversed loop is a DIFFERENT operation. This is the C₃ witness of
    ChiralHolonomyOrientation, expressed as a fiber endomap. -/
def rot3 : Three → Three
  | a => b
  | b => c
  | c => a

theorem rot3_not_blind : ¬ DirectionBlind rot3 := by
  intro h
  have h1 : rot3 (rot3 a) = a := h a
  exact absurd h1 (by decide)

theorem rot3_reversing : FiberReversing rot3 := by
  intro x; cases x <;> decide

/-- Quadrant III is inhabited. -/
theorem rotation_quadrant :
    ¬ DirectionBlind rot3 ∧ FiberReversing rot3 :=
  ⟨rot3_not_blind, rot3_reversing⟩

/-! ### Quadrant IV: neither — the anchored rotation -/

/-- A four-point fiber. -/
inductive Four where
  | w | x | y | z
deriving DecidableEq, Repr

open Four

/-- A 3-cycle with one anchored point: direction-sensitive, yet not
    fully reversing. -/
def rot4 : Four → Four
  | w => x
  | x => y
  | y => w
  | z => z

theorem rot4_not_blind : ¬ DirectionBlind rot4 := by
  intro h
  have h1 : rot4 (rot4 w) = w := h w
  exact absurd h1 (by decide)

theorem rot4_not_reversing : ¬ FiberReversing rot4 := by
  intro h
  exact (h z) rfl

/-- Quadrant IV is inhabited. -/
theorem anchored_rotation_quadrant :
    ¬ DirectionBlind rot4 ∧ ¬ FiberReversing rot4 :=
  ⟨rot4_not_blind, rot4_not_reversing⟩

/-! ### The independence theorem -/

/-- **The load-bearing classification.** The two axes are independent:
    all four combinations of direction-blindness and fiber-reversal are
    inhabited by explicit finite witnesses. In particular the Möbius kernel
    (blind, reversing) is not degenerate holonomy and not a weaker form of
    the rotation witness (sensitive, reversing) — they differ on an axis
    that neither implies nor excludes the other. -/
theorem axes_are_independent :
    (DirectionBlind flip ∧ FiberReversing flip) ∧
    (DirectionBlind partialFlip ∧ ¬ FiberReversing partialFlip) ∧
    (¬ DirectionBlind rot3 ∧ FiberReversing rot3) ∧
    (¬ DirectionBlind rot4 ∧ ¬ FiberReversing rot4) :=
  ⟨mobius_quadrant, partial_flip_quadrant, rotation_quadrant, anchored_rotation_quadrant⟩

end MobiusHolonomy

/-! ### Axiom budget (checked in-file; see the gate for the recorded output) -/
#print axioms MobiusHolonomy.involution_is_not_triviality
#print axioms MobiusHolonomy.mobius_involution_real
#print axioms MobiusHolonomy.c2_universally_direction_blind
#print axioms MobiusHolonomy.act_comp
#print axioms MobiusHolonomy.axes_are_independent

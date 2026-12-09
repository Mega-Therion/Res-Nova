/-
  Holocentricity.lean

  The center-independence kernel of homogeneous measurement, proved rather
  than asserted.

  CLAIM UNDER TEST:  in a homogeneous space — one whose symmetries carry any
  center onto any other — every symmetry-invariant measurement is the same at
  all centers. No center can be privileged by an invariant construction.

  This is the formal skeleton of the statement that a cosmology is not
  centered on any one observer: if the law is invariant, every center reads
  the same law. The measurement is allowed — indeed expected — to vary with
  the angle or scale of observation; what it cannot do is vary with WHICH
  center observes. The witness below makes exactly that point: the measured
  quantity is nonconstant in angle yet provably identical across centers.

  What this module does NOT establish:
    * no continuous geometry — no sphere, no rotation group SO(3), no cap or
      solid angle appears; the carriers are finite discrete types;
    * no measure theory — "measurement" is an arbitrary function, not a
      measure or integral;
    * no physical system — no observer, horizon, or cosmos is identified with
      these finite carriers;
    * no proof that any particular cosmology IS homogeneous — this is the
      algebraic skeleton of center-independence, not evidence about the world.

  Pure Lean 4 core. No Mathlib, no sorry.
-/

namespace Holocentricity

/-- A homogeneous measurement situation: a type of centers, a type of
    symmetries acting on them, a measurement valued in some type, and the
    two axioms of homogeneity — every measurement is invariant under every
    symmetry, and the symmetries carry any center onto any center. -/
structure HomogeneousMeasurement where
  Center : Type
  Sym : Type
  apply : Sym → Center → Center
  Val : Type
  measure : Center → Val
  invariant : ∀ s c, measure (apply s c) = measure c
  transitive : ∀ c₁ c₂, ∃ s, apply s c₁ = c₂

/-- **The holocentric theorem.** In a homogeneous measurement situation, the
    measurement cannot depend on the center: any two centers read exactly the
    same value. An invariant construction privileges no point, because a
    symmetry relating the points transports the construction, and invariance
    forbids the transport from changing anything. -/
theorem measure_center_independent (H : HomogeneousMeasurement)
    (c₁ c₂ : H.Center) :
    H.measure c₁ = H.measure c₂ := by
  obtain ⟨s, hs⟩ := H.transitive c₁ c₂
  subst hs
  exact (H.invariant s c₁).symm

/-- Equivalently in function form: all centers determine the SAME measurement
    function. There is no center-indexed family of laws — there is one law. -/
theorem one_law_all_centers (H : HomogeneousMeasurement) :
    ∀ c₁ c₂, H.measure c₁ = H.measure c₂ :=
  measure_center_independent H

/-! ### The witness: a three-center rotational toy with angle-dependent measurement -/

/-- Three centers — the toy's "points of the sphere". -/
inductive Pole where
  | p0 | p1 | p2
deriving DecidableEq, Repr

/-- Three rotation powers — the toy's symmetry type. -/
inductive Rot where
  | r0 | r1 | r2
deriving DecidableEq, Repr

open Pole Rot

/-- The cyclic action of rotations on centers. -/
def rotAct : Rot → Pole → Pole
  | r0, c  => c
  | r1, p0 => p1
  | r1, p1 => p2
  | r1, p2 => p0
  | r2, p0 => p2
  | r2, p1 => p0
  | r2, p2 => p1

/-- The observation angle — a toy analogue of the cap half-angle. -/
inductive Angle where
  | narrow | equatorial | wide
deriving DecidableEq, Repr

/-- The reading — a toy analogue of the cap fraction. Distinct constructors
    for distinct angles: the measurement genuinely varies with angle. -/
inductive Reading where
  | quarter | half | threeQuarter
deriving DecidableEq, Repr

open Angle Reading

/-- The cap-fraction function of angle: narrow caps cover little, equatorial
    caps exactly half (the hemisphere), wide caps more. -/
def readingOf : Angle → Reading
  | narrow    => quarter
  | equatorial => half
  | wide      => threeQuarter

/-- The measurement at any center is the angle-dependent reading function.
    The law never mentions which center it is evaluated at — the formal
    content of center-independence in this toy. -/
def capMeasure : Pole → Angle → Reading :=
  fun _ a => readingOf a

/-- Rotations do not change the measurement. -/
theorem capMeasure_invariant (s : Rot) (c : Pole) :
    capMeasure (rotAct s c) = capMeasure c := rfl

/-- The rotational toy is transitive: any center can be carried onto any
    center. -/
theorem rotAct_transitive (c₁ c₂ : Pole) : ∃ s, rotAct s c₁ = c₂ := by
  cases c₁ <;> cases c₂ <;>
    first
      | exact ⟨r0, rfl⟩
      | exact ⟨r1, rfl⟩
      | exact ⟨r2, rfl⟩

/-- The witness instance: the toy IS a homogeneous measurement situation. -/
def capToy : HomogeneousMeasurement where
  Center := Pole
  Sym := Rot
  apply := rotAct
  Val := Angle → Reading
  measure := capMeasure
  invariant := capMeasure_invariant
  transitive := rotAct_transitive

/-- **The first theorem of holocentric measurement, instantiated.** Any two
    poles of the toy read the same angle-dependent cap law — as functions,
    not just pointwise. -/
theorem cap_law_center_independent (c₁ c₂ : Pole) :
    capMeasure c₁ = capMeasure c₂ :=
  measure_center_independent capToy c₁ c₂

/-- The sameness is non-vacuous: the shared law genuinely discriminates
    angles. A narrow cap and an equatorial cap read differently, so the
    theorem is not the triviality "everything is the same because nothing
    is measured". -/
theorem cap_law_angle_sensitive :
    readingOf narrow ≠ readingOf equatorial ∧
    readingOf equatorial ≠ readingOf wide ∧
    readingOf narrow ≠ readingOf wide := by
  exact ⟨by decide, by decide, by decide⟩

/-- The two halves together: one angle-discriminating law, valid identically
    at every center. -/
theorem holocentric_witness_summary (c₁ c₂ : Pole) :
    capMeasure c₁ = capMeasure c₂ ∧
    readingOf narrow ≠ readingOf equatorial :=
  ⟨cap_law_center_independent c₁ c₂, by decide⟩

/-! ### The contrapositive witness: non-invariant measurements CAN privilege -/

/-- A measurement that is NOT symmetry-invariant — one that reads the center
    label itself — does distinguish centers. Homogeneity does not erase all
    differences between points; it erases exactly the invariant ones. This is
    the boundary of the theorem, stated positively. -/
def labelMeasure : Pole → Pole := fun c => c

theorem label_measure_distinguishes :
    labelMeasure p0 ≠ labelMeasure p1 := by decide

/-- The label measurement fails invariance: rotation changes it. -/
theorem label_measure_not_invariant :
    ¬ (∀ s c, labelMeasure (rotAct s c) = labelMeasure c) := by
  intro h
  have h1 := h r1 p0
  exact absurd h1 (by decide)

end Holocentricity

/-! ### Axiom budget (checked in-file; see the gate for the recorded output) -/
#print axioms Holocentricity.measure_center_independent
#print axioms Holocentricity.cap_law_center_independent
#print axioms Holocentricity.cap_law_angle_sensitive
#print axioms Holocentricity.holocentric_witness_summary
#print axioms Holocentricity.label_measure_not_invariant

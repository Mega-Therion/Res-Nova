/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/hopf_thales/HopfThales.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (8/12 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

/-
Coordinate distinction between a Thales diameter spin and the Hopf fiber.

Spinning the Thales triangle about its diameter moves a point over S² and is
not the Hopf fiber. The Hopf fiber holds the vertex fixed and rotates phase
in the orthogonal plane. Locking the original-circle rotation to the
new-circle rotation is the Hopf circle in S³.

Integer model. A point of S³ is a pair of complex coordinates (x1 + i y1, x2 + i y2).
The Hopf image in R³ is
  X = 2 (x1 x2 + y1 y2),  Y = 2 (x1 y2 − y1 x2),  Z = |z1|² − |z2|².
The Hopf circle multiplies both complex coordinates by i, which is
  (x, y) ↦ (−y, x) on each plane.
The Thales diameter spin rotates the S² image in the XY plane, (X, Y, Z) ↦ (−Y, X, Z).
-/

structure S3Pt where
  x1 : Int
  y1 : Int
  x2 : Int
  y2 : Int

def hopf (p : S3Pt) : Int × Int × Int :=
  ( 2 * (p.x1 * p.x2 + p.y1 * p.y2)
  , 2 * (p.x1 * p.y2 - p.y1 * p.x2)
  , (p.x1 * p.x1 + p.y1 * p.y1) - (p.x2 * p.x2 + p.y2 * p.y2))

/-- Hopf-circle step: rotate phase in both planes together. The S² vertex stays fixed. -/
def hopfCircleStep (p : S3Pt) : S3Pt where
  x1 := -p.y1
  y1 := p.x1
  x2 := -p.y2
  y2 := p.x2

/-- Diameter spin of the Thales triangle, acting on the S² image. This is not the fiber. -/
def diameterSpin (v : Int × Int × Int) : Int × Int × Int :=
  (-v.snd.fst, v.fst, v.snd.snd)

/-- Off-axis example: hopf(1, 0, 1, 0) = (2, 0, 0), not the pole (0, 0, 1). -/
def thalesExample : S3Pt where
  x1 := 1
  y1 := 0
  x2 := 1
  y2 := 0

theorem hopf_of_example : hopf thalesExample = (2, 0, 0) := by
  decide

theorem diameter_spin_of_example : diameterSpin (hopf thalesExample) = (0, 2, 0) := by
  decide

/-- The diameter spin moves this point over S², so it is not the Hopf fiber. -/
theorem diameter_spin_moves_base_point :
    diameterSpin (hopf thalesExample) ≠ hopf thalesExample := by
  decide

private theorem mul_neg_neg (a b : Int) : (-a) * (-b) = a * b :=
  Int.neg_mul_neg a b

private theorem step_X (x1 y1 x2 y2 : Int) :
    2 * ((-y1) * (-y2) + x1 * x2) = 2 * (x1 * x2 + y1 * y2) := by
  rw [mul_neg_neg]
  rw [Int.add_comm (y1 * y2) (x1 * x2)]

private theorem step_Y (x1 y1 x2 y2 : Int) :
    2 * ((-y1) * x2 - x1 * (-y2)) = 2 * (x1 * y2 - y1 * x2) := by
  rw [Int.neg_mul, Int.mul_neg]
  -- (-(y1 * x2)) - (-(x1 * y2)) = -(y1 * x2) + (x1 * y2)
  rw [Int.sub_eq_add_neg, Int.neg_neg]
  rw [Int.add_comm]
  rfl

private theorem step_Z (x1 y1 x2 y2 : Int) :
    ((-y1) * (-y1) + x1 * x1) - ((-y2) * (-y2) + x2 * x2)
      = (x1 * x1 + y1 * y1) - (x2 * x2 + y2 * y2) := by
  rw [mul_neg_neg y1 y1, mul_neg_neg y2 y2]
  rw [Int.add_comm (y1 * y1) (x1 * x1), Int.add_comm (y2 * y2) (x2 * x2)]

/-- The Hopf fiber holds the vertex fixed: one circle step leaves (X, Y, Z) unchanged.
    Locking both circle rotations is this simultaneous step, the Hopf circle in S³. -/
theorem hopf_circle_fixes_vertex (p : S3Pt) : hopf (hopfCircleStep p) = hopf p := by
  cases p with
  | mk x1 y1 x2 y2 =>
    simp only [hopf, hopfCircleStep]
    apply Prod.ext
    · exact step_X x1 y1 x2 y2
    · apply Prod.ext
      · exact step_Y x1 y1 x2 y2
      · exact step_Z x1 y1 x2 y2

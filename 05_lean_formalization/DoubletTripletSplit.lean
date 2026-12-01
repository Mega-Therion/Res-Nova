import Mathlib.Tactic

/-
The doublet-triplet mass on the SU(5) 5 that holds D_L and H_u.

An SU(5)-invariant mass uses one coefficient, so the color entry and the weak
entry get the same mass. A pure adjoint mass along the hypercharge generator
of `HyperchargeMatch.lean` moves both entries, and neither is zero.
The linear combination that cancels the weak entry is one ratio,
m0 = -3 m1. That ratio is not fixed by the representation. Once it is
chosen, the color entry has mass -5 m1.
-/

def yT : Int := -2
def yD : Int := 3

def mass (m0 m1 y : Int) : Int := m0 + m1 * y

theorem invariant_mass_is_shared (m0 : Int) : mass m0 0 yT = mass m0 0 yD := by
  simp [mass]

theorem pure_adjoint_moves_the_triplet_and_the_doublet (m1 : Int) (hm : m1 ≠ 0) :
    mass 0 m1 yT ≠ 0 ∧ mass 0 m1 yD ≠ 0 := by
  unfold mass yT yD
  constructor
  · simpa using mul_ne_zero hm (show (-2 : Int) ≠ 0 by decide)
  · simpa using mul_ne_zero hm (show (3 : Int) ≠ 0 by decide)

/-- One integer ratio zeros H_u and leaves D_L with mass -5 m1. -/
theorem tuned_split (m1 : Int) :
    mass (-(3 * m1)) m1 yD = 0 ∧ mass (-(3 * m1)) m1 yT = -(5 * m1) := by
  unfold mass yD yT
  omega

/-- The unit choice used by the ratio above. -/
theorem tuned_split_unit : mass (-3) 1 yD = 0 ∧ mass (-3) 1 yT = -5 := by
  simpa using tuned_split 1

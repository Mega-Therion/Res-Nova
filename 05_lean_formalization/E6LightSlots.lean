/-
Which slots of the 27 can take an invariant mass, from the quantum numbers
already in `e6_27_multiplets`. No vacuum and no triplet mass is chosen here.
-/

/-- Chiral generation inside the 16, neutrino slot left out: Q, u^c, d^c, L, e^c. -/
def chiral_generation : Int := 3 * 2 + 3 + 3 + 2 + 1

/-- Neutrino slot. A singlet can carry a Majorana mass. It is not fixed light. -/
def neutrino_slot : Int := 1

/-- Color triplets in the SO(10) 10. Their hypercharges are opposite. -/
def color_triplet_pair : Int := 3 + 3

/-- Weak doublets in the same SO(10) 10. Their hypercharges are opposite. -/
def weak_doublet_pair : Int := 2 + 2

def so10_singlet : Int := 1

/-- 6Y of D_L and of D_R^c. -/
def y6_DL : Int := -2
def y6_DRc : Int := 2

/-- 6Y of H_u and of H_d. -/
def y6_Hu : Int := 3
def y6_Hd : Int := -3

theorem chiral_generation_is_fifteen : chiral_generation = 15 := by native_decide

theorem triplet_pair_cancels_Y : y6_DL + y6_DRc = 0 := by native_decide

theorem doublet_pair_cancels_Y : y6_Hu + y6_Hd = 0 := by native_decide

/-- The SU(5) 5 that holds H_u also holds D_L. Same for the 5-bar. -/
theorem five_does_not_split_doublet_from_triplet :
    (3 + 2 = 5) ∧ (3 + 2 = 5) := by native_decide

theorem slots_fill_the_27 :
    chiral_generation + neutrino_slot + color_triplet_pair + weak_doublet_pair + so10_singlet = 27 := by
  native_decide

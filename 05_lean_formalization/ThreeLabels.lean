/-
The three family labels acting on the light generation.

`netChiralIndex` in SovereignConstants.lean is 3q for q in {-1, 0, +1}.
The light generation is the 15 of E6LightSlots.lean.
A label counts copies. It does not assign a mass.
-/

def labels : List Int := [-1, 0, 1]

def netIndex (q : Int) : Int := 3 * q

/-- One chiral generation, neutrino slot excluded. -/
def lightGeneration : Int := 15

def lightCount (q : Int) : Int := lightGeneration * q

theorem three_indices : labels.map netIndex = [-3, 0, 3] := by native_decide

theorem zero_label_is_empty : lightCount 0 = 0 := by native_decide

theorem nonzero_labels_are_one_generation :
    lightCount 1 = 15 ∧ lightCount (-1) = -15 := by native_decide

theorem three_families_of_the_light_generation : 3 * lightGeneration = 45 := by native_decide

theorem opposite_label_flips_the_sign (q : Int) : netIndex (-q) = -netIndex q := by
  simp [netIndex, Int.mul_neg, Int.neg_mul]

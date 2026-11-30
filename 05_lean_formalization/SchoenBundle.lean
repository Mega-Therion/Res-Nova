/-
Line-bundle charges from Anderson, Gray, Lukas, and Palti,
arXiv:1106.4804, equation (5.14).

Rows are the five bundles. Columns are the five divisor classes.
Their sum is zero, so c1(V) = 0. The slope vector κ has to lie along
(1, 2, 2, 1, 5) for every slope to vanish. The Kähler parameters that
produce that κ are the ones the paper says sit in the cone. They are
not recomputed here. The earlier posted matrix is not this one.
-/

def K : Fin 5 → Fin 5 → Int
  | 0, 0 => 1 | 0, 1 => 0 | 0, 2 => 0 | 0, 3 => -1 | 0, 4 => 0
  | 1, 0 => 1 | 1, 1 => -1 | 1, 2 => -2 | 1, 3 => 0 | 1, 4 => 1
  | 2, 0 => 0 | 2, 1 => 1 | 2, 2 => 1 | 2, 3 => 1 | 2, 4 => -1
  | 3, 0 => 0 | 3, 1 => -1 | 3, 2 => 1 | 3, 3 => 0 | 3, 4 => 0
  | 4, 0 => -2 | 4, 1 => 1 | 4, 2 => 0 | 4, 3 => 0 | 4, 4 => 0

/-- A divisor combination. Slopes vanish when κ is a multiple of this. -/
def slopeDirection : Fin 5 → Int
  | 0 => 1
  | 1 => 2
  | 2 => 2
  | 3 => 1
  | 4 => 5

def colSum (j : Fin 5) : Int :=
  K 0 j + K 1 j + K 2 j + K 3 j + K 4 j

def along (i : Fin 5) : Int :=
  K i 0 * slopeDirection 0 + K i 1 * slopeDirection 1 + K i 2 * slopeDirection 2
    + K i 3 * slopeDirection 3 + K i 4 * slopeDirection 4

theorem paper_c1_vanishes :
    colSum 0 = 0 ∧ colSum 1 = 0 ∧ colSum 2 = 0 ∧ colSum 3 = 0 ∧ colSum 4 = 0 := by
  native_decide

theorem slopes_vanish_along_that_direction :
    along 0 = 0 ∧ along 1 = 0 ∧ along 2 = 0 ∧ along 3 = 0 ∧ along 4 = 0 := by
  native_decide

theorem direction_is_not_zero : slopeDirection 4 = 5 := by native_decide

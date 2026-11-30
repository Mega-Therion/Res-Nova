/-
The Schoen charge matrix from PancharatnamWindow.lean, read as bundle charges.

Columns are the five line bundles. A right-null vector is a combination of
bundles whose charge against every row is zero. The triple intersection
numbers are not in the source, so the slopes are not evaluated.
-/

def K : Fin 5 → Fin 5 → Int
  | 0, 0 => 1 | 0, 1 => 0 | 0, 2 => 0 | 0, 3 => 0 | 0, 4 => -1
  | 1, 0 => 0 | 1, 1 => 1 | 1, 2 => 0 | 1, 3 => 0 | 1, 4 => -1
  | 2, 0 => 0 | 2, 1 => 0 | 2, 2 => 1 | 2, 3 => -1 | 2, 4 => 0
  | 3, 0 => -1 | 3, 1 => 0 | 3, 2 => 0 | 3, 3 => 1 | 3, 4 => 1
  | 4, 0 => 0 | 4, 1 => -1 | 4, 2 => -1 | 4, 3 => 0 | 4, 4 => 1

def kernel : Fin 5 → Int
  | 0 => 1
  | 1 => 1
  | 2 => 0
  | 3 => 0
  | 4 => 1

def rowDot (i : Fin 5) : Int :=
  K i 0 * kernel 0 + K i 1 * kernel 1 + K i 2 * kernel 2
    + K i 3 * kernel 3 + K i 4 * kernel 4

def colSum (j : Fin 5) : Int :=
  K 0 j + K 1 j + K 2 j + K 3 j + K 4 j

theorem bundle_columns_sum_to_zero :
    colSum 0 = 0 ∧ colSum 1 = 0 ∧ colSum 2 = 0 ∧ colSum 3 = 0 ∧ colSum 4 = 0 := by
  native_decide

theorem bundles_1_2_5_cancel :
    rowDot 0 = 0 ∧ rowDot 1 = 0 ∧ rowDot 2 = 0 ∧ rowDot 3 = 0 ∧ rowDot 4 = 0 := by
  native_decide

theorem kernel_is_not_zero : kernel 0 = 1 := by native_decide

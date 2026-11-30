/-
Posted Schoen charge matrix from BLK-1707, checked as integers.
This file does not evaluate Kähler slopes and does not compile a birefringence theorem.
-/

def K : Fin 5 → Fin 5 → Int
  | 0, 0 => 1 | 0, 1 => 0 | 0, 2 => 0 | 0, 3 => 0 | 0, 4 => -1
  | 1, 0 => 0 | 1, 1 => 1 | 1, 2 => 0 | 1, 3 => 0 | 1, 4 => -1
  | 2, 0 => 0 | 2, 1 => 0 | 2, 2 => 1 | 2, 3 => -1 | 2, 4 => 0
  | 3, 0 => -1 | 3, 1 => 0 | 3, 2 => 0 | 3, 3 => 1 | 3, 4 => 1
  | 4, 0 => 0 | 4, 1 => -1 | 4, 2 => -1 | 4, 3 => 0 | 4, 4 => 1

def rowSum (i : Fin 5) : Int :=
  K i 0 + K i 1 + K i 2 + K i 3 + K i 4

def colSum (j : Fin 5) : Int :=
  K 0 j + K 1 j + K 2 j + K 3 j + K 4 j

/-- 5×5 determinant by cofactor expansion on the first row. -/
def det5 (M : Fin 5 → Fin 5 → Int) : Int :=
  let a := M 0 0
  let b := M 0 1
  let c := M 0 2
  let d := M 0 3
  let e := M 0 4
  let minor (r1 r2 r3 r4 c1 c2 c3 c4 : Fin 5) : Int :=
    let m (i j : Fin 4) : Int :=
      let r := [r1, r2, r3, r4][i.val]!
      let col := [c1, c2, c3, c4][j.val]!
      M r col
    m 0 0 * (m 1 1 * (m 2 2 * m 3 3 - m 2 3 * m 3 2)
            - m 1 2 * (m 2 1 * m 3 3 - m 2 3 * m 3 1)
            + m 1 3 * (m 2 1 * m 3 2 - m 2 2 * m 3 1))
    - m 0 1 * (m 1 0 * (m 2 2 * m 3 3 - m 2 3 * m 3 2)
            - m 1 2 * (m 2 0 * m 3 3 - m 2 3 * m 3 0)
            + m 1 3 * (m 2 0 * m 3 2 - m 2 2 * m 3 0))
    + m 0 2 * (m 1 0 * (m 2 1 * m 3 3 - m 2 3 * m 3 1)
            - m 1 1 * (m 2 0 * m 3 3 - m 2 3 * m 3 0)
            + m 1 3 * (m 2 0 * m 3 1 - m 2 1 * m 3 0))
    - m 0 3 * (m 1 0 * (m 2 1 * m 3 2 - m 2 2 * m 3 1)
            - m 1 1 * (m 2 0 * m 3 2 - m 2 2 * m 3 0)
            + m 1 2 * (m 2 0 * m 3 1 - m 2 1 * m 3 0))
  a * minor 1 2 3 4 1 2 3 4
  - b * minor 1 2 3 4 0 2 3 4
  + c * minor 1 2 3 4 0 1 3 4
  - d * minor 1 2 3 4 0 1 2 4
  + e * minor 1 2 3 4 0 1 2 3

theorem schoen_row_sums :
    rowSum 0 = 0 ∧ rowSum 1 = 0 ∧ rowSum 2 = 0 ∧ rowSum 3 = 1 ∧ rowSum 4 = -1 := by
  native_decide

theorem schoen_col_sums :
    colSum 0 = 0 ∧ colSum 1 = 0 ∧ colSum 2 = 0 ∧ colSum 3 = 0 ∧ colSum 4 = 0 := by
  native_decide

theorem schoen_det : det5 K = 0 := by
  native_decide

theorem schoen_differences :
    (K 2 0 - K 4 0 = 0) ∧ (K 2 1 - K 4 1 = 1) ∧ (K 2 2 - K 4 2 = 2)
      ∧ (K 2 3 - K 4 3 = -1) ∧ (K 2 4 - K 4 4 = -1)
      ∧ (K 3 0 - K 4 0 = -1) ∧ (K 3 1 - K 4 1 = 1) ∧ (K 3 2 - K 4 2 = 1)
      ∧ (K 3 3 - K 4 3 = 1) ∧ (K 3 4 - K 4 4 = 0) := by
  native_decide

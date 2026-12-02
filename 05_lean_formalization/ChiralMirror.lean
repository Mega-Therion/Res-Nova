/-
  ChiralMirror.lean
  =================
  Involutive Chiral Mirror Decomposition (Two-Mirror Holonomy).
  
  Formalizes the orthogonal splitting of state space into forward (observable)
  and hidden/mirror sectors under an involutive operator S (S^2 = 1).
  
  Theorems:
    1. chiral_mirror_resolution:      P+ + P- = 1
    2. chiral_mirror_orthogonal:      P+ * P- = 0
    3. chiral_mirror_idempotent_plus: (P+)^2 = P+
    4. chiral_mirror_eigenspace_plus: S * P+ = P+
-/

import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

noncomputable section

def P_plus (S : ℝ) : ℝ := (1 + S) / 2
def P_minus (S : ℝ) : ℝ := (1 - S) / 2

theorem chiral_mirror_resolution (S : ℝ) :
    P_plus S + P_minus S = 1 := by
  dsimp [P_plus, P_minus]
  ring

theorem chiral_mirror_orthogonal (S : ℝ) (h_invol : S ^ 2 = 1) :
    P_plus S * P_minus S = 0 := by
  dsimp [P_plus, P_minus]
  have h : (1 + S) * (1 - S) = 1 - S ^ 2 := by ring
  calc
    (1 + S) / 2 * ((1 - S) / 2) = ((1 + S) * (1 - S)) / 4 := by ring
    _ = (1 - S ^ 2) / 4 := by rw [h]
    _ = (1 - 1) / 4 := by rw [h_invol]
    _ = 0 := by ring

theorem chiral_mirror_idempotent_plus (S : ℝ) (h_invol : S ^ 2 = 1) :
    (P_plus S) ^ 2 = P_plus S := by
  dsimp [P_plus]
  have h : (1 + S) ^ 2 = 1 + 2 * S + S ^ 2 := by ring
  calc
    ((1 + S) / 2) ^ 2 = (1 + 2 * S + S ^ 2) / 4 := by ring
    _ = (1 + 2 * S + 1) / 4 := by rw [h_invol]
    _ = (2 + 2 * S) / 4 := by ring
    _ = (1 + S) / 2 := by ring

theorem chiral_mirror_eigenspace_plus (S : ℝ) (h_invol : S ^ 2 = 1) :
    S * P_plus S = P_plus S := by
  dsimp [P_plus]
  have h : S * (1 + S) = S + S ^ 2 := by ring
  calc
    S * ((1 + S) / 2) = (S + S ^ 2) / 2 := by ring
    _ = (S + 1) / 2 := by rw [h_invol]
    _ = (1 + S) / 2 := by ring

end

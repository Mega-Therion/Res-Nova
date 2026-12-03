/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/trifurcation_papers/paper-2-discrete-mathematics/code/ConsonantalSubshift.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (12/12 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Matrix.Mul
import Mathlib.Tactic

/-!
# Paper II: the five-class consonantal subshift — Lean 4 checks

The subshift forbids two consecutive letters from the same articulatory class. Its adjacency
matrix is that of the complete multipartite graph `K_{4,4,4,5,5}`. Its class quotient is the
5 × 5 matrix `Q c d = n d` for `c ≠ d` and `Q c c = 0`, with class sizes `n = (4,4,4,5,5)`.

## What is proved here
1. `lamP_root`: `λ₊ = (13 + √489)/2` satisfies `λ² − 13λ − 80 = 0`.
2. `secular_identity`: `Σ_c n_c/(λ₊ + n_c) = 1`, the secular equation of `K_{4,4,4,5,5}`.
3. `quotient_eigen`: the strictly positive vector `x_c = 1/(λ₊ + n_c)` satisfies `Q x = λ₊ x`.
   For an irreducible nonnegative matrix, a positive eigenvector belongs to the Perron root
   (Perron–Frobenius, cited, not formalized here), so `λ₊` is the spectral radius of `Q` and of
   the 22 × 22 adjacency matrix.
4. `crt_idempotents_z22`: `e₁ = 11`, `e₂ = 12` are orthogonal idempotents of `ℤ/22` summing to 1.

## What is not proved here
The full characteristic polynomial `λ¹⁷(λ+4)²(λ+5)(λ²−13λ−80)` of the 22 × 22 matrix and all
coding-theory statements are computer-algebra / enumeration results (`subshift_spectrum.py`,
`qudit_codes.py`), not Lean theorems.
-/

noncomputable section

open Real

namespace ConsonantalSubshift

/-- The Perron root. -/
def lamP : ℝ := (13 + √489) / 2

theorem sqrt489_sq : (√489) ^ 2 = 489 := sq_sqrt (by norm_num)

theorem sqrt489_pos : 0 < √489 := by positivity

theorem lamP_pos : 0 < lamP := by unfold lamP; positivity

theorem lamP_root : lamP ^ 2 - 13 * lamP - 80 = 0 := by
  unfold lamP; nlinarith [sqrt489_sq]

/-- Class sizes: gutturals, labials, palatals (4 each); linguals, dentals (5 each). -/
def n : Fin 5 → ℝ := ![4, 4, 4, 5, 5]

theorem secular_identity :
    4 / (lamP + 4) + 4 / (lamP + 4) + 4 / (lamP + 4) + 5 / (lamP + 5) + 5 / (lamP + 5) = 1 := by
  have h4 : 0 < lamP + 4 := by linarith [lamP_pos]
  have h5 : 0 < lamP + 5 := by linarith [lamP_pos]
  field_simp
  nlinarith [lamP_root]

/-- The class quotient matrix of `K_{4,4,4,5,5}`. -/
def Q : Matrix (Fin 5) (Fin 5) ℝ := fun c d => if c = d then 0 else n d

/-- The positive Perron vector on classes. -/
def x : Fin 5 → ℝ := fun c => 1 / (lamP + n c)

theorem x_pos (c : Fin 5) : 0 < x c := by
  have : 0 < lamP + n c := by
    have hn : 0 < n c := by fin_cases c <;> simp [n]
    linarith [lamP_pos]
  exact one_div_pos.mpr this

theorem quotient_eigen : Q.mulVec x = lamP • x := by
  have h4 : 0 < lamP + 4 := by linarith [lamP_pos]
  have h5 : 0 < lamP + 5 := by linarith [lamP_pos]
  have hs := secular_identity
  funext c
  fin_cases c <;>
    simp [Matrix.mulVec, dotProduct, Fin.sum_univ_five, Q, x, n] <;>
    field_simp at hs ⊢ <;>
    nlinarith [lamP_root, hs]

theorem crt_idempotents_z22 :
    (11 * 11) % 22 = 11 ∧ (12 * 12) % 22 = 12 ∧ (11 + 12) % 22 = 1 ∧ (11 * 12) % 22 = 0 := by
  decide

end ConsonantalSubshift

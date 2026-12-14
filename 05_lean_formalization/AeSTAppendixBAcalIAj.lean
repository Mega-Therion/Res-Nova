import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T20.2 — Appendix-B `Acal^i_(A_j)` formula + antisymmetry `[D]`

Source: BSZ Appendix B:
`Acal^i_(A_j) = (√q/(8π G̃)) [ -K_B ε^{ijk} B_k + (2-K_B)(A^i D^j φ - A^j D^i φ) ]`

**Physical ontology (R14):** This is the derivative-of-lapse coefficient
in `Π̇^i ≈ -N Acal_(A_i) - Acal^j_(A_i) D_j N + …` (77d). The Levi-Civita
and antisym gradient pieces are the physical vector-sector response to
`B` and to the shear of `(A,Dφ)`. Finite-dim ℝ charts; ¬live 3-tensors.

`0 sorry`. ¬full curved Acal_(q_ij) live tensors.
-/

noncomputable section

namespace ResNova.AeSTAppendixBAcalIAj

/-- Finite-dim proxy for one ordered pair `(i,j)`.
`pref` absorbs `√q/(8π G̃)`; `epsB` stands for `-K_B ε^{ijk} B_k`
(already contracted on the free index pair); `KB2` is `2-K_B`;
`Ai Djphi` / `Aj Diphi` are the gradient-shear pieces. -/
def Acal_i_Aj (pref epsB KB2 Ai Djphi Aj Diphi : ℝ) : ℝ :=
  pref * (epsB + KB2 * (Ai * Djphi - Aj * Diphi))

/-- Swapped-index proxy: `ε` flips sign under `(i↔j)`; shear flips. -/
def Acal_j_Ai (pref epsB KB2 Ai Djphi Aj Diphi : ℝ) : ℝ :=
  pref * (-epsB + KB2 * (Aj * Diphi - Ai * Djphi))

theorem antisym_from_formula
    (pref epsB KB2 Ai Djphi Aj Diphi : ℝ) :
    Acal_i_Aj pref epsB KB2 Ai Djphi Aj Diphi =
      - Acal_j_Ai pref epsB KB2 Ai Djphi Aj Diphi := by
  unfold Acal_i_Aj Acal_j_Ai
  ring

/-- Vanishes when `B=0` (`epsB=0`) and either `A=0` or `Dφ=0`. -/
theorem vanishes_B0_A0 (pref KB2 Djphi Diphi : ℝ) :
    Acal_i_Aj pref 0 KB2 0 Djphi 0 Diphi = 0 := by
  unfold Acal_i_Aj
  ring

theorem vanishes_B0_Dphi0 (pref KB2 Ai Aj : ℝ) :
    Acal_i_Aj pref 0 KB2 Ai 0 Aj 0 = 0 := by
  unfold Acal_i_Aj
  ring

/-- Pure magnetic piece: `KB2=0` ⇒ proportional to `epsB`. -/
theorem pure_magnetic (pref epsB Ai Djphi Aj Diphi : ℝ) :
    Acal_i_Aj pref epsB 0 Ai Djphi Aj Diphi = pref * epsB := by
  unfold Acal_i_Aj
  ring

def full_curved_Acal_live_tensors : Prop := False
theorem no_full_curved : ¬ full_curved_Acal_live_tensors := fun h => nomatch h

theorem t202_ledger :
    (∀ pref epsB KB2 Ai Djphi Aj Diphi,
      Acal_i_Aj pref epsB KB2 Ai Djphi Aj Diphi =
        - Acal_j_Ai pref epsB KB2 Ai Djphi Aj Diphi) ∧
    (∀ pref KB2 Dj Dip, Acal_i_Aj pref 0 KB2 0 Dj 0 Dip = 0) ∧
    (∀ pref KB2 Ai Aj, Acal_i_Aj pref 0 KB2 Ai 0 Aj 0 = 0) ∧
    ¬ full_curved_Acal_live_tensors :=
  ⟨antisym_from_formula, vanishes_B0_A0, vanishes_B0_Dphi0, no_full_curved⟩

end ResNova.AeSTAppendixBAcalIAj

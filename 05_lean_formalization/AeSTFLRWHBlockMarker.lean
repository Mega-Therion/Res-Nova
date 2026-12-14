import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# T25.4 — FLRW H block marker `[D]` wall

T14.4 listed five blocks for full FLRW quadratic H. T24/T25 seal
FLRW curvature densitization and (77b) specialization — these feed
**block 1** inventory but do **not** derive full `ℋ` from live `ℋ_red`.

**Physical ontology (R14):** Knowing the FLRW GR force term is necessary
for quadratic H but not sufficient without constraint reduction and
mode decomposition.

`0 sorry`. ¬full FLRW H.
-/

noncomputable section

namespace ResNova.AeSTFLRWHBlockMarker

inductive Block where
  | still_owed
  | partial_inventory
  | sealed
  deriving DecidableEq, Repr

def block1_flrw_in_H_red : Block := .partial_inventory  -- advanced by T24/T25
def block2_quadratic_perturbation : Block := .still_owed
def block3_hubble_friction : Block := .sealed  -- T14.4
def block4_constraint_reduction : Block := .still_owed
def block5_kphys_mode_decomp : Block := .still_owed

theorem block1_progress : block1_flrw_in_H_red = .partial_inventory := rfl
theorem three_still_owed :
    block2_quadratic_perturbation = .still_owed ∧
    block4_constraint_reduction = .still_owed ∧
    block5_kphys_mode_decomp = .still_owed :=
  ⟨rfl, rfl, rfl⟩

def nStillOwed : ℕ := 3
theorem nStillOwed_eq : nStillOwed = 3 := rfl

def full_FLRW_H : Prop := False
theorem no_full_H : ¬ full_FLRW_H := fun h => nomatch h

/-- GR-kernel sealed ̸⇒ full H. -/
def gr_kernel_implies_full_H : Prop := False
theorem no_kernel_implies_H : ¬ gr_kernel_implies_full_H := fun h => nomatch h

theorem t254_ledger :
    block1_flrw_in_H_red = .partial_inventory ∧
    nStillOwed = 3 ∧
    ¬ full_FLRW_H ∧
    ¬ gr_kernel_implies_full_H :=
  ⟨rfl, nStillOwed_eq, no_full_H, no_kernel_implies_H⟩

end ResNova.AeSTFLRWHBlockMarker

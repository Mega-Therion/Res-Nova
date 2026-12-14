import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T13.3 — Full FLRW quadratic H expansion gap ledger

T10.4 listed five required blocks for a would-be FLRW quadratic Hamiltonian.
T11.4 / T12.4 sealed **kinetic pullbacks** densitized by `a³`. Those are
**not** a derivation of the full FLRW quadratic Hamiltonian from live
reduced ADM.

This slice records which blocks are still owed vs which pullbacks exist,
and seals that `H_kin^FLRW` (T12.4) ≠ full derived FLRW quadratic H.

`0 sorry`. ¬full FLRW H derived; ¬stability.
-/

noncomputable section

namespace ResNova.AeSTFLRWQuadraticExpansionGap

inductive BlockStatus where
  | sealed_partial
  | still_owed
  deriving DecidableEq, Repr

/-- Block 1: FLRW background in `ℋ_red`. -/
def block1_flrw_background_in_H_red : BlockStatus := .still_owed

/-- Block 2: quadratic perturbation expansion of live reduced ADM. -/
def block2_quadratic_perturbation : BlockStatus := .still_owed

/-- Block 3: Hubble friction from `a(t)` in the mode sector. -/
def block3_hubble_friction : BlockStatus := .still_owed

/-- Block 4: FLRW constraint reduction of the quadratic action. -/
def block4_constraint_reduction : BlockStatus := .still_owed

/-- Block 5: `k_phys=k/a` mode decomposition of the quadratic H. -/
def block5_kphys_mode_decomp : BlockStatus := .still_owed

/-- Kinetic pullback densitization (T12.4) — partial, not full H. -/
def kinetic_pullback_a3_sealed : BlockStatus := .sealed_partial

theorem five_blocks_still_owed :
    block1_flrw_background_in_H_red = .still_owed ∧
    block2_quadratic_perturbation = .still_owed ∧
    block3_hubble_friction = .still_owed ∧
    block4_constraint_reduction = .still_owed ∧
    block5_kphys_mode_decomp = .still_owed :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- T12.4 candidate: `H_kin^FLRW = ΣΠᵢ²/(2 K_B a³) + Π_σ²/(4 K₂ a³)`. -/
def H_kin_FLRW (KB K2 a Pi_vec2 Pi_s : ℝ) : ℝ :=
  Pi_vec2 / (2 * KB * a ^ 3) + Pi_s ^ 2 / (4 * K2 * a ^ 3)

theorem minkowski_recovers_endpoint (KB K2 Pi_vec2 Pi_s : ℝ) :
    H_kin_FLRW KB K2 1 Pi_vec2 Pi_s =
      Pi_vec2 / (2 * KB) + Pi_s ^ 2 / (4 * K2) := by
  unfold H_kin_FLRW
  ring

def flrw_quadratic_hamiltonian_derived : Prop := False
def flrw_stability_claimed : Prop := False
def kinetic_pullback_equals_full_H : Prop := False

theorem not_derived : ¬ flrw_quadratic_hamiltonian_derived := fun h => nomatch h
theorem no_stability : ¬ flrw_stability_claimed := fun h => nomatch h
theorem pullback_not_full : ¬ kinetic_pullback_equals_full_H := fun h => nomatch h

theorem t133_ledger :
    (block1_flrw_background_in_H_red = .still_owed ∧
      block2_quadratic_perturbation = .still_owed ∧
      block3_hubble_friction = .still_owed ∧
      block4_constraint_reduction = .still_owed ∧
      block5_kphys_mode_decomp = .still_owed) ∧
    kinetic_pullback_a3_sealed = .sealed_partial ∧
    ¬ flrw_quadratic_hamiltonian_derived ∧
    ¬ kinetic_pullback_equals_full_H ∧
    ¬ flrw_stability_claimed :=
  ⟨five_blocks_still_owed, rfl, not_derived, pullback_not_full, no_stability⟩

end ResNova.AeSTFLRWQuadraticExpansionGap

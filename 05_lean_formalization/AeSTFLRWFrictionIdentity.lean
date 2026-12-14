import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T15.4 — FLRW Hubble↔friction algebraic identity (harden block 3)

T14.4 sealed densitization scaling and a friction coefficient marker.
This slice seals the **algebraic identity** tying Hubble to the
densitization friction factor:

`friction_coeff_from_H (hubble ȧ a) = -3 ȧ / a` (a≠0),

and upgrades block 3 to `sealed_kinematic_identity` while blocks 1,2,4,5
remain owed. ¬full FLRW H. ¬stability.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTFLRWFrictionIdentity

inductive BlockStatus where
  | sealed_kinematic_identity
  | still_owed
  deriving DecidableEq, Repr

def block1_flrw_in_H_red : BlockStatus := .still_owed
def block2_quadratic_perturbation : BlockStatus := .still_owed
def block3_hubble_friction : BlockStatus := .sealed_kinematic_identity
def block4_constraint_reduction : BlockStatus := .still_owed
def block5_kphys_mode_decomp : BlockStatus := .still_owed

theorem four_still_owed :
    block1_flrw_in_H_red = .still_owed ∧
    block2_quadratic_perturbation = .still_owed ∧
    block4_constraint_reduction = .still_owed ∧
    block5_kphys_mode_decomp = .still_owed :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem block3_upgraded :
    block3_hubble_friction = .sealed_kinematic_identity := rfl

def hubble (aDot a : ℝ) : ℝ := aDot / a
def friction_coeff_from_H (H : ℝ) : ℝ := -3 * H

/-- Core `[D]`: friction coefficient via Hubble equals `-3 ȧ/a`. -/
theorem friction_via_hubble (aDot a : ℝ) (ha : a ≠ 0) :
    friction_coeff_from_H (hubble aDot a) = -3 * aDot / a := by
  unfold friction_coeff_from_H hubble
  field_simp [ha]

theorem friction_via_hubble_at_a1 (aDot : ℝ) :
    friction_coeff_from_H (hubble aDot 1) = -3 * aDot := by
  have h : (1 : ℝ) ≠ 0 := by norm_num
  simpa using friction_via_hubble aDot 1 h

def H_kin_slot (K a Pi : ℝ) : ℝ := Pi ^ 2 / (2 * K * a ^ 3)

theorem minkowski_recovers (K Pi : ℝ) :
    H_kin_slot K 1 Pi = Pi ^ 2 / (2 * K) := by
  unfold H_kin_slot
  ring

def flrw_quadratic_H_derived : Prop := False
def flrw_stability_claimed : Prop := False
theorem not_derived : ¬ flrw_quadratic_H_derived := fun h => nomatch h
theorem no_stability : ¬ flrw_stability_claimed := fun h => nomatch h

theorem t154_ledger :
    (block1_flrw_in_H_red = .still_owed ∧
      block2_quadratic_perturbation = .still_owed ∧
      block4_constraint_reduction = .still_owed ∧
      block5_kphys_mode_decomp = .still_owed) ∧
    block3_hubble_friction = .sealed_kinematic_identity ∧
    (∀ aDot, friction_coeff_from_H (hubble aDot 1) = -3 * aDot) ∧
    ¬ flrw_quadratic_H_derived ∧
    ¬ flrw_stability_claimed :=
  ⟨four_still_owed, block3_upgraded, friction_via_hubble_at_a1,
   not_derived, no_stability⟩

end ResNova.AeSTFLRWFrictionIdentity

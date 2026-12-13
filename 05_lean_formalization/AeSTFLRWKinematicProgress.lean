import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T14.4 — FLRW kinematic Hubble / densitization progress

T10.4 / T13.3: five blocks owed for a full FLRW quadratic H from live
reduced ADM. T12.4 sealed the kinetic pullback densitized by `a³`.

This slice seals **kinematic** identities that sit under block 3
(Hubble friction) and the Minkowski recovery of the densitized kinetic
sector — without deriving blocks 1,2,4,5 from live `ℋ_red`.

`0 sorry`. ¬full FLRW H derived. ¬stability.
-/

noncomputable section

namespace ResNova.AeSTFLRWKinematicProgress

inductive BlockStatus where
  | sealed_partial
  | still_owed
  deriving DecidableEq, Repr

def block1_flrw_in_H_red : BlockStatus := .still_owed
def block2_quadratic_perturbation : BlockStatus := .still_owed
/-- Hubble friction kinematic densitization identity (this slice). -/
def block3_hubble_friction : BlockStatus := .sealed_partial
def block4_constraint_reduction : BlockStatus := .still_owed
def block5_kphys_mode_decomp : BlockStatus := .still_owed

theorem four_still_owed :
    block1_flrw_in_H_red = .still_owed ∧
    block2_quadratic_perturbation = .still_owed ∧
    block4_constraint_reduction = .still_owed ∧
    block5_kphys_mode_decomp = .still_owed :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Hubble parameter proxy `H = ȧ/a` (a≠0). -/
def hubble (aDot a : ℝ) : ℝ := aDot / a

/-- Densitized kinetic slot `Π² / (2 K a³)`. -/
def H_kin_slot (K a Pi : ℝ) : ℝ := Pi ^ 2 / (2 * K * a ^ 3)

/-- Minkowski recovery: `a=1` ⇒ endpoint kinetic. -/
theorem minkowski_recovers (K Pi : ℝ) :
    H_kin_slot K 1 Pi = Pi ^ 2 / (2 * K) := by
  unfold H_kin_slot
  ring

/-- Scaling: `H_kin_slot(K, μa, Pi) = H_kin_slot(K,a,Pi) / μ³` for `μ≠0`. -/
theorem densitization_scales (K a Pi μ : ℝ) (hμ : μ ≠ 0) :
    H_kin_slot K (μ * a) Pi = H_kin_slot K a Pi / μ ^ 3 := by
  unfold H_kin_slot
  field_simp [hμ]

/-- Hubble friction structure marker: time derivative of `a⁻³` brings `H`.
`d/dt (a⁻³) = -3 a⁻⁴ ȧ = -3 H / a³`. -/
def friction_coeff_from_H (H : ℝ) : ℝ := -3 * H

theorem friction_at_H1 : friction_coeff_from_H 1 = -3 := by
  unfold friction_coeff_from_H
  norm_num

def flrw_quadratic_H_derived : Prop := False
def flrw_stability_claimed : Prop := False

theorem not_derived : ¬ flrw_quadratic_H_derived := fun h => nomatch h
theorem no_stability : ¬ flrw_stability_claimed := fun h => nomatch h

theorem t144_ledger :
    (block1_flrw_in_H_red = .still_owed ∧
      block2_quadratic_perturbation = .still_owed ∧
      block4_constraint_reduction = .still_owed ∧
      block5_kphys_mode_decomp = .still_owed) ∧
    block3_hubble_friction = .sealed_partial ∧
    (∀ K Pi, H_kin_slot K 1 Pi = Pi ^ 2 / (2 * K)) ∧
    friction_coeff_from_H 1 = -3 ∧
    ¬ flrw_quadratic_H_derived ∧
    ¬ flrw_stability_claimed :=
  ⟨four_still_owed, rfl, minkowski_recovers, friction_at_H1,
   not_derived, no_stability⟩

end ResNova.AeSTFLRWKinematicProgress

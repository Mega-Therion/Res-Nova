import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T16.4 — FLRW constant-H (de Sitter proxy) friction `[D]`

T15.4 sealed `friction(Hubble(ȧ,a))=-3ȧ/a`. This slice seals the
**constant-H** specialization: if `ȧ = H₀·a`, then friction `=-3 H₀`
independent of `a` (a≠0). Blocks 1,2,4,5 still owed. ¬full FLRW H.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTFLRWDeSitterFriction

inductive BlockStatus where
  | sealed_kinematic_identity
  | still_owed
  deriving DecidableEq, Repr

def block1 : BlockStatus := .still_owed
def block2 : BlockStatus := .still_owed
def block3 : BlockStatus := .sealed_kinematic_identity
def block4 : BlockStatus := .still_owed
def block5 : BlockStatus := .still_owed

theorem four_owed :
    block1 = .still_owed ∧ block2 = .still_owed ∧
    block4 = .still_owed ∧ block5 = .still_owed :=
  ⟨rfl, rfl, rfl, rfl⟩

def hubble (aDot a : ℝ) : ℝ := aDot / a
def friction_coeff_from_H (H : ℝ) : ℝ := -3 * H

/-- Constant-H ansatz: `ȧ = H₀ · a`. -/
theorem friction_constant_H (H₀ a : ℝ) (ha : a ≠ 0) :
    friction_coeff_from_H (hubble (H₀ * a) a) = -3 * H₀ := by
  unfold friction_coeff_from_H hubble
  field_simp [ha]

theorem friction_constant_H_at_a1 (H₀ : ℝ) :
    friction_coeff_from_H (hubble (H₀ * 1) 1) = -3 * H₀ := by
  have h : (1 : ℝ) ≠ 0 := by norm_num
  simpa using friction_constant_H H₀ 1 h

def flrw_quadratic_H_derived : Prop := False
theorem not_derived : ¬ flrw_quadratic_H_derived := fun h => nomatch h

theorem t164_ledger :
    (block1 = .still_owed ∧ block2 = .still_owed ∧
      block4 = .still_owed ∧ block5 = .still_owed) ∧
    block3 = .sealed_kinematic_identity ∧
    (∀ H₀, friction_coeff_from_H (hubble (H₀ * 1) 1) = -3 * H₀) ∧
    ¬ flrw_quadratic_H_derived :=
  ⟨four_owed, rfl, friction_constant_H_at_a1, not_derived⟩

end ResNova.AeSTFLRWDeSitterFriction

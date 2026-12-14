import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T17.4 — FLRW densitized kinetic under constant-H marker `[D]`

Seals that under `ȧ = H₀·a`, the friction factor is `-3 H₀`, and that
`H_kin` at `a=1` recovers the Minkowski endpoint — without deriving
full FLRW H from live ADM (blocks 1,2,4,5 owed).

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTFLRWKineticConstantH

def hubble (aDot a : ℝ) : ℝ := aDot / a
def friction (H : ℝ) : ℝ := -3 * H
def H_kin (K a Pi : ℝ) : ℝ := Pi ^ 2 / (2 * K * a ^ 3)

theorem friction_constH (H₀ a : ℝ) (ha : a ≠ 0) :
    friction (hubble (H₀ * a) a) = -3 * H₀ := by
  unfold friction hubble
  field_simp [ha]

theorem kin_at_a1 (K Pi : ℝ) :
    H_kin K 1 Pi = Pi ^ 2 / (2 * K) := by
  unfold H_kin
  ring

def blocks_1245_owed : Prop := True
theorem owed : blocks_1245_owed := trivial

def flrw_H_derived : Prop := False
theorem not_derived : ¬ flrw_H_derived := fun h => nomatch h

theorem t174_ledger :
    (∀ H₀, friction (hubble (H₀ * 1) 1) = -3 * H₀) ∧
    (∀ K Pi, H_kin K 1 Pi = Pi ^ 2 / (2 * K)) ∧
    blocks_1245_owed ∧
    ¬ flrw_H_derived :=
  ⟨fun H₀ => by
      have h : (1 : ℝ) ≠ 0 := by norm_num
      simpa using friction_constH H₀ 1 h,
   kin_at_a1, owed, not_derived⟩

end ResNova.AeSTFLRWKineticConstantH

import Mathlib.Data.Real.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T19.4 — `P_X = 0` concrete live-branch witness `[D]`

On the λ_s=0 chart `K_B=b=1`, `μ=1`, `k=1`, `Q₀=1`, `D=3`:
`√(1/2)·√2 = 1`, hence `P_X = PY/3 - PY/3 = 0`.

**Physical ontology (R14):** `P_X` is the X-channel canonical momentum
set to zero by the live constitutive relation. Observable: reconstructed
momenta land on `P_X=0` for this positive parameter chart.

`0 sorry`. ¬general-all-parameters theorem.
-/

noncomputable section

namespace ResNova.AeSTPXZeroWitness

theorem sqrt_half_mul_sqrt_two :
    Real.sqrt (1 / 2) * Real.sqrt 2 = (1 : ℝ) := by
  have h := Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 1 / 2) (2 : ℝ)
  -- sqrt(1/2)*sqrt(2)=sqrt(1)=1
  calc
    Real.sqrt (1 / 2) * Real.sqrt 2 = Real.sqrt (1 / 2 * 2) := by
      rw [← h]
    _ = Real.sqrt 1 := by norm_num
    _ = 1 := by norm_num

/-- Cleared constitutive residual after using `s·√2=1`. -/
def PX_cleared (PY : ℝ) : ℝ := PY / 3 - PY / 3

theorem PX_cleared_zero (PY : ℝ) : PX_cleared PY = 0 := by
  unfold PX_cleared
  ring

/-- Full residual before clearing: `s·√2·PY/3 - PY/3`. -/
def PX_raw (PY : ℝ) : ℝ :=
  Real.sqrt (1 / 2) * Real.sqrt 2 * PY / 3 - PY / 3

theorem PX_raw_zero (PY : ℝ) : PX_raw PY = 0 := by
  unfold PX_raw
  have h := sqrt_half_mul_sqrt_two
  -- (1)*PY/3 - PY/3 = 0
  calc
    Real.sqrt (1 / 2) * Real.sqrt 2 * PY / 3 - PY / 3
        = 1 * PY / 3 - PY / 3 := by rw [h]
    _ = 0 := by ring

def general_all_params_claimed : Prop := False
theorem no_general : ¬ general_all_params_claimed := fun h => nomatch h

theorem t194_ledger :
    PX_raw 0 = 0 ∧
    PX_raw 1 = 0 ∧
    PX_raw 7 = 0 ∧
    ¬ general_all_params_claimed :=
  ⟨PX_raw_zero 0, PX_raw_zero 1, PX_raw_zero 7, no_general⟩

end ResNova.AeSTPXZeroWitness

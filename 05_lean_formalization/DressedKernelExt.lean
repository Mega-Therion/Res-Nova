import Mathlib.Data.Real.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# Dressed Kernel Extension — toward the A6 dressing target

Source: `MasterEquationCore.lean` (constitutive sector: `F_std'(x) = x · mu_std(x)`,
`mu_std(x) = x / √(1 + x²)`, `F_std(x) = 1/2 · (x · √(1 + x²) − asinh(x))`).
Objective: record and verify the exact algebraic relations for the dressing
coefficient `D(ε*)` that must equal `0.990391859014056 = 4 · A_req` (from Gate-1/A6)
to close the A6 susceptibility amplitude gap.

The dressing arises from extending the scalar gradient profile into the `(u, ε)`
potential `E = J(u)/(1 + 2ε) + V(ε)`, where stationarity at `u = 1` requires the
dressing to absorb the ~0.96% residual between the natural per-site amplitude `1/4`
and `A_req = 0.247597964753514`.

Constitutional reminder: this file does not re-prove the live constitutive sector
and does not claim a derivation of `A_req` or `eps_star` from `MasterEquationCore`.
It machine-checks the exact rational/real closure identities and bounds for the
Gate-1/A6 dressing target.
-/

namespace ResNova.DressedKernelExt

/-- Required per-site susceptibility amplitude from Gate-1/A6. -/
def A_req : ℝ := 0.247597964753514

/-- Required dressing coefficient `D(ε*) = 4 · A_req` to close the A6 amplitude gap. -/
def dressing_target : ℝ := 4 * A_req

/-- Reference expansion parameter `ε*` from the Gate-1 memo. -/
def eps_star : ℝ := 0.1374409666

/-- Total dressing deficit `1 - D(ε*)` below unity. -/
def dressing_deficit : ℝ := 1 - dressing_target

/-- Leading `O(ε*²)` expansion contribution `ε*² / 2`. -/
noncomputable def leading_O2 : ℝ := eps_star ^ 2 / 2

/-- Residual `O(ε*²)` gap between the required deficit and the leading `ε*² / 2` term. -/
noncomputable def dressing_O2_gap : ℝ := dressing_deficit - leading_O2

/-- Quartic `O(ε*⁴)` completion coefficient required to absorb `dressing_O2_gap`. -/
noncomputable def c4_req : ℝ := dressing_O2_gap / eps_star ^ 4

/-- Exact decimal value of the dressing target `4 · A_req`. -/
theorem dressing_target_eq : dressing_target = 0.990391859014056 := by
  unfold dressing_target A_req
  norm_num

/-- Exact decimal value of the dressing deficit `1 - dressing_target`. -/
theorem dressing_deficit_eq : dressing_deficit = 0.009608140985944 := by
  unfold dressing_deficit dressing_target A_req
  norm_num

/-- Dividing `dressing_target` by 4 recovers `A_req` identically. -/
theorem dressing_target_div_4 : dressing_target / 4 = A_req := by
  unfold dressing_target
  ring

/-- The required dressing coefficient lies strictly below unity. -/
theorem dressing_target_lt_one : dressing_target < 1 := by
  unfold dressing_target A_req
  norm_num

/-- The residual `O(ε*²)` gap is strictly positive: `1 - 4·A_req > ε*² / 2`. -/
theorem dressing_O2_gap_pos : 0 < dressing_O2_gap := by
  unfold dressing_O2_gap dressing_deficit dressing_target leading_O2 A_req eps_star
  norm_num

/-- Tight numerical enclosure of the `O(ε*²)` gap: `1.6e-4 < dressing_O2_gap < 1.7e-4`. -/
theorem dressing_O2_gap_bounds :
    (1.6e-4 : ℝ) < dressing_O2_gap ∧ dressing_O2_gap < (1.7e-4 : ℝ) := by
  unfold dressing_O2_gap dressing_deficit dressing_target leading_O2 A_req eps_star
  norm_num

/-- Amplitude closure equivalence: a dressing `D` yields `A_req` per site iff `D = dressing_target`. -/
theorem dressed_potential_amplitude_closure :
    ∀ D : ℝ, D / 4 = A_req ↔ D = dressing_target := by
  intro D
  unfold dressing_target
  constructor
  · intro h
    linarith
  · intro h
    rw [h]
    ring

/-- Exact algebraic `O(ε*⁴)` completion identity: adding `c4_req · ε*⁴` to `ε*² / 2`
recovers `dressing_target` identically. -/
theorem quartic_completion_exact :
    1 - (eps_star ^ 2 / 2 + c4_req * eps_star ^ 4) = dressing_target := by
  have hne : eps_star ^ 4 ≠ 0 := by
    unfold eps_star
    norm_num
  unfold c4_req dressing_O2_gap dressing_deficit leading_O2
  rw [div_mul_cancel₀ _ hne]
  ring

/-- Tight numerical enclosure of the required quartic coefficient: `0.45 < c4_req < 0.46`. -/
theorem c4_req_bounds : (0.45 : ℝ) < c4_req ∧ c4_req < (0.46 : ℝ) := by
  have hpos : (0 : ℝ) < eps_star ^ 4 := by
    unfold eps_star
    norm_num
  unfold c4_req
  constructor
  · rw [lt_div_iff₀ hpos]
    unfold dressing_O2_gap dressing_deficit dressing_target leading_O2 A_req eps_star
    norm_num
  · rw [div_lt_iff₀ hpos]
    unfold dressing_O2_gap dressing_deficit dressing_target leading_O2 A_req eps_star
    norm_num

/-- Sign-obstruction No-Go (Born-Infeld factor): `1 / √(1 + ε*²) > dressing_target`.
Because `1 / √(1 + ε²)` is convex (`c4 = -3/8 < 0`), it strictly overshoots `dressing_target`
and cannot close the A6 amplitude gap. -/
theorem bi_factor_overshoots_target :
    dressing_target < 1 / Real.sqrt (1 + eps_star ^ 2) := by
  have h1 : (0 : ℝ) < 1 + eps_star ^ 2 := by
    unfold eps_star
    norm_num
  have hsq : (0 : ℝ) < Real.sqrt (1 + eps_star ^ 2) := Real.sqrt_pos.mpr h1
  rw [lt_div_iff₀ hsq]
  have hdt : (0 : ℝ) < dressing_target := by
    unfold dressing_target A_req
    norm_num
  have hlt : dressing_target ^ 2 * (1 + eps_star ^ 2) < 1 := by
    unfold dressing_target A_req eps_star
    norm_num
  nlinarith [Real.sq_sqrt (le_of_lt h1), sq_nonneg (dressing_target * Real.sqrt (1 + eps_star ^ 2) - 1)]

/-- Sign-obstruction No-Go (constitutive `mu_std` dressing):
`1 - (1/2) * ε* * (ε* / √(1 + ε*²)) > dressing_target`.
Because `mu_std(ε)` has `c4 = -1/4 < 0`, it strictly overshoots `dressing_target`. -/
theorem mu_std_dressing_overshoots_target :
    dressing_target < 1 - (1 / 2 : ℝ) * eps_star * (eps_star / Real.sqrt (1 + eps_star ^ 2)) := by
  have h1 : (1 : ℝ) ≤ 1 + eps_star ^ 2 := by
    unfold eps_star
    norm_num
  have hsq_ge : (1 : ℝ) ≤ Real.sqrt (1 + eps_star ^ 2) := by
    calc (1 : ℝ) = Real.sqrt 1 := Real.sqrt_one.symm
      _ ≤ Real.sqrt (1 + eps_star ^ 2) := Real.sqrt_le_sqrt h1
  have hsq_pos : (0 : ℝ) < Real.sqrt (1 + eps_star ^ 2) := by linarith
  have hdiv : eps_star ^ 2 / Real.sqrt (1 + eps_star ^ 2) ≤ eps_star ^ 2 := by
    rw [div_le_iff₀ hsq_pos]
    have he2 : (0 : ℝ) ≤ eps_star ^ 2 := sq_nonneg _
    nlinarith
  have hgap : dressing_target < 1 - eps_star ^ 2 / 2 := by
    unfold dressing_target A_req eps_star
    norm_num
  have hrew : (1 / 2 : ℝ) * eps_star * (eps_star / Real.sqrt (1 + eps_star ^ 2)) =
      (eps_star ^ 2 / Real.sqrt (1 + eps_star ^ 2)) / 2 := by ring
  linarith

end ResNova.DressedKernelExt

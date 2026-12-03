import ExpanderQuantumChannel
import GKSLMinimaxBridge
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# Expander-Graph Lindbladian Tomography Bridge (`ExpanderTomographyBridge.lean`)

Couples Angle 6 (`ExpanderQuantumChannel.lean`: `F4.RH` ↔ `quant-ph`) and Angle 4
(`GKSLMinimaxBridge.lean`: `R0.GKSL` ↔ `math.ST`) to bound discrete-time Quantum Fisher
Information attenuation and minimax Cramér–Rao sample complexity on `(q + 1)`-regular
Ramanujan expander graphs (`arXiv:2606.23652`):

1. `expanderQFI`: `I_k = I₀ * (ramanujanRatio q)^(2 * k)`.
2. `expanderCramerRaoRisk`: `R_k = 1 / (n * I_k) = ((q + 1)^2 / (4 * q))^k / (n * I₀)`.
3. `expander_cramerRao_eq_inv_qfi`: exact algebraic equivalence between `1 / (n * I_k)` and `R_k`.
4. `expander_cramerRao_strictMono`: for `q > 1`, `n > 0`, `I₀ > 0`, the minimax estimation
   variance floor grows **strictly monotonically** with step depth `k`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion SymPy/NumPy check: `06_unification_and_spin/unified_spine_v2/verify_new_directions.py`.
- `[O]` Full `k`-local Lindbladian structure-learning sample complexity lower bounds remain open.
-/

noncomputable section

namespace ResNova.ExpanderTomographyBridge

open ResNova.ExpanderQuantumChannel Real

/-- Discrete-time QFI under `k` steps of a `(q + 1)`-regular Ramanujan expander channel. -/
def expanderQFI (I₀ q : ℝ) (k : ℕ) : ℝ :=
  I₀ * ((ramanujanRatio q) ^ 2) ^ k

/-- Discrete-time Cramér–Rao minimax risk floor across `n` shots after `k` expander steps. -/
def expanderCramerRaoRisk (n I₀ q : ℝ) (k : ℕ) : ℝ :=
  (((q + 1) ^ 2) / (4 * q)) ^ k / (n * I₀)

/-- Exact identity `(ramanujanRatio q)^2 = (4 * q) / (q + 1)^2` for `q ≥ 0`. -/
theorem ramanujanRatio_sq_eq {q : ℝ} (hq : 0 ≤ q) :
    (ramanujanRatio q) ^ 2 = (4 * q) / (q + 1) ^ 2 := by
  unfold ramanujanRatio
  rw [div_pow, mul_pow, Real.sq_sqrt hq]
  ring

/-- Equivalence `1 / (n * expanderQFI I₀ q k) = expanderCramerRaoRisk n I₀ q k`. -/
theorem expander_cramerRao_eq_inv_qfi {n I₀ q : ℝ} (k : ℕ)
    (hn : n ≠ 0) (hI : I₀ ≠ 0) (hq : 0 < q) :
    1 / (n * expanderQFI I₀ q k) = expanderCramerRaoRisk n I₀ q k := by
  unfold expanderQFI expanderCramerRaoRisk
  rw [ramanujanRatio_sq_eq hq.le]
  have hq1 : q + 1 ≠ 0 := by linarith
  have hpow_ne : ((4 * q) / (q + 1) ^ 2) ^ k ≠ 0 := by positivity
  have hinv : (((4 * q) / (q + 1) ^ 2) ^ k)⁻¹ = (((q + 1) ^ 2) / (4 * q)) ^ k := by
    rw [← inv_pow, inv_div]
  calc
    1 / (n * (I₀ * ((4 * q) / (q + 1) ^ 2) ^ k))
        = (((4 * q) / (q + 1) ^ 2) ^ k)⁻¹ / (n * I₀) := by
          field_simp [hn, hI, hpow_ne]
    _ = (((q + 1) ^ 2) / (4 * q)) ^ k / (n * I₀) := by rw [hinv]

/-- For `q > 1`, `(q + 1)^2 / (4 * q) > 1`, so minimax estimation risk grows strictly with `k`. -/
theorem expander_cramerRao_strictMono {n I₀ q : ℝ}
    (hn : 0 < n) (hI : 0 < I₀) (hq : 1 < q) (k : ℕ) :
    expanderCramerRaoRisk n I₀ q k < expanderCramerRaoRisk n I₀ q (k + 1) := by
  unfold expanderCramerRaoRisk
  have hq0 : 0 < 4 * q := by linarith
  have hbase_gt1 : 1 < (q + 1) ^ 2 / (4 * q) := by
    rw [one_lt_div hq0]
    nlinarith [sq_pos_of_pos (sub_pos.mpr hq)]
  have hpow_pos : 0 < (((q + 1) ^ 2) / (4 * q)) ^ k := by positivity
  have hnum : (((q + 1) ^ 2) / (4 * q)) ^ k < (((q + 1) ^ 2) / (4 * q)) ^ (k + 1) := by
    rw [pow_succ]
    exact lt_mul_of_one_lt_right hpow_pos hbase_gt1
  exact div_lt_div_of_pos_right hnum (mul_pos hn hI)

#print axioms ramanujanRatio_sq_eq
#print axioms expander_cramerRao_eq_inv_qfi
#print axioms expander_cramerRao_strictMono

end ResNova.ExpanderTomographyBridge

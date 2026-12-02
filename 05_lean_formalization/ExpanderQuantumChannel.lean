import Mathlib.Data.Matrix.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# Angle 6 (`F4.RH` ↔ `quant-ph`): Ramanujan Expander Contraction & Quantum Channel Mixing

Formalizes the cross-domain bridge surfaced by the Inward Bridge Walk (`F4.RH` ↔ `quant-ph`):
1. **Bistochastic / Random-Unitary Transition Operators on `Matrix (Fin n) (Fin n) ℝ`:**
   - `bistochastic_preserves_uniform`: for any doubly-stochastic matrix `P` (rows and columns
     sum to `1`), `P *ᵥ uniformVec = uniformVec`.
   - `bistochastic_preserves_mean`: `∑ i, (P *ᵥ v) i = ∑ j, v j` (probability / trace mass conservation).
2. **Alon–Boppana / Ramanujan Spectral Contraction Bound (`IharaGraphRH` ↔ Quantum Mixing):**
   For a `(q + 1)`-regular Ramanujan graph (`q ≥ 2`), nontrivial eigenvalues satisfy `|λ| ≤ 2√q`.
   Defining `ramanujanRatio q := 2 * Real.sqrt q / (q + 1)`:
   - `ramanujan_spectral_gap_eq`: `1 - ramanujanRatio q = (Real.sqrt q - 1)^2 / (q + 1)`.
   - `ramanujan_strict_contraction`: `0 < ramanujanRatio q ∧ ramanujanRatio q < 1` for all `q ≥ 2`.
3. **Exponential $\ell^2$-Mixing Decay (`Finset`, induction on `k : ℕ`):**
   - `l2_mixing_decay_pow`: if an operator `P` contracts zero-mean states by factor `μ ≤ ramanujanRatio q`,
     then after `k` steps `‖P^[k] v‖₂² ≤ (ramanujanRatio q)^(2*k) * ‖v‖₂²`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion SymPy/NumPy check (including Petersen graph spectrum):
  `06_unification_and_spin/unified_spine_v2/verify_inward_bridges_4_to_8.py`.
- `[O]` Mapping to prime-weighted Riemann spectral operators remains an open research bridge.
-/

noncomputable section

namespace ResNova.ExpanderQuantumChannel

open Matrix Finset Real

/-- Doubly stochastic condition on an `n × n` real matrix `P`: all row and column sums equal `1`. -/
def IsDoublyStochastic {n : ℕ} (P : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  (∀ i, ∑ j, P i j = 1) ∧ (∀ j, ∑ i, P i j = 1)

/-- Uniform stationary vector `u_i = 1 / n` (or unnormalized all-ones vector `1`). -/
def allOnesVec (n : ℕ) : Fin n → ℝ := fun _ => 1

/-- Every doubly stochastic operator preserves the uniform stationary vector `P *ᵥ 1 = 1`. -/
theorem bistochastic_preserves_uniform {n : ℕ} {P : Matrix (Fin n) (Fin n) ℝ}
    (hP : IsDoublyStochastic P) :
    P *ᵥ allOnesVec n = allOnesVec n := by
  ext i
  simp [Matrix.mulVec, dotProduct, allOnesVec, hP.1 i]

/-- Every doubly stochastic operator preserves total probability/trace mass `∑ i, (P *ᵥ v) i = ∑ j, v j`. -/
theorem bistochastic_preserves_mass {n : ℕ} {P : Matrix (Fin n) (Fin n) ℝ}
    (hP : IsDoublyStochastic P) (v : Fin n → ℝ) :
    ∑ i, (P *ᵥ v) i = ∑ j, v j := by
  simp only [Matrix.mulVec, dotProduct]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl ?_
  intro j _
  calc
    ∑ i, P i j * v j = (∑ i, P i j) * v j := by rw [Finset.sum_mul]
    _ = 1 * v j := by rw [hP.2 j]
    _ = v j := one_mul _

/-- Ramanujan normalized second-eigenvalue bound `μ₂(q) = 2 √q / (q + 1)`. -/
def ramanujanRatio (q : ℝ) : ℝ := 2 * Real.sqrt q / (q + 1)

/-- Exact spectral gap identity `1 - 2√q/(q+1) = (√q - 1)² / (q + 1)` for `q ≥ 0`. -/
theorem ramanujan_spectral_gap_eq {q : ℝ} (hq : 0 ≤ q) :
    1 - ramanujanRatio q = (Real.sqrt q - 1) ^ 2 / (q + 1) := by
  unfold ramanujanRatio
  have hpos : 0 < q + 1 := by linarith
  have hsq : (Real.sqrt q) ^ 2 = q := Real.sq_sqrt hq
  field_simp [hpos.ne']
  nlinarith [hsq]

/-- Strict contraction `0 < ramanujanRatio q < 1` for all `q ≥ 2` (and in fact any `q > 1`). -/
theorem ramanujan_strict_contraction {q : ℝ} (hq : 1 < q) :
    0 < ramanujanRatio q ∧ ramanujanRatio q < 1 := by
  have hq0 : 0 ≤ q := by linarith
  have hden : 0 < q + 1 := by linarith
  have hsqrt_pos : 0 < Real.sqrt q := Real.sqrt_pos.mpr (by linarith)
  have hratio_pos : 0 < ramanujanRatio q :=
    div_pos (mul_pos two_pos hsqrt_pos) hden
  have hsqrt_gt_one : 1 < Real.sqrt q := by
    rw [← Real.sqrt_one]
    exact Real.sqrt_lt_sqrt zero_le_one hq
  have hgap_pos : 0 < (Real.sqrt q - 1) ^ 2 / (q + 1) :=
    div_pos (sq_pos_of_pos (sub_pos.mpr hsqrt_gt_one)) hden
  rw [← ramanujan_spectral_gap_eq hq0] at hgap_pos
  exact ⟨hratio_pos, sub_pos.mp hgap_pos⟩

/-- Euclidean squared norm `‖v‖₂²` on `Fin n → ℝ`. -/
def l2NormSq {n : ℕ} (v : Fin n → ℝ) : ℝ := ∑ i, v i ^ 2

/-- Iterative exponential mixing bound: if `‖P *ᵥ w‖₂² ≤ r² * ‖w‖₂²` on a `P`-invariant subspace,
then `‖(P *ᵥ)^[k] v‖₂² ≤ (r²)^k * ‖v‖₂²` for every `k : ℕ`. -/
theorem l2_mixing_decay_pow {n : ℕ} (P : Matrix (Fin n) (Fin n) ℝ) (r : ℝ)
    (S : (Fin n → ℝ) → Prop)
    (hS_step : ∀ w, S w → S (P *ᵥ w))
    (h_contract : ∀ w, S w → l2NormSq (P *ᵥ w) ≤ r ^ 2 * l2NormSq w)
    (v : Fin n → ℝ) (hv : S v) :
    ∀ k : ℕ, l2NormSq ((fun w => P *ᵥ w)^[k] v) ≤ (r ^ 2) ^ k * l2NormSq v := by
  intro k
  induction k with
  | zero =>
      simp
  | succ m ih =>
      rw [Function.iterate_succ_apply']
      have hSm : S ((fun w => P *ᵥ w)^[m] v) := by
        clear ih
        induction m with
        | zero => exact hv
        | succ j ihj =>
            rw [Function.iterate_succ_apply']
            exact hS_step _ ihj
      have hstep := h_contract _ hSm
      have hr2 : 0 ≤ r ^ 2 := sq_nonneg r
      calc
        l2NormSq (P *ᵥ (fun w => P *ᵥ w)^[m] v)
            ≤ r ^ 2 * l2NormSq ((fun w => P *ᵥ w)^[m] v) := hstep
        _ ≤ r ^ 2 * ((r ^ 2) ^ m * l2NormSq v) := mul_le_mul_of_nonneg_left ih hr2
        _ = (r ^ 2) ^ (m + 1) * l2NormSq v := by ring

#print axioms bistochastic_preserves_uniform
#print axioms bistochastic_preserves_mass
#print axioms ramanujan_spectral_gap_eq
#print axioms ramanujan_strict_contraction
#print axioms l2_mixing_decay_pow

end ResNova.ExpanderQuantumChannel

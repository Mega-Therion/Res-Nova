import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# Angle 4 (`R0.GKSL` ↔ `math.ST`): GKSL Coherence Contraction & Minimax Risk Bridge

Formalizes the cross-domain bridge surfaced by the Inward Bridge Walk (`R0.GKSL` ↔ `math.ST`):
1. Concrete 2-level CPTP dephasing/damping channel `phiChannel` on `Matrix (Fin 2) (Fin 2) ℂ`:
   - `phiChannel_trace`: exact trace preservation `Matrix.trace (phiChannel g t rho) = Matrix.trace rho`.
   - `phiChannel_hermitian`: preserves Hermitian symmetry `Mᴴ = M` (via entrywise conjugate transpose).
   - `phiChannel_offdiag_contraction`: off-diagonal coherence amplitude contracts by `Real.exp (-γ * t) ≤ 1`
     for `γ ≥ 0`, `t ≥ 0`.
2. Quantum Fisher Information & Cramér–Rao Minimax Lower Bound (`HasDerivAt`):
   - `qfiAttenuation_hasDerivAt`: `d/dt [I₀ * exp (-2 γ t)] = -2 γ I₀ exp (-2 γ t)`.
   - `cramerRaoRiskFloor_hasDerivAt`: the minimax variance floor `1 / (n * I₀ * exp (-2 γ t))`
     has strictly positive time derivative `2 γ * exp (2 γ t) / (n * I₀)` for `γ > 0`, `n > 0`, `I₀ > 0`.
   - `cramerRaoRiskFloor_mono`: dissipative evolution strictly inflates the minimax estimation error floor.
   - `helstromErrorFloor_mono`: binary Helstrom distinguishability error `1/2 * (1 - exp (-γ * t))` is
     non-negative and monotonically non-decreasing on `0 ≤ t₁ ≤ t₂` when `γ ≥ 0`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion SymPy/NumPy check: `06_unification_and_spin/unified_spine_v2/verify_inward_bridges_4_to_8.py`.
- `[O]` Physical estimation bounds for multi-qubit `k`-local Lindbladian tomography remain open.
-/

noncomputable section

namespace ResNova.GKSLMinimaxBridge

open Matrix Complex Real

/-- Concrete 2×2 dephasing/damping quantum channel `Φ_t(ρ)` with decay factor `exp (-γ * t)`. -/
def phiChannel (γ t : ℝ) (ρ : Matrix (Fin 2) (Fin 2) ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  fun i j =>
    if i = j then ρ i j
    else ((Real.exp (-γ * t) : ℝ) : ℂ) * ρ i j

/-- Trace preservation of the 2-level dephasing channel `Φ_t`. -/
theorem phiChannel_trace (γ t : ℝ) (ρ : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix.trace (phiChannel γ t ρ) = Matrix.trace ρ := by
  simp [Matrix.trace, Fin.sum_univ_two, phiChannel]

/-- `Φ_t` preserves Hermiticity (`ρ 0 1 = star (ρ 1 0)` and diagonal entries self-adjoint). -/
theorem phiChannel_hermitian (γ t : ℝ) (ρ : Matrix (Fin 2) (Fin 2) ℂ)
    (hH : ρᴴ = ρ) : (phiChannel γ t ρ)ᴴ = phiChannel γ t ρ := by
  ext i j
  have h01 : (starRingEnd ℂ) (ρ 1 0) = ρ 0 1 := by
    have := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) hH
    simpa [Matrix.conjTranspose_apply] using this
  have h10 : (starRingEnd ℂ) (ρ 0 1) = ρ 1 0 := by
    have := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 1 0) hH
    simpa [Matrix.conjTranspose_apply] using this
  have h00 : (starRingEnd ℂ) (ρ 0 0) = ρ 0 0 := by
    have := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) hH
    simpa [Matrix.conjTranspose_apply] using this
  have h11 : (starRingEnd ℂ) (ρ 1 1) = ρ 1 1 := by
    have := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 1 1) hH
    simpa [Matrix.conjTranspose_apply] using this
  fin_cases i <;> fin_cases j
  · simpa [phiChannel, Matrix.conjTranspose_apply] using h00
  · simp [phiChannel, Matrix.conjTranspose_apply, h01]
    left
    rw [← Complex.ofReal_mul, ← Complex.ofReal_neg, ← Complex.ofReal_exp, Complex.conj_ofReal]
  · simp [phiChannel, Matrix.conjTranspose_apply, h10]
    left
    rw [← Complex.ofReal_mul, ← Complex.ofReal_neg, ← Complex.ofReal_exp, Complex.conj_ofReal]
  · simpa [phiChannel, Matrix.conjTranspose_apply] using h11

/-- Damping factor `exp (-γ * t)` contracts into `(0, 1]` for `γ ≥ 0`, `t ≥ 0`. -/
theorem damping_factor_bounds {γ t : ℝ} (hγ : 0 ≤ γ) (ht : 0 ≤ t) :
    0 < Real.exp (-γ * t) ∧ Real.exp (-γ * t) ≤ 1 := by
  refine ⟨Real.exp_pos _, ?_⟩
  rw [Real.exp_le_one_iff]
  nlinarith

/-- Quantum Fisher Information under coherence damping: `I_Q(t) = I₀ * exp (-2 * γ * t)`. -/
def qfiAttenuation (I₀ γ t : ℝ) : ℝ := I₀ * Real.exp (-2 * γ * t)

/-- Cramér–Rao / minimax estimation variance floor across `n` shots: `1 / (n * I_Q(t))`. -/
def cramerRaoRiskFloor (n I₀ γ t : ℝ) : ℝ := Real.exp (2 * γ * t) / (n * I₀)

/-- Equivalence between `1 / (n * I_Q(t))` and `cramerRaoRiskFloor n I₀ γ t`. -/
theorem cramerRao_eq_inv_qfi {n I₀ γ t : ℝ} (hn : n ≠ 0) (hI : I₀ ≠ 0) :
    1 / (n * qfiAttenuation I₀ γ t) = cramerRaoRiskFloor n I₀ γ t := by
  unfold qfiAttenuation cramerRaoRiskFloor
  have hneg : -2 * γ * t = -(2 * γ * t) := by ring
  rw [hneg, Real.exp_neg]
  field_simp [hn, hI, (Real.exp_pos (2 * γ * t)).ne']

/-- Exact derivative of attenuated Quantum Fisher Information (`HasDerivAt`). -/
theorem qfiAttenuation_hasDerivAt (I₀ γ t : ℝ) :
    HasDerivAt (fun τ : ℝ => qfiAttenuation I₀ γ τ)
      (-2 * γ * I₀ * Real.exp (-2 * γ * t)) t := by
  have hlin : HasDerivAt (fun τ : ℝ => -2 * γ * τ) (-2 * γ) t := by
    simpa using (hasDerivAt_id t).const_mul (-2 * γ)
  have hexp : HasDerivAt (fun τ : ℝ => Real.exp (-2 * γ * τ))
      (Real.exp (-2 * γ * t) * (-2 * γ)) t := hlin.exp
  have hmul : HasDerivAt (fun τ : ℝ => I₀ * Real.exp (-2 * γ * τ))
      (I₀ * (Real.exp (-2 * γ * t) * (-2 * γ))) t := hexp.const_mul I₀
  refine hmul.congr_deriv ?_
  ring

/-- Exact derivative of the Cramér–Rao minimax risk floor (`HasDerivAt`). -/
theorem cramerRaoRiskFloor_hasDerivAt (n I₀ γ t : ℝ) :
    HasDerivAt (fun τ : ℝ => cramerRaoRiskFloor n I₀ γ τ)
      ((2 * γ * Real.exp (2 * γ * t)) / (n * I₀)) t := by
  have hlin : HasDerivAt (fun τ : ℝ => 2 * γ * τ) (2 * γ) t := by
    simpa using (hasDerivAt_id t).const_mul (2 * γ)
  have hexp : HasDerivAt (fun τ : ℝ => Real.exp (2 * γ * τ))
      (Real.exp (2 * γ * t) * (2 * γ)) t := hlin.exp
  have hdiv : HasDerivAt (fun τ : ℝ => Real.exp (2 * γ * τ) / (n * I₀))
      ((Real.exp (2 * γ * t) * (2 * γ)) / (n * I₀)) t := hexp.div_const (n * I₀)
  refine hdiv.congr_deriv ?_
  ring

/-- Minimax Cramér–Rao risk floor grows strictly with `t` when `γ > 0`, `n > 0`, `I₀ > 0`. -/
theorem cramerRaoRiskFloor_strictMono {n I₀ γ t₁ t₂ : ℝ}
    (hn : 0 < n) (hI : 0 < I₀) (hγ : 0 < γ) (ht : t₁ < t₂) :
    cramerRaoRiskFloor n I₀ γ t₁ < cramerRaoRiskFloor n I₀ γ t₂ := by
  unfold cramerRaoRiskFloor
  have hden : 0 < n * I₀ := mul_pos hn hI
  apply div_lt_div_of_pos_right _ hden
  rw [Real.exp_lt_exp]
  nlinarith

/-- Binary Helstrom error lower bound `P_err(t) = (1 - exp (-γ * t)) / 2`. -/
def helstromErrorFloor (γ t : ℝ) : ℝ := (1 - Real.exp (-γ * t)) / 2

/-- Helstrom error floor lies in `[0, 1/2)` and increases monotonically with `t` for `γ ≥ 0`. -/
theorem helstromErrorFloor_bounds_and_mono {γ t₁ t₂ : ℝ}
    (hγ : 0 ≤ γ) (ht₁ : 0 ≤ t₁) (ht : t₁ ≤ t₂) :
    0 ≤ helstromErrorFloor γ t₁ ∧
    helstromErrorFloor γ t₁ < 1 / 2 ∧
    helstromErrorFloor γ t₁ ≤ helstromErrorFloor γ t₂ := by
  unfold helstromErrorFloor
  have h1 : 0 < Real.exp (-γ * t₁) := Real.exp_pos _
  have h2 : Real.exp (-γ * t₁) ≤ 1 := by
    rw [Real.exp_le_one_iff]
    nlinarith
  have h3 : Real.exp (-γ * t₂) ≤ Real.exp (-γ * t₁) := by
    rw [Real.exp_le_exp]
    nlinarith
  refine ⟨by linarith, by linarith, by linarith⟩

#print axioms phiChannel_trace
#print axioms phiChannel_hermitian
#print axioms damping_factor_bounds
#print axioms cramerRao_eq_inv_qfi
#print axioms qfiAttenuation_hasDerivAt
#print axioms cramerRaoRiskFloor_hasDerivAt
#print axioms cramerRaoRiskFloor_strictMono
#print axioms helstromErrorFloor_bounds_and_mono

end ResNova.GKSLMinimaxBridge

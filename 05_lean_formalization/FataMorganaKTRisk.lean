import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Complex.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
  FataMorganaKTRisk.lean
  Angle 2 (KT <-> ST Fata Morgana / CPTP K0-Risk): Lean 4 formalization of
  K0-index defect, CPTP trace conservation, and K0-weighted statistical
  excess-risk non-negativity (both Int algebraic core and Matrix (Fin n) (Fin n) C
  projection lift, tier STRUCT).

  Epistemic Scope:
  - [P] Exact integer algebraic identities and complex matrix projection K0-index
        theorems (zero unfinished proof terms, 100% axiom-print coverage).
  - [D] Companion SymPy symbolic verification:
        06_unification_and_spin/unified_spine_v2/fata_morgana_kt_risk_verify.py.
  - [O] Full infinite-dimensional C*-K-theory to minimax statistical risk
        equivalence remains an open research bridge.
-/

namespace FataMorganaKTRisk

/-- K0-class topological defect `p_plus - p_minus` over `Int`. -/
def k0Defect (pPlus pMinus : Int) : Int :=
  pPlus - pMinus

/-- CPTP trace-conservation residual `trOut - trIn`. -/
def cptpTraceResidual (trOut trIn : Int) : Int :=
  trOut - trIn

/-- K0-weighted statistical excess risk: `(k0Defect pPlus pMinus)^2 * excessRisk`. -/
def k0WeightedRisk (pPlus pMinus excessRisk : Int) : Int :=
  (k0Defect pPlus pMinus) * (k0Defect pPlus pMinus) * excessRisk

private theorem int_sq_nonneg (x : Int) : 0 ≤ x * x := by
  rcases Int.le_total 0 x with h | h
  · exact Int.mul_nonneg h h
  · have hneg : 0 ≤ -x := Int.neg_nonneg_of_nonpos h
    have heq : x * x = (-x) * (-x) := (Int.neg_mul_neg x x).symm
    rw [heq]
    exact Int.mul_nonneg hneg hneg

/-- [P] Under CPTP trace preservation (`trOut = trIn`), the trace residual vanishes. -/
theorem cptpTraceResidual_zero (trOut trIn : Int) (h : trOut = trIn) :
    cptpTraceResidual trOut trIn = 0 := by
  simp [cptpTraceResidual, h]

/-- [P] K0-weighted statistical excess risk is non-negative whenever `excessRisk >= 0`. -/
theorem k0WeightedRisk_nonneg (pPlus pMinus excessRisk : Int) (hr : 0 ≤ excessRisk) :
    0 ≤ k0WeightedRisk pPlus pMinus excessRisk := by
  simp only [k0WeightedRisk]
  exact Int.mul_nonneg (int_sq_nonneg _) hr

/-- [P] If the K0 topological defect vanishes (`pPlus = pMinus`), the K0-weighted risk vanishes. -/
theorem k0WeightedRisk_zero_of_balanced (pPlus pMinus excessRisk : Int) (h : pPlus = pMinus) :
    k0WeightedRisk pPlus pMinus excessRisk = 0 := by
  simp [k0WeightedRisk, k0Defect, h]

section MatrixProjections

open Matrix

/-- `K0`-index defect of two `n × n` complex matrix projections `P_+`, `P_-`:
`Tr(P_+) - Tr(P_-)`. -/
noncomputable def matrixK0Defect {n : ℕ} (PPlus PMinus : Matrix (Fin n) (Fin n) ℂ) : ℂ :=
  Matrix.trace PPlus - Matrix.trace PMinus

/-- `[P]` Matrix `K0`-index defect is antisymmetric under swapping `P_+` and `P_-`. -/
theorem matrixK0Defect_antisym {n : ℕ} (PPlus PMinus : Matrix (Fin n) (Fin n) ℂ) :
    matrixK0Defect PPlus PMinus = -matrixK0Defect PMinus PPlus := by
  unfold matrixK0Defect
  ring

/-- `[P]` If a CPTP channel `Phi` preserves trace (`Tr(Phi M) = Tr(M)`), then the
`K0`-index defect is invariant under `Phi`. -/
theorem matrixK0Defect_cptp_invariant {n : ℕ}
    (Phi : Matrix (Fin n) (Fin n) ℂ → Matrix (Fin n) (Fin n) ℂ)
    (hTr : ∀ M, Matrix.trace (Phi M) = Matrix.trace M)
    (PPlus PMinus : Matrix (Fin n) (Fin n) ℂ) :
    matrixK0Defect (Phi PPlus) (Phi PMinus) = matrixK0Defect PPlus PMinus := by
  unfold matrixK0Defect
  rw [hTr PPlus, hTr PMinus]

/-- `[P]` Real `K0`-weighted statistical excess risk `(Re(Tr P_+ - Tr P_-))^2 * excessRisk`
is non-negative whenever `excessRisk ≥ 0`. -/
theorem matrixK0WeightedRisk_nonneg {n : ℕ} (PPlus PMinus : Matrix (Fin n) (Fin n) ℂ)
    {excessRisk : ℝ} (hRisk : 0 ≤ excessRisk) :
    0 ≤ (matrixK0Defect PPlus PMinus).re ^ 2 * excessRisk := by
  exact mul_nonneg (sq_nonneg _) hRisk

end MatrixProjections

end FataMorganaKTRisk

#print axioms FataMorganaKTRisk.cptpTraceResidual_zero
#print axioms FataMorganaKTRisk.k0WeightedRisk_nonneg
#print axioms FataMorganaKTRisk.k0WeightedRisk_zero_of_balanced
#print axioms FataMorganaKTRisk.matrixK0Defect_antisym
#print axioms FataMorganaKTRisk.matrixK0Defect_cptp_invariant
#print axioms FataMorganaKTRisk.matrixK0WeightedRisk_nonneg

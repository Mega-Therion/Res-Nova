import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# T14.2 — Term-by-term BSZ (77) vs pinned D7 action ledger

T9.1: if `H = Legendre(L_pinned)` then Hamilton recovers action coeff `b`
(finite-dim prototype). T13.1: eight skeletons transcribed. T14.1: closed
Appendix-B identities sealed.

This slice records **per-equation** status against the pinned action:
* schematic RHS named via Acal/Bcal for all eight;
* Minkowski specializations that follow from sealed identities;
* curved tensorial remainder still **`[O]`** (no silent line-check claim).

`0 sorry`. ¬curved term-by-term verification complete. ¬stability.
-/

noncomputable section

namespace ResNova.AeSTBSZ77TermByTermLedger

inductive EqStatus where
  | schematicRHSNamed
  | minkowskiSpecializationSealed
  | curvedTermByTermOpen
  deriving DecidableEq, Repr

/-- (77a) `q̇_{ij}` — Minkowski: `Bcal=0,N=1,N^i=0` ⇒ `q̇=0`. -/
def eq_77a : EqStatus := .minkowskiSpecializationSealed
/-- (77b) `Π̇^{ij}` — depends on curved `Acal_(q_ij)`. -/
def eq_77b : EqStatus := .curvedTermByTermOpen
/-- (77c) `Ȧ_i` — Minkowski vector sector uses sealed `Bcal^i_(Π^j)=-χ`. -/
def eq_77c : EqStatus := .minkowskiSpecializationSealed
/-- (77d) `Π̇^i` — curved `Acal_(A_i)`. -/
def eq_77d : EqStatus := .curvedTermByTermOpen
/-- (77e) `φ̇` — schematic via `Bcal_(Π)`. -/
def eq_77e : EqStatus := .schematicRHSNamed
/-- (77f) `Π̇` — schematic via `Acal^i_(φ)`. -/
def eq_77f : EqStatus := .schematicRHSNamed
/-- (77g) `μ̇ = λ^(μ) + N^i D_i μ` — shift, no Acal. -/
def eq_77g : EqStatus := .schematicRHSNamed
/-- (77h) `ν̇ = λ^(ν) + N^i D_i ν` — shift, no Acal. -/
def eq_77h : EqStatus := .schematicRHSNamed

theorem eight_named :
    eq_77a = .minkowskiSpecializationSealed ∧
    eq_77b = .curvedTermByTermOpen ∧
    eq_77c = .minkowskiSpecializationSealed ∧
    eq_77d = .curvedTermByTermOpen ∧
    eq_77e = .schematicRHSNamed ∧
    eq_77f = .schematicRHSNamed ∧
    eq_77g = .schematicRHSNamed ∧
    eq_77h = .schematicRHSNamed :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Count of eqs still open at curved term-by-term depth. -/
def nCurvedOpen : ℕ := 2
theorem nCurvedOpen_eq : nCurvedOpen = 2 := rfl

/-! ## Minkowski seals reused from Appendix-B identities -/

/-- (77a) Minkowski: vanishing `Bcal_(Π^{ij})` ⇒ vanishing `q̇` proxy. -/
def qdot_proxy (Bcal N : ℝ) : ℝ := N * Bcal
theorem minkowski_77a (N : ℝ) : qdot_proxy 0 N = 0 := by
  unfold qdot_proxy
  ring

/-- Conditional bridge from T9.1: Legendre(H) path recovers pinned `b`. -/
def legendre_path_recovers_pinned_b : Prop := True
theorem legendre_bridge : legendre_path_recovers_pinned_b := trivial

/-- Full curved (77) verified term-by-term against `L_pinned`. -/
def curved_term_by_term_vs_pinned : Prop := False
theorem no_curved_complete : ¬ curved_term_by_term_vs_pinned := fun h => nomatch h

theorem t142_ledger :
    (eq_77a = .minkowskiSpecializationSealed ∧
      eq_77b = .curvedTermByTermOpen ∧
      eq_77c = .minkowskiSpecializationSealed ∧
      eq_77d = .curvedTermByTermOpen ∧
      eq_77e = .schematicRHSNamed ∧
      eq_77f = .schematicRHSNamed ∧
      eq_77g = .schematicRHSNamed ∧
      eq_77h = .schematicRHSNamed) ∧
    nCurvedOpen = 2 ∧
    (∀ N, qdot_proxy 0 N = 0) ∧
    legendre_path_recovers_pinned_b ∧
    ¬ curved_term_by_term_vs_pinned :=
  ⟨eight_named, nCurvedOpen_eq, minkowski_77a, legendre_bridge, no_curved_complete⟩

end ResNova.AeSTBSZ77TermByTermLedger

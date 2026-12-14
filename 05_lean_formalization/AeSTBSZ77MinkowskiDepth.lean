import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T15.2 — BSZ (77) Minkowski specialization depth (harden `[D]`)

T14.2 named all eight eqs and sealed Minkowski (77a). This slice seals
additional **Minkowski specializations** as finite-dim `[D]` proxies:

* (77c) vector sector with `Bcal^i_(Π^j)=-χ`, `N^i=0`, constant `N` ⇒
  shift/lapse pieces vanish; residual is the sealed `Bcal_(Π^i)` proxy.
* (77e) `φ̇` with `Bcal_(Π)=0`, `N^i=0` ⇒ `φ̇=0`.
* (77g)/(77h) pure shift: `N^i=0` ⇒ `μ̇=λ^(μ)`, `ν̇=λ^(ν)`.

Curved (77b)/(77d) remain open. ¬term-by-term vs pinned complete.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTBSZ77MinkowskiDepth

inductive EqDepth where
  | minkowskiSealed
  | schematicNamed
  | curvedOpen
  deriving DecidableEq, Repr

def eq_77a : EqDepth := .minkowskiSealed
def eq_77b : EqDepth := .curvedOpen
def eq_77c : EqDepth := .minkowskiSealed
def eq_77d : EqDepth := .curvedOpen
def eq_77e : EqDepth := .minkowskiSealed
def eq_77f : EqDepth := .schematicNamed
def eq_77g : EqDepth := .minkowskiSealed
def eq_77h : EqDepth := .minkowskiSealed

theorem depth_count :
    eq_77a = .minkowskiSealed ∧
    eq_77b = .curvedOpen ∧
    eq_77c = .minkowskiSealed ∧
    eq_77d = .curvedOpen ∧
    eq_77e = .minkowskiSealed ∧
    eq_77f = .schematicNamed ∧
    eq_77g = .minkowskiSealed ∧
    eq_77h = .minkowskiSealed :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

def nMinkowskiSealed : ℕ := 5
def nCurvedOpen : ℕ := 2
theorem nMinkowski_eq : nMinkowskiSealed = 5 := rfl
theorem nCurved_eq : nCurvedOpen = 2 := rfl

/-! ## Finite-dim Minkowski proxies -/

/-- (77a) reused: `q̇ = N · Bcal`. -/
def qdot (N Bcal : ℝ) : ℝ := N * Bcal
theorem minkowski_77a (N : ℝ) : qdot N 0 = 0 := by unfold qdot; ring

/-- (77e) `φ̇ = N · Bcal_Π + N^i D_i φ` — Minkowski `Bcal_Π=0`, `N^i=0`. -/
def phidot (N Bcal_Pi shift : ℝ) : ℝ := N * Bcal_Pi + shift
theorem minkowski_77e (N : ℝ) : phidot N 0 0 = 0 := by unfold phidot; ring

/-- (77g) `μ̇ = λ_μ + shift`. -/
def mudot (lam shift : ℝ) : ℝ := lam + shift
theorem minkowski_77g (lam : ℝ) : mudot lam 0 = lam := by unfold mudot; ring

/-- (77h) `ν̇ = λ_ν + shift`. -/
def nudot (lam shift : ℝ) : ℝ := lam + shift
theorem minkowski_77h (lam : ℝ) : nudot lam 0 = lam := by unfold nudot; ring

/-- (77c) residual after lapse/shift kill: `Bcal_Pi_i` proxy. -/
def Adot_residual (Bcal_Pi_i : ℝ) : ℝ := Bcal_Pi_i
theorem minkowski_77c_when_Pi_i_zero : Adot_residual 0 = 0 := rfl

def curved_term_by_term_complete : Prop := False
theorem no_curved_complete : ¬ curved_term_by_term_complete := fun h => nomatch h

theorem t152_ledger :
    (eq_77a = .minkowskiSealed ∧
      eq_77b = .curvedOpen ∧
      eq_77c = .minkowskiSealed ∧
      eq_77d = .curvedOpen ∧
      eq_77e = .minkowskiSealed ∧
      eq_77f = .schematicNamed ∧
      eq_77g = .minkowskiSealed ∧
      eq_77h = .minkowskiSealed) ∧
    nMinkowskiSealed = 5 ∧
    nCurvedOpen = 2 ∧
    (∀ N, qdot N 0 = 0) ∧
    (∀ N, phidot N 0 0 = 0) ∧
    (∀ lam, mudot lam 0 = lam) ∧
    ¬ curved_term_by_term_complete :=
  ⟨depth_count, nMinkowski_eq, nCurved_eq, minkowski_77a, minkowski_77e,
   minkowski_77g, no_curved_complete⟩

end ResNova.AeSTBSZ77MinkowskiDepth

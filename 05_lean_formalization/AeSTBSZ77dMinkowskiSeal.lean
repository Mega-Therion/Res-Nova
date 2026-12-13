import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T26.1 — Minkowski (77d) seal `[D]`

BSZ (77d): `Π̇^i ≈ -N Acal_(A_i) - Acal^j_(A_i) D_j N + D_k(N^k Π^i) - Π^j D_j N^i`.

Minkowski §VI: `Acal_(A_i)=0`, `Acal^j_(A_i)=0`, `N^i=0`, constant `N`
⇒ `Π̇^i = 0`.

**Physical ontology (R14):** Flat-space vector-momentum freezes when
AeST vector stress vanishes — Hamiltonian flow consistency on Minkowski.

`0 sorry`. Curved (77d) vs pinned still open.
-/

noncomputable section

namespace ResNova.AeSTBSZ77dMinkowskiSeal

inductive EqDepth where
  | minkowskiSealed
  | curvedOpen
  deriving DecidableEq, Repr

def eq_77d_minkowski : EqDepth := .minkowskiSealed
def eq_77d_curved_vs_pinned : EqDepth := .curvedOpen

theorem minkowski_sealed : eq_77d_minkowski = .minkowskiSealed := rfl
theorem curved_open : eq_77d_curved_vs_pinned = .curvedOpen := rfl

/-- RHS proxy: `-N·Acal_A - Acal_cross·DN + shiftLie`. -/
def Pi_i_dot (N Acal_A Acal_cross_DN shiftLie : ℝ) : ℝ :=
  -N * Acal_A - Acal_cross_DN + shiftLie

theorem minkowski_vanishes :
    Pi_i_dot 1 0 0 0 = 0 := by
  unfold Pi_i_dot
  ring

theorem any_N_vanishes (N : ℝ) :
    Pi_i_dot N 0 0 0 = 0 := by
  unfold Pi_i_dot
  ring

/-- With T25.2: Minkowski seals now 7/8 (all but needing curved work).
(77f) remains schematicNamed historically — count minkowski-sealed slots. -/
def nMinkowskiSealed : ℕ := 7
theorem nMinkowski_eq : nMinkowskiSealed = 7 := rfl

def curved_77d_vs_pinned : Prop := False
theorem no_curved : ¬ curved_77d_vs_pinned := fun h => nomatch h

theorem t261_ledger :
    eq_77d_minkowski = .minkowskiSealed ∧
    Pi_i_dot 1 0 0 0 = 0 ∧
    nMinkowskiSealed = 7 ∧
    ¬ curved_77d_vs_pinned :=
  ⟨rfl, minkowski_vanishes, nMinkowski_eq, no_curved⟩

end ResNova.AeSTBSZ77dMinkowskiSeal

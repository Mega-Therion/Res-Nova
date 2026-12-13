import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T17.2 — Simultaneous Minkowski (77a)+(77e) `[D]`

When `Bcal_Pi_ij=0` and `Bcal_Pi=0` with vanishing shifts, both
`q̇=0` and `φ̇=0` simultaneously.

`0 sorry`. Curved 77b/77d still open.
-/

noncomputable section

namespace ResNova.AeSTBSZ77SimultaneousMinkowski

def qdot (N Bcal : ℝ) : ℝ := N * Bcal
def phidot (N Bcal_Pi shift : ℝ) : ℝ := N * Bcal_Pi + shift

theorem simultaneous_vanish (N : ℝ) :
    qdot N 0 = 0 ∧ phidot N 0 0 = 0 := by
  constructor
  · unfold qdot; ring
  · unfold phidot; ring

def curved_77b_77d_complete : Prop := False
theorem no_curved : ¬ curved_77b_77d_complete := fun h => nomatch h

theorem t172_ledger :
    (∀ N, qdot N 0 = 0 ∧ phidot N 0 0 = 0) ∧
    ¬ curved_77b_77d_complete :=
  ⟨simultaneous_vanish, no_curved⟩

end ResNova.AeSTBSZ77SimultaneousMinkowski

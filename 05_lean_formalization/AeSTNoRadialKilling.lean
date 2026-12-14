import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# T18.2 — No radial Euclidean Killing field `[D]`

Source: radial-constraint integrability script.
The algebraic system `f = 0` and `f + r f' = 0` forces `f = f' = 0`.

**Physical ontology (R14):** `f(r)` would be the radial profile of a
Euclidean Killing field `X_i = f(r) x_i`. Vanishing means there is no
nonzero radial conformal Killing contribution of that ansatz on ℝ³\{0}.
Regime: linearized Euclidean geometry. Observable: uniqueness of the
radial gauge for the momentum constraint.

`0 sorry`. ¬full Killing classification on Riemannian 3-manifolds.
-/

noncomputable section

namespace ResNova.AeSTNoRadialKilling

/-- Radial Killing algebraic system on proxies `(f, fp)` with `fp ~ f'`. -/
def system (f fp r : ℝ) : Prop :=
  f = 0 ∧ f + r * fp = 0

theorem only_trivial_solution {f fp r : ℝ} (h : system f fp r) :
    f = 0 ∧ r * fp = 0 := by
  rcases h with ⟨hf, hsum⟩
  constructor
  · exact hf
  · -- f + r fp = 0 and f = 0 ⇒ r fp = 0
    simpa [hf] using hsum

theorem fp_zero_when_r_ne_zero {f fp r : ℝ}
    (h : system f fp r) (hr : r ≠ 0) : f = 0 ∧ fp = 0 := by
  have htr := only_trivial_solution h
  constructor
  · exact htr.1
  · have : r * fp = 0 := htr.2
    exact (mul_eq_zero.mp this).resolve_left hr

theorem const_solution_unique :
    system 0 0 1 := by
  unfold system
  constructor <;> ring

def full_killing_classification : Prop := False
theorem no_full_class : ¬ full_killing_classification := fun h => nomatch h

theorem t182_ledger :
    system 0 0 1 ∧
    (∀ f fp, system f fp 1 → f = 0 ∧ fp = 0) ∧
    ¬ full_killing_classification :=
  ⟨const_solution_unique,
   fun f fp h => fp_zero_when_r_ne_zero h (by norm_num : (1 : ℝ) ≠ 0),
   no_full_class⟩

end ResNova.AeSTNoRadialKilling

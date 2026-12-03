import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# Copula Operad Entropy & Dynamical Information Flow (`CategoryChaosCopulaBridge.lean`)

Formalizes the new `math.CT` ↔ `nlin.CD` bridge surfaced by the fresh void-pair sweep
(`arXiv:2609.20512` *Copula Operad and Copula Entropy* ↔ `arXiv:1808.06723` *Modes of Information Flow*):

1. **Pointwise Gibbs / Log-Sum Bound (`Real.log_le_sub_one_of_pos`):**
   - `kl_term_lower_bound`: for `p ≥ 0` and `q > 0`, `p * log (p / q) ≥ p - q`
     (with equality at `p = q`).
2. **Kullback–Leibler Divergence / Copula Entropy Non-Negativity over `Finset α`:**
   - `klDivergence S p q := ∑ x ∈ S, p x * Real.log (p x / q x)`.
   - `klDivergence_nonneg`: for any finite state space `S : Finset α` with `p x ≥ 0`, `q x > 0`,
     and equal total mass `∑ x ∈ S, p x = ∑ x ∈ S, q x`, `0 ≤ klDivergence S p q`.
3. **Bivariate Copula Mutual Information Non-Negativity (`Finset (α × β)`):**
   - `copulaMutualInfo_nonneg`: for any joint distribution `pXY` and product marginal
     `pX x * pY y > 0` with matched total mass, `0 ≤ klDivergence (S_X ×ˢ S_Y) pXY (fun z => pX z.1 * pY z.2)`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion SymPy/NumPy check: `06_unification_and_spin/unified_spine_v2/verify_new_directions.py`.
- `[O]` Infinite-dimensional operadic continuous copula density limits remain open.
-/

noncomputable section

namespace ResNova.CategoryChaosCopulaBridge

open Finset Real

/-- Pointwise Gibbs bound: for `p ≥ 0` and `q > 0`, `p - q ≤ p * log (p / q)`
(using convention `0 * log 0 = 0`). -/
theorem kl_term_lower_bound {p q : ℝ} (hp : 0 ≤ p) (hq : 0 < q) :
    p - q ≤ p * Real.log (p / q) := by
  by_cases hp0 : p = 0
  · subst hp0
    simp
    linarith
  · have hp_pos : 0 < p := lt_of_le_of_ne hp (Ne.symm hp0)
    have hqp : 0 < q / p := div_pos hq hp_pos
    have hlog : Real.log (q / p) ≤ q / p - 1 := Real.log_le_sub_one_of_pos hqp
    have hlog_neg : -(q / p - 1) ≤ -Real.log (q / p) := neg_le_neg hlog
    have hinv : -Real.log (q / p) = Real.log (p / q) := by
      rw [← Real.log_inv (q / p), inv_div]
    rw [hinv] at hlog_neg
    have hmul := mul_le_mul_of_nonneg_left hlog_neg hp
    have hlhs : p * -(q / p - 1) = p - q := by
      field_simp [hp_pos.ne']
      ring
    linarith

/-- Discrete Kullback–Leibler divergence `D_KL(p ‖ q)` on `S : Finset α`. -/
def klDivergence {α : Type*} (S : Finset α) (p q : α → ℝ) : ℝ :=
  ∑ x ∈ S, p x * Real.log (p x / q x)

/-- Gibbs' inequality: `0 ≤ klDivergence S p q` whenever `p ≥ 0`, `q > 0`, and `∑ p = ∑ q`. -/
theorem klDivergence_nonneg {α : Type*} (S : Finset α) (p q : α → ℝ)
    (hp : ∀ x ∈ S, 0 ≤ p x) (hq : ∀ x ∈ S, 0 < q x)
    (hmass : ∑ x ∈ S, p x = ∑ x ∈ S, q x) :
    0 ≤ klDivergence S p q := by
  unfold klDivergence
  have hsum : ∑ x ∈ S, (p x - q x) ≤ ∑ x ∈ S, p x * Real.log (p x / q x) := by
    refine Finset.sum_le_sum ?_
    intro x hx
    exact kl_term_lower_bound (hp x hx) (hq x hx)
  have hzero : ∑ x ∈ S, (p x - q x) = 0 := by
    rw [Finset.sum_sub_distrib, hmass, sub_self]
  linarith

/-- Copula mutual information `I(X; Y) = D_KL(P_XY ‖ P_X ⊗ P_Y)` is non-negative. -/
theorem copulaMutualInfo_nonneg {α β : Type*}
    (SX : Finset α) (SY : Finset β)
    (pXY : α × β → ℝ) (pX : α → ℝ) (pY : β → ℝ)
    (hp : ∀ z ∈ SX ×ˢ SY, 0 ≤ pXY z)
    (hX : ∀ x ∈ SX, 0 < pX x)
    (hY : ∀ y ∈ SY, 0 < pY y)
    (hmass : ∑ z ∈ SX ×ˢ SY, pXY z = ∑ z ∈ SX ×ˢ SY, pX z.1 * pY z.2) :
    0 ≤ klDivergence (SX ×ˢ SY) pXY (fun z => pX z.1 * pY z.2) := by
  refine klDivergence_nonneg (SX ×ˢ SY) pXY (fun z => pX z.1 * pY z.2) hp ?_ hmass
  intro z hz
  rcases Finset.mem_product.mp hz with ⟨hx, hy⟩
  exact mul_pos (hX z.1 hx) (hY z.2 hy)

#print axioms kl_term_lower_bound
#print axioms klDivergence_nonneg
#print axioms copulaMutualInfo_nonneg

end ResNova.CategoryChaosCopulaBridge

import Mathlib.Data.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Trace-window chirality: two statements behind `five_videos_synthesis.py`

What each theorem binds:

* `detailed_balance_loop`: if a chain equals its mirror (`π i * P i j = π j * P j i`, with `π` positive), then
  the product of transition weights around any three-step loop equals the product the other way round.
  This is the easy half of Kolmogorov's criterion; its contrapositive is how a non-trivial loop product
  certifies a handed chain.
* `or_window_mass`: for a probability vector `π` and a window `A` of mass `θ`, the pairs `(i, j)` with at
  least one member in `A` carry mass `θ * (2 - θ)` under the product measure. With `θ = 7/10` this is
  `91/100`, whose square root is the corpus's `κ`.
-/

open Finset

theorem detailed_balance_loop {ι : Type*} (π : ι → ℝ) (P : ι → ι → ℝ) (hπ : ∀ i, 0 < π i)
    (hdb : ∀ i j, π i * P i j = π j * P j i) (i j k : ι) :
    P i j * P j k * P k i = P j i * P k j * P i k := by
  have h1 := hdb i j
  have h2 := hdb j k
  have h3 := hdb k i
  have hpos : 0 < π i * π j * π k := mul_pos (mul_pos (hπ i) (hπ j)) (hπ k)
  have key : π i * π j * π k * (P i j * P j k * P k i) = π i * π j * π k * (P j i * P k j * P i k) := by
    calc π i * π j * π k * (P i j * P j k * P k i)
        = (π i * P i j) * (π j * P j k) * (π k * P k i) := by ring
      _ = (π j * P j i) * (π k * P k j) * (π i * P i k) := by rw [h1, h2, h3]
      _ = π i * π j * π k * (P j i * P k j * P i k) := by ring
  exact mul_left_cancel₀ (ne_of_gt hpos) key

theorem or_window_mass {ι : Type*} [Fintype ι] [DecidableEq ι] (π : ι → ℝ)
    (hsum : ∑ i, π i = 1) (A : Finset ι) :
    ∑ p ∈ (univ : Finset (ι × ι)).filter (fun p => p.1 ∈ A ∨ p.2 ∈ A), π p.1 * π p.2
      = (∑ i ∈ A, π i) * (2 - ∑ i ∈ A, π i) := by
  have htot : ∑ p : ι × ι, π p.1 * π p.2 = 1 := by
    rw [Fintype.sum_prod_type, ← Finset.sum_mul_sum, hsum, one_mul]
  have hcompl : ∑ i ∈ Aᶜ, π i = 1 - ∑ i ∈ A, π i := by
    rw [← hsum, ← Finset.sum_add_sum_compl A π]; ring
  have hneither : ∑ p ∈ (univ : Finset (ι × ι)).filter (fun p => ¬ (p.1 ∈ A ∨ p.2 ∈ A)), π p.1 * π p.2
      = (∑ i ∈ Aᶜ, π i) * (∑ i ∈ Aᶜ, π i) := by
    rw [Finset.sum_mul_sum, ← Finset.sum_product']
    apply Finset.sum_congr _ (fun _ _ => rfl)
    ext p
    simp [not_or]
  have hsplit := Finset.sum_filter_add_sum_filter_not (univ : Finset (ι × ι))
    (fun p => p.1 ∈ A ∨ p.2 ∈ A) (fun p => π p.1 * π p.2)
  rw [htot, hneither, hcompl] at hsplit
  linarith [hsplit]

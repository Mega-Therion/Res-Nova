import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Common

/-!
# Evolutionary recurrence — the probe-memory algebra

Machine-checked fragment of the "Evolutionary recurrence" section of the
flagship manuscript (`publication/recurrence.tex`). The section proposes a
controlled probe: two drive histories that deliver the same summed drive but
different orderings must leave different records if returns carry memory.

This file proves the algebraic core of that proposal and nothing more:

* `step`/`iterate` define the affine record update `M' = q·M + (1−q)·u`.
* `two_return_contrast` evaluates the two-ordering contrast exactly:
  histories `(1,0)` and `(0,1)` differ by `−(1−q)²` after two returns.
* `common_tail_scales` shows that `m` further identical drives scale the
  contrast by `q^m`, giving the manuscript's `−q^m(1−q)²` prediction.
* `probe_contrast_nonzero` shows the contrast is nonzero for `0 < q < 1`.
* `orbit_gap_identity` / `second_order_discrepancy_pos` record the
  second-order discrepancy `q(1−q)² > 0` of the return-series resummation.

NOT claimed: that any physical system obeys this update, that `q` is the
capacity-relaxation rate, that the oscillator partition-function identity
`P_∞ = Z_osc^{−1}` holds (it is analytical, not formalized here), or that
return weights imply memory — the manuscript's static counterexample stands.
-/

namespace EvolutionaryRecurrence

/-- One return-step of the dimensionless record: `M' = q·M + (1−q)·u`. -/
def step (q M u : ℝ) : ℝ := q * M + (1 - q) * u

/-- Record after `n` drive steps from initial record `M0`.
    `u k` is the dimensionless drive delivered on return `k`. -/
def iterate (q : ℝ) (u : ℕ → ℝ) (M0 : ℝ) : ℕ → ℝ
  | 0 => M0
  | n + 1 => step q (iterate q u M0 n) (u n)

theorem iterate_zero (q : ℝ) (u : ℕ → ℝ) (M0 : ℝ) :
    iterate q u M0 0 = M0 := rfl

theorem iterate_succ (q : ℝ) (u : ℕ → ℝ) (M0 : ℝ) (n : ℕ) :
    iterate q u M0 (n + 1) = step q (iterate q u M0 n) (u n) := rfl

/-- History A: full drive on the first return, none on the second. -/
def histA : ℕ → ℝ := fun k => if k = 0 then 1 else 0

/-- History B: none on the first return, full drive on the second.
    `histA` and `histB` deliver the same summed drive over two returns. -/
def histB : ℕ → ℝ := fun k => if k = 1 then 1 else 0

/-- The two-ordering contrast after two returns from a common initial
    record: `(1,0)` leads `(0,1)` by exactly `−(1−q)²`. -/
theorem two_return_contrast (q : ℝ) :
    iterate q histA 0 2 - iterate q histB 0 2 = -(1 - q) ^ 2 := by
  simp [iterate, step, histA, histB]
  ring

/-- `m` further identical drives scale the record difference by `q^m`:
    common tails cannot create or erase a contrast, only attenuate it. -/
theorem common_tail_scales (q : ℝ) (a b : ℕ → ℝ) (M0 : ℝ) (n : ℕ)
    (h : ∀ k, n ≤ k → a k = b k) (m : ℕ) :
    iterate q a M0 (n + m) - iterate q b M0 (n + m)
      = q ^ m * (iterate q a M0 n - iterate q b M0 n) := by
  induction m with
  | zero => simp
  | succ m ih =>
      have hnm : n + (m + 1) = (n + m) + 1 := by omega
      rw [hnm]
      have hab : a (n + m) = b (n + m) := h (n + m) (Nat.le_add_right n m)
      have hstep : step q (iterate q a M0 (n + m)) (a (n + m))
                - step q (iterate q b M0 (n + m)) (b (n + m))
                = q * (iterate q a M0 (n + m) - iterate q b M0 (n + m)) := by
        rw [hab]
        simp [step]
        ring
      rw [iterate_succ, iterate_succ, hstep, ih, pow_succ]
      ring

/-- The manuscript's probe prediction for unit drive amplitude:
    after `2 + m` returns the ordering contrast is `−q^m (1−q)²`. -/
theorem probe_contrast (q : ℝ) (m : ℕ) :
    iterate q histA 0 (2 + m) - iterate q histB 0 (2 + m)
      = -(q ^ m * (1 - q) ^ 2) := by
  have htail : ∀ k, 2 ≤ k → histA k = histB k := by
    intro k hk
    have hk0 : k ≠ 0 := by omega
    have hk1 : k ≠ 1 := by omega
    simp [histA, histB, hk0, hk1]
  have hscale := common_tail_scales q histA histB 0 2 htail m
  rw [hscale, two_return_contrast]
  ring

/-- For `0 < q < 1` the predicted contrast never vanishes:
    a measurable signature distinguishes the two histories. -/
theorem probe_contrast_nonzero (q : ℝ) (hq0 : 0 < q) (hq1 : q < 1) (m : ℕ) :
    iterate q histA 0 (2 + m) - iterate q histB 0 (2 + m) ≠ 0 := by
  rw [probe_contrast q m]
  have hq : (0 : ℝ) < q ^ m := pow_pos hq0 m
  have hsub : (0 : ℝ) < (1 - q) ^ 2 :=
    sq_pos_of_ne_zero (sub_ne_zero.mpr (ne_of_gt hq1))
  have hprod : (0 : ℝ) < q ^ m * (1 - q) ^ 2 := mul_pos hq hsub
  exact neg_ne_zero.mpr (ne_of_gt hprod)

/-- The return-series second-order identity recorded in the manuscript:
    `(1−q)(1−q²) − (1−q)(1−q) = q(1−q)²`. Pure algebra; `ring` suffices. -/
theorem orbit_gap_identity (q : ℝ) :
    (1 - q) * (1 - q * q) - (1 - q) * (1 - q) = q * (1 - q) * (1 - q) := by
  ring

/-- For finite positive relaxation rate the discrepancy is strictly
    positive: `0 < q(1−q)²` whenever `0 < q < 1`. -/
theorem second_order_discrepancy_pos (q : ℝ) (hq0 : 0 < q) (hq1 : q < 1) :
    0 < q * (1 - q) ^ 2 := by
  have hsub : (0 : ℝ) < (1 - q) ^ 2 :=
    sq_pos_of_ne_zero (sub_ne_zero.mpr (ne_of_gt hq1))
  exact mul_pos hq0 hsub

end EvolutionaryRecurrence

#print axioms EvolutionaryRecurrence.two_return_contrast
#print axioms EvolutionaryRecurrence.common_tail_scales
#print axioms EvolutionaryRecurrence.probe_contrast
#print axioms EvolutionaryRecurrence.probe_contrast_nonzero
#print axioms EvolutionaryRecurrence.orbit_gap_identity
#print axioms EvolutionaryRecurrence.second_order_discrepancy_pos

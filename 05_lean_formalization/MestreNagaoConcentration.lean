import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Angle 8 (`F4.BSD` ↔ `math.PR`): Mestre–Nagao Sums & Weighted Tail Concentration

Formalizes the cross-domain bridge surfaced by the Inward Bridge Walk (`F4.BSD` ↔ `math.PR`):
1. **Hasse–Weil Normalization & Chebyshev Degree-2 Spectral Polynomial:**
   - Given Frobenius trace `a_p` obeying `|a_p| ≤ 2√p` (`p > 0`), the normalized angle parameter
     `x_p = a_p / (2√p)` lies in `[-1, 1]` (`hasse_normalized_abs_le_one`).
   - Degree-2 Chebyshev polynomial `T₂(x) = 2x² - 1` satisfies `|T₂(x)| ≤ 1` whenever `|x| ≤ 1`
     (`chebyshev_T2_bounded`).
2. **Weighted Markov & Chebyshev Concentration Inequalities over Arbitrary Finite Windows (`Finset ℕ`):**
   - `weighted_markov_bound`: for any non-negative weights `w_p ≥ 0` and non-negative observable
     `f_p ≥ 0`, `ε * ∑_{p ∈ S, ε ≤ f p} w_p ≤ ∑_{p ∈ S} w_p * f_p`.
   - `weighted_chebyshev_bound`: for any `ε > 0`,
     `ε² * ∑_{p ∈ S, ε ≤ |X p - μ|} w_p ≤ ∑_{p ∈ S} w_p * (X p - μ)²`.
3. **Cauchy–Schwarz Upper Bound on Mestre–Nagao Partial Sums (`Finset.sum_mul_sq_le_sq_mul_sq`):**
   - `mestreNagao_cauchy_schwarz`:
     `(∑ p ∈ S, a p * Real.log p / p)^2 ≤ (∑ p ∈ S, 4 * (Real.log p)^2 / p) * (∑ p ∈ S, (a p)^2 / (4 * p))`.
   - `mestreNagao_hasse_l2_bound`: combining Hasse's bound `(a p)^2 ≤ 4 p` gives
     `(∑ p ∈ S, a p * Real.log p / p)^2 ≤ (∑ p ∈ S, 4 * (Real.log p)^2 / p) * (S.card : ℝ)`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion SymPy/NumPy verification: `06_unification_and_spin/unified_spine_v2/verify_inward_bridges_4_to_8.py`.
- `[O]` Full asymptotic Mestre–Nagao rank convergence under BSD remains open.
-/

noncomputable section

namespace ResNova.MestreNagaoConcentration

open Finset Real

/-- Normalized Hasse–Weil trace `x_p = a_p / (2 √p)`. -/
def normalizedTrace (a p : ℝ) : ℝ := a / (2 * Real.sqrt p)

/-- Hasse bound `|a_p| ≤ 2√p` (`p > 0`) places `normalizedTrace a p` in `[-1, 1]`. -/
theorem hasse_normalized_abs_le_one {a p : ℝ} (hp : 0 < p) (hH : |a| ≤ 2 * Real.sqrt p) :
    |normalizedTrace a p| ≤ 1 := by
  unfold normalizedTrace
  have hden : 0 < 2 * Real.sqrt p := mul_pos two_pos (Real.sqrt_pos.mpr hp)
  rw [abs_div, abs_of_pos hden, div_le_one hden]
  exact hH

/-- Chebyshev polynomial `T₂(x) = 2x² - 1` maps `[-1, 1]` into `[-1, 1]`. -/
def chebyshevT2 (x : ℝ) : ℝ := 2 * x ^ 2 - 1

theorem chebyshev_T2_bounded {x : ℝ} (hx : |x| ≤ 1) :
    |chebyshevT2 x| ≤ 1 := by
  unfold chebyshevT2
  have hx2 : x ^ 2 ≤ 1 := by
    nlinarith [abs_le.mp hx]
  have hlow : -1 ≤ 2 * x ^ 2 - 1 := by nlinarith [sq_nonneg x]
  have hhigh : 2 * x ^ 2 - 1 ≤ 1 := by linarith
  exact abs_le.mpr ⟨hlow, hhigh⟩

/-- Weighted Markov inequality over a finite sample window `S : Finset ℕ`. -/
theorem weighted_markov_bound (S : Finset ℕ) (w f : ℕ → ℝ) (ε : ℝ)
    (hw : ∀ p ∈ S, 0 ≤ w p) (hf : ∀ p ∈ S, 0 ≤ f p) (_hε : 0 ≤ ε) :
    ε * (∑ p ∈ S.filter (fun p => ε ≤ f p), w p) ≤ ∑ p ∈ S, w p * f p := by
  rw [Finset.mul_sum]
  calc
    ∑ p ∈ S.filter (fun p => ε ≤ f p), ε * w p
        ≤ ∑ p ∈ S.filter (fun p => ε ≤ f p), w p * f p := by
          refine Finset.sum_le_sum ?_
          intro p hp
          have hpS : p ∈ S := (Finset.mem_filter.mp hp).1
          have hpf : ε ≤ f p := (Finset.mem_filter.mp hp).2
          have hwp : 0 ≤ w p := hw p hpS
          nlinarith
    _ ≤ ∑ p ∈ S, w p * f p := by
          refine Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) ?_
          intro p hpS _
          exact mul_nonneg (hw p hpS) (hf p hpS)

/-- Weighted Chebyshev tail concentration inequality over `S : Finset ℕ`. -/
theorem weighted_chebyshev_bound (S : Finset ℕ) (w X : ℕ → ℝ) (μ ε : ℝ)
    (hw : ∀ p ∈ S, 0 ≤ w p) (hε : 0 ≤ ε) :
    ε ^ 2 * (∑ p ∈ S.filter (fun p => ε ≤ |X p - μ|), w p) ≤
      ∑ p ∈ S, w p * (X p - μ) ^ 2 := by
  have hfilter :
      S.filter (fun p => ε ≤ |X p - μ|) ⊆ S.filter (fun p => ε ^ 2 ≤ (X p - μ) ^ 2) := by
    intro p hp
    rcases Finset.mem_filter.mp hp with ⟨hpS, hpabs⟩
    refine Finset.mem_filter.mpr ⟨hpS, ?_⟩
    have hsq : ε ^ 2 ≤ |X p - μ| ^ 2 := by nlinarith [abs_nonneg (X p - μ)]
    simpa [sq_abs] using hsq
  have hsub :
      ε ^ 2 * (∑ p ∈ S.filter (fun p => ε ≤ |X p - μ|), w p) ≤
        ε ^ 2 * (∑ p ∈ S.filter (fun p => ε ^ 2 ≤ (X p - μ) ^ 2), w p) := by
    refine mul_le_mul_of_nonneg_left ?_ (sq_nonneg ε)
    refine Finset.sum_le_sum_of_subset_of_nonneg hfilter ?_
    intro p hp _
    exact hw p (Finset.mem_filter.mp hp).1
  exact le_trans hsub
    (weighted_markov_bound S w (fun p => (X p - μ) ^ 2) (ε ^ 2)
      hw (fun _ _ => sq_nonneg _) (sq_nonneg ε))

/-- Cauchy–Schwarz bound on the Mestre–Nagao weighted prime sum over any `S : Finset ℕ` (`p > 0`). -/
theorem mestreNagao_cauchy_schwarz (S : Finset ℕ) (a : ℕ → ℝ)
    (hpos : ∀ p ∈ S, (0 : ℝ) < p) :
    (∑ p ∈ S, a p * Real.log p / p) ^ 2 ≤
      (∑ p ∈ S, 4 * (Real.log p) ^ 2 / p) * (∑ p ∈ S, (a p) ^ 2 / (4 * p)) := by
  have hfactor : ∀ p ∈ S,
      a p * Real.log p / p =
        (2 * Real.log p / Real.sqrt p) * (a p / (2 * Real.sqrt p)) := by
    intro p hp
    have hp0 : (0 : ℝ) < p := hpos p hp
    have hsq : (Real.sqrt p) ^ 2 = p := Real.sq_sqrt hp0.le
    have hsp : Real.sqrt p ≠ 0 := (Real.sqrt_pos.mpr hp0).ne'
    field_simp [hp0.ne', hsp]
    rw [hsq]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq S
    (fun p => 2 * Real.log p / Real.sqrt p) (fun p => a p / (2 * Real.sqrt p))
  have hlhs : (∑ p ∈ S, (2 * Real.log p / Real.sqrt p) * (a p / (2 * Real.sqrt p))) =
      ∑ p ∈ S, a p * Real.log p / p := by
    refine Finset.sum_congr rfl ?_
    intro p hp
    exact (hfactor p hp).symm
  have hrhs1 : (∑ p ∈ S, (2 * Real.log p / Real.sqrt p) ^ 2) =
      ∑ p ∈ S, 4 * (Real.log p) ^ 2 / p := by
    refine Finset.sum_congr rfl ?_
    intro p hp
    have hp0 : (0 : ℝ) < p := hpos p hp
    have hsq : (Real.sqrt p) ^ 2 = p := Real.sq_sqrt hp0.le
    rw [div_pow, hsq]
    ring
  have hrhs2 : (∑ p ∈ S, (a p / (2 * Real.sqrt p)) ^ 2) =
      ∑ p ∈ S, (a p) ^ 2 / (4 * p) := by
    refine Finset.sum_congr rfl ?_
    intro p hp
    have hp0 : (0 : ℝ) < p := hpos p hp
    have hsq : (Real.sqrt p) ^ 2 = p := Real.sq_sqrt hp0.le
    rw [div_pow, mul_pow, hsq]
    ring
  rw [hlhs, hrhs1, hrhs2] at hcs
  exact hcs

/-- Under the Hasse bound `|a p| ≤ 2√p`, `(∑ a_p ln p / p)^2 ≤ (∑ 4 (ln p)^2 / p) * |S|`. -/
theorem mestreNagao_hasse_l2_bound (S : Finset ℕ) (a : ℕ → ℝ)
    (hpos : ∀ p ∈ S, (0 : ℝ) < p)
    (hHasse : ∀ p ∈ S, |a p| ≤ 2 * Real.sqrt p) :
    (∑ p ∈ S, a p * Real.log p / p) ^ 2 ≤
      (∑ p ∈ S, 4 * (Real.log p) ^ 2 / p) * (S.card : ℝ) := by
  have hcs := mestreNagao_cauchy_schwarz S a hpos
  have hnorm : ∑ p ∈ S, (a p) ^ 2 / (4 * p) ≤ (S.card : ℝ) := by
    calc
      ∑ p ∈ S, (a p) ^ 2 / (4 * p) ≤ ∑ _p ∈ S, (1 : ℝ) := by
        refine Finset.sum_le_sum ?_
        intro p hp
        have hp0 : (0 : ℝ) < p := hpos p hp
        have ha2 : (a p) ^ 2 ≤ (2 * Real.sqrt p) ^ 2 := by
          have habs := hHasse p hp
          have : (a p) ^ 2 = |a p| ^ 2 := (sq_abs _).symm
          rw [this]
          nlinarith [abs_nonneg (a p)]
        have hrhs : (2 * Real.sqrt p) ^ 2 = 4 * p := by
          rw [mul_pow, Real.sq_sqrt hp0.le]
          ring
        rw [hrhs] at ha2
        exact (div_le_one (by linarith)).mpr ha2
      _ = (S.card : ℝ) := by simp
  have hfirst_nonneg : 0 ≤ ∑ p ∈ S, 4 * (Real.log p) ^ 2 / p := by
    refine Finset.sum_nonneg ?_
    intro p hp
    have hp0 : (0 : ℝ) < p := hpos p hp
    positivity
  exact le_trans hcs (mul_le_mul_of_nonneg_left hnorm hfirst_nonneg)

#print axioms hasse_normalized_abs_le_one
#print axioms chebyshev_T2_bounded
#print axioms weighted_markov_bound
#print axioms weighted_chebyshev_bound
#print axioms mestreNagao_cauchy_schwarz
#print axioms mestreNagao_hasse_l2_bound

end ResNova.MestreNagaoConcentration

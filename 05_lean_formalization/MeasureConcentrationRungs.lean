import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import MestreNagaoConcentration

/-!
# Measure-Concentration Rungs (BLK-2582)

Successor rungs to `MestreNagaoConcentration.lean`. That module established the weighted
Markov and weighted Chebyshev tails over an arbitrary finite window `S : Finset ℕ`, plus the
Cauchy–Schwarz and Hasse-`L²` bounds on the Mestre–Nagao partial sum. This module adds the
next honest rungs of the same ladder and nothing else:

1. **Degree-3 spectral polynomial** (`chebyshev_T3_bounded`): `T₃(x) = 4x³ - 3x` maps
   `[-1, 1]` into `[-1, 1]`, extending the degree-2 rung to the next Chebyshev polynomial.
2. **Weighted exponential Markov / Chernoff rung** (`weighted_exponential_markov`): for any
   `t ≥ 0` and `ε ≥ 0`, `e^{tε} · Σ_{p ∈ S, ε ≤ f p} w p ≤ Σ_{p ∈ S} w p · e^{t f p}`.
   This is the exponential-moment engine every Chernoff-style tail bound runs on; it is
   stated over the same weighted finite window as the Markov rung it generalizes.
3. **One-sided (Cantelli-type) weighted tail** (`weighted_cantelli_one_sided`): the upper-tail
   mass about a reference `μ` is controlled by the weighted second moment about `μ`,
   `ε² · Σ_{p ∈ S, ε ≤ X p - μ} w p ≤ Σ_{p ∈ S} w p · (X p - μ)²`.
4. **Mestre–Nagao weighted tail concentration** (`mestreNagao_weighted_tail_concentration`):
   under the Hasse bound `|a_p| ≤ 2√p`, the weighted mass of primes whose normalized trace
   `x_p = a_p / (2√p)` deviates from `0` by at least `ε` is at most `1/ε²` of the total weight.
5. **Unweighted tail-count corollary** (`hasse_tail_count_bound`): the same statement as a
   counting bound, `ε² · #{p ∈ S : ε ≤ |x_p|} ≤ S.card`, i.e. at most a `1/ε²` fraction of
   any finite prime window sits off-center by `ε` or more.

## Epistemic scope

- `[P]` All five rungs are machine-checked in Lean 4 with zero unfinished proof terms and
  standard axioms only (`propext`, `Classical.choice`, `Quot.sound`).
- `[C]` The imported facts (`weighted_chebyshev_bound`, `hasse_normalized_abs_le_one`) come
  from `MestreNagaoConcentration.lean` and carry the same axiom footprint.
- `[O]` Nothing here touches asymptotic Mestre–Nagao rank convergence, BSD, or any
  probabilistic independence assumption: all windows are finite and deterministic, so the
  bounds are statements about weighted finite sums, not about a probability space.

## Non-claims

- No measure-theoretic probability space is constructed; no independence, no random
  variables, no almost-sure statements.
- The sharp two-sided Cantelli constant `V·W / (V + ε²W)` is **not** proved here; rung 3 is
  the one-sided second-moment bound only.
- No claim is made that these bounds sharpen any Res-Nova physical result. They are the
  formal tail machinery the module docstring of `MestreNagaoConcentration` names as open.
-/

noncomputable section

namespace ResNova.MeasureConcentration

open Finset Real
open ResNova.MestreNagaoConcentration

/-- Degree-3 Chebyshev polynomial `T₃(x) = 4x³ - 3x`. -/
def chebyshevT3 (x : ℝ) : ℝ := 4 * x ^ 3 - 3 * x

/-- `T₃` maps `[-1, 1]` into `[-1, 1]`. -/
theorem chebyshev_T3_bounded {x : ℝ} (hx : |x| ≤ 1) : |chebyshevT3 x| ≤ 1 := by
  unfold chebyshevT3
  have hxl : -1 ≤ x := (abs_le.mp hx).1
  have hxr : x ≤ 1 := (abs_le.mp hx).2
  have hlow : -1 ≤ 4 * x ^ 3 - 3 * x := by
    have h1 : 0 ≤ x + 1 := by linarith
    have h2 : 0 ≤ (2 * x - 1) ^ 2 := sq_nonneg _
    have hprod : 0 ≤ (x + 1) * (2 * x - 1) ^ 2 := mul_nonneg h1 h2
    have hfac : (x + 1) * (2 * x - 1) ^ 2 = 4 * x ^ 3 - 3 * x + 1 := by ring
    rw [hfac] at hprod
    linarith
  have hhigh : 4 * x ^ 3 - 3 * x ≤ 1 := by
    have h1 : x - 1 ≤ 0 := by linarith
    have h2 : 0 ≤ (2 * x + 1) ^ 2 := sq_nonneg _
    have hprod : (x - 1) * (2 * x + 1) ^ 2 ≤ 0 := mul_nonpos_of_nonpos_of_nonneg h1 h2
    have hfac : (x - 1) * (2 * x + 1) ^ 2 = 4 * x ^ 3 - 3 * x - 1 := by ring
    rw [hfac] at hprod
    linarith
  exact abs_le.mpr ⟨hlow, hhigh⟩

/-- Weighted exponential Markov (Chernoff) bound over a finite window `S : Finset ℕ`. -/
theorem weighted_exponential_markov (S : Finset ℕ) (w f : ℕ → ℝ) (ε t : ℝ)
    (hw : ∀ p ∈ S, 0 ≤ w p) (ht : 0 ≤ t) (_hε : 0 ≤ ε) :
    Real.exp (t * ε) * (∑ p ∈ S.filter (fun p => ε ≤ f p), w p) ≤
      ∑ p ∈ S, w p * Real.exp (t * f p) := by
  rw [Finset.mul_sum]
  calc
    ∑ p ∈ S.filter (fun p => ε ≤ f p), Real.exp (t * ε) * w p
        ≤ ∑ p ∈ S.filter (fun p => ε ≤ f p), w p * Real.exp (t * f p) := by
          refine Finset.sum_le_sum ?_
          intro p hp
          obtain ⟨hpS, hpf⟩ := Finset.mem_filter.mp hp
          have hmul : t * ε ≤ t * f p := mul_le_mul_of_nonneg_left hpf ht
          have hexp : Real.exp (t * ε) ≤ Real.exp (t * f p) := Real.exp_le_exp.mpr hmul
          calc
            Real.exp (t * ε) * w p ≤ Real.exp (t * f p) * w p :=
              mul_le_mul_of_nonneg_right hexp (hw p hpS)
            _ = w p * Real.exp (t * f p) := by ring
    _ ≤ ∑ p ∈ S, w p * Real.exp (t * f p) := by
          refine Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) ?_
          intro p hpS _
          exact mul_nonneg (hw p hpS) (Real.exp_pos _).le

/-- One-sided (Cantelli-type) weighted tail bound about a reference value `μ`. -/
theorem weighted_cantelli_one_sided (S : Finset ℕ) (w X : ℕ → ℝ) (μ ε : ℝ)
    (hw : ∀ p ∈ S, 0 ≤ w p) (hε : 0 ≤ ε) :
    ε ^ 2 * (∑ p ∈ S.filter (fun p => ε ≤ X p - μ), w p) ≤
      ∑ p ∈ S, w p * (X p - μ) ^ 2 := by
  have hsub :
      S.filter (fun p => ε ≤ X p - μ) ⊆ S.filter (fun p => ε ≤ |X p - μ|) := by
    intro p hp
    obtain ⟨hpS, hpf⟩ := Finset.mem_filter.mp hp
    exact Finset.mem_filter.mpr ⟨hpS, le_trans hpf (le_abs_self _)⟩
  have hmono :
      ε ^ 2 * (∑ p ∈ S.filter (fun p => ε ≤ X p - μ), w p) ≤
        ε ^ 2 * (∑ p ∈ S.filter (fun p => ε ≤ |X p - μ|), w p) := by
    refine mul_le_mul_of_nonneg_left ?_ (sq_nonneg ε)
    refine Finset.sum_le_sum_of_subset_of_nonneg hsub ?_
    intro p hp _
    exact hw p (Finset.mem_filter.mp hp).1
  exact le_trans hmono (weighted_chebyshev_bound S w X μ ε hw hε)

/-- Weighted tail concentration of the Mestre–Nagao normalized Frobenius trace under Hasse. -/
theorem mestreNagao_weighted_tail_concentration (S : Finset ℕ) (a w : ℕ → ℝ) (ε : ℝ)
    (hpos : ∀ p ∈ S, (0 : ℝ) < p) (hw : ∀ p ∈ S, 0 ≤ w p)
    (hHasse : ∀ p ∈ S, |a p| ≤ 2 * Real.sqrt p) (hε : 0 ≤ ε) :
    ε ^ 2 * (∑ p ∈ S.filter (fun p => ε ≤ |normalizedTrace (a p) (p : ℝ)|), w p) ≤
      ∑ p ∈ S, w p := by
  have hcheb := weighted_chebyshev_bound S w
    (fun p => normalizedTrace (a p) (p : ℝ)) 0 ε hw hε
  simp only [sub_zero] at hcheb
  refine le_trans hcheb ?_
  refine Finset.sum_le_sum ?_
  intro p hp
  have hx : |normalizedTrace (a p) (p : ℝ)| ≤ 1 :=
    hasse_normalized_abs_le_one (hpos p hp) (hHasse p hp)
  have hx2 : (normalizedTrace (a p) (p : ℝ)) ^ 2 ≤ 1 := by
    have hsq : (normalizedTrace (a p) (p : ℝ)) ^ 2
        = |normalizedTrace (a p) (p : ℝ)| ^ 2 := (sq_abs _).symm
    rw [hsq]
    nlinarith [abs_nonneg (normalizedTrace (a p) (p : ℝ))]
  calc
    w p * normalizedTrace (a p) (p : ℝ) ^ 2 ≤ w p * 1 :=
      mul_le_mul_of_nonneg_left hx2 (hw p hp)
    _ = w p := by ring

/-- Counting form: at most a `1/ε²` fraction of a finite prime window sits off-center by `ε`. -/
theorem hasse_tail_count_bound (S : Finset ℕ) (a : ℕ → ℝ) (ε : ℝ)
    (hpos : ∀ p ∈ S, (0 : ℝ) < p)
    (hHasse : ∀ p ∈ S, |a p| ≤ 2 * Real.sqrt p) (hε : 0 ≤ ε) :
    ε ^ 2 * ((S.filter (fun p => ε ≤ |normalizedTrace (a p) (p : ℝ)|)).card : ℝ) ≤
      (S.card : ℝ) := by
  have h := mestreNagao_weighted_tail_concentration S a (fun _ => (1 : ℝ)) ε
    hpos (fun _ _ => zero_le_one) hHasse hε
  simpa using h

#print axioms chebyshev_T3_bounded
#print axioms weighted_exponential_markov
#print axioms weighted_cantelli_one_sided
#print axioms mestreNagao_weighted_tail_concentration
#print axioms hasse_tail_count_bound

end ResNova.MeasureConcentration

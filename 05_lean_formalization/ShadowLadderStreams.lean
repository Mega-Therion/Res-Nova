/-
ShadowLadderStreams.lean — algorithm → stream → real, as coalgebra.

The corrected form of the μF/νF sketch (2026-10-14):
* the blueprint is a coalgebra `g : B → Digit × B` (a state machine), not a finite list;
* the dynamics is the final coalgebra of `F X = Digit × X`: digit streams;
* `unfold g` is the unique coalgebra homomorphism into the streams (finality);
* `out` is a bijection (Lambek's lemma for νF);
* a signed-digit stream converges, and `toReal` is within `2⁻ⁿ` of every n-digit prefix
  (the ladder rungs, bridged by Cauchy convergence).
-/
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Analysis.Normed.Group.InfiniteSum

namespace ShadowLadder

/-- Signed binary digits −1, 0, +1. -/
inductive Digit | m1 | z | p1
  deriving DecidableEq, Repr

/-- The integer value of a digit. -/
def Digit.val : Digit → ℤ
  | .m1 => -1
  | .z => 0
  | .p1 => 1

lemma Digit.abs_val_le (d : Digit) : |(d.val : ℝ)| ≤ 1 := by
  cases d <;> simp [Digit.val]

/-! ## νF: digit streams are the final coalgebra of `F X = Digit × X` -/

/-- νF = streams of digits. -/
abbrev Str := ℕ → Digit

/-- The coalgebra structure on streams: observe the head, keep the tail. -/
def out (s : Str) : Digit × Str := (s 0, fun n => s (n + 1))

/-- Its inverse: put a digit in front of a stream. -/
def cons (p : Digit × Str) : Str := fun n => Nat.casesOn n p.1 (fun k => p.2 k)

/-- Lambek's lemma for νF: `out` is an isomorphism `Str ≃ Digit × Str`. -/
def lambek : Str ≃ Digit × Str where
  toFun := out
  invFun := cons
  left_inv s := by funext n; cases n <;> rfl
  right_inv p := by rcases p with ⟨d, s⟩; rfl

/-- The state after `n` steps of a coalgebra `g` started at `b`. -/
def state {B : Type*} (g : B → Digit × B) (b : B) : ℕ → B
  | 0 => b
  | n + 1 => (g (state g b n)).2

/-- Run a coalgebra (a state machine) into its digit stream. -/
def unfold {B : Type*} (g : B → Digit × B) (b : B) : Str :=
  fun n => (g (state g b n)).1

lemma state_succ' {B : Type*} (g : B → Digit × B) (b : B) (n : ℕ) :
    state g b (n + 1) = state g (g b).2 n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [state] at *; rw [ih]

/-- `unfold g` is a coalgebra homomorphism: `out ∘ unfold g = (id × unfold g) ∘ g`. -/
theorem unfold_hom {B : Type*} (g : B → Digit × B) (b : B) :
    out (unfold g b) = ((g b).1, unfold g (g b).2) := by
  refine Prod.ext rfl ?_
  funext n
  simp only [out, unfold, state_succ']

/-- Finality: any coalgebra homomorphism into the streams equals `unfold g`. -/
theorem unfold_unique {B : Type*} (g : B → Digit × B) (h : B → Str)
    (hh : ∀ b, out (h b) = ((g b).1, h (g b).2)) : h = unfold g := by
  have key : ∀ n b, h b n = unfold g b n := by
    intro n
    induction n with
    | zero =>
      intro b
      have := congrArg Prod.fst (hh b)
      simpa [out, unfold, state] using this
    | succ n ih =>
      intro b
      have h1 : h b (n + 1) = h (g b).2 n := by
        have := congrArg (fun p => p.2 n) (hh b)
        simpa [out] using this
      rw [h1, ih]
      simp only [unfold, state_succ']
  funext b n
  exact key n b

/-! ## Meaning: a signed-digit stream denotes a real in [−1, 1] -/

/-- The weighted k-th term `d_k / 2^(k+1)`. -/
noncomputable def term (s : Str) (k : ℕ) : ℝ := (s k).val / 2 ^ (k + 1)

lemma abs_term_le (s : Str) (k : ℕ) : |term s k| ≤ (1 / 2) ^ (k + 1) := by
  unfold term
  rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < 2 ^ (k + 1)), one_div_pow]
  exact div_le_div_of_nonneg_right (Digit.abs_val_le _) (by positivity)

lemma summable_term (s : Str) : Summable (term s) :=
  Summable.of_norm_bounded (summable_geometric_two.mul_right (1 / 2))
    (fun k => (Real.norm_eq_abs _).trans_le ((abs_term_le s k).trans_eq (pow_succ _ _)))

/-- The real number a stream denotes. -/
noncomputable def toReal (s : Str) : ℝ := ∑' k, term s k

/-- The n-th rung: the rational value of the first n digits. -/
noncomputable def approx (s : Str) (n : ℕ) : ℝ := ∑ k ∈ Finset.range n, term s k

/-- Every rung is within `2⁻ⁿ` of the real: the ladder converges to its meaning. -/
theorem abs_toReal_sub_approx_le (s : Str) (n : ℕ) :
    |toReal s - approx s n| ≤ (1 / 2) ^ n := by
  have hs := summable_term s
  have hsplit : toReal s - approx s n = ∑' k, term s (k + n) := by
    unfold toReal approx
    rw [← hs.sum_add_tsum_nat_add n]
    ring
  rw [hsplit]
  have hpow : (fun k : ℕ => (1 / 2 : ℝ) ^ (k + n + 1)) = fun k => (1 / 2) ^ (n + 1) * (1 / 2) ^ k := by
    funext k; rw [← pow_add]; ring_nf
  have hsn := (hs.comp_injective (add_left_injective n)).abs
  calc |∑' k, term s (k + n)|
      ≤ ∑' k, |term s (k + n)| := by
        simpa [Real.norm_eq_abs] using
          norm_tsum_le_tsum_norm (f := fun k => term s (k + n)) (by simpa [Real.norm_eq_abs] using hsn)
    _ ≤ ∑' k : ℕ, (1 / 2 : ℝ) ^ (k + n + 1) :=
        Summable.tsum_le_tsum (fun k => abs_term_le s (k + n)) hsn
          (by rw [hpow]; exact summable_geometric_two.mul_left _)
    _ = (1 / 2) ^ n := by
        rw [hpow, tsum_mul_left, tsum_geometric_two]
        ring

/-- The whole chain: a state machine denotes a real, and its n-digit output pins it to 2⁻ⁿ. -/
theorem algorithm_denotes {B : Type*} (g : B → Digit × B) (b : B) (n : ℕ) :
    |toReal (unfold g b) - approx (unfold g b) n| ≤ (1 / 2) ^ n :=
  abs_toReal_sub_approx_le _ n

end ShadowLadder

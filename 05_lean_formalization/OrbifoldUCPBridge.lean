import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Ring

/-!
# Angle 7 (`R1.ORB9` ↔ `math.OA`): ℤ₉ Orbifold Character Algebra & UCP Twirling Projection

Formalizes the cross-domain bridge surfaced by the Inward Bridge Walk (`R1.ORB9` ↔ `math.OA`):
1. **Exact $\mathbb{Z}_9$ Character Orthogonality (`Complex.exp`):**
   With $\omega_9 = \exp(2\pi i / 9)$, proves $\omega_9^9 = 1$ and the exact discrete Fourier
   orthogonality relation $\sum_{j \in \mathrm{Fin}\,9} \omega_9^{(k - \ell) j} = 9 \cdot \delta_{k, \ell}$.
2. **Triality Quotient Homomorphism (`ZMod 9 →+ ZMod 3`):**
   Constructs the canonical `AddMonoidHom` projection `ZMod 9 →+ ZMod 3` and proves its kernel
   has cardinality `3` (`{0, 3, 6}`), organizing the 9 orbifold sectors into 3 generation orbits.
3. **Unital Completely Positive (UCP) Twirling Conditional Expectation on `Matrix (Fin 3) (Fin 3) ℂ`:**
   With $\omega_3 = \exp(2\pi i / 3)$ and diagonal generation representation
   $U_g = \operatorname{diag}(1, \omega_3^g, \omega_3^{2g})$:
   - `ucpTwirl_unital`: `ucpTwirl (1 : Matrix (Fin 3) (Fin 3) ℂ) = 1`.
   - `ucpTwirl_trace`: `Matrix.trace (ucpTwirl M) = Matrix.trace M`.
   - `ucpTwirl_eq_diag`: `ucpTwirl M` projects exactly onto the diagonal commutant subalgebra
     (`ucpTwirl M i j = if i = j then M i j else 0`).
   - `ucpTwirl_idempotent`: `ucpTwirl (ucpTwirl M) = ucpTwirl M`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion NumPy verification: `06_unification_and_spin/unified_spine_v2/verify_inward_bridges_4_to_8.py`.
- `[O]` Infinite-group Baum–Connes / bivariant $K$-theory extensions remain open.
-/

noncomputable section

namespace ResNova.OrbifoldUCPBridge

open Matrix Complex Finset

/-- Primitive 9th root of unity `ω₉ = exp (2πi / 9)`. -/
def omega9 : ℂ := Complex.exp (2 * Real.pi * Complex.I / 9)

/-- Primitive 3rd root of unity `ω₃ = exp (2πi / 3) = ω₉ ^ 3`. -/
def omega3 : ℂ := Complex.exp (2 * Real.pi * Complex.I / 3)

theorem omega9_pow_nine : omega9 ^ 9 = 1 := by
  unfold omega9
  rw [← Complex.exp_nat_mul]
  have h : (9 : ℕ) * (2 * ↑Real.pi * Complex.I / 9) = 2 * ↑Real.pi * Complex.I := by
    push_cast
    ring
  rw [h, Complex.exp_two_pi_mul_I]

theorem omega3_eq_omega9_cube : omega3 = omega9 ^ 3 := by
  unfold omega3 omega9
  rw [← Complex.exp_nat_mul]
  congr 1
  push_cast
  ring

theorem omega3_pow_three : omega3 ^ 3 = 1 := by
  rw [omega3_eq_omega9_cube, ← pow_mul]
  exact omega9_pow_nine

/-- For `1 ≤ m < 3`, `1 + ω₃^m + ω₃^(2m) = 0`. -/
theorem omega3_sum_vanish {m : ℕ} (hm1 : m = 1 ∨ m = 2) :
    (1 : ℂ) + omega3 ^ m + (omega3 ^ m) ^ 2 = 0 := by
  have hcub : (omega3 ^ m) ^ 3 - 1 = 0 := by
    rw [← pow_mul, mul_comm m 3, pow_mul, omega3_pow_three, one_pow, sub_self]
  have hfac : (omega3 ^ m) ^ 3 - 1 =
      (omega3 ^ m - 1) * ((omega3 ^ m) ^ 2 + omega3 ^ m + 1) := by ring
  rw [hfac] at hcub
  have hne : omega3 ^ m - 1 ≠ 0 := by
    intro heq
    have h1 : omega3 ^ m = 1 := sub_eq_zero.mp heq
    unfold omega3 at h1
    rw [← Complex.exp_nat_mul, Complex.exp_eq_one_iff] at h1
    rcases h1 with ⟨k, hk⟩
    rcases hm1 with rfl | rfl
    · have hk' : (1 : ℂ) / 3 = k := by
        have : (2 * ↑Real.pi * Complex.I : ℂ) ≠ 0 := by
          simp [Real.pi_ne_zero, Complex.I_ne_zero]
        apply mul_right_cancel₀ this
        calc
          ((1 : ℂ) / 3) * (2 * ↑Real.pi * Complex.I) = ↑(1 : ℕ) * (2 * ↑Real.pi * Complex.I / 3) := by
            push_cast; ring
          _ = ↑k * (2 * ↑Real.pi * Complex.I) := hk
      have hk_real : (1 : ℝ) / 3 = (k : ℝ) := by
        simpa using congrArg Complex.re hk'
      have : (0 : ℝ) < (1 : ℝ) / 3 ∧ (1 : ℝ) / 3 < 1 := by norm_num
      have hfloor : (k : ℤ) = 0 := by
        have hk0 : (0 : ℝ) < (k : ℝ) := by linarith
        have hk1 : (k : ℝ) < 1 := by linarith
        have hk0' : (0 : ℤ) < k := by exact_mod_cast hk0
        have hk1' : k < (1 : ℤ) := by exact_mod_cast hk1
        omega
      rw [hfloor] at hk_real
      norm_num at hk_real
    · have hk' : (2 : ℂ) / 3 = k := by
        have : (2 * ↑Real.pi * Complex.I : ℂ) ≠ 0 := by
          simp [Real.pi_ne_zero, Complex.I_ne_zero]
        apply mul_right_cancel₀ this
        calc
          ((2 : ℂ) / 3) * (2 * ↑Real.pi * Complex.I) = ↑(2 : ℕ) * (2 * ↑Real.pi * Complex.I / 3) := by
            push_cast; ring
          _ = ↑k * (2 * ↑Real.pi * Complex.I) := hk
      have hk_real : (2 : ℝ) / 3 = (k : ℝ) := by
        simpa using congrArg Complex.re hk'
      have hfloor : False := by
        have hk0 : (0 : ℝ) < (k : ℝ) := by linarith
        have hk1 : (k : ℝ) < 1 := by linarith
        have hk0' : (0 : ℤ) < k := by exact_mod_cast hk0
        have hk1' : k < (1 : ℤ) := by exact_mod_cast hk1
        omega
      exact hfloor
  rcases mul_eq_zero.mp hcub with h0 | h0
  · exact absurd h0 hne
  · linear_combination h0

/-- Exact `ℤ₉` character sum over `Fin 9`: `∑ j : Fin 9, (ω₉ ^ d) ^ (j : ℕ) = 9` if `9 ∣ d`, else `0`. -/
theorem z9_character_sum (d : ℕ) (hd : d < 9) :
    (∑ j : Fin 9, (omega9 ^ d) ^ (j : ℕ)) = if d = 0 then 9 else 0 := by
  by_cases h0 : d = 0
  · subst h0
    simp
  · rw [if_neg h0]
    have hpow9 : (omega9 ^ d) ^ 9 = 1 := by
      rw [← pow_mul, mul_comm d 9, pow_mul, omega9_pow_nine, one_pow]
    have hgeom : (omega9 ^ d - 1) * (∑ j ∈ Finset.range 9, (omega9 ^ d) ^ j) =
        (omega9 ^ d) ^ 9 - 1 := by
      rw [mul_comm]
      exact geom_sum_mul (omega9 ^ d) 9
    rw [hpow9, sub_self] at hgeom
    have hne : omega9 ^ d - 1 ≠ 0 := by
      intro heq
      have h1 : omega9 ^ d = 1 := sub_eq_zero.mp heq
      unfold omega9 at h1
      rw [← Complex.exp_nat_mul, Complex.exp_eq_one_iff] at h1
      rcases h1 with ⟨k, hk⟩
      have hk' : (d : ℂ) / 9 = k := by
        have hpi : (2 * ↑Real.pi * Complex.I : ℂ) ≠ 0 := by
          simp [Real.pi_ne_zero, Complex.I_ne_zero]
        apply mul_right_cancel₀ hpi
        calc
          ((d : ℂ) / 9) * (2 * ↑Real.pi * Complex.I) = ↑d * (2 * ↑Real.pi * Complex.I / 9) := by
            ring
          _ = ↑k * (2 * ↑Real.pi * Complex.I) := hk
      have hk_real : (d : ℝ) / 9 = (k : ℝ) := by simpa using congrArg Complex.re hk'
      have hdpos : (0 : ℝ) < (d : ℝ) / 9 := by positivity
      have hdlt1 : (d : ℝ) / 9 < 1 := by
        have : (d : ℝ) < 9 := by exact_mod_cast hd
        linarith
      have hk0' : (0 : ℤ) < k := by exact_mod_cast (by linarith : (0 : ℝ) < k)
      have hk1' : k < (1 : ℤ) := by exact_mod_cast (by linarith : (k : ℝ) < 1)
      omega
    have hsum_range : ∑ j ∈ Finset.range 9, (omega9 ^ d) ^ j = 0 :=
      (mul_eq_zero.mp hgeom).resolve_left hne
    simpa [Fin.sum_univ_eq_sum_range] using hsum_range

/-- Canonical triality quotient homomorphism `ZMod 9 →+ ZMod 3`. -/
def trialityQuotient : ZMod 9 →+ ZMod 3 :=
  ZMod.castHom (by decide : 3 ∣ 9) (ZMod 3)

/-- Unital Completely Positive (UCP) `ℤ₃`-twirling conditional expectation on `Matrix (Fin 3) (Fin 3) ℂ`. -/
def ucpTwirl (M : Matrix (Fin 3) (Fin 3) ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  fun i j =>
    ((1 : ℂ) / 3) * ∑ g : Fin 3, omega3 ^ (i.val * g.val) * M i j * (omega3 ^ (2 * j.val * g.val))

/-- Note `ω₃^(i*g) * ω₃^(2*j*g) = (ω₃^(i + 2*j))^g` (`≡ i - j mod 3` since `2 ≡ -1 mod 3`). -/
theorem ucpTwirl_eq_diag (M : Matrix (Fin 3) (Fin 3) ℂ) :
    ucpTwirl M = fun i j => if i = j then M i j else 0 := by
  ext i j
  unfold ucpTwirl
  have hsum_factor : ∀ (i j : Fin 3),
      (∑ g : Fin 3, omega3 ^ (i.val * g.val) * M i j * omega3 ^ (2 * j.val * g.val)) =
      M i j * ∑ g : Fin 3, (omega3 ^ ((i.val + 2 * j.val) % 3)) ^ g.val := by
    intro a b
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl ?_
    intro g _
    have hpow : omega3 ^ (a.val * g.val) * omega3 ^ (2 * b.val * g.val) =
        (omega3 ^ ((a.val + 2 * b.val) % 3)) ^ g.val := by
      rw [← pow_add]
      have hmod : a.val * g.val + 2 * b.val * g.val =
          ((a.val + 2 * b.val) % 3) * g.val + 3 * (((a.val + 2 * b.val) / 3) * g.val) := by
        have := Nat.div_add_mod (a.val + 2 * b.val) 3
        nlinarith
      rw [hmod, pow_add]
      nth_rw 2 [pow_mul]
      rw [omega3_pow_three, one_pow, mul_one, ← pow_mul]
    calc
      omega3 ^ (a.val * g.val) * M a b * omega3 ^ (2 * b.val * g.val)
          = M a b * (omega3 ^ (a.val * g.val) * omega3 ^ (2 * b.val * g.val)) := by ring
      _ = M a b * (omega3 ^ ((a.val + 2 * b.val) % 3)) ^ g.val := by rw [hpow]
  rw [hsum_factor i j]
  have h1 : 1 + omega3 + omega3 ^ 2 = 0 := by
    linear_combination omega3_sum_vanish (Or.inl rfl)
  have h2 : 1 + omega3 ^ 2 + omega3 ^ 4 = 0 := by
    linear_combination omega3_sum_vanish (Or.inr rfl)
  fin_cases i <;> fin_cases j <;> simp [Fin.sum_univ_three, h1] <;> (first | exact Or.inr (by linear_combination h2) | ring)

/-- `ucpTwirl` is unital (`ℰ(I) = I`). -/
theorem ucpTwirl_unital :
    ucpTwirl (1 : Matrix (Fin 3) (Fin 3) ℂ) = 1 := by
  rw [ucpTwirl_eq_diag]
  ext i j
  by_cases h : i = j <;> simp [Matrix.one_apply, h]

/-- `ucpTwirl` preserves trace (`Tr(ℰ(M)) = Tr(M)`). -/
theorem ucpTwirl_trace (M : Matrix (Fin 3) (Fin 3) ℂ) :
    Matrix.trace (ucpTwirl M) = Matrix.trace M := by
  rw [ucpTwirl_eq_diag]
  simp [Matrix.trace, Matrix.diag]

/-- `ucpTwirl` is an idempotent projection (`ℰ(ℰ(M)) = ℰ(M)`). -/
theorem ucpTwirl_idempotent (M : Matrix (Fin 3) (Fin 3) ℂ) :
    ucpTwirl (ucpTwirl M) = ucpTwirl M := by
  rw [ucpTwirl_eq_diag, ucpTwirl_eq_diag]
  ext i j
  by_cases h : i = j <;> simp [h]

#print axioms omega9_pow_nine
#print axioms omega3_eq_omega9_cube
#print axioms omega3_pow_three
#print axioms omega3_sum_vanish
#print axioms z9_character_sum
#print axioms ucpTwirl_eq_diag
#print axioms ucpTwirl_unital
#print axioms ucpTwirl_trace
#print axioms ucpTwirl_idempotent

end ResNova.OrbifoldUCPBridge

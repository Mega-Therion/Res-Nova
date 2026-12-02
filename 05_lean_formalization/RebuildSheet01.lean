import Mathlib

/-!
# Rebuild Sheet 01, step 3: typecheck of the surviving derivations

Written from `SHEET_01_THE_23.md` and `step2_derive.py` only. No old `.lean` file was consulted.
A typecheck shows the steps follow. It does not promote any hypothesis.
-/

namespace Rebuild.Sheet01

open Real

/-- D0. On [0, π], cos a ≥ √0.91 iff a ≤ arcsin 0.3. -/
theorem D0 (a : ℝ) (ha : a ∈ Set.Icc 0 π) :
    Real.sqrt (91 / 100) ≤ Real.cos a ↔ a ≤ Real.arcsin (3 / 10) := by
  have hc : Real.cos (Real.arcsin (3 / 10)) = Real.sqrt (91 / 100) := by
    rw [Real.cos_arcsin]; norm_num
  have hmem : Real.arcsin (3 / 10) ∈ Set.Icc 0 π := by
    constructor
    · exact Real.arcsin_nonneg.mpr (by norm_num)
    · exact (Real.arcsin_le_pi_div_two _).trans (by linarith [Real.pi_pos])
  rw [← hc]
  constructor
  · intro h
    by_contra hlt
    push Not at hlt
    have := Real.cos_lt_cos_of_nonneg_of_le_pi hmem.1 ha.2 hlt
    linarith
  · intro h
    exact Real.cos_le_cos_of_nonneg_of_le_pi ha.1 hmem.2 h

/-- D1, core identity: cosh(2·arsinh x) − 1 = 2x². -/
theorem D1_core (x : ℝ) : Real.cosh (2 * Real.arsinh x) - 1 = 2 * x ^ 2 := by
  rw [Real.cosh_two_mul, Real.cosh_sq, Real.sinh_arsinh]
  ring

/-- Collar amplitude, defined from the sheet. -/
noncomputable def A (l : ℝ) : ℝ := Real.cosh (2 * Real.arsinh (1 / Real.sinh (l / 2))) - 1

/-- D1. A(ℓ) = 2 / sinh²(ℓ/2), and it is positive for ℓ > 0. -/
theorem D1 (l : ℝ) (hl : 0 < l) : A l = 2 / Real.sinh (l / 2) ^ 2 ∧ 0 < A l := by
  have hs : 0 < Real.sinh (l / 2) := Real.sinh_pos_iff.mpr (by linarith)
  have e : A l = 2 / Real.sinh (l / 2) ^ 2 := by
    unfold A; rw [D1_core]; field_simp
  exact ⟨e, by rw [e]; positivity⟩

/-- D2. A is antitone on (0, ∞). -/
theorem D2 {a b : ℝ} (ha : 0 < a) (hab : a ≤ b) : A b ≤ A a := by
  have hsa : 0 < Real.sinh (a / 2) := Real.sinh_pos_iff.mpr (by linarith)
  have hsab : Real.sinh (a / 2) ≤ Real.sinh (b / 2) := Real.sinh_le_sinh.mpr (by linarith)
  rw [(D1 b (by linarith)).1, (D1 a ha).1]
  apply div_le_div_of_nonneg_left (by norm_num) (by positivity)
  exact pow_le_pow_left₀ hsa.le hsab 2

/-- H11 (holonomy part). The structure group of a real line bundle is O(1) = {±1}:
two unit vectors of ℝ are equal or opposite. -/
theorem H11_O1 (v w : ℝ) (hv : |v| = 1) (hw : |w| = 1) : w = v ∨ w = -v := by
  rcases abs_eq (zero_le_one) |>.mp hv with h1 | h1 <;>
  rcases abs_eq (zero_le_one) |>.mp hw with h2 | h2 <;>
  [left; right; right; left] <;> linarith

/-- H11 (connection part). For a differentiable real path of unit vectors in ℝⁿ,
the real Berry connection ⟨ψ, ψ'⟩ vanishes. -/
theorem H11_connection {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (ψ ψ' : ℝ → E) (t : ℝ)
    (hd : ∀ s, HasDerivAt ψ (ψ' s) s) (hunit : ∀ s, ‖ψ s‖ ^ 2 = 1) :
    inner ℝ (ψ t) (ψ' t) = 0 := by
  have h1 : HasDerivAt (fun s => inner ℝ (ψ s) (ψ s))
      (inner ℝ (ψ t) (ψ' t) + inner ℝ (ψ' t) (ψ t)) t := (hd t).inner ℝ (hd t)
  have hconst : (fun s => inner ℝ (ψ s) (ψ s)) = fun _ => (1 : ℝ) := by
    funext s; rw [real_inner_self_eq_norm_sq]; exact hunit s
  rw [hconst] at h1
  have h0 := h1.unique (hasDerivAt_const t (1 : ℝ))
  have hc : inner ℝ (ψ' t) (ψ t) = inner ℝ (ψ t) (ψ' t) := real_inner_comm _ _
  linarith [h0, hc]

/-- H13 algebra. P_c(χ) = χ²/(1+χ²) equals 1/3 at χ = 1/√2. -/
theorem H13_gate : (1 / Real.sqrt 2) ^ 2 / (1 + (1 / Real.sqrt 2) ^ 2) = 1 / 3 := by
  have h : (1 / Real.sqrt 2) ^ 2 = 1 / 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2)]; norm_num
  rw [h]; norm_num

/-- The domain correction for block 6: (N−1)/(N−2) is positive only for N ≥ 3.
At N = 2 the typed statement forces Δ = 0. -/
theorem block6_domain (N : ℕ) (hN : 3 ≤ N) : 0 < ((N : ℝ) - 1) / ((N : ℝ) - 2) := by
  have : (3 : ℝ) ≤ N := by exact_mod_cast hN
  apply div_pos <;> linarith

theorem block6_false_at_two :
    ¬ ∃ Δ : ℝ, Δ > 0 ∧ Δ = (0.9539 / 0.7) * (((2 : ℕ) : ℝ) - 1) / (((2 : ℕ) : ℝ) - 2) := by
  rintro ⟨Δ, hpos, heq⟩
  norm_num at heq
  linarith

end Rebuild.Sheet01

#print axioms Rebuild.Sheet01.D0
#print axioms Rebuild.Sheet01.D1
#print axioms Rebuild.Sheet01.D2
#print axioms Rebuild.Sheet01.H11_O1
#print axioms Rebuild.Sheet01.H11_connection
#print axioms Rebuild.Sheet01.H13_gate
#print axioms Rebuild.Sheet01.block6_false_at_two

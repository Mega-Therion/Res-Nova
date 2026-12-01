import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Real.Archimedean
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt

/-!
# Prime side of the explicit formula (increment 1)

`primeSideSum` is defined from primes only. No zero of `ζ` appears.

If `h` vanishes outside a radius `R`, only finitely many prime-power lengths
`m * log p` can meet `h`. The sum is taken over a canonical finite cutoff
computed from `R`.

Not in this file: the archimedean term, the Fourier transform, and any equality
between this sum and a sum over zeros.
-/

namespace Rebuild.PrimeSide

noncomputable def primeLoopWeight (p m : ℕ) : ℝ :=
  Real.log (p : ℝ) / (p : ℝ) ^ ((m : ℝ) / 2)

theorem primeLoopWeight_pos {p : ℕ} (hp : 2 ≤ p) (m : ℕ) : 0 < primeLoopWeight p m := by
  unfold primeLoopWeight
  have hp_real : (1 : ℝ) < (p : ℝ) := by exact_mod_cast (lt_of_lt_of_le (by norm_num : 1 < 2) hp)
  have hlog : 0 < Real.log (p : ℝ) := Real.log_pos hp_real
  have hpow : 0 < (p : ℝ) ^ ((m : ℝ) / 2) := Real.rpow_pos_of_pos (by linarith) _
  exact div_pos hlog hpow

def vanishesOutside (h : ℝ → ℝ) (R : ℝ) : Prop :=
  ∀ x : ℝ, R < |x| → h x = 0

noncomputable def loopLength (p m : ℕ) : ℝ :=
  (m : ℝ) * Real.log (p : ℝ)

def contributes (h : ℝ → ℝ) (p m : ℕ) : Prop :=
  Nat.Prime p ∧ 0 < m ∧ (h (loopLength p m) ≠ 0 ∨ h (-loopLength p m) ≠ 0)

theorem loopLength_eq_log_pow {p m : ℕ} (_hp : Nat.Prime p) (_hm : 0 < m) :
    loopLength p m = Real.log ((p : ℝ) ^ m) := by
  rw [loopLength, ← Real.log_pow]

theorem primeLoopWeight_eq_vonMangoldt {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m) :
    primeLoopWeight p m =
      ArithmeticFunction.vonMangoldt (p ^ m) / Real.sqrt ((p : ℝ) ^ m) := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast hp.pos
  have hm0 : m ≠ 0 := Nat.pos_iff_ne_zero.mp hm
  rw [ArithmeticFunction.vonMangoldt_apply_pow hm0, ArithmeticFunction.vonMangoldt_apply_prime hp]
  unfold primeLoopWeight
  rw [Real.sqrt_eq_rpow, ← Real.rpow_natCast, ← Real.rpow_mul (le_of_lt hp0)]
  congr 1
  ring

theorem loopLength_pos {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m) : 0 < loopLength p m := by
  have hlog : 0 < Real.log (p : ℝ) := by
    refine Real.log_pos ?_
    exact_mod_cast (lt_of_lt_of_le (by norm_num : (1 : ℕ) < 2) hp.two_le)
  exact mul_pos (by exact_mod_cast hm) hlog

theorem contributes_length_le {h : ℝ → ℝ} {R : ℝ} (hv : vanishesOutside h R) {p m : ℕ}
    (hc : contributes h p m) : loopLength p m ≤ R := by
  rcases hc with ⟨hp, hm, hne⟩
  have hlen_pos : 0 < loopLength p m := loopLength_pos hp hm
  apply le_of_not_gt
  intro hgt
  have habs : R < |loopLength p m| := by rwa [abs_of_pos hlen_pos]
  have h1 : h (loopLength p m) = 0 := hv _ habs
  have h2 : h (-loopLength p m) = 0 := hv _ (by rwa [abs_neg])
  cases hne with
  | inl hl => exact hl h1
  | inr hr => exact hr h2

theorem contributes_empty_of_nonpos {h : ℝ → ℝ} {R : ℝ} (hv : vanishesOutside h R) (hR : R ≤ 0)
    (p m : ℕ) : ¬ contributes h p m := by
  intro hc
  have hle := contributes_length_le hv hc
  have hpos : 0 < loopLength p m := loopLength_pos hc.1 hc.2.1
  linarith

noncomputable def primeCutoff (R : ℝ) : ℕ :=
  Nat.ceil (Real.exp R) + 1

noncomputable def multCutoff (R : ℝ) : ℕ :=
  Nat.ceil (R / Real.log 2) + 1

theorem log_prime_pos {p : ℕ} (hp : Nat.Prime p) : 0 < Real.log (p : ℝ) := by
  refine Real.log_pos ?_
  exact_mod_cast (lt_of_lt_of_le (by norm_num : (1 : ℕ) < 2) hp.two_le)

theorem contributes_prime_lt {h : ℝ → ℝ} {R : ℝ} (hv : vanishesOutside h R) (_hR : 0 < R) {p m : ℕ}
    (hc : contributes h p m) : p < primeCutoff R := by
  have hle : loopLength p m ≤ R := contributes_length_le hv hc
  rcases hc with ⟨hp, hm, _⟩
  have hlog : 0 < Real.log (p : ℝ) := log_prime_pos hp
  have hm1 : (1 : ℝ) ≤ (m : ℝ) := by exact_mod_cast Nat.succ_le_of_lt hm
  have hlog_le_len : Real.log (p : ℝ) ≤ loopLength p m := by
    unfold loopLength
    nth_rewrite 1 [← one_mul (Real.log (p : ℝ))]
    exact mul_le_mul_of_nonneg_right hm1 (le_of_lt hlog)
  have hlog_le : Real.log (p : ℝ) ≤ R := hlog_le_len.trans hle
  have hp0 : (0 : ℝ) < (p : ℝ) := by exact_mod_cast hp.pos
  have hp_le : (p : ℝ) ≤ Real.exp R := (Real.log_le_iff_le_exp hp0).1 hlog_le
  have hp_ceil : p ≤ Nat.ceil (Real.exp R) := by
    have hceil_p : Nat.ceil (p : ℝ) = p := Nat.ceil_natCast p
    have hmono : Nat.ceil (p : ℝ) ≤ Nat.ceil (Real.exp R) := Nat.ceil_mono hp_le
    simpa [hceil_p] using hmono
  exact Nat.lt_succ_of_le hp_ceil

theorem contributes_mult_lt {h : ℝ → ℝ} {R : ℝ} (hv : vanishesOutside h R) (hR : 0 < R) {p m : ℕ}
    (hc : contributes h p m) : m < multCutoff R := by
  have hle : loopLength p m ≤ R := contributes_length_le hv hc
  rcases hc with ⟨hp, hm, _⟩
  have hlog : 0 < Real.log (p : ℝ) := log_prime_pos hp
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hm_le_div : (m : ℝ) ≤ R / Real.log (p : ℝ) := by
    unfold loopLength at hle
    rwa [le_div_iff₀ hlog]
  have hlog_ge : Real.log 2 ≤ Real.log (p : ℝ) :=
    Real.log_le_log (by norm_num) (by exact_mod_cast hp.two_le)
  have hdiv : R / Real.log (p : ℝ) ≤ R / Real.log 2 :=
    div_le_div_of_nonneg_left (le_of_lt hR) hlog2 hlog_ge
  have hm_le : (m : ℝ) ≤ R / Real.log 2 := hm_le_div.trans hdiv
  have hm_ceil : m ≤ Nat.ceil (R / Real.log 2) := by
    have hmono : Nat.ceil (m : ℝ) ≤ Nat.ceil (R / Real.log 2) := Nat.ceil_mono hm_le
    simpa [Nat.ceil_natCast] using hmono
  exact Nat.lt_succ_of_le hm_ceil

noncomputable def candidate (R : ℝ) : Finset (ℕ × ℕ) :=
  ((Finset.range (primeCutoff R)) ×ˢ (Finset.range (multCutoff R))).filter
    fun pm => Nat.Prime pm.1 ∧ 0 < pm.2

theorem contributes_mem_candidate {h : ℝ → ℝ} {R : ℝ} (hv : vanishesOutside h R) (hR : 0 < R)
    {p m : ℕ} (hc : contributes h p m) : (p, m) ∈ candidate R := by
  refine Finset.mem_filter.mpr ?_
  refine ⟨?_, hc.1, hc.2.1⟩
  refine Finset.mem_product.mpr ?_
  exact ⟨Finset.mem_range.mpr (contributes_prime_lt hv hR hc),
    Finset.mem_range.mpr (contributes_mult_lt hv hR hc)⟩

theorem contributes_finite (h : ℝ → ℝ) {R : ℝ} (hv : vanishesOutside h R) :
    {pm : ℕ × ℕ | contributes h pm.1 pm.2}.Finite := by
  by_cases hR : R ≤ 0
  · have hempty : {pm : ℕ × ℕ | contributes h pm.1 pm.2} = ∅ := by
      ext pm
      simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false]
      exact contributes_empty_of_nonpos hv hR _ _
    simp [hempty]
  · have hR0 : 0 < R := lt_of_not_ge hR
    refine (candidate R).finite_toSet.subset ?_
    intro pm hpm
    exact contributes_mem_candidate hv hR0 hpm

noncomputable def primeSideSum (h : ℝ → ℝ) (R : ℝ) : ℝ :=
  Finset.sum (candidate R) fun pm =>
    primeLoopWeight pm.1 pm.2 * (h (loopLength pm.1 pm.2) + h (-loopLength pm.1 pm.2))

theorem primeSideSum_zero_of_nonpos {h : ℝ → ℝ} {R : ℝ} (hv : vanishesOutside h R) (hR : R ≤ 0) :
    primeSideSum h R = 0 := by
  unfold primeSideSum
  refine Finset.sum_eq_zero ?_
  intro pm hpm
  have hmem := (Finset.mem_filter.mp hpm).2
  have hp : Nat.Prime pm.1 := hmem.1
  have hm : 0 < pm.2 := hmem.2
  have hpos : 0 < loopLength pm.1 pm.2 := loopLength_pos hp hm
  have habs : R < |loopLength pm.1 pm.2| := lt_of_le_of_lt hR (by rwa [abs_of_pos hpos])
  have h1 : h (loopLength pm.1 pm.2) = 0 := hv _ habs
  have h2 : h (-loopLength pm.1 pm.2) = 0 := hv _ (by rwa [abs_neg])
  simp [h1, h2]

/-- The zero function vanishes outside every radius, and its prime-side sum is zero. -/
theorem primeSideSum_zero_fn (R : ℝ) : primeSideSum (fun _ => 0) R = 0 := by
  unfold primeSideSum
  refine Finset.sum_eq_zero ?_
  intro pm _
  simp

/-- The pair of test-function values that enters every prime-side summand. -/
noncomputable def evenEval (h : ℝ → ℝ) (x : ℝ) : ℝ :=
  h x + h (-x)

theorem continuous_evenEval {h : ℝ → ℝ} (hc : Continuous h) : Continuous (evenEval h) := by
  unfold evenEval
  exact hc.add (hc.comp continuous_neg)

theorem evenEval_of_even {h : ℝ → ℝ} (he : ∀ x, h (-x) = h x) (x : ℝ) :
    evenEval h x = 2 * h x := by
  unfold evenEval
  rw [he x, two_mul]

/-- One summand: weight times the pair of values at `± m log p`. -/
noncomputable def summand (h : ℝ → ℝ) (pm : ℕ × ℕ) : ℝ :=
  primeLoopWeight pm.1 pm.2 * evenEval h (loopLength pm.1 pm.2)

theorem summand_eq_evenEval (h : ℝ → ℝ) (pm : ℕ × ℕ) :
    summand h pm = primeLoopWeight pm.1 pm.2 * evenEval h (loopLength pm.1 pm.2) := rfl

theorem summand_eq_vonMangoldt {h : ℝ → ℝ} {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m) :
    summand h (p, m) =
      ArithmeticFunction.vonMangoldt (p ^ m) / Real.sqrt ((p : ℝ) ^ m) *
        (h (Real.log ((p : ℝ) ^ m)) + h (-Real.log ((p : ℝ) ^ m))) := by
  rw [summand, evenEval, primeLoopWeight_eq_vonMangoldt hp hm, loopLength_eq_log_pow hp hm]

/-- Classical summand `Λ(n) / √n · (h(log n) + h(-log n))`. -/
noncomputable def vonMangoldtSummand (h : ℝ → ℝ) (n : ℕ) : ℝ :=
  ArithmeticFunction.vonMangoldt n / Real.sqrt (n : ℝ) * evenEval h (Real.log (n : ℝ))

theorem vonMangoldtSummand_eq_evenEval (h : ℝ → ℝ) (n : ℕ) :
    vonMangoldtSummand h n =
      ArithmeticFunction.vonMangoldt n / Real.sqrt (n : ℝ) * evenEval h (Real.log (n : ℝ)) := rfl

theorem vonMangoldtSummand_eq_zero_of_not_primePow {h : ℝ → ℝ} {n : ℕ} (hn : ¬ IsPrimePow n) :
    vonMangoldtSummand h n = 0 := by
  simp [vonMangoldtSummand, ArithmeticFunction.vonMangoldt_apply, hn]

theorem summand_eq_vonMangoldtSummand {h : ℝ → ℝ} {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m) :
    summand h (p, m) = vonMangoldtSummand h (p ^ m) := by
  rw [summand_eq_vonMangoldt hp hm, vonMangoldtSummand, evenEval, Nat.cast_pow]

theorem primeSideSum_eq_summand (h : ℝ → ℝ) (R : ℝ) :
    primeSideSum h R = Finset.sum (candidate R) (summand h) := by
  rfl

/-- The prime-side sum is a finite sum of even evaluations. There is no integral and no
integrability hypothesis. Continuity of `h` makes each evaluation continuous, and it is
not required for the equality. -/
theorem primeSideSum_eq_evenEval (h : ℝ → ℝ) (R : ℝ) :
    primeSideSum h R =
      Finset.sum (candidate R) fun pm =>
        primeLoopWeight pm.1 pm.2 * evenEval h (loopLength pm.1 pm.2) := by
  rw [primeSideSum_eq_summand]
  rfl

theorem primeSideSum_of_even {h : ℝ → ℝ} (he : ∀ x, h (-x) = h x) (R : ℝ) :
    primeSideSum h R =
      Finset.sum (candidate R) fun pm =>
        primeLoopWeight pm.1 pm.2 * (2 * h (loopLength pm.1 pm.2)) := by
  rw [primeSideSum_eq_evenEval]
  refine Finset.sum_congr rfl ?_
  intro pm _
  rw [evenEval_of_even he]

/-- The prime-side sum is the von Mangoldt sum over the prime powers inside the cutoff. -/
theorem primeSideSum_eq_vonMangoldtSum (h : ℝ → ℝ) (R : ℝ) :
    primeSideSum h R =
      Finset.sum (candidate R) fun pm => vonMangoldtSummand h (pm.1 ^ pm.2) := by
  rw [primeSideSum_eq_summand]
  refine Finset.sum_congr rfl ?_
  intro pm hpm
  have hmem := (Finset.mem_filter.mp hpm).2
  exact summand_eq_vonMangoldtSummand hmem.1 hmem.2

theorem summand_eq_zero_of_length_gt {h : ℝ → ℝ} {R : ℝ} (hv : vanishesOutside h R) {p m : ℕ}
    (hp : Nat.Prime p) (hm : 0 < m) (hgt : R < loopLength p m) : summand h (p, m) = 0 := by
  have hpos : 0 < loopLength p m := loopLength_pos hp hm
  have habs : R < |loopLength p m| := by rwa [abs_of_pos hpos]
  have h1 : h (loopLength p m) = 0 := hv _ habs
  have h2 : h (-loopLength p m) = 0 := hv _ (by rwa [abs_neg])
  simp [summand, evenEval, h1, h2]

theorem primeCutoff_mono {R R' : ℝ} (hRR : R ≤ R') : primeCutoff R ≤ primeCutoff R' := by
  unfold primeCutoff
  exact Nat.add_le_add_right (Nat.ceil_mono ((Real.exp_le_exp).2 hRR)) 1

theorem multCutoff_mono {R R' : ℝ} (hRR : R ≤ R') : multCutoff R ≤ multCutoff R' := by
  unfold multCutoff
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hdiv : R / Real.log 2 ≤ R' / Real.log 2 := div_le_div_of_nonneg_right hRR (le_of_lt hlog)
  exact Nat.add_le_add_right (Nat.ceil_mono hdiv) 1

theorem candidate_mono {R R' : ℝ} (hRR : R ≤ R') : candidate R ⊆ candidate R' := by
  intro pm hpm
  have hfilt := Finset.mem_filter.mp hpm
  have hprod := Finset.mem_product.mp hfilt.1
  refine Finset.mem_filter.mpr ⟨Finset.mem_product.mpr ⟨?_, ?_⟩, hfilt.2⟩
  · exact Finset.mem_range.mpr <| lt_of_lt_of_le (Finset.mem_range.mp hprod.1) (primeCutoff_mono hRR)
  · exact Finset.mem_range.mpr <| lt_of_lt_of_le (Finset.mem_range.mp hprod.2) (multCutoff_mono hRR)

theorem length_gt_of_not_mem_candidate {R : ℝ} {p m : ℕ} (hp : Nat.Prime p) (hm : 0 < m)
    (hnot : (p, m) ∉ candidate R) : R < loopLength p m := by
  have hlog : 0 < Real.log (p : ℝ) := log_prime_pos hp
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  by_cases hpR : p < primeCutoff R
  · have hmR : multCutoff R ≤ m := by
      by_contra hm_not
      have hm_lt : m < multCutoff R := lt_of_not_ge hm_not
      apply hnot
      refine Finset.mem_filter.mpr ⟨Finset.mem_product.mpr ⟨?_, ?_⟩, hp, hm⟩
      · exact Finset.mem_range.mpr hpR
      · exact Finset.mem_range.mpr hm_lt
    have hm_real : (Nat.ceil (R / Real.log 2) : ℝ) + 1 ≤ (m : ℝ) := by
      exact_mod_cast hmR
    have hceil : R / Real.log 2 ≤ (Nat.ceil (R / Real.log 2) : ℝ) := Nat.le_ceil _
    have hm_gt : R / Real.log 2 < (m : ℝ) := by linarith
    have hlog_ge : Real.log 2 ≤ Real.log (p : ℝ) :=
      Real.log_le_log (by norm_num) (by exact_mod_cast hp.two_le)
    have hlen_ge : (m : ℝ) * Real.log 2 ≤ loopLength p m := by
      unfold loopLength
      exact mul_le_mul_of_nonneg_left hlog_ge (by exact_mod_cast (Nat.zero_le m))
    have hlen_gt : R < (m : ℝ) * Real.log 2 := (div_lt_iff₀ hlog2).mp hm_gt
    exact hlen_gt.trans_le hlen_ge
  · have hp_ge : primeCutoff R ≤ p := Nat.le_of_not_gt hpR
    have hp_real : (Nat.ceil (Real.exp R) : ℝ) + 1 ≤ (p : ℝ) := by exact_mod_cast hp_ge
    have hceil : Real.exp R ≤ (Nat.ceil (Real.exp R) : ℝ) := Nat.le_ceil _
    have hp_gt : Real.exp R < (p : ℝ) := by linarith
    have hlog_gt : R < Real.log (p : ℝ) := by
      rw [← Real.log_exp R]
      exact Real.log_lt_log (Real.exp_pos _) hp_gt
    have hm1 : (1 : ℝ) ≤ (m : ℝ) := by exact_mod_cast Nat.succ_le_of_lt hm
    have hlen_ge : Real.log (p : ℝ) ≤ loopLength p m := by
      unfold loopLength
      nth_rewrite 1 [← one_mul (Real.log (p : ℝ))]
      exact mul_le_mul_of_nonneg_right hm1 (le_of_lt hlog)
    exact hlog_gt.trans_le hlen_ge

/-- Enlarging the radius does not change the sum, once `h` already vanishes outside `R`. -/
theorem primeSideSum_eq_of_le {h : ℝ → ℝ} {R R' : ℝ} (hv : vanishesOutside h R) (hRR : R ≤ R') :
    primeSideSum h R' = primeSideSum h R := by
  rw [primeSideSum_eq_summand, primeSideSum_eq_summand]
  have hsub : candidate R ⊆ candidate R' := candidate_mono hRR
  have hdisj : Disjoint (candidate R) (candidate R' \ candidate R) := Finset.disjoint_sdiff
  have hzero : Finset.sum (candidate R' \ candidate R) (summand h) = 0 := by
    refine Finset.sum_eq_zero ?_
    intro pm hpm
    have hin : pm ∈ candidate R' := (Finset.mem_sdiff.mp hpm).1
    have hout : pm ∉ candidate R := (Finset.mem_sdiff.mp hpm).2
    have hmem := (Finset.mem_filter.mp hin).2
    have hgt : R < loopLength pm.1 pm.2 := length_gt_of_not_mem_candidate hmem.1 hmem.2 hout
    exact summand_eq_zero_of_length_gt hv hmem.1 hmem.2 hgt
  rw [← Finset.union_sdiff_of_subset hsub, Finset.sum_union hdisj, hzero, add_zero]

end Rebuild.PrimeSide

#print axioms Rebuild.PrimeSide.primeLoopWeight_pos
#print axioms Rebuild.PrimeSide.contributes_length_le
#print axioms Rebuild.PrimeSide.contributes_finite
#print axioms Rebuild.PrimeSide.primeSideSum_zero_of_nonpos
#print axioms Rebuild.PrimeSide.primeSideSum_zero_fn
#print axioms Rebuild.PrimeSide.primeSideSum_eq_of_le
#print axioms Rebuild.PrimeSide.primeLoopWeight_eq_vonMangoldt
#print axioms Rebuild.PrimeSide.summand_eq_vonMangoldt
#print axioms Rebuild.PrimeSide.loopLength_eq_log_pow
#print axioms Rebuild.PrimeSide.vonMangoldtSummand_eq_zero_of_not_primePow
#print axioms Rebuild.PrimeSide.primeSideSum_eq_vonMangoldtSum
#print axioms Rebuild.PrimeSide.continuous_evenEval
#print axioms Rebuild.PrimeSide.primeSideSum_eq_evenEval
#print axioms Rebuild.PrimeSide.primeSideSum_of_even

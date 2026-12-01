import Archimedean
import FourierSide
import PrimeSide

/-!
# Cutoff remainder of the explicit formula

`explicitRemainder h R` is the archimedean term minus `primeSideSum h R`.

`cutoffSides_eq` writes that remainder next to the even prime sum and the folded
cosine sum. It does not claim that the remainder equals the cosine sum, a sum over
the zeros of `ζ`, or the Guinand–Weil identity.
-/

open Rebuild.Archimedean Rebuild.FourierSide Rebuild.PrimeSide intervalIntegral

namespace Rebuild.ExplicitRemainder

noncomputable def explicitRemainder (h : ℝ → ℝ) (R : ℝ) : ℝ :=
  archimedeanTerm h R - primeSideSum h R

theorem explicitRemainder_eq_vonMangoldt (h : ℝ → ℝ) (R : ℝ) :
    explicitRemainder h R =
      archimedeanTerm h R -
        Finset.sum (candidate R) fun pm => vonMangoldtSummand h (pm.1 ^ pm.2) := by
  unfold explicitRemainder
  rw [primeSideSum_eq_vonMangoldtSum]

theorem archimedeanTerm_zero (R : ℝ) : archimedeanTerm (fun _ => 0) R = 0 := by
  unfold archimedeanTerm archimedeanIntegrand
  simp [integral_zero]

theorem explicitRemainder_zero_fn (R : ℝ) : explicitRemainder (fun _ => 0) R = 0 := by
  unfold explicitRemainder
  rw [primeSideSum_zero_fn, archimedeanTerm_zero, sub_zero]

theorem explicitRemainder_eq_archimedean_of_nonpos {h : ℝ → ℝ} {R : ℝ}
    (hv : vanishesOutside h R) (hR : R ≤ 0) :
    explicitRemainder h R = archimedeanTerm h R := by
  unfold explicitRemainder
  rw [primeSideSum_zero_of_nonpos hv hR, sub_zero]

/-- Growing the cutoff past a radius where `h` already vanishes does not change the
prime-side sum, so the remainder changes exactly when the archimedean term does. -/
theorem explicitRemainder_sub_eq_archimedean_sub {h : ℝ → ℝ} {R R' : ℝ}
    (hv : vanishesOutside h R) (hRR : R ≤ R') :
    explicitRemainder h R' - explicitRemainder h R =
      archimedeanTerm h R' - archimedeanTerm h R := by
  unfold explicitRemainder
  rw [primeSideSum_eq_of_le hv hRR]
  ring

theorem explicitRemainder_eq_of_archimedean_eq {h : ℝ → ℝ} {R R' : ℝ}
    (hv : vanishesOutside h R) (hRR : R ≤ R')
    (hA : archimedeanTerm h R = archimedeanTerm h R') :
    explicitRemainder h R = explicitRemainder h R' := by
  have hsub := explicitRemainder_sub_eq_archimedean_sub hv hRR
  rw [hA, sub_self, sub_eq_zero] at hsub
  exact hsub.symm

/-- A negative radius forces `h = 0`, so every larger cutoff has the same remainder. -/
theorem explicitRemainder_eq_of_le_of_neg {h : ℝ → ℝ} {R R' : ℝ}
    (hv : vanishesOutside h R) (hR : R < 0) (_hRR : R ≤ R') :
    explicitRemainder h R = explicitRemainder h R' := by
  have h0 : h = fun _ => 0 := by
    funext x
    exact hv x (lt_of_lt_of_le hR (abs_nonneg x))
  rw [h0, explicitRemainder_zero_fn, explicitRemainder_zero_fn]

private theorem archimedeanIntegrand_eq_zero_of_gt {h : ℝ → ℝ} {R t : ℝ}
    (hv : vanishesOutside h R) (ht : R < |t|) :
    archimedeanIntegrand h t = 0 := by
  unfold archimedeanIntegrand
  rw [hv t ht, zero_mul]

/-- If the archimedean integrand is interval-integrable on the larger cutoff, vanishing of
`h` outside `R` makes the two archimedean terms agree. For continuous `h` that hypothesis
is discharged by `archimedeanTerm_eq_of_le_of_continuous`. -/
theorem archimedeanTerm_eq_of_le {h : ℝ → ℝ} {R R' : ℝ}
    (hv : vanishesOutside h R) (hR : 0 ≤ R) (hRR : R ≤ R')
    (hint : IntervalIntegrable (archimedeanIntegrand h)
      MeasureTheory.volume (-R') R') :
    archimedeanTerm h R = archimedeanTerm h R' := by
  set f : ℝ → ℝ := archimedeanIntegrand h
  have hsub_mid : Set.uIcc (-R) R ⊆ Set.uIcc (-R') R' := by
    rw [Set.uIcc_of_le (by linarith), Set.uIcc_of_le (by linarith)]
    intro t ht
    rw [Set.mem_Icc] at ht ⊢
    exact ⟨by linarith, by linarith⟩
  have hsub_left : Set.uIcc (-R') (-R) ⊆ Set.uIcc (-R') R' := by
    rw [Set.uIcc_of_le (by linarith), Set.uIcc_of_le (by linarith)]
    intro t ht
    rw [Set.mem_Icc] at ht ⊢
    exact ⟨ht.1, by linarith⟩
  have hsub_right : Set.uIcc R R' ⊆ Set.uIcc (-R') R' := by
    rw [Set.uIcc_of_le hRR, Set.uIcc_of_le (by linarith)]
    intro t ht
    rw [Set.mem_Icc] at ht ⊢
    exact ⟨by linarith, ht.2⟩
  have hmid : IntervalIntegrable f MeasureTheory.volume (-R) R := hint.mono_set hsub_mid
  have hleft : IntervalIntegrable f MeasureTheory.volume (-R') (-R) := hint.mono_set hsub_left
  have hright : IntervalIntegrable f MeasureTheory.volume R R' := hint.mono_set hsub_right
  have hleft0 : ∫ t in (-R')..(-R), f t = 0 := by
    rw [← integral_zero (a := -R') (b := -R)]
    refine integral_congr_ae ?_
    have hae : ∀ᵐ t ∂MeasureTheory.volume, t ≠ -R := by
      rw [MeasureTheory.ae_iff]
      simp [MeasureTheory.measure_singleton]
    filter_upwards [hae] with t htne ht
    rw [Set.mem_uIoc] at ht
    rcases ht with ⟨_hlo, hhi⟩ | ⟨hlo, hhi⟩
    · have hlt : t < -R := lt_of_le_of_ne hhi htne
      have habs : R < |t| := by
        have hneg : t < 0 := lt_of_lt_of_le hlt (neg_nonpos.mpr hR)
        rw [abs_of_neg hneg]
        linarith
      exact archimedeanIntegrand_eq_zero_of_gt hv habs
    · exact (lt_irrefl (-R) (lt_of_lt_of_le hlo (le_trans hhi (neg_le_neg hRR)))).elim
  have hright0 : ∫ t in R..R', f t = 0 := by
    rw [← integral_zero (a := R) (b := R')]
    refine integral_congr_ae ?_
    refine Filter.Eventually.of_forall ?_
    intro t ht
    rw [Set.mem_uIoc] at ht
    rcases ht with ⟨hlo, _hhi⟩ | ⟨hlo, hhi⟩
    · have habs : R < |t| := by
        rw [abs_of_nonneg (le_trans hR (le_of_lt hlo))]
        exact hlo
      exact archimedeanIntegrand_eq_zero_of_gt hv habs
    · exact (lt_irrefl R (lt_of_le_of_lt hRR (lt_of_lt_of_le hlo hhi))).elim
  have hadj1 :
      (∫ t in (-R')..(-R), f t) + ∫ t in (-R)..R, f t = ∫ t in (-R')..R, f t :=
    integral_add_adjacent_intervals hleft hmid
  have hadj2 :
      (∫ t in (-R')..R, f t) + ∫ t in R..R', f t = ∫ t in (-R')..R', f t :=
    integral_add_adjacent_intervals (hleft.trans hmid) hright
  have hint_eq : ∫ t in (-R)..R, f t = ∫ t in (-R')..R', f t := by
    rw [← hadj2, ← hadj1, hleft0, hright0, zero_add, add_zero]
  unfold archimedeanTerm
  rw [hint_eq]

theorem archimedeanTerm_eq_of_le_of_continuous {h : ℝ → ℝ} {R R' : ℝ}
    (hc : Continuous h) (hv : vanishesOutside h R) (hR : 0 ≤ R) (hRR : R ≤ R') :
    archimedeanTerm h R = archimedeanTerm h R' :=
  archimedeanTerm_eq_of_le hv hR hRR (archimedeanIntegrand_intervalIntegrable hc (-R') R')

theorem explicitRemainder_eq_of_le {h : ℝ → ℝ} {R R' : ℝ}
    (hv : vanishesOutside h R) (hR : 0 ≤ R) (hRR : R ≤ R')
    (hint : IntervalIntegrable (fun t => h t * archimedeanDensity t)
      MeasureTheory.volume (-R') R') :
    explicitRemainder h R = explicitRemainder h R' :=
  explicitRemainder_eq_of_archimedean_eq hv hRR (archimedeanTerm_eq_of_le hv hR hRR hint)

/-- Continuity of `h` and of the digamma density discharges the integrability hypothesis. -/
theorem explicitRemainder_eq_of_le_of_continuous {h : ℝ → ℝ} {R R' : ℝ}
    (hc : Continuous h) (hv : vanishesOutside h R) (hR : 0 ≤ R) (hRR : R ≤ R') :
    explicitRemainder h R = explicitRemainder h R' := by
  refine explicitRemainder_eq_of_le hv hR hRR ?_
  exact archimedeanIntegrand_intervalIntegrable hc (-R') R'

/-- The archimedean remainder, the even prime sum, and the folded cosine sum, side by side.
The conjunction does not identify the remainder with the cosine sum. -/
theorem cutoffSides_eq {h : ℝ → ℝ} (hc : Continuous h) (he : EvenFn h) (R : ℝ) (γs : List ℝ) :
    (explicitRemainder h R = archimedeanTerm h R - primeSideSum h R) ∧
      (primeSideSum h R =
        Finset.sum (candidate R) fun pm =>
          primeLoopWeight pm.1 pm.2 * (2 * h (loopLength pm.1 pm.2))) ∧
        (zeroSideSum h R γs = cosineSideSum h R γs) := by
  refine ⟨?_, ?_, ?_⟩
  · unfold explicitRemainder
    rfl
  · exact primeSideSum_of_even he R
  · exact zeroSideSum_eq_cosineSideSum hc he R γs

end Rebuild.ExplicitRemainder

#print axioms Rebuild.ExplicitRemainder.explicitRemainder_eq_vonMangoldt
#print axioms Rebuild.ExplicitRemainder.archimedeanTerm_zero
#print axioms Rebuild.ExplicitRemainder.explicitRemainder_zero_fn
#print axioms Rebuild.ExplicitRemainder.explicitRemainder_eq_archimedean_of_nonpos
#print axioms Rebuild.ExplicitRemainder.explicitRemainder_sub_eq_archimedean_sub
#print axioms Rebuild.ExplicitRemainder.explicitRemainder_eq_of_archimedean_eq
#print axioms Rebuild.ExplicitRemainder.explicitRemainder_eq_of_le_of_neg
#print axioms Rebuild.ExplicitRemainder.archimedeanTerm_eq_of_le
#print axioms Rebuild.ExplicitRemainder.archimedeanTerm_eq_of_le_of_continuous
#print axioms Rebuild.ExplicitRemainder.explicitRemainder_eq_of_le
#print axioms Rebuild.ExplicitRemainder.explicitRemainder_eq_of_le_of_continuous
#print axioms Rebuild.ExplicitRemainder.cutoffSides_eq

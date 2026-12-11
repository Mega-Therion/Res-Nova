import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import MuStdUniqueness
import PostulateRAnalyticNoGo

/-!
# Fisher curvature of binary entropy and the auxiliary potential

On `p ∈ (0,1)`, the slope of `Real.binEntropy` is `log(1−p) − log p`, and the
derivative of that slope is `−1/(p(1−p))`. That denominator is the Bernoulli
Fisher information. The chiral coordinate `m = 2p − 1` converts it by the exact
factor four:

```text
1/(p(1−p)) = 4 / (1 − m²) = 4 · fisherChiral m
```

The auxiliary potential of `PostulateRAnalyticNoGo` then satisfies

```text
auxPot'(s) = (s² / 2) · fisherChiral s
```

for `|s| < 1`, and it is the unique `C¹` potential on that interval with this
derivative and `V(0) = 0`.

This is calculus. It does not make Fisher-weighted quadratic response
dynamically necessary, does not select `μ_std`, and does not identify `p` or
`m` with an acceleration ratio.
-/

namespace ChiralFisherPotential

open Real Set ResNova.PostulateRAnalyticNoGo ResNova.MuStdUniqueness

/-- Bernoulli Fisher information of a two-outcome lean. -/
noncomputable def fisherBernoulli (p : ℝ) : ℝ := 1 / (p * (1 - p))

/-- Interior slope of binary entropy, in nats. -/
noncomputable def entropySlope (p : ℝ) : ℝ := log (1 - p) - log p

/-- Chiral coordinate sending the balanced lean `1/2` to `0`. -/
def chiralOf (p : ℝ) : ℝ := 2 * p - 1

lemma deriv_binEntropy_eq_entropySlope : deriv binEntropy = entropySlope := by
  funext p
  rw [deriv_binEntropy, entropySlope]

theorem hasDerivAt_entropySlope {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) :
    HasDerivAt entropySlope (-fisherBernoulli p) p := by
  have hp : p ≠ 0 := hp0.ne'
  have hm : 1 - p ≠ 0 := (sub_pos.mpr hp1).ne'
  have h1 : HasDerivAt (fun t : ℝ => log (1 - t)) ((-1) / (1 - p)) p := by
    have hd : HasDerivAt (fun t : ℝ => 1 - t) (-1) p := by
      simpa using (hasDerivAt_id p).const_sub 1
    simpa using hd.log hm
  have h2 : HasDerivAt (fun t : ℝ => log t) (1 / p) p := (hasDerivAt_id p).log hp
  have h := h1.sub h2
  refine h.congr_deriv ?_
  unfold fisherBernoulli
  field_simp [hp, hm]
  ring

/-- Negative binary-entropy curvature is the Bernoulli Fisher information. -/
theorem binEntropy_curvature_eq_neg_fisher {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) :
    HasDerivAt (deriv binEntropy) (-fisherBernoulli p) p := by
  rw [deriv_binEntropy_eq_entropySlope]
  exact hasDerivAt_entropySlope hp0 hp1

theorem chiral_of_mem_Ioo {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) :
    chiralOf p ∈ Ioo (-1) 1 := by
  constructor <;> unfold chiralOf <;> linarith

/-- The chiral change of coordinate multiplies Fisher information by four. -/
theorem fisherBernoulli_eq_four_fisherChiral {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) :
    fisherBernoulli p = 4 * fisherChiral (chiralOf p) := by
  have hprod : 1 - chiralOf p ^ 2 = 4 * (p * (1 - p)) := by
    unfold chiralOf
    ring
  have hden : p * (1 - p) ≠ 0 := mul_ne_zero hp0.ne' (sub_pos.mpr hp1).ne'
  unfold fisherBernoulli fisherChiral
  rw [hprod]
  field_simp [hden]

/-- The auxiliary-potential slope is the Fisher-weighted quadratic lean. -/
theorem auxPotDeriv_eq_half_square_fisher {s : ℝ} (hs : |s| < 1) :
    auxPotDeriv s = s ^ 2 / 2 * fisherChiral s := by
  have hsq : s ^ 2 < 1 := by
    have hlt := abs_lt.mp hs
    nlinarith
  have hden : 1 - s ^ 2 ≠ 0 := (sub_pos.mpr hsq).ne'
  unfold auxPotDeriv fisherChiral
  field_simp [hden]

theorem auxPot_zero : auxPot 0 = 0 := by
  simp [auxPot]

/-- Zero normalization selects the auxiliary potential for this response. -/
theorem auxPot_unique {V : ℝ → ℝ} (h0 : V 0 = 0)
    (hV : ∀ s, |s| < 1 → HasDerivAt V (auxPotDeriv s) s) :
    ∀ s, |s| < 1 → V s = auxPot s := by
  intro s hs
  let f := V - auxPot
  have hf0 : f 0 = 0 := by simp [f, Pi.sub_apply, h0, auxPot_zero]
  have hderiv : ∀ t, |t| < 1 → HasDerivAt f 0 t := fun t ht => by
    simpa [f, sub_self] using (hV t ht).sub (hasDerivAt_auxPot ht)
  have hclose : f s = f 0 := by
    rcases lt_trichotomy s 0 with hneg | rfl | hpos
    · have hcont : ContinuousOn f (Icc s 0) := by
        intro t ht
        have habs : |t| < 1 := by
          rw [abs_lt]
          constructor <;> linarith [abs_lt.mp hs, ht.1, ht.2]
        exact (hderiv t habs).continuousAt.continuousWithinAt
      obtain ⟨_, _, hc⟩ :=
        exists_hasDerivAt_eq_slope f (fun _ => (0 : ℝ)) hneg hcont
          (fun t ht => by
            have habs : |t| < 1 := by
              rw [abs_lt]
              constructor <;> linarith [abs_lt.mp hs, ht.1, ht.2]
            exact hderiv t habs)
      have hsne : (0 : ℝ) - s ≠ 0 := sub_ne_zero.mpr hneg.ne'
      have hzero : (f 0 - f s) / (0 - s) = 0 := by simpa using hc.symm
      rw [div_eq_zero_iff] at hzero
      rcases hzero with hdiff | hden
      · linarith
      · exact absurd hden hsne
    · rfl
    · have hcont : ContinuousOn f (Icc 0 s) := by
        intro t ht
        have habs : |t| < 1 := by
          rw [abs_lt]
          constructor <;> linarith [abs_lt.mp hs, ht.1, ht.2]
        exact (hderiv t habs).continuousAt.continuousWithinAt
      obtain ⟨_, _, hc⟩ :=
        exists_hasDerivAt_eq_slope f (fun _ => (0 : ℝ)) hpos hcont
          (fun t ht => by
            have habs : |t| < 1 := by
              rw [abs_lt]
              constructor <;> linarith [abs_lt.mp hs, ht.1, ht.2]
            exact hderiv t habs)
      have hsne : s - 0 ≠ 0 := sub_ne_zero.mpr hpos.ne'
      have hzero : (f s - f 0) / (s - 0) = 0 := by simpa using hc.symm
      rw [div_eq_zero_iff] at hzero
      rcases hzero with hdiff | hden
      · linarith
      · exact absurd hden hsne
  have hfs : f s = 0 := hclose.trans hf0
  simpa [f, Pi.sub_apply, sub_eq_zero] using hfs

/-- On the live branch the stationary slope is the same Fisher-weighted lean. -/
theorem auxPotDeriv_at_muStd (x : ℝ) :
    auxPotDeriv (muStd x) = muStd x ^ 2 / 2 * fisherChiral (muStd x) :=
  auxPotDeriv_eq_half_square_fisher (abs_muStd_lt_one x)

end ChiralFisherPotential

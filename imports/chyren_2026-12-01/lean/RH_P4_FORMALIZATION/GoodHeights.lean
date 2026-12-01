import Mathlib.Analysis.Calculus.FDeriv.Analytic
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.ZetaZeros
import Mathlib.Order.Interval.Set.Infinite
import Mathlib.Topology.Order.Compact

/-!
# Heights where a horizontal segment misses the zeros

A real number `T` is a good height when the segment from real part `-1` to real part `2`
at imaginary part `T` misses the pole `s = 1` and every zero of `ζ`. The pole lies on the
real axis, and the zeros meeting any bounded rectangle are finite, so each bounded interval
of heights contains finitely many bad heights. Arbitrarily large good heights therefore exist.

On one good height the segment is compact and `ζ′/ζ` is continuous there, so the norm has a
finite maximum. The maximum depends on the height. This file does not prove a bound
`C |T| ^ k`, and it does not conclude that a horizontal integral is `O(|T| ^ (-2))`.
-/

open Complex Set

namespace Rebuild.GoodHeights

/-- The point at real part `σ` and imaginary part `T`. -/
def horizontalPoint (σ T : ℝ) : ℂ :=
  (σ : ℂ) + (T : ℂ) * I

theorem horizontalPoint_re (σ T : ℝ) : (horizontalPoint σ T).re = σ := by
  simp [horizontalPoint, add_re, mul_re, I_re, I_im, ofReal_re, ofReal_im]

theorem horizontalPoint_im (σ T : ℝ) : (horizontalPoint σ T).im = T := by
  simp [horizontalPoint, add_im, mul_im, I_re, I_im, ofReal_re, ofReal_im]

theorem horizontalPoint_eq_one {σ T : ℝ} :
    horizontalPoint σ T = 1 ↔ σ = 1 ∧ T = 0 := by
  constructor
  · intro h
    have hre : (horizontalPoint σ T).re = (1 : ℂ).re := congr_arg re h
    have him : (horizontalPoint σ T).im = (1 : ℂ).im := congr_arg im h
    simp [horizontalPoint_re, horizontalPoint_im] at hre him
    exact ⟨hre, him⟩
  · rintro ⟨rfl, rfl⟩
    simp [horizontalPoint]

/-- `T` is good when the segment `σ ∈ [-1, 2]` at height `T` misses `s = 1` and the zeros. -/
def GoodHeight (T : ℝ) : Prop :=
  ∀ σ ∈ Icc (-1 : ℝ) 2, riemannZeta (horizontalPoint σ T) ≠ 0 ∧ horizontalPoint σ T ≠ 1

/-- The closed rectangle `-1 ≤ Re ≤ 2`, `A ≤ Im ≤ B`. -/
def horizontalRectangle (A B : ℝ) : Set ℂ :=
  {z | -1 ≤ z.re ∧ z.re ≤ 2 ∧ A ≤ z.im ∧ z.im ≤ B}

theorem horizontalRectangle_eq (A B : ℝ) :
    horizontalRectangle A B =
      (fun p : ℝ × ℝ => (p.1 : ℂ) + (p.2 : ℂ) * I) '' (Icc (-1) 2 ×ˢ Icc A B) := by
  ext z
  constructor
  · intro hz
    refine ⟨(z.re, z.im), ?_, z.re_add_im⟩
    exact ⟨⟨hz.1, hz.2.1⟩, ⟨hz.2.2.1, hz.2.2.2⟩⟩
  · rintro ⟨⟨x, y⟩, ⟨⟨hx0, hx1⟩, ⟨hy0, hy1⟩⟩, rfl⟩
    have hre : ((x : ℂ) + (y : ℂ) * I).re = x := by
      simp [add_re, ofReal_re, ofReal_im, mul_re, I_re, I_im]
    have him : ((x : ℂ) + (y : ℂ) * I).im = y := by
      simp [add_im, ofReal_re, ofReal_im, mul_im, I_re, I_im]
    simp [horizontalRectangle, hre, him, hx0, hx1, hy0, hy1]

theorem isCompact_horizontalRectangle (A B : ℝ) : IsCompact (horizontalRectangle A B) := by
  rw [horizontalRectangle_eq]
  refine IsCompact.image (isCompact_Icc.prod isCompact_Icc) ?_
  fun_prop

theorem finite_riemannZetaZeros_horizontalRectangle (A B : ℝ) :
    (horizontalRectangle A B ∩ riemannZetaZeros).Finite :=
  (isCompact_horizontalRectangle A B).inter_riemannZetaZeros_finite

/-- In any bounded interval of heights, only finitely many miss being good. -/
theorem finite_not_goodHeight {A B : ℝ} :
    {T : ℝ | T ∈ Icc A B ∧ ¬ GoodHeight T}.Finite := by
  let Z := horizontalRectangle A B ∩ riemannZetaZeros
  have hZ : Z.Finite := finite_riemannZetaZeros_horizontalRectangle A B
  refine ((hZ.image Complex.im).insert (0 : ℝ)).subset ?_
  intro T hT
  rcases hT with ⟨hI, hbad⟩
  have hbad' : ∃ σ ∈ Icc (-1 : ℝ) 2,
      riemannZeta (horizontalPoint σ T) = 0 ∨ horizontalPoint σ T = 1 := by
    -- `not_and` rewrites to an implication. Build the disjunction by hand.
    unfold GoodHeight at hbad
    rw [Classical.not_forall] at hbad
    obtain ⟨σ, hσ⟩ := hbad
    rw [Classical.not_imp] at hσ
    rcases hσ with ⟨hmem, hnot⟩
    refine ⟨σ, hmem, ?_⟩
    rw [not_and_or] at hnot
    rcases hnot with h1 | h2
    · exact Or.inl (not_not.mp h1)
    · exact Or.inr (not_not.mp h2)
  rcases hbad' with ⟨σ, hσ, hzero | hone⟩
  · refine Or.inr ⟨horizontalPoint σ T, ⟨?_, ?_⟩, horizontalPoint_im σ T⟩
    · simp [horizontalRectangle, horizontalPoint_re, horizontalPoint_im, hσ.1, hσ.2, hI.1, hI.2]
    · simpa [mem_riemannZetaZeros] using hzero
  · rw [(horizontalPoint_eq_one.mp hone).2]
    exact mem_insert (0 : ℝ) _

/-- There is a good height above any prescribed bound. -/
theorem exists_goodHeight_gt (T₀ : ℝ) : ∃ T, T₀ < T ∧ GoodHeight T := by
  let A := T₀ + 1
  let B := T₀ + 2
  have hab : A < B := by dsimp [A, B]; linarith
  by_contra h
  have hsub : Icc A B ⊆ {T : ℝ | T ∈ Icc A B ∧ ¬ GoodHeight T} := by
    intro T hT
    refine ⟨hT, ?_⟩
    intro hgood
    apply h
    exact ⟨T, lt_of_lt_of_le (by dsimp [A]; linarith) hT.1, hgood⟩
  exact (Icc_infinite hab).not_finite
    ((finite_not_goodHeight (A := A) (B := B)).subset hsub)

/-- On one good height, `‖ζ′/ζ‖` attains a finite maximum on the segment. -/
theorem exists_bound_logDeriv_goodHeight {T : ℝ} (hT : GoodHeight T) :
    ∃ M : ℝ, 0 ≤ M ∧ ∀ σ ∈ Icc (-1 : ℝ) 2,
      ‖logDeriv riemannZeta (horizontalPoint σ T)‖ ≤ M := by
  let seg : ℝ → ℂ := fun σ => horizontalPoint σ T
  let S : Set ℂ := {s | s ≠ 1 ∧ riemannZeta s ≠ 0}
  have hderiv : ContinuousOn (deriv riemannZeta) {1}ᶜ :=
    analyticOn_riemannZeta.deriv.continuousOn
  have hζ : ContinuousOn riemannZeta {1}ᶜ := analyticOn_riemannZeta.continuousOn
  have hsub : S ⊆ {1}ᶜ := fun _ hs => hs.1
  have hlog : ContinuousOn (logDeriv riemannZeta) S := by
    simpa [logDeriv] using (hderiv.mono hsub).div (hζ.mono hsub) fun s hs => hs.2
  have hmap : MapsTo seg (Icc (-1 : ℝ) 2) S := by
    intro σ hσ
    rcases hT σ hσ with ⟨hz, hone⟩
    exact ⟨hone, hz⟩
  have hseg : Continuous seg := by
    unfold seg horizontalPoint
    fun_prop
  have hcont : ContinuousOn (fun σ => logDeriv riemannZeta (seg σ)) (Icc (-1 : ℝ) 2) :=
    hlog.comp hseg.continuousOn hmap
  have hnorm : ContinuousOn (fun σ => ‖logDeriv riemannZeta (seg σ)‖) (Icc (-1 : ℝ) 2) :=
    continuous_norm.comp_continuousOn hcont
  have hne : (Icc (-1 : ℝ) 2).Nonempty := nonempty_Icc.mpr (by norm_num)
  obtain ⟨σ₀, _, hmax⟩ := isCompact_Icc.exists_isMaxOn hne hnorm
  refine ⟨‖logDeriv riemannZeta (seg σ₀)‖, norm_nonneg _, ?_⟩
  intro σ hσ
  exact (isMaxOn_iff.mp hmax) σ hσ

end Rebuild.GoodHeights

#print axioms Rebuild.GoodHeights.finite_not_goodHeight
#print axioms Rebuild.GoodHeights.exists_goodHeight_gt
#print axioms Rebuild.GoodHeights.exists_bound_logDeriv_goodHeight

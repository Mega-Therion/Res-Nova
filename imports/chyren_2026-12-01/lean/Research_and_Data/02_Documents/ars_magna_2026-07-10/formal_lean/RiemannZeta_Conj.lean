/-
# Riemann Zeta Reflection:  ζ(conj s) = conj ζ(s)

Discharges the `conjugate_symmetry` axiom that `RiemannHypothesis_Reduced.lean §4.5`
flagged as an *honest open reduction target* ("~50–100 lines once `riemannZeta_conj`
lands or is proven locally"). This is the Schwarz-reflection identity: genuinely
true, and here proved from Mathlib primitives — **no new axiom, no `sorry`.**

## Strategy (Schwarz reflection via the identity theorem)

Let `g s := conj (ζ (conj s))`. Then:
  1. `g` is holomorphic on `ℂ \ {1}`  (`DifferentiableAt.star_star`: `star ∘ f ∘ star`
     is holomorphic when `f` is), and so is `ζ`  (`differentiableAt_riemannZeta`).
  2. `g` and `ζ` agree on the real ray `(1, ∞)`: there `ζ` is real, because its
     Dirichlet series `∑ 1/nˣ` has real terms.
  3. `ℂ \ {1}` is connected and the ray accumulates at `2`, so the identity theorem
     forces `g = ζ` on all of `ℂ \ {1}`.
Applying `star` gives `ζ (conj s) = conj (ζ s)` for every `s ≠ 1`; hence the
conjugate of a non-trivial zero is a zero.
-/
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Analysis.Calculus.FDeriv.Star
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Normed.Module.Connected

open Complex ComplexConjugate Filter Topology

namespace RiemannZetaReflection

/-- The reflected function `g s = conj (ζ (conj s))`, i.e. `star ∘ ζ ∘ star`. -/
noncomputable def g : ℂ → ℂ := star ∘ riemannZeta ∘ star

/-- The accumulating sequence of real points `> 1` tending to `2`. -/
noncomputable def uSeq : ℕ → ℂ := fun n => ((2 + 1 / ((n : ℝ) + 1) : ℝ) : ℂ)

/-! ### Step 1 — `ζ` is real on real arguments `> 1` -/

/-- On the reals `> 1`, `ζ(x)` is real: its Dirichlet series `∑ 1/nˣ` has real terms,
    so conjugation fixes it. -/
lemma conj_riemannZeta_ofReal {x : ℝ} (hx : 1 < x) :
    conj (riemannZeta (x : ℂ)) = riemannZeta (x : ℂ) := by
  have hx' : 1 < ((x : ℂ)).re := by simpa using hx
  have hHS : HasSum (fun n : ℕ => 1 / (n : ℂ) ^ (x : ℂ)) (riemannZeta (x : ℂ)) := by
    rw [zeta_eq_tsum_one_div_nat_cpow hx']
    exact (Complex.summable_one_div_nat_cpow.mpr hx').hasSum
  have hreal : ∀ n : ℕ, conj (1 / (n : ℂ) ^ (x : ℂ)) = 1 / (n : ℂ) ^ (x : ℂ) := by
    intro n
    have hterm : (1 / (n : ℂ) ^ (x : ℂ)) = (((1 / (n : ℝ) ^ x : ℝ)) : ℂ) := by
      rw [Complex.ofReal_div, Complex.ofReal_one,
          Complex.ofReal_cpow (Nat.cast_nonneg n), Complex.ofReal_natCast]
    rw [hterm, Complex.conj_ofReal]
  have hmap := hHS.map (starRingEnd ℂ).toAddMonoidHom Complex.continuous_conj
  rw [show (⇑(starRingEnd ℂ).toAddMonoidHom ∘ fun n : ℕ => 1 / (n : ℂ) ^ (x : ℂ))
        = fun n : ℕ => 1 / (n : ℂ) ^ (x : ℂ) from funext (fun n => by simpa using hreal n)] at hmap
  exact hmap.unique hHS

/-! ### Step 2 — holomorphy of `ζ` and of `g` on `ℂ \ {1}` -/

lemma analyticOnNhd_riemannZeta : AnalyticOnNhd ℂ riemannZeta {(1 : ℂ)}ᶜ :=
  DifferentiableOn.analyticOnNhd
    (fun z hz => (differentiableAt_riemannZeta (by simpa using hz)).differentiableWithinAt)
    isOpen_compl_singleton

lemma analyticOnNhd_g : AnalyticOnNhd ℂ g {(1 : ℂ)}ᶜ := by
  refine DifferentiableOn.analyticOnNhd (fun z hz => ?_) isOpen_compl_singleton
  have hz1 : z ≠ 1 := by simpa using hz
  have hsz : star z ≠ 1 := fun h => hz1 (by rw [← star_star z, h, star_one])
  have hd := (differentiableAt_riemannZeta hsz).star_star
  rw [star_star] at hd
  exact hd.differentiableWithinAt

/-! ### Step 3 — the identity theorem forces `g = ζ` on `ℂ \ {1}` -/

lemma eqOn_g_riemannZeta : Set.EqOn g riemannZeta {(1 : ℂ)}ᶜ := by
  have hxgt : ∀ n : ℕ, 1 < (2 + 1 / ((n : ℝ) + 1) : ℝ) := by
    intro n; have : (0 : ℝ) ≤ 1 / ((n : ℝ) + 1) := by positivity
    linarith
  -- u → 2
  have hr : Tendsto (fun n : ℕ => (2 + 1 / ((n : ℝ) + 1) : ℝ)) atTop (𝓝 2) := by
    have h0 : Tendsto (fun n : ℕ => 1 / ((n : ℝ) + 1)) atTop (𝓝 0) :=
      tendsto_one_div_add_atTop_nhds_zero_nat
    have h1 := (tendsto_const_nhds (x := (2 : ℝ)) (f := (atTop : Filter ℕ))).add h0
    rwa [add_zero] at h1
  have hu_tendsto : Tendsto uSeq atTop (𝓝 (2 : ℂ)) := by
    have h2 : ((2 : ℝ) : ℂ) = (2 : ℂ) := by norm_num
    have := (Complex.continuous_ofReal.tendsto (2 : ℝ)).comp hr
    rw [h2] at this
    exact this
  have hu_ne : ∀ n : ℕ, uSeq n ≠ 2 := by
    intro n h
    rw [uSeq, show (2 : ℂ) = ((2 : ℝ) : ℂ) by norm_num, Complex.ofReal_inj] at h
    have hpos : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
    linarith
  have hu_within : Tendsto uSeq atTop (𝓝[≠] (2 : ℂ)) :=
    tendsto_nhdsWithin_iff.mpr ⟨hu_tendsto, Eventually.of_forall (fun n => hu_ne n)⟩
  -- on each `uSeq n`, `g = ζ`
  have heq_seq : ∀ n : ℕ, g (uSeq n) = riemannZeta (uSeq n) := by
    intro n
    have hstar : star (uSeq n) = uSeq n := by simp [uSeq]
    simp only [g, Function.comp_apply, hstar]
    exact conj_riemannZeta_ofReal (hxgt n)
  have hfreq : ∃ᶠ z in 𝓝[≠] (2 : ℂ), g z = riemannZeta z :=
    hu_within.frequently ((Eventually.of_forall heq_seq).frequently)
  exact analyticOnNhd_g.eqOn_of_preconnected_of_frequently_eq analyticOnNhd_riemannZeta
    ((isConnected_compl_singleton_of_one_lt_rank (by simp) (1 : ℂ)).isPreconnected)
    (by norm_num) hfreq

/-! ### Main results -/

/-- **Riemann zeta reflection (was `axiom conjugate_symmetry`).**
    For every `s ≠ 1`, `ζ(conj s) = conj (ζ s)`. Proven, not axiomatized. -/
theorem riemannZeta_conj {s : ℂ} (hs : s ≠ 1) :
    riemannZeta (conj s) = conj (riemannZeta s) := by
  have hmem : s ∈ ({(1 : ℂ)}ᶜ : Set ℂ) := by simpa using hs
  have hg : g s = riemannZeta s := eqOn_g_riemannZeta hmem
  simp only [g, Function.comp_apply] at hg
  -- hg : star (riemannZeta (star s)) = riemannZeta s
  have hkey : riemannZeta (star s) = star (riemannZeta s) := by
    have := congrArg star hg
    rwa [star_star] at this
  simpa only [starRingEnd_apply] using hkey

/-- **Conjugate symmetry of the zeros (the honest content of the axiom).**
    If `s ≠ 1` is a zero of `ζ`, then so is its complex conjugate. -/
theorem zeta_zero_conj {s : ℂ} (hs : s ≠ 1) (h : riemannZeta s = 0) :
    riemannZeta (conj s) = 0 := by
  rw [riemannZeta_conj hs, h, map_zero]

end RiemannZetaReflection

import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic
import MuStdUniqueness

/-!
# AQUAL weak form: contract and the flux–density link

Origin: Manus, `AQUALWeakFormDraft.lean` (Res-Nova PR #176, 2026-10-13), which fixed the sign convention and
wrote the weak residual. Taken over by Claude Code CLI on RY's instruction the same day. The definitions
`aqualFlux`, `weakResidual` and `IsWeakAQUALSolution` are Manus's, kept as written apart from names. The draft's
one theorem restated an existing identity; the three theorems here are new.

Convention: `div (mu_std (|grad Phi| / a0) • grad Phi) = 4 π G ρ`, whose weak form against a compactly
supported test function is `∫ J · grad v + 4 π G ∫ ρ v = 0`.

What the theorems bind:

* `aqualKineticDensity_hasDerivAt`: the kinetic density `a0² · F_std (g / a0)` has derivative
  `g · mu_std (g / a0)` in the gradient magnitude `g`.
* `norm_aqualFlux`: the flux has magnitude `|grad Phi| · mu_std (|grad Phi| / a0)`.
* `aqualFlux_norm_is_density_derivative`: so the flux magnitude is the derivative of the kinetic density at the
  gradient magnitude. This is the pointwise half of "the flux comes from this density".
* `zero_isWeakAQUALSolution`: the zero field with zero source satisfies the weak form, so the predicate is
  inhabited.

What is not here: that the supplied vector field is a gradient; the first variation of an integrated action;
equivalence of the weak form and the PDE; boundary terms; units. `ℝ` carries no units. Not a target of
Res-Nova's proof gate.
-/

namespace MasterEquation.AQUAL

open MeasureTheory ResNova.MuStdUniqueness

/-- Euclidean spatial points in dimension `n`. -/
abbrev Point (n : ℕ) := EuclideanSpace ℝ (Fin n)

/-- A test function, its proposed gradient, and the admissibility condition for the domain. -/
structure TestData (n : ℕ) where
  value : Point n → ℝ
  gradient : Point n → Point n
  admissibleOn : Set (Point n) → Prop

/-- The AQUAL flux `mu_std (|grad Phi| / a0) • grad Phi`. -/
noncomputable def aqualFlux {n : ℕ} (a0 : ℝ) (gradPhi : Point n → Point n) (x : Point n) : Point n :=
  (mu_std (‖gradPhi x‖ / a0)) • gradPhi x

/-- The weak residual of `div J = 4 π G ρ` on `Ω`. -/
noncomputable def weakResidual {n : ℕ} (Ω : Set (Point n)) (a0 G : ℝ) (gradPhi : Point n → Point n)
    (rhoMass : Point n → ℝ) (v : TestData n) : ℝ :=
  (∫ x, inner ℝ (aqualFlux a0 gradPhi x) (v.gradient x) ∂(volume.restrict Ω))
    + (4 * Real.pi * G) * (∫ x, rhoMass x * v.value x ∂(volume.restrict Ω))

/-- Weak solution: positive scales, and for every admissible test function both integrands are integrable and
the residual vanishes. Integrability is required so a non-integrable case cannot pass by convention. -/
def IsWeakAQUALSolution {n : ℕ} (Ω : Set (Point n)) (a0 G : ℝ) (gradPhi : Point n → Point n)
    (rhoMass : Point n → ℝ) : Prop :=
  0 < a0 ∧ 0 < G ∧
    ∀ v : TestData n, v.admissibleOn Ω →
      Integrable (fun x => inner ℝ (aqualFlux a0 gradPhi x) (v.gradient x)) (volume.restrict Ω) ∧
      Integrable (fun x => rhoMass x * v.value x) (volume.restrict Ω) ∧
      weakResidual Ω a0 G gradPhi rhoMass v = 0

/-- The kinetic density as a function of the gradient magnitude. -/
noncomputable def aqualKineticDensity (a0 : ℝ) (g : ℝ) : ℝ :=
  a0 ^ 2 * F_std (g / a0)

/-- `mu_std` is non-negative on non-negative arguments. -/
theorem mu_std_nonneg {x : ℝ} (hx : 0 ≤ x) : 0 ≤ mu_std x := by
  unfold mu_std
  exact div_nonneg hx (Real.sqrt_nonneg _)

/-- The kinetic density has derivative `g * mu_std (g / a0)` in the gradient magnitude. -/
theorem aqualKineticDensity_hasDerivAt {a0 : ℝ} (ha : a0 ≠ 0) (g : ℝ) :
    HasDerivAt (aqualKineticDensity a0) (g * mu_std (g / a0)) g := by
  have h : HasDerivAt F_std (g / a0 * mu_std (g / a0)) ((fun y : ℝ => y / a0) g) :=
    theorem_A_constitutive (g / a0)
  have hd : HasDerivAt (fun y : ℝ => y / a0) (1 / a0) g := by
    simpa using (hasDerivAt_id g).div_const a0
  have hc : HasDerivAt (F_std ∘ fun y : ℝ => y / a0) (g / a0 * mu_std (g / a0) * (1 / a0)) g :=
    HasDerivAt.comp g h hd
  have hm : HasDerivAt (fun y : ℝ => a0 ^ 2 * F_std (y / a0))
      (a0 ^ 2 * (g / a0 * mu_std (g / a0) * (1 / a0))) g := hc.const_mul (a0 ^ 2)
  have he : a0 ^ 2 * (g / a0 * mu_std (g / a0) * (1 / a0)) = g * mu_std (g / a0) := by
    field_simp
  rw [he] at hm
  exact hm

/-- The flux magnitude. -/
theorem norm_aqualFlux {n : ℕ} {a0 : ℝ} (ha : 0 < a0) (gradPhi : Point n → Point n) (x : Point n) :
    ‖aqualFlux a0 gradPhi x‖ = ‖gradPhi x‖ * mu_std (‖gradPhi x‖ / a0) := by
  have hnn : 0 ≤ mu_std (‖gradPhi x‖ / a0) := mu_std_nonneg (div_nonneg (norm_nonneg _) ha.le)
  unfold aqualFlux
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hnn, mul_comm]

/-- The flux magnitude is the derivative of the kinetic density at the gradient magnitude. -/
theorem aqualFlux_norm_is_density_derivative {n : ℕ} {a0 : ℝ} (ha : 0 < a0) (gradPhi : Point n → Point n)
    (x : Point n) :
    HasDerivAt (aqualKineticDensity a0) ‖aqualFlux a0 gradPhi x‖ ‖gradPhi x‖ := by
  rw [norm_aqualFlux ha]
  exact aqualKineticDensity_hasDerivAt ha.ne' ‖gradPhi x‖

/-- The zero field with zero source is a weak solution: the predicate is inhabited. -/
theorem zero_isWeakAQUALSolution {n : ℕ} (Ω : Set (Point n)) {a0 G : ℝ} (ha : 0 < a0) (hG : 0 < G) :
    IsWeakAQUALSolution Ω a0 G (fun _ => 0) (fun _ => 0) := by
  refine ⟨ha, hG, fun v _ => ⟨?_, ?_, ?_⟩⟩
  · simp [aqualFlux]
  · simp
  · simp [weakResidual, aqualFlux]

end MasterEquation.AQUAL

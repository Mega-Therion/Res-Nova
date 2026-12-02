import Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
# Postulates C and R are one postulate; μ_std is a ratio of Unruh temperatures (2026-12-01, P4 and P5)

**P4: the Gudermannian bridge.** Write the chirality as m = tanh ψ (ψ is the rapidity). Then:
* `gudermannian`: arcsin(tanh ψ) = arctan(sinh ψ);
* `fisherAngle_iff_celerity`: "Fisher angle = slope angle", arcsin m = arctan x, holds iff x = sinh ψ (the celerity);
* `celerity_gives_postulateR`: if x = sinh ψ and the AQUAL constitutive law F′(x) = x·μ_std(x) holds,
  then d/dψ F(x(ψ)) = x², which is Postulate R of `MuStdUniqueness.lean`.

Theorem A of `MuStdUniqueness.lean` gives the converse: Postulate R plus normalization forces x = sinh ψ.
So the Fisher-angle postulate (C) and Postulate R are the same postulate, and the program carries two
selection postulates where it had three.

**P5: the temperature ratio.** For proper acceleration a and horizon acceleration a_H > 0, the
de Sitter–Unruh temperature is proportional to √(a² + a_H²) and the Minkowski one to a (same 2π/ħ
prefactor). `muStd_eq_temperature_ratio`: their ratio is exactly μ_std(a/a_H). The physical inputs, the
quadrature form √(a²+a_H²) (Narnhofer–Peter–Thirring 1996; Deser–Levin 1997) and "inertia ∝ temperature
ratio", are [C]/[O]. This module proves only the algebra.
-/

namespace PostulateReduction

open Real

theorem gudermannian (ψ : ℝ) : arcsin (tanh ψ) = arctan (sinh ψ) := by
  have hc : 0 < cosh ψ := cosh_pos ψ
  have hs : sqrt (1 + sinh ψ ^ 2) = cosh ψ := by
    rw [show 1 + sinh ψ ^ 2 = cosh ψ ^ 2 by rw [cosh_sq]; ring]
    exact sqrt_sq hc.le
  have hsin : sin (arctan (sinh ψ)) = tanh ψ := by
    rw [sin_arctan, hs, tanh_eq_sinh_div_cosh]
  rw [← hsin]
  exact arcsin_sin (neg_pi_div_two_lt_arctan _).le (arctan_lt_pi_div_two _).le

theorem fisherAngle_iff_celerity (ψ x : ℝ) : arcsin (tanh ψ) = arctan x ↔ x = sinh ψ := by
  rw [gudermannian]
  constructor
  · intro h
    have h' := congrArg tan h
    rw [tan_arctan, tan_arctan] at h'
    exact h'.symm
  · intro h
    rw [h]

theorem celerity_gives_postulateR (F : ℝ → ℝ) (ψ : ℝ)
    (hF : HasDerivAt F (sinh ψ * tanh ψ) (sinh ψ)) :
    HasDerivAt (fun t => F (sinh t)) (sinh ψ ^ 2) ψ := by
  have h := hF.comp ψ (hasDerivAt_sinh ψ)
  have hc : cosh ψ ≠ 0 := (cosh_pos ψ).ne'
  have e : sinh ψ * tanh ψ * cosh ψ = sinh ψ ^ 2 := by
    rw [tanh_eq_sinh_div_cosh]; field_simp
  rw [e] at h
  exact h

noncomputable def muStd (x : ℝ) : ℝ := x / sqrt (1 + x ^ 2)

theorem muStd_eq_temperature_ratio (a aH : ℝ) (haH : 0 < aH) :
    a / sqrt (a ^ 2 + aH ^ 2) = muStd (a / aH) := by
  unfold muStd
  have h1 : 1 + (a / aH) ^ 2 = (a ^ 2 + aH ^ 2) / aH ^ 2 := by
    field_simp; ring
  rw [h1, sqrt_div' _ (sq_nonneg aH), sqrt_sq haH.le]
  have hpos : 0 < sqrt (a ^ 2 + aH ^ 2) := sqrt_pos.mpr (by positivity)
  field_simp

/-- Reciprocity: x ↦ 1/x exchanges the Minkowski and horizon temperatures; μ(x)² + μ(1/x)² = 1. -/
theorem temperature_reciprocity (x : ℝ) (hx : 0 < x) : muStd x ^ 2 + muStd (1 / x) ^ 2 = 1 := by
  unfold muStd
  have h1 : 0 < 1 + x ^ 2 := by positivity
  have h2 : 0 < 1 + (1 / x) ^ 2 := by positivity
  rw [div_pow, div_pow, sq_sqrt h1.le, sq_sqrt h2.le]
  field_simp
  ring

end PostulateReduction

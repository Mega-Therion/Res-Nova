import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Artanh
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import DeSitterGudermannianBridge
import PoincareStep

/-!
# Collinear rapidities add. Velocities do not.

A successive collinear boost composes by adding rapidity. The latitude of the
sum is the relativistic velocity sum

```text
tanh(ψ₁ + ψ₂) = (tanh ψ₁ + tanh ψ₂) / (1 + tanh ψ₁ tanh ψ₂).
```

That latitude equals the ordinary sum `tanh ψ₁ + tanh ψ₂` only when one
rapidity vanishes or the two cancel. The inertial response of the composed
celerity is the same latitude: `μ_std(sinh(ψ₁ + ψ₂)) = tanh(ψ₁ + ψ₂)`.

The circle latitude `tanh ψ = 1/(2π)` is not idempotent under this composition,
and the composed latitude is not the Galilean double. A circular pair
`(sin t, cos t)` stays on the unit circle. The hyperbolic pair
`(sinh t, cosh t)` leaves that circle whenever `t ≠ 0`.

Nothing here selects the latitude. It stays the input `thermalRapidity` in
`PoincareStep`. No galactic scale is identified. A spacetime component of the
chirality stress-energy is not derived.
-/

namespace ResNova.PoincareAddition

noncomputable section

open Real PoincareStep DeSitterGudermannianBridge ResNova.MuStdDuality PostulateReduction

theorem one_add_tanh_mul_eq_cosh_ratio (x y : ℝ) :
    (1 + tanh x * tanh y) * (cosh x * cosh y) = cosh (x + y) := by
  have hx : cosh x ≠ 0 := (cosh_pos x).ne'
  have hy : cosh y ≠ 0 := (cosh_pos y).ne'
  rw [tanh_eq_sinh_div_cosh, tanh_eq_sinh_div_cosh, cosh_add]
  field_simp [hx, hy]

theorem one_add_tanh_mul_ne_zero (x y : ℝ) : 1 + tanh x * tanh y ≠ 0 := by
  intro h
  have hratio := one_add_tanh_mul_eq_cosh_ratio x y
  rw [h, zero_mul] at hratio
  exact (cosh_pos (x + y)).ne' hratio.symm

/-- Collinear rapidity addition, written on the latitudes. -/
theorem tanh_add (x y : ℝ) :
    tanh (x + y) = (tanh x + tanh y) / (1 + tanh x * tanh y) := by
  have hx : cosh x ≠ 0 := (cosh_pos x).ne'
  have hy : cosh y ≠ 0 := (cosh_pos y).ne'
  have hden : 1 + tanh x * tanh y ≠ 0 := one_add_tanh_mul_ne_zero x y
  rw [tanh_eq_sinh_div_cosh, sinh_add, cosh_add, tanh_eq_sinh_div_cosh, tanh_eq_sinh_div_cosh]
  field_simp [hx, hy, hden]

/-- The Galilean sum agrees with rapidity addition only for a vanishing or cancelling kick. -/
theorem composition_eq_sum_iff (x y : ℝ) :
    tanh (x + y) = tanh x + tanh y ↔ x = 0 ∨ y = 0 ∨ x = -y := by
  constructor
  · intro h
    rw [tanh_add, div_eq_iff (one_add_tanh_mul_ne_zero x y)] at h
    have hz : (tanh x + tanh y) * (tanh x * tanh y) = 0 := by
      nlinarith [h]
    rcases mul_eq_zero.mp hz with hsum | hprod
    · have htan : tanh x = tanh (-y) := by
        rw [tanh_neg]
        linarith
      exact Or.inr (Or.inr (tanh_injective htan))
    · rcases mul_eq_zero.mp hprod with hx | hy
      · exact Or.inl (tanh_injective (by rw [hx, tanh_zero]))
      · exact Or.inr (Or.inl (tanh_injective (by rw [hy, tanh_zero])))
  · rintro (rfl | rfl | hxy)
    · simp [tanh_zero]
    · simp [tanh_zero]
    · rw [hxy, neg_add_cancel, tanh_zero, tanh_neg]
      exact (neg_add_cancel (tanh y)).symm

/-- The inertial response of a celerity is the latitude of that rapidity. -/
theorem response_of_celerity (ψ : ℝ) : mu_std (sinh ψ) = tanh ψ := by
  rw [mu_std_eq_muStd]
  unfold muStd
  rw [tanh_eq_sinh_div_cosh, ← cosh_sq', sqrt_sq (cosh_pos ψ).le]

/-- The response of a composed celerity is the relativistic sum of the latitudes. -/
theorem response_of_sum (x y : ℝ) :
    mu_std (sinh (x + y)) = (tanh x + tanh y) / (1 + tanh x * tanh y) := by
  rw [response_of_celerity, tanh_add]

theorem circle_latitude : tanh thermalRapidity = (1 : ℝ) / (2 * Real.pi) := by
  simpa [thermalRapidity] using tanh_artanh two_pi_latitude_mem_Ioo

theorem thermalRapidity_ne_zero : thermalRapidity ≠ 0 := by
  intro h
  have hlat := circle_latitude
  rw [h, tanh_zero] at hlat
  have hpos : (0 : ℝ) < 1 / (2 * Real.pi) := by positivity
  linarith

/-- Two copies of the circle latitude do not compose back to it. -/
theorem circle_not_idempotent :
    tanh (thermalRapidity + thermalRapidity) ≠ tanh thermalRapidity := by
  intro h
  rw [tanh_add, circle_latitude] at h
  have hden : 1 + (1 / (2 * Real.pi)) * (1 / (2 * Real.pi)) ≠ 0 := by
    have hmul := one_add_tanh_mul_ne_zero thermalRapidity thermalRapidity
    rwa [circle_latitude] at hmul
  rw [div_eq_iff hden] at h
  have hpos : (0 : ℝ) < 1 / (2 * Real.pi) := by positivity
  have hlt : (1 : ℝ) / (2 * Real.pi) < 1 := two_pi_latitude_mem_Ioo.2
  have hdiff : (1 / (2 * Real.pi)) * (1 - (1 / (2 * Real.pi)) ^ 2) = 0 := by
    nlinarith [h]
  rcases mul_eq_zero.mp hdiff with h0 | hsq
  · exact hpos.ne' h0
  · have hsq1 : (1 / (2 * Real.pi)) ^ 2 = 1 := by linarith
    nlinarith [hsq1, hlt, hpos]

/-- The composed circle latitude is not the Galilean double. -/
theorem circle_composition_ne_galilean_sum :
    tanh (thermalRapidity + thermalRapidity) ≠
      tanh thermalRapidity + tanh thermalRapidity := by
  intro h
  rcases (composition_eq_sum_iff thermalRapidity thermalRapidity).mp h with h0 | h0 | hneg
  · exact thermalRapidity_ne_zero h0
  · exact thermalRapidity_ne_zero h0
  · exact thermalRapidity_ne_zero (by linarith)

theorem circular_pair_closes (t : ℝ) : sin t ^ 2 + cos t ^ 2 = 1 :=
  sin_sq_add_cos_sq t

/-- A nonzero hyperbolic pair is not a point of the unit circle. -/
theorem hyperbolic_pair_leaves_the_circle {t : ℝ} (ht : t ≠ 0) :
    sinh t ^ 2 + cosh t ^ 2 ≠ 1 := by
  intro h
  have hid : cosh t ^ 2 - sinh t ^ 2 = 1 := cosh_sq_sub_sinh_sq t
  have htwo : 2 * sinh t ^ 2 = 0 := by
    nlinarith [h, hid]
  have hsin : sinh t = 0 := by
    have hsq : sinh t ^ 2 = 0 := by linarith
    exact sq_eq_zero_iff.mp hsq
  exact ht (sinh_eq_zero.mp hsin)

theorem collinear_composition (x y : ℝ) :
    tanh (x + y) = (tanh x + tanh y) / (1 + tanh x * tanh y) ∧
      (tanh (x + y) = tanh x + tanh y ↔ x = 0 ∨ y = 0 ∨ x = -y) ∧
      mu_std (sinh (x + y)) = tanh (x + y) :=
  ⟨tanh_add x y, composition_eq_sum_iff x y, response_of_celerity (x + y)⟩

theorem circle_latitude_is_not_a_rotation :
    tanh (thermalRapidity + thermalRapidity) ≠ tanh thermalRapidity ∧
      tanh (thermalRapidity + thermalRapidity) ≠
        tanh thermalRapidity + tanh thermalRapidity ∧
      sinh thermalRapidity ^ 2 + cosh thermalRapidity ^ 2 ≠ 1 :=
  ⟨circle_not_idempotent, circle_composition_ne_galilean_sum,
    hyperbolic_pair_leaves_the_circle thermalRapidity_ne_zero⟩

end

end ResNova.PoincareAddition

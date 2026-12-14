import Mathlib.Analysis.InnerProductSpace.PiL2
import AQUALWeakForm

/-!
# AQUAL flux additivity defect

The flux in `AQUALWeakForm` is `J(v) = mu_std (‖v‖ / a0) • v`. Its magnitude is
`‖v‖ · mu_std (‖v‖ / a0)` by `norm_aqualFlux`, which is the derivative of the kinetic
density. This module records the obstruction already computed by
`audits/2026-12-13/free_fall_projector.py`: that flux does not add.

At two collinear accelerations of length `a0`, the scalar response
`r(g) = mu_std(g / a0) · g` satisfies

`r(2 a0) - 2 r(a0) = (4 / √5 - √2) a0`.

The same quantity is the norm of `J(g + g) - (J(g) + J(g))`. The bare acceleration
adds: `(g1 + g2) - g1 - g2 = 0`. One function of the total acceleration therefore
cannot delete a constant piece and remain this flux.

What is not here: a new `μ`, a galaxy refit, deletion of a constant host after the
flux has been applied, existence of a weak solution, boundary terms, units, the live
covariant variation, or the quasistatic equation in the free-fall frame.
-/

namespace MasterEquation.AQUAL

open Real ResNova.MuStdUniqueness

/-- Scalar AQUAL response `r(g) = mu_std(g / a0) · g` on an acceleration magnitude. -/
noncomputable def aqualResponse (a0 g : ℝ) : ℝ :=
  mu_std (g / a0) * g

theorem mu_std_one : mu_std (1 : ℝ) = 1 / sqrt 2 := by
  unfold mu_std
  have h : (1 : ℝ) + (1 : ℝ) ^ 2 = 2 := by norm_num
  rw [h]

theorem mu_std_two : mu_std (2 : ℝ) = 2 / sqrt 5 := by
  unfold mu_std
  have h : (1 : ℝ) + (2 : ℝ) ^ 2 = 5 := by norm_num
  rw [h]

/-- `4/√5` is strictly larger than `√2`, so the equal-scale defect is positive. -/
theorem four_div_sqrt_five_gt_sqrt_two : sqrt 2 < 4 / sqrt 5 := by
  have h5nonneg : (0 : ℝ) ≤ 5 := by norm_num
  have h2nonneg : (0 : ℝ) ≤ 2 := by norm_num
  have hsq : (sqrt 2) ^ 2 < (4 / sqrt 5) ^ 2 := by
    rw [sq_sqrt h2nonneg, div_pow, sq_sqrt h5nonneg]
    norm_num
  have hpos : 0 ≤ 4 / sqrt 5 := div_nonneg (by norm_num) (sqrt_nonneg _)
  have habs := (sq_lt_sq).mp hsq
  rwa [abs_of_nonneg (sqrt_nonneg _), abs_of_nonneg hpos] at habs

/-- The bare acceleration adds. This is the control next to the flux defect. -/
theorem acceleration_response_additive (g1 g2 : ℝ) :
    (g1 + g2) - g1 - g2 = 0 := by
  ring

/-- Exact defect of the scalar response at two accelerations equal to the scale. -/
theorem aqualResponse_equal_scale_defect {a0 : ℝ} (ha : 0 < a0) :
    aqualResponse a0 (a0 + a0) - aqualResponse a0 a0 - aqualResponse a0 a0 =
      (4 / sqrt 5 - sqrt 2) * a0 := by
  unfold aqualResponse
  have hdiv : a0 / a0 = (1 : ℝ) := div_self ha.ne'
  have hsum : (a0 + a0) / a0 = (2 : ℝ) := by
    rw [← two_mul]
    field_simp
  rw [hdiv, hsum, mu_std_one, mu_std_two]
  have hsqrt : (2 : ℝ) / sqrt 2 = sqrt 2 := by
    have h2 : 0 < sqrt 2 := sqrt_pos.2 (by norm_num)
    field_simp
    rw [sq_sqrt (by norm_num)]
  calc
    (2 / sqrt 5) * (a0 + a0) - (1 / sqrt 2) * a0 - (1 / sqrt 2) * a0
        = (2 / sqrt 5) * (2 * a0) - (2 / sqrt 2) * a0 := by ring
    _ = (4 / sqrt 5) * a0 - sqrt 2 * a0 := by rw [hsqrt]; ring
    _ = (4 / sqrt 5 - sqrt 2) * a0 := by ring

theorem aqualResponse_not_additive {a0 : ℝ} (ha : 0 < a0) :
    aqualResponse a0 (a0 + a0) ≠ aqualResponse a0 a0 + aqualResponse a0 a0 := by
  intro h
  have hzero : aqualResponse a0 (a0 + a0) - aqualResponse a0 a0 - aqualResponse a0 a0 = 0 := by
    rw [h]
    ring
  have hd := aqualResponse_equal_scale_defect ha
  rw [hzero] at hd
  have hpos : 0 < (4 / sqrt 5 - sqrt 2) * a0 :=
    mul_pos (sub_pos.2 four_div_sqrt_five_gt_sqrt_two) ha
  exact hpos.ne' hd.symm

/-- The proved flux magnitude is the scalar response of the gradient magnitude. -/
theorem aqualFlux_norm_eq_response {n : ℕ} {a0 : ℝ} (ha : 0 < a0)
    (v : Point n → Point n) (x : Point n) :
    ‖aqualFlux a0 v x‖ = aqualResponse a0 ‖v x‖ := by
  rw [norm_aqualFlux ha, aqualResponse, mul_comm]

theorem euclidean_single_one_norm {n : ℕ} (i : Fin n) :
    ‖(EuclideanSpace.single i (1 : ℝ) : Point n)‖ = 1 := by
  rw [PiLp.norm_single, Real.norm_eq_abs, abs_one]

/-- Two collinear fluxes of length `a0` miss `J` of their sum by the scalar defect. -/
theorem aqualFlux_collinear_defect {n : ℕ} {a0 : ℝ} (ha : 0 < a0) (u : Point n)
    (hu : ‖u‖ = 1) (x : Point n) :
    ‖aqualFlux a0 (fun _ => (a0 • u) + (a0 • u)) x -
        (aqualFlux a0 (fun _ => a0 • u) x + aqualFlux a0 (fun _ => a0 • u) x)‖ =
      (4 / sqrt 5 - sqrt 2) * a0 := by
  have hg : ‖a0 • u‖ = a0 := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos ha, hu, mul_one]
  have hsumvec : (a0 • u) + (a0 • u) = (a0 + a0) • u := by
    rw [add_smul]
  have hsumNorm : ‖(a0 • u) + (a0 • u)‖ = a0 + a0 := by
    rw [hsumvec, norm_smul, Real.norm_eq_abs, abs_of_pos (add_pos ha ha), hu, mul_one]
  have hdiv1 : ‖a0 • u‖ / a0 = (1 : ℝ) := by
    rw [hg, div_self ha.ne']
  have hdiv2 : ‖(a0 • u) + (a0 • u)‖ / a0 = (2 : ℝ) := by
    rw [hsumNorm, ← two_mul]
    field_simp
  have hJg : aqualFlux a0 (fun _ => a0 • u) x = (1 / sqrt 2) • (a0 • u) := by
    unfold aqualFlux
    rw [hdiv1, mu_std_one]
  have hJsum : aqualFlux a0 (fun _ => (a0 • u) + (a0 • u)) x =
      (2 / sqrt 5) • ((a0 • u) + (a0 • u)) := by
    unfold aqualFlux
    rw [hdiv2, mu_std_two]
  have hcoef : (2 : ℝ) / sqrt 2 = sqrt 2 := by
    have h2 : 0 < sqrt 2 := sqrt_pos.2 (by norm_num)
    field_simp
    rw [sq_sqrt (by norm_num)]
  have hsumFlux : aqualFlux a0 (fun _ => a0 • u) x + aqualFlux a0 (fun _ => a0 • u) x =
      (sqrt 2 * a0) • u := by
    have halg : (2 : ℝ) * ((1 / sqrt 2) * a0) = sqrt 2 * a0 := by
      calc
        (2 : ℝ) * ((1 / sqrt 2) * a0) = (2 / sqrt 2) * a0 := by ring
        _ = sqrt 2 * a0 := by rw [hcoef]
    rw [hJg]
    have hsm : (1 / sqrt 2) • (a0 • u) = ((1 / sqrt 2) * a0) • u := by
      rw [smul_smul]
    rw [hsm, ← two_smul ℝ, smul_smul, halg]
  have hbig : aqualFlux a0 (fun _ => (a0 • u) + (a0 • u)) x = ((4 / sqrt 5) * a0) • u := by
    rw [hJsum, hsumvec, smul_smul]
    have halg : (2 / sqrt 5) * (a0 + a0) = (4 / sqrt 5) * a0 := by ring
    rw [halg]
  have hdiff :
      aqualFlux a0 (fun _ => (a0 • u) + (a0 • u)) x -
          (aqualFlux a0 (fun _ => a0 • u) x + aqualFlux a0 (fun _ => a0 • u) x) =
        ((4 / sqrt 5 - sqrt 2) * a0) • u := by
    rw [hbig, hsumFlux]
    have hsub : ((4 / sqrt 5) * a0) • u - (sqrt 2 * a0) • u =
        (((4 / sqrt 5) * a0) - sqrt 2 * a0) • u := by
      rw [← sub_smul]
    rw [hsub]
    congr 1
    ring
  rw [hdiff, norm_smul, Real.norm_eq_abs, hu, mul_one]
  have hpos : 0 ≤ (4 / sqrt 5 - sqrt 2) * a0 :=
    mul_nonneg (sub_nonneg.2 four_div_sqrt_five_gt_sqrt_two.le) ha.le
  rw [abs_of_nonneg hpos]

/-- In every positive dimension the flux of two collinear scale-length vectors does not add. -/
theorem aqualFlux_not_additive {n : ℕ} (hn : 0 < n) {a0 : ℝ} (ha : 0 < a0) (x : Point n) :
    ∃ g : Point n, ‖g‖ = a0 ∧
      aqualFlux a0 (fun _ => g + g) x ≠
        aqualFlux a0 (fun _ => g) x + aqualFlux a0 (fun _ => g) x := by
  let i : Fin n := ⟨0, hn⟩
  let u : Point n := EuclideanSpace.single i (1 : ℝ)
  have hu : ‖u‖ = 1 := euclidean_single_one_norm i
  refine ⟨a0 • u, ?_, ?_⟩
  · rw [norm_smul, Real.norm_eq_abs, abs_of_pos ha, hu, mul_one]
  · intro h
    have hd := aqualFlux_collinear_defect ha u hu x
    have hzero : aqualFlux a0 (fun _ => (a0 • u) + (a0 • u)) x -
        (aqualFlux a0 (fun _ => a0 • u) x + aqualFlux a0 (fun _ => a0 • u) x) = 0 := by
      rw [h]
      abel
    rw [hzero, norm_zero] at hd
    have hpos : 0 < (4 / sqrt 5 - sqrt 2) * a0 :=
      mul_pos (sub_pos.2 four_div_sqrt_five_gt_sqrt_two) ha
    exact hpos.ne' hd.symm

#print axioms MasterEquation.AQUAL.mu_std_one
#print axioms MasterEquation.AQUAL.mu_std_two
#print axioms MasterEquation.AQUAL.four_div_sqrt_five_gt_sqrt_two
#print axioms MasterEquation.AQUAL.acceleration_response_additive
#print axioms MasterEquation.AQUAL.aqualResponse_equal_scale_defect
#print axioms MasterEquation.AQUAL.aqualResponse_not_additive
#print axioms MasterEquation.AQUAL.aqualFlux_norm_eq_response
#print axioms MasterEquation.AQUAL.euclidean_single_one_norm
#print axioms MasterEquation.AQUAL.aqualFlux_collinear_defect
#print axioms MasterEquation.AQUAL.aqualFlux_not_additive

end MasterEquation.AQUAL

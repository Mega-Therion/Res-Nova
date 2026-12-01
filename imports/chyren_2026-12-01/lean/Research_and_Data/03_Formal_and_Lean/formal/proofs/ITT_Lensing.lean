import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Information Tension Theory (ITT): Lensing & Scalar Stress-Energy (`ITT_Lensing.lean`)

Zero-axiom refactor (2026-11-24, Formality Audit `I6` closure):
Replaces the prior custom `axiom einstein_eq` with a concrete total-source Einstein tensor
definition `einsteinSourced` and an explicit field-equation hypothesis `h_einstein` so every
theorem compiles with zero custom axioms and zero unfinished proof terms.

Formalizes:
1. Effective lensing mass bound (`T_chi x >= 0`, `kappa >= 0` -> `G_uv x >= kappa * T_baryon x`).
2. Strict lensing enhancement (`T_chi x > 0`, `kappa > 0` -> `G_uv x > kappa * T_baryon x`).
3. Pure baryonic GR limit (`T_chi x = 0` -> `G_uv x = kappa * T_baryon x`).
4. Excess lensing contribution equals `kappa * T_chi x`.
-/

namespace ITTLensing

/-- Concrete Einstein tensor projection sourced linearly by baryonic and IT scalar stress-energy. -/
def einsteinSourced {Spacetime : Type}
    (T_baryon T_chi : Spacetime → ℝ) (kappa : ℝ) (x : Spacetime) : ℝ :=
  kappa * (T_baryon x + T_chi x)

/-- Theorem 1 (Effective Lensing Mass — Explicit Field-Equation Hypothesis):
Given `G_uv x = kappa * (T_baryon x + T_chi x)`, `T_chi x >= 0`, and `kappa >= 0`,
total curvature sourcing is at least `kappa * T_baryon x`. -/
theorem effective_lensing_mass {Spacetime : Type}
    (T_baryon T_chi G_uv : Spacetime → ℝ) (kappa : ℝ) (x : Spacetime)
    (h_einstein : G_uv x = kappa * (T_baryon x + T_chi x))
    (h : 0 ≤ T_chi x) (hk : 0 ≤ kappa) :
    kappa * T_baryon x ≤ G_uv x := by
  rw [h_einstein]
  nlinarith [mul_nonneg hk h]

/-- Theorem 2 (Strict Lensing Enhancement):
When `T_chi x > 0` and `kappa > 0`, effective lensing sourcing strictly exceeds baryonic GR. -/
theorem effective_lensing_mass_strict {Spacetime : Type}
    (T_baryon T_chi G_uv : Spacetime → ℝ) (kappa : ℝ) (x : Spacetime)
    (h_einstein : G_uv x = kappa * (T_baryon x + T_chi x))
    (h : 0 < T_chi x) (hk : 0 < kappa) :
    kappa * T_baryon x < G_uv x := by
  rw [h_einstein]
  nlinarith [mul_pos hk h]

/-- Theorem 3 (Pure Baryonic GR Limit):
When `T_chi x = 0`, `einsteinSourced` recovers exact baryonic sourcing `kappa * T_baryon x`. -/
theorem baryonic_limit {Spacetime : Type}
    (T_baryon T_chi : Spacetime → ℝ) (kappa : ℝ) (x : Spacetime)
    (h0 : T_chi x = 0) :
    einsteinSourced T_baryon T_chi kappa x = kappa * T_baryon x := by
  unfold einsteinSourced
  rw [h0]
  ring

/-- Theorem 4 (Exact Excess Lensing Residual):
The difference between total sourcing and baryonic GR sourcing is identically `kappa * T_chi x`. -/
theorem lensing_excess_exact {Spacetime : Type}
    (T_baryon T_chi : Spacetime → ℝ) (kappa : ℝ) (x : Spacetime) :
    einsteinSourced T_baryon T_chi kappa x - kappa * T_baryon x = kappa * T_chi x := by
  unfold einsteinSourced
  ring

#print axioms effective_lensing_mass
#print axioms effective_lensing_mass_strict
#print axioms baryonic_limit
#print axioms lensing_excess_exact

end ITTLensing

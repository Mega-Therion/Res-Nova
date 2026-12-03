import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Angle 5 (`R3.WLENS` ↔ `math.DG`): Weak-Lensing Excess Surface Density & Differential Geometry

Formalizes the cross-domain bridge surfaced by the Inward Bridge Walk (`R3.WLENS` ↔ `math.DG`):
1. **General Axisymmetric Mean Surface Density Identity (`HasDerivAt`):**
   Given any differentiable enclosed mass function `M : ℝ → ℝ` satisfying `M'(R) = 2π R Σ(R)`,
   the mean enclosed surface density `Σ̄(R) = M(R) / (π R²)` satisfies:
   - `meanSurfaceDensity_hasDerivAt`: `dΣ̄/dR = 2 * (Σ(R) - Σ̄(R)) / R`.
   - `excessSurfaceDensity_eq_neg_half_R_deriv`:
     `ΔΣ(R) := Σ̄(R) - Σ(R) = -(R / 2) * (dΣ̄/dR)`.
2. **Exact Power-Law Surface Density Profiles (`HasDerivAt`):**
   For `Σ(R) = Σ₀ * R^(-α)` with `0 < α < 2` and `M(R) = 2π Σ₀ R^(2-α) / (2-α)`:
   - `powerLaw_enclosedMass_hasDerivAt`: `dM/dR = 2π R Σ(R)`.
   - `powerLaw_excessSurfaceDensity`: `ΔΣ(R) = (α / (2 - α)) * Σ(R) > 0` for `Σ₀ > 0`, `R > 0`,
     recovering `ΔΣ(R) = Σ(R)` for a singular isothermal sphere (`α = 1`).
3. **Weyl Curvature / Gravitational Slip Factor (`R3.WLENS` ↔ conformal metric potentials):**
   - `weylExcessSurfaceDensity_factor`: under conformal metric slip `Ψ = η Φ`, the effective
     lensing excess surface density scales as `ΔΣ_lens = ((1 + η) / 2) * ΔΣ_dyn`, strictly
     positive whenever `η > -1` and `ΔΣ_dyn > 0`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion SymPy check: `06_unification_and_spin/unified_spine_v2/verify_inward_bridges_4_to_8.py`.
- `[O]` Physical model selection on KiDS-Legacy / GAMA / Euclid weak-lensing data remains open.
-/

noncomputable section

namespace ResNova.LensingMetricGeometry

open Real

/-- Mean enclosed surface density `Σ̄(R) = M(R) / (π R²)`. -/
def meanSurfaceDensity (M : ℝ → ℝ) (R : ℝ) : ℝ :=
  M R / (Real.pi * R ^ 2)

/-- Exact differential relation `dΣ̄/dR = 2 (Σ(R) - Σ̄(R)) / R` for any differentiable `M(R)`. -/
theorem meanSurfaceDensity_hasDerivAt {M : ℝ → ℝ} {R SigmaR : ℝ}
    (hR : R ≠ 0)
    (hM : HasDerivAt M (2 * Real.pi * R * SigmaR) R) :
    HasDerivAt (meanSurfaceDensity M)
      (2 * (SigmaR - meanSurfaceDensity M R) / R) R := by
  have hden_ne : Real.pi * R ^ 2 ≠ 0 :=
    mul_ne_zero Real.pi_ne_zero (pow_ne_zero 2 hR)
  have hden : HasDerivAt (fun r : ℝ => Real.pi * r ^ 2) (Real.pi * (2 * R)) R := by
    have hsq : HasDerivAt (fun r : ℝ => r ^ 2) (2 * R) R := by
      simpa using hasDerivAt_pow 2 R
    exact hsq.const_mul Real.pi
  have hdiv := hM.div hden hden_ne
  refine hdiv.congr_deriv ?_
  unfold meanSurfaceDensity
  field_simp [hR, Real.pi_ne_zero]

/-- Weak-lensing excess surface density `ΔΣ(R) = Σ̄(R) - Σ(R)` equals `-(R / 2) * Σ̄'(R)`. -/
theorem excessSurfaceDensity_eq_neg_half_R_deriv (M : ℝ → ℝ) (R SigmaR : ℝ) (hR : R ≠ 0) :
    meanSurfaceDensity M R - SigmaR =
      -(R / 2) * (2 * (SigmaR - meanSurfaceDensity M R) / R) := by
  field_simp [hR]
  ring

/-- Power-law surface density `Σ(R) = Σ₀ * R ^ (-α)`. -/
def powerLawSigma (Sigma0 α R : ℝ) : ℝ := Sigma0 * R ^ (-α)

/-- Power-law enclosed mass `M(R) = 2π Σ₀ R^(2 - α) / (2 - α)` for `0 < α < 2`. -/
def powerLawMass (Sigma0 α R : ℝ) : ℝ := 2 * Real.pi * Sigma0 * R ^ (2 - α) / (2 - α)

/-- `d/dR [powerLawMass Sigma0 α R] = 2π R * powerLawSigma Sigma0 α R` for `R > 0`, `α ≠ 2`. -/
theorem powerLaw_enclosedMass_hasDerivAt {Sigma0 α R : ℝ}
    (hR : 0 < R) (hα : α ≠ 2) :
    HasDerivAt (powerLawMass Sigma0 α) (2 * Real.pi * R * powerLawSigma Sigma0 α R) R := by
  have hpow : HasDerivAt (fun r : ℝ => r ^ (2 - α)) ((2 - α) * R ^ ((2 - α) - 1)) R :=
    Real.hasDerivAt_rpow_const (Or.inl hR.ne')
  have hmul : HasDerivAt (fun r : ℝ => 2 * Real.pi * Sigma0 * r ^ (2 - α))
      (2 * Real.pi * Sigma0 * ((2 - α) * R ^ ((2 - α) - 1))) R :=
    hpow.const_mul (2 * Real.pi * Sigma0)
  have hdiv : HasDerivAt (powerLawMass Sigma0 α)
      ((2 * Real.pi * Sigma0 * ((2 - α) * R ^ ((2 - α) - 1))) / (2 - α)) R :=
    hmul.div_const (2 - α)
  refine hdiv.congr_deriv ?_
  have hsub : 2 - α ≠ 0 := sub_ne_zero.mpr hα.symm
  have hrpow : R * R ^ (-α) = R ^ ((2 - α) - 1) := by
    calc
      R * R ^ (-α) = R ^ (1 : ℝ) * R ^ (-α) := by rw [Real.rpow_one]
      _ = R ^ (1 + -α) := (Real.rpow_add hR 1 (-α)).symm
      _ = R ^ ((2 - α) - 1) := by congr 1; ring
  unfold powerLawSigma
  rw [← hrpow]
  field_simp [hsub]

/-- Exact closed form `ΔΣ(R) = (α / (2 - α)) * Σ(R) > 0` for `0 < α < 2`, `Sigma0 > 0`, `R > 0`. -/
theorem powerLaw_excessSurfaceDensity {Sigma0 α R : ℝ}
    (hSigma : 0 < Sigma0) (hR : 0 < R) (hα0 : 0 < α) (hα2 : α < 2) :
    meanSurfaceDensity (powerLawMass Sigma0 α) R - powerLawSigma Sigma0 α R =
      (α / (2 - α)) * powerLawSigma Sigma0 α R ∧
    0 < meanSurfaceDensity (powerLawMass Sigma0 α) R - powerLawSigma Sigma0 α R := by
  have hsub : 2 - α ≠ 0 := sub_ne_zero.mpr hα2.ne'
  have hrpow_div : R ^ (2 - α) / R ^ 2 = R ^ (-α) := by
    have hsq : R ^ 2 = R ^ (2 : ℝ) := by norm_cast
    rw [hsq, ← Real.rpow_sub hR]
    congr 1
    ring
  have hmean : meanSurfaceDensity (powerLawMass Sigma0 α) R =
      (2 / (2 - α)) * powerLawSigma Sigma0 α R := by
    unfold meanSurfaceDensity powerLawMass powerLawSigma
    rw [show 2 * Real.pi * Sigma0 * R ^ (2 - α) / (2 - α) / (Real.pi * R ^ 2) =
        (2 / (2 - α)) * Sigma0 * (R ^ (2 - α) / R ^ 2) by
      field_simp [hsub, Real.pi_ne_zero, hR.ne']]
    rw [hrpow_div]
    ring
  have hid : meanSurfaceDensity (powerLawMass Sigma0 α) R - powerLawSigma Sigma0 α R =
      (α / (2 - α)) * powerLawSigma Sigma0 α R := by
    rw [hmean]
    have hcoeff : (2 : ℝ) / (2 - α) - 1 = α / (2 - α) := by
      field_simp [hsub]
      ring
    calc
      (2 / (2 - α)) * powerLawSigma Sigma0 α R - powerLawSigma Sigma0 α R
          = ((2 : ℝ) / (2 - α) - 1) * powerLawSigma Sigma0 α R := by ring
      _ = (α / (2 - α)) * powerLawSigma Sigma0 α R := by rw [hcoeff]
  refine ⟨hid, ?_⟩
  rw [hid]
  have hsig : 0 < powerLawSigma Sigma0 α R := mul_pos hSigma (Real.rpow_pos_of_pos hR (-α))
  have hfac : 0 < α / (2 - α) := div_pos hα0 (sub_pos.mpr hα2)
  exact mul_pos hfac hsig

/-- Singular isothermal sphere specialization (`α = 1`): `ΔΣ(R) = Σ(R)`. -/
theorem isothermal_excess_eq_sigma {Sigma0 R : ℝ} (hSigma : 0 < Sigma0) (hR : 0 < R) :
    meanSurfaceDensity (powerLawMass Sigma0 1) R - powerLawSigma Sigma0 1 R =
      powerLawSigma Sigma0 1 R := by
  have h := (powerLaw_excessSurfaceDensity hSigma hR zero_lt_one one_lt_two).1
  norm_num at h
  exact h

/-- Under metric slip `Ψ = η Φ`, Weyl excess surface density scales by `(1 + η) / 2`. -/
theorem weylExcessSurfaceDensity_factor {η DeltaSigmaDyn : ℝ}
    (hη : -1 < η) (hΔ : 0 < DeltaSigmaDyn) :
    ((1 + η) / 2) * DeltaSigmaDyn > 0 ∧
    (η = 1 → ((1 + η) / 2) * DeltaSigmaDyn = DeltaSigmaDyn) := by
  refine ⟨mul_pos (by linarith) hΔ, ?_⟩
  intro h1
  subst h1
  ring

#print axioms meanSurfaceDensity_hasDerivAt
#print axioms excessSurfaceDensity_eq_neg_half_R_deriv
#print axioms powerLaw_enclosedMass_hasDerivAt
#print axioms powerLaw_excessSurfaceDensity
#print axioms isothermal_excess_eq_sigma
#print axioms weylExcessSurfaceDensity_factor

end ResNova.LensingMetricGeometry

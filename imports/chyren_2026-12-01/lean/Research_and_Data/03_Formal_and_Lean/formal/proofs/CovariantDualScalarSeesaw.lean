import Mathlib.Data.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# Covariant Dual-Scalar Seesaw: arithmetic consistency of the stated mass formulas

Scope (anti-vacuity statement, 2026-10-13; audits BLK-142 and BLK-151).
This file does not derive the seesaw. The two "eigenvalues" and the "Hessian
determinant" below are definitions (`m_Phi_sq`, `m_phi_sq`, `hessian_det`); no
potential and no Hessian matrix appear. What is machine-checked: products of
positive reals are positive, and `m_phi_sq p = M_pl * hbar * H_0` holds by
unfolding the definition of `m_phi_sq`. The light scale goes in by definition;
it does not come out of anything.

Tier: [P] for those real-number identities only. The potential, the coupling
g = ħ H₀ and the light scale as physics are [O].

This file is not in the `Proofs` roots of `formal/lakefile.lean`, so `lake build`
does not compile it.
-/

namespace CovariantDualScalarSeesaw

/-- Structure representing the physical parameters of the dual-scalar model. -/
structure SeesawParameters where
  M_pl : ℝ        -- Reduced Planck mass
  hbar : ℝ        -- Reduced Planck constant
  H_0 : ℝ         -- Hubble expansion parameter
  lambda_Phi : ℝ  -- Heavy dilaton quartic self-coupling
  lambda_phi : ℝ  -- Light scalar quartic self-coupling
  hM : 0 < M_pl
  hhbar : 0 < hbar
  hH : 0 < H_0
  hlam_Phi : 0 < lambda_Phi
  hlam_phi : 0 < lambda_phi

/-- The trilinear horizon coupling g = ħ * H₀. -/
def g (p : SeesawParameters) : ℝ := p.hbar * p.H_0

/-- Theorem 1: Positivity of the trilinear coupling. -/
theorem trilinear_coupling_pos (p : SeesawParameters) : 0 < g p := by
  dsimp [g]
  exact mul_pos p.hhbar p.hH

/-- The heavy mass eigenvalue m_Phi^2 = 2 * M_pl^2 * lambda_Phi. -/
def m_Phi_sq (p : SeesawParameters) : ℝ := 2 * (p.M_pl ^ 2) * p.lambda_Phi

/-- The light mass eigenvalue m_phi^2 = M_pl * (ħ * H₀). -/
def m_phi_sq (p : SeesawParameters) : ℝ := p.M_pl * (g p)

/-- Theorem 2a: Heavy eigenvalue is strictly positive (stable Planckian minimum). -/
theorem heavy_eigenvalue_pos (p : SeesawParameters) : 0 < m_Phi_sq p := by
  dsimp [m_Phi_sq]
  have hM2 : 0 < p.M_pl ^ 2 := sq_pos_of_ne_zero (ne_of_gt p.hM)
  have h2M2 : 0 < (2 : ℝ) * (p.M_pl ^ 2) := mul_pos (by norm_num) hM2
  exact mul_pos h2M2 p.hlam_Phi

/-- Theorem 2b: Light eigenvalue is strictly positive (stable cosmological minimum). -/
theorem light_eigenvalue_pos (p : SeesawParameters) : 0 < m_phi_sq p := by
  dsimp [m_phi_sq]
  exact mul_pos p.hM (trilinear_coupling_pos p)

/-- The Hessian matrix determinant at the vacuum: det(H) = m_Phi^2 * m_phi^2. -/
def hessian_det (p : SeesawParameters) : ℝ := (m_Phi_sq p) * (m_phi_sq p)

/-- Theorem 3: The Hessian determinant is strictly positive (vacuum stability). -/
theorem hessian_strictly_positive_definite (p : SeesawParameters) : 0 < hessian_det p := by
  dsimp [hessian_det]
  exact mul_pos (heavy_eigenvalue_pos p) (light_eigenvalue_pos p)

/-- Theorem 4: Exact algebraic formulation of the light mass-squared scale:
    m_phi^2 = M_pl * ħ * H₀. -/
theorem light_mass_sq_exact (p : SeesawParameters) :
    m_phi_sq p = p.M_pl * p.hbar * p.H_0 := by
  dsimp [m_phi_sq, g]
  ring

end CovariantDualScalarSeesaw

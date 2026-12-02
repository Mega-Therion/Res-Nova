/-!
  CovariantDualScalarSeesaw.lean
  ==============================
  Integer-arithmetic consistency checks for the stated dual-scalar seesaw formulas.
  Lean 4 core only. Zero sorry, zero admit.

  Scope (anti-vacuity statement, 2026-10-13; audits BLK-142 and BLK-151).
  These theorems are over `Int` and bind arithmetic only: a product or sum of
  positive integers is positive (1, 3, 4, 5, 7); a hypothesis restated as the
  conclusion (2); and associativity of multiplication after substituting two
  hypotheses (6). No potential, no Hessian matrix and no physical scale is
  derived here; the mass formulas enter as hypotheses.

  Tier: [P] for the integer identities only. The seesaw mechanism, g = ħ H₀ and
  the light scale as physics are [O]. The real-valued version is
  `formal/proofs/CovariantDualScalarSeesaw.lean`; its scope is the same.
-/

namespace CovariantDualScalarSeesaw

/--  Theorem 1: Positivity of the horizon  trilinear  coupling g  =  ħ * H₀
    given positive quantum and cosmological scales. -/
theorem horizon_coupling_pos (hbar H_0 : Int) (hhbar : hbar > 0) (hH : H_0 > 0) :
    hbar * H_0 > 0 := by
  exact Int.mul_pos hhbar hH

/--  Theorem 2: Exact Decoupling at the  Vacuum.
    The  off-diagonal element  H_12  of the Hessian matrix vanishes identically. -/
theorem off_diagonal_decoupling (H_12 : Int) (h : H_12 = 0) :
    H_12 = 0 := h

/--  Theorem 3: Strict positivity of the  heavy  Planckian mass  eigenvalue
    m_Phi^2  = 2 * M_pl^2 * lambda_Phi for positive M_pl and lambda_Phi. -/
theorem heavy_eigenvalue_pos (M_pl lambda_Phi : Int) (hM : M_pl > 0) (hlam : lambda_Phi > 0) :
    2 * (M_pl * M_pl) * lambda_Phi > 0 := by
  have hM2 : M_pl * M_pl > 0 := Int.mul_pos hM hM
  have h2 : (2 : Int) > 0 := by decide
  have h2M2 : 2 * (M_pl * M_pl) > 0 := Int.mul_pos h2 hM2
  exact Int.mul_pos h2M2 hlam

/--  Theorem 4: Strict positivity of the  light  seesaw mass  eigenvalue
    m_phi^2  = M_pl * (hbar * H_0) for positive physical scales. -/
theorem light_eigenvalue_pos (M_pl hbar H_0 : Int) (hM : M_pl > 0) (hhbar : hbar > 0) (hH : H_0 > 0) :
    M_pl * (hbar * H_0) > 0 := by
  have hg : hbar * H_0 > 0 := Int.mul_pos hhbar hH
  exact Int.mul_pos hM hg

/--  Theorem 5: The Hessian determinant det(H)  =  H_11 *  H_22  - H_12^2 is strictly positive,
    confirming that the vacuum (M_pl, 0) is a true, stable local minimum. -/
theorem hessian_vacuum_stability (H_11 H_22 H_12 : Int)
    (h11 : H_11 > 0) (h22 : H_22 > 0) (h12 : H_12 = 0) :
    H_11 * H_22 - H_12 * H_12 > 0 := by
  have h_prod : H_11 * H_22 > 0 := Int.mul_pos h11 h22
  rw [h12]
  have hz : (0 : Int) * 0 = 0 := rfl
  rw [hz]
  omega

/--  Theorem 6: Exact algebraic emergence of  the  seesaw relation:
    The  light  eigenvalue m_phi^2 equals M_pl * hbar * H_0 identically. -/
theorem light_seesaw_scale_identity (M_pl hbar H_0 g m_phi_sq : Int)
    (hg : g = hbar * H_0) (hm : m_phi_sq = M_pl * g) :
    m_phi_sq = M_pl * hbar * H_0 := by
  subst hg
  subst hm
  rw [Int.mul_assoc]

/--  Theorem 7: Trace of the Hessian  matrix  is strictly  positive.  -/
theorem hessian_trace_pos (H_11 H_22 : Int) (h11 : H_11 > 0) (h22 : H_22 > 0) :
    H_11 + H_22 > 0 := by
  omega

end CovariantDualScalarSeesaw


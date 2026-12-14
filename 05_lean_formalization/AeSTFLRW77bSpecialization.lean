import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T25.1 — FLRW (77b) specialization `[D]`

BSZ (77b): `Π̇^{ij} ≈ -N Acal_(q_ij) - 2Π^{k(j} D_k N^{i)} + D_k(N^k Π^{ij})
          + (√q/(16πG̃))(D^i D^j N - q^{ij} D² N)`.

On FLRW with vanishing shift (`N^i=0`) and constant lapse (Hessian=0),
the RHS collapses to `-N · Acal_(q_ij)`. Using the T24 GR-kernel sector
as the curvature response (AeST ornaments set to zero):
`Π̇ ≈ -N · Acal_GR`.

**Physical ontology (R14):** Isotropic vacuum metric-momentum evolution
on an FLRW slice with AeST vector stress off — the GR force term only.
¬term-by-term vs pinned D7. ¬live Ricci.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTFLRW77bSpecialization

def Acal_GR (pref R_ij R q Lambda : ℝ) : ℝ :=
  pref * (R_ij - (1 / 2) * R * q + Lambda * q)

/-- (77b) RHS under N^i=0 and Hessian=0. -/
def Pi_dot_77b_simplified (N Acal : ℝ) : ℝ := -N * Acal

theorem flrw_rhs_is_minus_N_Acal_GR
    (N pref R_ij R q Lambda : ℝ) :
    Pi_dot_77b_simplified N (Acal_GR pref R_ij R q Lambda) =
      -N * Acal_GR pref R_ij R q Lambda := rfl

/-- FLRW plug-in `R_ij=(R/3)q`. -/
theorem flrw_plug (N pref R q Lambda : ℝ) :
    Pi_dot_77b_simplified N (Acal_GR pref ((R / 3) * q) R q Lambda) =
      -N * pref * ((R / 3 - R / 2 + Lambda) * q) := by
  unfold Pi_dot_77b_simplified Acal_GR
  ring

/-- Vacuum FLRW with `Λ=0` and `R=0` ⇒ freeze. -/
theorem vacuum_flat_freezes (N pref q : ℝ) :
    Pi_dot_77b_simplified N (Acal_GR pref 0 0 q 0) = 0 := by
  unfold Pi_dot_77b_simplified Acal_GR
  ring

def vs_pinned_D7_complete : Prop := False
theorem no_vs_pinned : ¬ vs_pinned_D7_complete := fun h => nomatch h

theorem t251_ledger :
    (∀ N pref q, Pi_dot_77b_simplified N (Acal_GR pref 0 0 q 0) = 0) ∧
    ¬ vs_pinned_D7_complete :=
  ⟨vacuum_flat_freezes, no_vs_pinned⟩

end ResNova.AeSTFLRW77bSpecialization

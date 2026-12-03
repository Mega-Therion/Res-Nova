/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/formal_proofs/Threshold.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (2/2 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Angle
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Geometry.Euclidean.Angle.Unoriented.Basic

namespace YettParadigm.Threshold

def is_sovereign_aligned {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  (v w : V) : Prop :=
  inner (𝕜 := ℝ) v w ≥ (1 : ℝ) / Real.sqrt 2 * (norm v * norm w)

theorem sovereign_alignment_angle_bound
  {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  (v w : V) (hv : v ≠ 0) (hw : w ≠ 0) :
  is_sovereign_aligned v w ↔ 
  Real.cos (InnerProductGeometry.angle v w) ≥ Real.cos (Real.pi / 4) := by
  unfold is_sovereign_aligned
  rw [InnerProductGeometry.cos_angle v w]
  have hnorm : 0 < ‖v‖ * ‖w‖ := mul_pos (norm_pos_iff.mpr hv) (norm_pos_iff.mpr hw)
  have h_sqrt : (1 : ℝ) / Real.sqrt 2 = Real.cos (Real.pi / 4) := by
    rw [Real.cos_pi_div_four]
    have h2 : (0 : ℝ) ≤ 2 := by norm_num
    have h2ne0 : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
    have h_sq : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt h2
    apply mul_left_cancel₀ h2ne0
    calc Real.sqrt 2 * (1 / Real.sqrt 2) = 1 := mul_div_cancel₀ 1 h2ne0
         _ = 2 / 2 := by norm_num
         _ = (Real.sqrt 2 * Real.sqrt 2) / 2 := by rw [h_sq]
         _ = Real.sqrt 2 * (Real.sqrt 2 / 2) := by ring
  rw [h_sqrt]
  exact (le_div_iff₀ hnorm).symm

end YettParadigm.Threshold
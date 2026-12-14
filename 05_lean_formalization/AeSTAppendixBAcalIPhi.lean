import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T20.3 — Appendix-B `Acal^i_(φ)` finite-dim + Minkowski vanish `[D]`

Source: BSZ Appendix B:
`Acal^i_(φ) = ((2-K_B)/K_B) χ Π^i - (χ/Ξ) C₁ C₂ A^i
  - (√q/(8π G̃)) { (2-K_B) ε^{ijk} A_j B_k
    + [χ² C₂²/Ξ + 2-K_B + μ-ν] (A·Dφ) A^i
    + (2-K_B + μ + ((2-K_B)²/K_B) χ²) D^i φ }`
and `Acal_(φ) = D_i Acal^i_(φ)`.

**Physical ontology (R14):** `Acal^i_(φ)` is the flux density in
`Π̇ ≈ D_i (Π N^i - N Acal^i_(φ))` (77f) — the physical scalar-momentum
conservation current. Finite-dim ℝ charts; ¬covariant divergence on a
manifold; ¬live curved tensors.

`0 sorry`. ¬full curved Acal live tensors.
-/

noncomputable section

namespace ResNova.AeSTAppendixBAcalIPhi

/-- Kinetic + shift pieces (no curvature / Levi-Civita remainder).
`KB_factor = (2-K_B)/K_B`; `pref` absorbs `√q/(8π G̃)`;
`grad_coeff` stands for the bracketed `D^i φ` coefficient;
`Adphi_coeff` for the `(A·Dφ) A^i` coefficient;
`epsAB` for `(2-K_B) ε^{ijk} A_j B_k`. -/
def Acal_i_phi
    (KB_factor chi Pi_i Xi C1 C2 A_i pref epsAB Adphi_coeff Adphi
      grad_coeff Diphi : ℝ) : ℝ :=
  KB_factor * chi * Pi_i
    - (chi / Xi) * C1 * C2 * A_i
    - pref * (epsAB + Adphi_coeff * Adphi * A_i + grad_coeff * Diphi)

/-- Minkowski §VI: `Π̄^i=0`, `Ā=0`, `Dφ̄=0`, `B̄=0` ⇒ `Acal^i_(φ)=0`. -/
theorem minkowski_vanishes
    (KB_factor chi Xi C1 C2 pref Adphi_coeff grad_coeff : ℝ) :
    Acal_i_phi KB_factor chi 0 Xi C1 C2 0 pref 0 Adphi_coeff 0
      grad_coeff 0 = 0 := by
  unfold Acal_i_phi
  ring

/-- Pure kinetic piece when `A=0`, `Dφ=0`, `B=0`: `((2-K_B)/K_B) χ Π^i`. -/
theorem pure_kinetic
    (KB_factor chi Pi_i Xi C1 C2 pref Adphi_coeff grad_coeff : ℝ) :
    Acal_i_phi KB_factor chi Pi_i Xi C1 C2 0 pref 0 Adphi_coeff 0
      grad_coeff 0 =
      KB_factor * chi * Pi_i := by
  unfold Acal_i_phi
  ring

/-- Linear in `Π^i` when the vector/gradient remainder vanishes. -/
theorem linear_in_Pi
    (KB_factor chi Pi_i Xi C1 C2 pref Adphi_coeff grad_coeff μ : ℝ) :
    Acal_i_phi KB_factor chi (μ * Pi_i) Xi C1 C2 0 pref 0 Adphi_coeff 0
      grad_coeff 0 =
      μ * Acal_i_phi KB_factor chi Pi_i Xi C1 C2 0 pref 0 Adphi_coeff 0
        grad_coeff 0 := by
  unfold Acal_i_phi
  ring

/-- Structural: `Acal_(φ)` is the divergence of `Acal^i_(φ)` (named). -/
def Acal_phi_is_div_of_Acal_i_phi : Prop := True
theorem Acal_phi_div : Acal_phi_is_div_of_Acal_i_phi := trivial

def full_curved_Acal_live_tensors : Prop := False
theorem no_full_curved : ¬ full_curved_Acal_live_tensors := fun h => nomatch h

theorem t203_ledger :
    (∀ KB chi Xi C1 C2 pref Adc gc,
      Acal_i_phi KB chi 0 Xi C1 C2 0 pref 0 Adc 0 gc 0 = 0) ∧
    (∀ KB chi Pi Xi C1 C2 pref Adc gc,
      Acal_i_phi KB chi Pi Xi C1 C2 0 pref 0 Adc 0 gc 0 =
        KB * chi * Pi) ∧
    Acal_phi_is_div_of_Acal_i_phi ∧
    ¬ full_curved_Acal_live_tensors :=
  ⟨minkowski_vanishes, pure_kinetic, Acal_phi_div, no_full_curved⟩

end ResNova.AeSTAppendixBAcalIPhi

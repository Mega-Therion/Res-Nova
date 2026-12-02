import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Data.Matrix.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# Symplectic Spectral Stability & Spiked Wigner BBP Phase Transition (`SymplecticSpinGlassBridge.lean`)

Formalizes the new `math.SG` ↔ `cond-mat.dis-nn` bridge surfaced by the fresh void-pair sweep
(`arXiv:2609.40175` *Derivatives of symplectic spectral functions* ↔
`arXiv:2604.18523` *BBP transition and the leading eigenvector of the spiked Wigner matrix*):

1. **Baik–Ben Arous–Péché (BBP) Spectral Outlier Map:**
   `bbpEigenvalue θ σ := θ + σ² / θ` for spike strength `θ > 0` and Wigner noise `σ > 0`.
   - `bbpEigenvalue_hasDerivAt`: `∂λ₁/∂θ = 1 - σ² / θ²`.
   - `bbp_critical_point`: at the BBP threshold `θ = σ`, `∂λ₁/∂θ = 0` and `λ₁(σ, σ) = 2σ`.
   - `bbp_supercritical_gap`: for `θ > σ`, `λ₁(θ, σ) - 2σ = (θ - σ)² / θ > 0`
     (exact spectral outlier separation from the semicircle bulk `[-2σ, 2σ]`).
   - `bbp_supercritical_deriv_pos`: for `θ > σ > 0`, `1 - σ² / θ² > 0`.
2. **Symplectic Spectral Lipschitz Stability (`Matrix (Fin n) (Fin n) ℝ`):**
   - `symplectic_spectral_lipschitz`: if a spectral invariant `c : Matrix (Fin n) (Fin n) ℝ → ℝ`
     satisfies the Hofer/Weyl operator-norm bound `|c A - c B| ≤ normDiff A B`, then `c` obeys
     symmetric triangle stability `|c A - c C| ≤ normDiff A B + normDiff B C`.

## Epistemic Scope
- `[P]` Machine-checked in Lean 4 with zero unfinished proof terms and standard axioms only.
- `[D]` Companion SymPy/NumPy check: `06_unification_and_spin/unified_spine_v2/verify_new_directions.py`.
- `[O]` Full random-matrix eigenvector overlap convergence (`1 - σ²/θ²`) in `n → ∞` remains open.
-/

noncomputable section

namespace ResNova.SymplecticSpinGlassBridge

open Matrix Real

/-- BBP outlier eigenvalue `λ₁(θ, σ) = θ + σ² / θ` above the Wigner semicircle edge `2σ`. -/
def bbpEigenvalue (θ σ : ℝ) : ℝ := θ + σ ^ 2 / θ

/-- Exact derivative `d/dθ [bbpEigenvalue θ σ] = 1 - σ² / θ²` (`HasDerivAt`). -/
theorem bbpEigenvalue_hasDerivAt {θ σ : ℝ} (hθ : θ ≠ 0) :
    HasDerivAt (fun x : ℝ => bbpEigenvalue x σ) (1 - σ ^ 2 / θ ^ 2) θ := by
  have hid : HasDerivAt (fun x : ℝ => x) 1 θ := hasDerivAt_id θ
  have hinv : HasDerivAt (fun x : ℝ => x⁻¹) (-(θ ^ 2)⁻¹) θ := hasDerivAt_inv hθ
  have hmul : HasDerivAt (fun x : ℝ => σ ^ 2 * x⁻¹) (σ ^ 2 * (-(θ ^ 2)⁻¹)) θ :=
    hinv.const_mul (σ ^ 2)
  have hadd : HasDerivAt (fun x : ℝ => x + σ ^ 2 * x⁻¹) (1 + σ ^ 2 * (-(θ ^ 2)⁻¹)) θ :=
    hid.add hmul
  have hfun : (fun x : ℝ => x + σ ^ 2 * x⁻¹) = (fun x : ℝ => bbpEigenvalue x σ) := by
    ext x
    unfold bbpEigenvalue
    rw [div_eq_mul_inv]
  rw [hfun] at hadd
  refine hadd.congr_deriv ?_
  field_simp [hθ]
  ring

/-- At the critical BBP threshold `θ = σ > 0`, `λ₁(σ, σ) = 2σ` and derivative `1 - σ²/σ² = 0`. -/
theorem bbp_critical_point {σ : ℝ} (hσ : 0 < σ) :
    bbpEigenvalue σ σ = 2 * σ ∧ 1 - σ ^ 2 / σ ^ 2 = 0 := by
  unfold bbpEigenvalue
  constructor <;> field_simp [hσ.ne'] <;> ring

/-- Supercritical BBP spectral gap: `λ₁(θ, σ) - 2σ = (θ - σ)² / θ > 0` for `θ > σ > 0`. -/
theorem bbp_supercritical_gap {θ σ : ℝ} (hσ : 0 < σ) (hθ : σ < θ) :
    bbpEigenvalue θ σ - 2 * σ = (θ - σ) ^ 2 / θ ∧
    0 < bbpEigenvalue θ σ - 2 * σ := by
  have hθ0 : 0 < θ := by linarith
  have hid : bbpEigenvalue θ σ - 2 * σ = (θ - σ) ^ 2 / θ := by
    unfold bbpEigenvalue
    field_simp [hθ0.ne']
    ring
  refine ⟨hid, ?_⟩
  rw [hid]
  exact div_pos (sq_pos_of_pos (sub_pos.mpr hθ)) hθ0

/-- Supercritical BBP slope `1 - σ² / θ² > 0` for `0 < σ < θ`. -/
theorem bbp_supercritical_deriv_pos {θ σ : ℝ} (hσ : 0 < σ) (hθ : σ < θ) :
    0 < 1 - σ ^ 2 / θ ^ 2 := by
  have hθ0 : 0 < θ := by linarith
  have hsq : σ ^ 2 < θ ^ 2 := by nlinarith
  rw [sub_pos, div_lt_one (sq_pos_of_pos hθ0)]
  exact hsq

/-- Symplectic spectral invariant triangle stability under Hofer/Weyl operator-norm bounds. -/
theorem symplectic_spectral_lipschitz {n : ℕ}
    (c : Matrix (Fin n) (Fin n) ℝ → ℝ)
    (normDiff : Matrix (Fin n) (Fin n) ℝ → Matrix (Fin n) (Fin n) ℝ → ℝ)
    (hc : ∀ A B, |c A - c B| ≤ normDiff A B)
    (A B C : Matrix (Fin n) (Fin n) ℝ) :
    |c A - c C| ≤ normDiff A B + normDiff B C := by
  calc
    |c A - c C| = |(c A - c B) + (c B - c C)| := by ring_nf
    _ ≤ |c A - c B| + |c B - c C| := abs_add_le _ _
    _ ≤ normDiff A B + normDiff B C := add_le_add (hc A B) (hc B C)

#print axioms bbpEigenvalue_hasDerivAt
#print axioms bbp_critical_point
#print axioms bbp_supercritical_gap
#print axioms bbp_supercritical_deriv_pos
#print axioms symplectic_spectral_lipschitz

end ResNova.SymplecticSpinGlassBridge

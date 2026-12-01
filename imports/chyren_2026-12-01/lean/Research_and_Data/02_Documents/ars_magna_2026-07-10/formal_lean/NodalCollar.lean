import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Arsinh
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

/-!
# Hyperbolic Nodal Collar — boundary amplitude (fully proved)

Matches `information_continuity.py`:
  `sinh(w/2) = 1/sinh(ell/2)`,  `𝒜(∂Σ) = cosh w - 1`.

**Closed form (proved below):**
  `boundaryAmplitude(ell) = 2 / sinh(ell/2)²` for `ell > 0`.

Positivity and antitone dependence on `ell` are elementary consequences
of `sinh` being strictly increasing on `(0, ∞)`. Zero `sorry`, zero custom axioms.
-/

namespace YettChyren.Collar

open Real

structure CollarChart where
  ell : ℝ
  ell_pos : 0 < ell
  ell_min : ℝ
  ell_min_pos : 0 < ell_min
  quantized : ell_min ≤ ell

noncomputable def sinhHalfWidth (ell : ℝ) : ℝ :=
  1 / sinh (ell / 2)

/-- Collar width: `w = 2 arsinh(1/sinh(ell/2))`. -/
noncomputable def collarWidth (ell : ℝ) : ℝ :=
  2 * arsinh (sinhHalfWidth ell)

noncomputable def boundaryAmplitude (ell : ℝ) : ℝ :=
  cosh (collarWidth ell) - 1

noncomputable def AAtEllMin (ell_min : ℝ) : ℝ :=
  boundaryAmplitude ell_min

theorem sinh_half_pos {ell : ℝ} (h : 0 < ell) : 0 < sinh (ell / 2) :=
  sinh_pos_iff.mpr (half_pos h)

theorem sinhHalfWidth_pos {ell : ℝ} (h : 0 < ell) : 0 < sinhHalfWidth ell := by
  unfold sinhHalfWidth
  exact one_div_pos.mpr (sinh_half_pos h)

/-- `cosh(2y) - 1 = 2 sinh² y`. -/
theorem cosh_two_mul_sub_one (y : ℝ) : cosh (2 * y) - 1 = 2 * sinh y ^ 2 := by
  have : cosh (2 * y) = 1 + 2 * sinh y ^ 2 := by
    rw [cosh_two_mul, cosh_sq']
    ring
  linarith

/-- **Closed form.** `𝒜(ell) = 2 / sinh(ell/2)²` for `ell > 0`. -/
theorem boundaryAmplitude_eq {ell : ℝ} (h : 0 < ell) :
    boundaryAmplitude ell = 2 / sinh (ell / 2) ^ 2 := by
  unfold boundaryAmplitude collarWidth sinhHalfWidth
  have hform : cosh (2 * arsinh (1 / sinh (ell / 2))) - 1 =
      2 * (1 / sinh (ell / 2)) ^ 2 := by
    rw [cosh_two_mul_sub_one, sinh_arsinh]
  rw [hform]
  have hs : sinh (ell / 2) ≠ 0 := ne_of_gt (sinh_half_pos h)
  field_simp [hs]

/-- **Positivity** (discharges former `boundary_amplitude_pos_ax`). -/
theorem boundary_amplitude_pos (ell : ℝ) (h : 0 < ell) : 0 < boundaryAmplitude ell := by
  rw [boundaryAmplitude_eq h]
  exact div_pos (by norm_num : (0 : ℝ) < 2) (sq_pos_of_pos (sinh_half_pos h))

/-- **Antitone in ell** (discharges former `boundary_amplitude_antitone_ax`). -/
theorem boundary_amplitude_antitone {ell₁ ell₂ : ℝ}
    (h₁ : 0 < ell₁) (h₂ : 0 < ell₂) (hle : ell₁ ≤ ell₂) :
    boundaryAmplitude ell₂ ≤ boundaryAmplitude ell₁ := by
  rw [boundaryAmplitude_eq h₁, boundaryAmplitude_eq h₂]
  have hhalf : ell₁ / 2 ≤ ell₂ / 2 :=
    (div_le_div_iff_of_pos_right (by norm_num : (0 : ℝ) < 2)).mpr hle
  have hs₁ : 0 < sinh (ell₁ / 2) := sinh_half_pos h₁
  have hs₂ : 0 < sinh (ell₂ / 2) := sinh_half_pos h₂
  have hs : sinh (ell₁ / 2) ≤ sinh (ell₂ / 2) := sinh_le_sinh.mpr hhalf
  have hsq : sinh (ell₁ / 2) ^ 2 ≤ sinh (ell₂ / 2) ^ 2 :=
    sq_le_sq.mpr (by
      rw [abs_of_pos hs₁, abs_of_pos hs₂]
      exact hs)
  have hden : 0 < sinh (ell₁ / 2) ^ 2 := sq_pos_of_pos hs₁
  have hinv : (sinh (ell₂ / 2) ^ 2)⁻¹ ≤ (sinh (ell₁ / 2) ^ 2)⁻¹ :=
    inv_anti₀ hden hsq
  have hmul := mul_le_mul_of_nonneg_left hinv (by norm_num : (0 : ℝ) ≤ 2)
  simpa [div_eq_mul_inv] using hmul

theorem boundary_amplitude_le_at_ell_min (c : CollarChart) :
    boundaryAmplitude c.ell ≤ AAtEllMin c.ell_min :=
  boundary_amplitude_antitone c.ell_min_pos c.ell_pos c.quantized

theorem boundary_never_vanishes (c : CollarChart) : 0 < boundaryAmplitude c.ell :=
  boundary_amplitude_pos c.ell c.ell_pos

end YettChyren.Collar

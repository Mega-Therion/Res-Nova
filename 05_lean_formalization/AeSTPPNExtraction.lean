import Mathlib.Data.Real.Basic
import Mathlib.Tactic
import AeSTC2LiftAlphaBound

/-!
# AeST PPN Extraction Leg — Target D3 (`[D]` → `[P]`)

Formalizes the PPN extraction algebra from the linearized Einstein-aether / AeST
post-Newtonian pipeline (`exploration/d3_alpha/aest_c2_ppn_pipeline.py`), turning
the `α₁ = -4 c₁₄,eff` extraction leg from `[D]` into `[P]`.

## What this module proves `[thm]`

1. **Will–Nordtvedt PPN inversion (`ppn_inversion`)**:
   Given the standard PPN metric coefficients `a_V = -(7 + α₁ - α₂)/2` and
   `a_W = -(1 + α₂)/2` (with `γ = 1, ξ = ζ = 0`), the inverse relations
   `α₂ = -2 a_W - 1` and `α₁ = -2 a_V - 7 + α₂` hold identically.
2. **B-independence of `α₁` (`alpha1_eq_neg_two_A_div_u0_sub_eight`)**:
   From `a_W = -B / (2 u₀)` and `a_V = A / u₀ - a_W` (with `u₀ ≠ 0`),
   `α₁ = -2 (A / u₀) - 8`, independent of the longitudinal amplitude `B`.
3. **Extraction of `α₁ = -4 c₁₄,eff` (`alpha1_from_c14eff`)**:
   When the gauge-fixed vector-sector ratio satisfies `A / u₀ = 2 c₁₄,eff - 4`,
   the PPN extraction yields `α₁ = -4 c₁₄,eff`, matching `AeSTC2LiftAlphaBound.alpha1`.
4. **GR validation point (`gr_ppn_vanishes`)**:
   At the GR values `A = -4 u₀` and `B = u₀` (`u₀ ≠ 0`), `a_V = -7/2`, `a_W = -1/2`,
   and `α₁ = 0`, `α₂ = 0`.
-/

namespace ResNova.AeSTPPNExtraction

/-- Will–Nordtvedt PPN coefficient `a_V = -(7 + α₁ - α₂)/2`. -/
noncomputable def aV_of_ppn (alpha1 alpha2 : ℝ) : ℝ := -(7 + alpha1 - alpha2) / 2

/-- Will–Nordtvedt PPN coefficient `a_W = -(1 + α₂)/2`. -/
noncomputable def aW_of_ppn (alpha2 : ℝ) : ℝ := -(1 + alpha2) / 2

/-- Extracted `α₂` from `a_W`: `α₂ = -2 a_W - 1`. -/
noncomputable def extract_alpha2 (aW : ℝ) : ℝ := -2 * aW - 1

/-- Extracted `α₁` from `a_V, a_W`: `α₁ = -2 a_V - 7 + (-2 a_W - 1)`. -/
noncomputable def extract_alpha1 (aV aW : ℝ) : ℝ := -2 * aV - 7 + extract_alpha2 aW

/-- `a_W` from gauge-fixed longitudinal amplitude `B` and Newtonian potential `u₀`. -/
noncomputable def aW_from_amplitudes (B u0 : ℝ) : ℝ := -B / (2 * u0)

/-- `a_V` from gauge-fixed transverse amplitude `A`, `B`, and Newtonian potential `u₀`. -/
noncomputable def aV_from_amplitudes (A B u0 : ℝ) : ℝ := A / u0 - aW_from_amplitudes B u0

/-- Exact inversion of the Will–Nordtvedt PPN definitions. -/
theorem ppn_inversion (alpha1 alpha2 : ℝ) :
    extract_alpha2 (aW_of_ppn alpha2) = alpha2 ∧
    extract_alpha1 (aV_of_ppn alpha1 alpha2) (aW_of_ppn alpha2) = alpha1 := by
  unfold extract_alpha1 extract_alpha2 aW_of_ppn aV_of_ppn
  constructor <;> ring

/-- `α₁` depends only on `A / u₀`, independent of `B` and `a_W`. -/
theorem alpha1_eq_neg_two_A_div_u0_sub_eight (A B u0 : ℝ) :
    extract_alpha1 (aV_from_amplitudes A B u0) (aW_from_amplitudes B u0) = -2 * (A / u0) - 8 := by
  unfold extract_alpha1 extract_alpha2 aV_from_amplitudes aW_from_amplitudes
  ring

/-- PPN extraction of `α₁ = -4 c₁₄,eff` when `A / u₀ = 2 c₁₄,eff - 4`. -/
theorem alpha1_from_c14eff (A B u0 KB lam : ℝ)
    (hA : A / u0 = 2 * ResNova.AeSTC2LiftAlphaBound.c14eff KB lam - 4) :
    extract_alpha1 (aV_from_amplitudes A B u0) (aW_from_amplitudes B u0) =
      ResNova.AeSTC2LiftAlphaBound.alpha1 KB lam := by
  rw [alpha1_eq_neg_two_A_div_u0_sub_eight, hA]
  unfold ResNova.AeSTC2LiftAlphaBound.alpha1
  ring

/-- GR validation point: at `A = -4 u₀` and `B = u₀` (`u₀ ≠ 0`),
`a_V = -7/2`, `a_W = -1/2`, and `α₁ = 0`, `α₂ = 0`. -/
theorem gr_ppn_vanishes (u0 : ℝ) (hu0 : u0 ≠ 0) :
    aV_from_amplitudes (-4 * u0) u0 u0 = -7 / 2 ∧
    aW_from_amplitudes u0 u0 = -1 / 2 ∧
    extract_alpha1 (aV_from_amplitudes (-4 * u0) u0 u0) (aW_from_amplitudes u0 u0) = 0 ∧
    extract_alpha2 (aW_from_amplitudes u0 u0) = 0 := by
  unfold aV_from_amplitudes aW_from_amplitudes extract_alpha1 extract_alpha2
  refine ⟨?_, ?_, ?_, ?_⟩ <;> field_simp <;> ring

#print axioms ppn_inversion
#print axioms alpha1_eq_neg_two_A_div_u0_sub_eight
#print axioms alpha1_from_c14eff
#print axioms gr_ppn_vanishes

end ResNova.AeSTPPNExtraction

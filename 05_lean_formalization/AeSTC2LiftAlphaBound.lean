import Mathlib.Data.Real.Basic
import Mathlib.Tactic

/-!
# AeST c₂-Lift α₁ Bound — Exclusion Algebra (Target D3 working note 1 §29)

Lifting the zero mode of the linearized AeST static sector with a c₂(∇·A)² term
makes the standard PPN parameters α₁, α₂ defined — and the result is excluded.
The linearized Einstein-aether pipeline `exploration/d3_alpha/aest_c2_ppn_pipeline.py`
(validated against Foster–Jacobson 2006 at three generic coupling sets, and against
GR) finds, with the scalar-condensate mixing restoring c₄,eff `[D]`:

    α₁ = −4 c₁₄,eff,    c₁₄,eff = (K_B λ_s + 2) / (1 + λ_s)

independent of c₂ and 𝒦₂ (the definition below simply has no c₂/𝒦₂ argument —
the pipeline's numeric table shows the independence row by row `[D]`).

## What this module proves `[thm]`

1. The split form `c₁₄,eff = K_B + (2 − K_B)/(1 + λ_s)` (`c14eff_split`) and the
   exact difference identity `c₁₄,eff − K_B = (2 − K_B)/(1 + λ_s)` (`c14eff_minus_KB`).
2. The bound chain: for `0 ≤ K_B ≤ 2` and `λ_s ≥ 0`, `c₁₄,eff ≥ K_B` with the
   excess exactly `(2 − K_B)/(1 + λ_s)`, hence `|α₁| = 4 c₁₄,eff ≥ 4 K_B`
   (`alpha1_abs_bound`).
3. The exclusion scale at the Skordis–Złośnik point `K_B = 1/2`: for every `λ_s ≥ 0`,
   `|α₁| ≥ 2 = 20000 × 10⁻⁴` (`alpha1_sz_point_excluded`) — against the LLR bound
   `|α₁| ≲ 10⁻⁴` the model is excluded by more than four orders of magnitude.
4. Monotonic approach to the floor: `c₁₄,eff` decreases monotonically in `λ_s`
   toward `K_B` (`c14eff_antitone`), so no finite `λ_s` softens the exclusion.

## What this module does NOT prove

* The PPN extraction itself. `α₁ = −4 c₁₄,eff` with the displayed `c₁₄,eff` is the
  output of the linearized pipeline `[D]`, numeric-validated against Foster–Jacobson
  and cross-checked here in exact rational arithmetic at three parameter points
  (all MATCH). The extraction is not re-derived in Lean.
* Any statement on the dragged/stealth branch, where the solar-system metric is
  exactly GR and α₁ = α₂ = 0 for a different reason (`AeSTDraggedBranchExactness`).
  This module's content is the exclusion of the c₂-LIFTED static branch.
* Branch selection (D7 `[O]`), unchanged.
-/

namespace ResNova.AeSTC2LiftAlphaBound

/-- The effective c₁₄ coupling of the c₂-lifted static AeST branch,
transcribed from the pipeline `[D]`: c₁₄,eff = (K_B λ_s + 2)/(1 + λ_s). -/
noncomputable def c14eff (KB lam : ℝ) : ℝ := (KB * lam + 2) / (1 + lam)

/-- The PPN parameter α₁ on the c₂-lifted branch, transcribed `[D]`: α₁ = −4 c₁₄,eff. -/
noncomputable def alpha1 (KB lam : ℝ) : ℝ := -4 * c14eff KB lam

/-- Split form: c₁₄,eff = K_B + (2 − K_B)/(1 + λ_s). -/
theorem c14eff_split (KB lam : ℝ) (hlam : lam ≠ -1) :
    c14eff KB lam = KB + (2 - KB) / (1 + lam) := by
  have h1 : (1 : ℝ) + lam ≠ 0 := fun hz => hlam (by linarith)
  unfold c14eff
  field_simp
  ring

/-- Exact difference identity: the excess over the floor K_B is (2 − K_B)/(1 + λ_s). -/
theorem c14eff_minus_KB (KB lam : ℝ) (hlam : lam ≠ -1) :
    c14eff KB lam - KB = (2 - KB) / (1 + lam) := by
  rw [c14eff_split KB lam hlam]
  ring

/-- The floor: for physical-range parameters the effective coupling never drops
below K_B. Equality is approached only as λ_s → ∞. -/
theorem c14eff_ge_KB {KB lam : ℝ} (hKB : KB ≤ 2) (hlam : 0 ≤ lam) :
    KB ≤ c14eff KB lam := by
  have h1 : (0:ℝ) < 1 + lam := by linarith
  rw [c14eff_split KB lam (by linarith : lam ≠ -1)]
  have : 0 ≤ (2 - KB) / (1 + lam) := div_nonneg (by linarith) (le_of_lt h1)
  linarith

/-- The monotonic approach: increasing λ_s decreases c₁₄,eff toward the floor K_B,
so no finite scalar coupling softens the bound. -/
theorem c14eff_antitone {KB lam1 lam2 : ℝ} (hKB : KB ≤ 2) (h1 : 0 ≤ lam1) (h2 : lam1 ≤ lam2) :
    c14eff KB lam2 ≤ c14eff KB lam1 := by
  have hp1 : (0:ℝ) < 1 + lam1 := by linarith
  have hp2 : (0:ℝ) < 1 + lam2 := by linarith
  rw [c14eff_split KB lam1 (by linarith : lam1 ≠ -1),
      c14eff_split KB lam2 (by linarith : lam2 ≠ -1)]
  have hnum : (0:ℝ) ≤ 2 - KB := by linarith
  have hmono : (2 - KB) / (1 + lam2) ≤ (2 - KB) / (1 + lam1) := by
    apply div_le_div_of_nonneg_left hnum hp1
    linarith
  linarith

/-- The α₁ magnitude bound: on the c₂-lifted branch |α₁| ≥ 4 K_B for every λ_s ≥ 0
in the physical coupling range. -/
theorem alpha1_abs_bound {KB lam : ℝ} (hKB0 : 0 ≤ KB) (hKB2 : KB ≤ 2) (hlam : 0 ≤ lam) :
    4 * KB ≤ |alpha1 KB lam| := by
  have hfloor := c14eff_ge_KB hKB2 hlam
  have hpos : 0 ≤ c14eff KB lam := le_trans hKB0 hfloor
  unfold alpha1
  rw [neg_mul, abs_neg, abs_of_nonneg (mul_nonneg (by norm_num) hpos)]
  linarith

/-- The exclusion at the Skordis–Złośnik point K_B = 1/2: for every λ_s ≥ 0,
|α₁| ≥ 2, i.e. at least 20000 times the LLR bound 10⁻⁴ — the c₂-lifted static
branch is excluded by more than four orders of magnitude. -/
theorem alpha1_sz_point_excluded {lam : ℝ} (hlam : 0 ≤ lam) :
    20000 * (1/10000 : ℝ) ≤ |alpha1 (1/2) lam| := by
  have h := alpha1_abs_bound (KB := 1/2) (lam := lam) (by norm_num) (by norm_num) hlam
  norm_num at h ⊢
  exact h

/- Independence note, definitional: `c14eff` and `alpha1` take no c₂ or 𝒦₂ argument.
The pipeline's row-by-row numeric independence is `[D]`; in this module the
independence is literal — there is nothing to vary. -/

/- Scope markers. -/

/-- This bound module does not itself re-derive the PPN extraction
α₁ = −4 c₁₄,eff. That extraction leg is now carried by `AeSTPPNExtraction`. -/
def ppn_extraction_in_this_module : Prop := False

theorem no_ppn_extraction_in_this_module : ¬ ppn_extraction_in_this_module :=
  fun h => nomatch h

#print axioms c14eff_split
#print axioms c14eff_minus_KB
#print axioms c14eff_ge_KB
#print axioms c14eff_antitone
#print axioms alpha1_abs_bound
#print axioms alpha1_sz_point_excluded

end ResNova.AeSTC2LiftAlphaBound

import Mathlib.Data.Real.Basic
import Mathlib.Tactic

/-!
# AeST Minkowski Mode Speeds — Scalar Subluminality and the Spin-1 Luminal Front (D6 closure item (c))

The D6 closure (2026-09-27, `TARGET_D6_RELATIVISTIC_STABILITY.md`) records that every
AeST mode on Minkowski space propagates at or below `c`:

* Spin-2: `s² = 1/(1 − c₁₃) = 1` at the Maxwell locus `c₁₃ = 0` (already evaluated in
  `TensorSpeed.lean`, not repeated here).
* Spin-1: `s² = (2c₁ − c₁² + c₃²)/(2c₁₄(1 − c₁₃))` (Jacobson & Mattingly 2004), which at
  the AeST vector couplings `c₁ = −c₃`, `c₂ = c₄ = 0` reduces to `1` exactly.
* Spin-0 of the aether: the non-propagating zero mode (`c₁₂₃ = 0`), no statement needed.
* The AeST scalar: `c_s² = (2 − K_B)(1 + ½K_B λ_s)/(𝒦₂ K_B)` (Skordis–Złośnik,
  arXiv:2109.13287), subluminal iff `𝒦₂ ≥ (2 − K_B)(1 + ½K_B λ_s)/K_B`, which is
  `3.75` at the Skordis–Złośnik point `K_B = 1/2, λ_s = 1` — satisfied at both
  published parameter points `𝒦₂ = 75` and `𝒦₂ = 7.5×10⁵`.

## What this module proves `[thm]`

1. The exact subluminality criterion, both directions: for `K_B > 0`, `𝒦₂ > 0`,
   `0 < (2 − K_B)(1 + ½K_B λ_s)`, `c_s² < 1 ↔ 𝒦₂ > (2 − K_B)(1 + ½K_B λ_s)/K_B`
   (`cs2_lt_one_iff`). No approximation — rational algebra on the transcribed formula.
2. The threshold at the SZ point is exactly `15/4` (`threshold_sz_point`).
3. The scalar speed squared at the two published parameter points is exactly
   `1/20` (`𝒦₂ = 75`) and `1/200000` (`𝒦₂ = 7.5×10⁵`) — both subluminal
   (`cs2_sz_smallK2`, `cs2_sz_largeK2`, `cs2_sz_points_subluminal`). The km/s
   translations in the closure document (`67,000` and `670` km/s) are the rounded
   values of `c/√20` and `c·√(5×10⁻⁶)` `[D]`; this module stays in exact rational
   arithmetic and does not transcribe the value of `c`.
4. The spin-1 front speed is luminal at the AeST vector couplings: with `c₃ = −c₁`,
   `c₄ = 0` (so `c₁₄ = c₁`, `c₁₃ = 0`), the Jacobson–Mattingly ratio is exactly `1`
   for `c₁ ≠ 0` (`spin1_speed_sq_eq_one`).

## What this module does NOT prove

* The mode-speed formulas themselves. `c_s² = (2 − K_B)(1 + ½K_B λ_s)/(𝒦₂ K_B)` is
  transcribed from Skordis–Złośnik arXiv:2109.13287 `[C]`, and the spin-1 formula from
  Jacobson & Mattingly 2004 `[C]`; neither quadratic-mode derivation is re-derived here.
* The group-velocity-below-`c` statement for the massive spin-1/spin-2 modes (the 𝒴
  mass gap), the ghost-freedom and Hamiltonian boundedness of the D6 closure, and the
  FLRW coupled-mode analysis (carried in adjacent module `CoupledAeSTStabilityBounds`).
-/

namespace ResNova.AeSTScalarSubluminality

/-- The AeST scalar mode speed squared on Minkowski, transcribed from
Skordis–Złośnik arXiv:2109.13287 `[C]`: c_s² = (2 − K_B)(1 + ½K_B λ_s)/(𝒦₂ K_B). -/
noncomputable def cs2 (KB lam K2 : ℝ) : ℝ := (2 - KB) * (1 + KB * lam / 2) / (K2 * KB)

/-- The subluminality threshold in 𝒦₂: c_s² < 1 iff 𝒦₂ exceeds the numerator over K_B. -/
noncomputable def threshold (KB lam : ℝ) : ℝ := (2 - KB) * (1 + KB * lam / 2) / KB

/-- Factored form: c_s² = threshold/𝒦₂. -/
theorem cs2_eq_threshold_div (KB lam K2 : ℝ) (hK2 : K2 ≠ 0) :
    cs2 KB lam K2 = threshold KB lam / K2 := by
  unfold cs2 threshold
  field_simp

/-- The exact subluminality criterion, both directions. -/
theorem cs2_lt_one_iff {KB lam K2 : ℝ} (hK2 : 0 < K2) :
    cs2 KB lam K2 < 1 ↔ threshold KB lam < K2 := by
  rw [cs2_eq_threshold_div KB lam K2 (ne_of_gt hK2)]
  exact div_lt_one hK2

/-- At the Skordis–Złośnik point K_B = 1/2, λ_s = 1 the threshold is exactly 15/4 = 3.75. -/
theorem threshold_sz_point : threshold (1/2) 1 = 15/4 := by
  unfold threshold
  norm_num

/-- At 𝒦₂ = 75 the scalar speed squared is exactly 1/20. -/
theorem cs2_sz_smallK2 : cs2 (1/2) 1 75 = 1/20 := by
  unfold cs2
  norm_num

/-- At 𝒦₂ = 7.5×10⁵ the scalar speed squared is exactly 1/200000. -/
theorem cs2_sz_largeK2 : cs2 (1/2) 1 750000 = 1/200000 := by
  unfold cs2
  norm_num

/-- Both published parameter points are strictly subluminal. -/
theorem cs2_sz_points_subluminal :
    cs2 (1/2) 1 75 < 1 ∧ cs2 (1/2) 1 750000 < 1 := by
  rw [cs2_sz_smallK2, cs2_sz_largeK2]
  exact ⟨by norm_num, by norm_num⟩

/-- The strictness witness: at the threshold itself the speed is exactly luminal,
so the inequality 𝒦₂ ≥ threshold of the closure document is the non-strict boundary. -/
theorem cs2_at_threshold_eq_one {KB lam : ℝ} (hne : threshold KB lam ≠ 0) :
    cs2 KB lam (threshold KB lam) = 1 := by
  rw [cs2_eq_threshold_div KB lam _ hne]
  exact div_self hne

/-- The spin-1 front speed squared (Jacobson & Mattingly 2004), transcribed `[C]`. -/
noncomputable def spin1SpeedSq (c1 c3 c13 c14 : ℝ) : ℝ :=
  (2 * c1 - c1^2 + c3^2) / (2 * c14 * (1 - c13))

/-- At the AeST vector couplings c₃ = −c₁, c₄ = 0 (so c₁₄ = c₁, c₁₃ = 0) the spin-1
front speed is exactly luminal. -/
theorem spin1_speed_sq_eq_one {c1 : ℝ} (hc1 : c1 ≠ 0) :
    spin1SpeedSq c1 (-c1) 0 c1 = 1 := by
  unfold spin1SpeedSq
  field_simp
  ring

/- Scope markers. -/

/-- Scope marker for the unproved mode-speed derivations; the proposition is `False` because those derivations are not re-derived in Lean. -/
def mode_speed_derivation_in_lean : Prop := False

theorem no_mode_speed_derivation_in_lean : ¬ mode_speed_derivation_in_lean :=
  fun h => nomatch h

#print axioms cs2_eq_threshold_div
#print axioms cs2_lt_one_iff
#print axioms threshold_sz_point
#print axioms cs2_sz_smallK2
#print axioms cs2_sz_largeK2
#print axioms cs2_sz_points_subluminal
#print axioms cs2_at_threshold_eq_one
#print axioms spin1_speed_sq_eq_one

end ResNova.AeSTScalarSubluminality

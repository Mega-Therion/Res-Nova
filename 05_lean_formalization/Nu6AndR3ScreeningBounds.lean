import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# Candidate `ν₆` Single-Valuedness Bound, C3 Mass-Term Suppression, and R3 Projector Orthogonality

Machine-checked Lean 4 theorems (admit-free, standard axioms only) backing the algebraic
and structural components of Issues `#186` and `#187`:

1. **Exact polynomial factorization for the `ν₆` (`n = 6`) slope ceiling (`#187`):**
   For `y₆(x) = x² / (1 + x⁶)^(1/6)`, `y₆'(x) = x (2 + x⁶) / (1 + x⁶)^(7/6)`, so with `t = x⁶ ≥ 0`,
   `(y₆'(x))⁶ = t (2 + t)⁶ / (1 + t)⁷`. At `t* = 2/5`, this attains
   `M₆⁶ = (2/5)(12/5)⁶ / (7/5)⁷ = 5971968 / 823543`.
   We prove the exact identity
   `5971968 (1 + t)⁷ - 823543 t (2 + t)⁶ = (5 t - 2)² P₅(t)`
   where `P₅(t) ≥ 1492992 > 0` for all `t ≥ 0`, establishing `823543 t (2 + t)⁶ ≤ 5971968 (1 + t)⁷`
   globally on `t ≥ 0` with equality if and only if `t = 2/5`.
2. **Exact `1 / (M₆ - 1)` single-valuedness threshold (`#187`):**
   With `η = λ_s / (1 + λ_s)` (`λ_s ≥ 0`) and `M > 1`, proves
   `1 - η M > 0 ↔ λ_s < 1 / (M - 1)`, closing the algebraic reduction noted in
   `06_foundations/nu6_total_embedding/README.md`.
3. **Golden-ratio spherical anchor identity (`#187`):**
   If `φ² = 1 + φ` (`φ = (1 + √5)/2`), then at `t = φ` (`x = φ^(1/6)`), `t² = 1 + t`,
   establishing `(x²)⁶ = 1 + x⁶`.
4. **C3 ghost-condensate mass-term suppression (`#186`):**
   For `0 ≤ r_M ≤ 4 / 100` (pc) and `0 ≤ m ≤ 10⁻⁶` (pc⁻¹), `(m r_M)² ≤ 16 × 10⁻¹⁶ < 2 × 10⁻¹⁵`.
5. **Route R3 spatial projector trace orthogonality (`#186`):**
   On a comoving unit-timelike background (`g_{00} = -1`, `A^0 = 1`), `q^{00} = g^{00} + (A^0)² = 0`,
   and for any traceless `3 × 3` spatial tensor perturbation `h : Fin 3 → Fin 3 → ℝ`,
   the Kronecker contraction `∑ i, ∑ j, δ_{ij} h_{ij}` vanishes identically.

Scope note: `ν₆` is a candidate function and is NOT adopted (`GALAXY_LAW_SCOPE_2026-11-21.md`).
-/

noncomputable section

namespace ResNova.Nu6AndR3ScreeningBounds

/-- Strictly positive quintic cofactor in the `ν₆` sixth-power slope gap polynomial. -/
def nu6Cofactor (t : ℝ) : ℝ :=
  205937 * t ^ 5 + 1441600 * t ^ 4 + 4160280 * t ^ 3 +
    6187648 * t ^ 2 + 4739216 * t + 1492992

/-- Exact sixth-power polynomial gap `5971968 (1 + t)⁷ - 823543 t (2 + t)⁶`. -/
def nu6SlopeGap (t : ℝ) : ℝ :=
  5971968 * (1 + t) ^ 7 - 823543 * t * (2 + t) ^ 6

/-- Exact polynomial factorization `nu6SlopeGap t = (5 t - 2)² * nu6Cofactor t`. -/
theorem nu6SlopeGap_factorization (t : ℝ) :
    nu6SlopeGap t = (5 * t - 2) ^ 2 * nu6Cofactor t := by
  unfold nu6SlopeGap nu6Cofactor
  ring

/-- On `t ≥ 0`, `nu6Cofactor t ≥ 1492992 > 0`. -/
theorem nu6Cofactor_pos {t : ℝ} (ht : 0 ≤ t) : 0 < nu6Cofactor t := by
  unfold nu6Cofactor
  have h2 : 0 ≤ t ^ 2 := sq_nonneg t
  have h3 : 0 ≤ t ^ 3 := pow_nonneg ht 3
  have h4 : 0 ≤ t ^ 4 := pow_nonneg ht 4
  have h5 : 0 ≤ t ^ 5 := pow_nonneg ht 5
  linarith

/-- Global upper bound `823543 t (2 + t)⁶ ≤ 5971968 (1 + t)⁷` for all `t ≥ 0`. -/
theorem nu6_yprime_sixth_le {t : ℝ} (ht : 0 ≤ t) :
    823543 * t * (2 + t) ^ 6 ≤ 5971968 * (1 + t) ^ 7 := by
  have hgap : 0 ≤ nu6SlopeGap t := by
    rw [nu6SlopeGap_factorization]
    exact mul_nonneg (sq_nonneg (5 * t - 2)) (le_of_lt (nu6Cofactor_pos ht))
  unfold nu6SlopeGap at hgap
  linarith

/-- On `t ≥ 0`, equality `823543 t (2 + t)⁶ = 5971968 (1 + t)⁷` holds iff `t = 2 / 5`. -/
theorem nu6_yprime_sixth_eq_iff {t : ℝ} (ht : 0 ≤ t) :
    823543 * t * (2 + t) ^ 6 = 5971968 * (1 + t) ^ 7 ↔ t = 2 / 5 := by
  have hpos : nu6Cofactor t ≠ 0 := ne_of_gt (nu6Cofactor_pos ht)
  constructor
  · intro heq
    have hzero : nu6SlopeGap t = 0 := by
      unfold nu6SlopeGap
      linarith
    rw [nu6SlopeGap_factorization] at hzero
    rcases mul_eq_zero.mp hzero with hsq | hcof
    · have hlin : 5 * t - 2 = 0 := sq_eq_zero_iff.mp hsq
      linarith
    · exact absurd hcof hpos
  · intro htval
    have hzero : nu6SlopeGap t = 0 := by
      rw [nu6SlopeGap_factorization, htval]
      ring
    unfold nu6SlopeGap at hzero
    linarith

/-- Tracking fraction `η(λ_s) = λ_s / (1 + λ_s)`. -/
def etaOf (lam_s : ℝ) : ℝ := lam_s / (1 + lam_s)

/-- Exact equivalence `1 - η(λ_s) M > 0 ↔ λ_s < 1 / (M - 1)` for `λ_s ≥ 0` and `M > 1`. -/
theorem nu6_single_valued_threshold_iff {lam_s M : ℝ}
    (hlam : 0 ≤ lam_s) (hM : 1 < M) :
    0 < 1 - etaOf lam_s * M ↔ lam_s < 1 / (M - 1) := by
  unfold etaOf
  have hden : (0 : ℝ) < 1 + lam_s := by linarith
  have hM1 : (0 : ℝ) < M - 1 := by linarith
  have hident : 1 - lam_s / (1 + lam_s) * M = (1 - lam_s * (M - 1)) / (1 + lam_s) := by
    field_simp [ne_of_gt hden]
    ring
  rw [hident, div_pos_iff_of_pos_right hden]
  constructor
  · intro h
    rw [lt_div_iff₀ hM1]
    linarith
  · intro h
    rw [lt_div_iff₀ hM1] at h
    linarith

/-- Golden-ratio sixth-power anchor: if `φ² = 1 + φ` and `x⁶ = φ`, then `(x²)⁶ = 1 + x⁶`. -/
theorem nu6_golden_anchor_sixth {x phi : ℝ}
    (hphi : phi ^ 2 = 1 + phi) (hx : x ^ 6 = phi) :
    (x ^ 2) ^ 6 = 1 + x ^ 6 := by
  calc
    (x ^ 2) ^ 6 = (x ^ 6) ^ 2 := by ring
    _ = phi ^ 2 := by rw [hx]
    _ = 1 + phi := hphi
    _ = 1 + x ^ 6 := by rw [hx]

/-- C3 ghost-condensate mass-term suppression: for `0 ≤ r_M ≤ 4/100` and `0 ≤ m ≤ 10⁻⁶`,
`(m * r_M)² < 2 × 10⁻¹⁵`. -/
theorem c3_mass_screening_suppression {r_M m : ℝ}
    (hr0 : 0 ≤ r_M) (hr1 : r_M ≤ 4 / 100)
    (hm0 : 0 ≤ m) (hm1 : m ≤ (10 : ℝ)⁻¹ ^ 6) :
    (m * r_M) ^ 2 < 2 * (10 : ℝ)⁻¹ ^ 15 := by
  have hprod : m * r_M ≤ (10 : ℝ)⁻¹ ^ 6 * (4 / 100) :=
    mul_le_mul hm1 hr1 hr0 (by norm_num)
  have hnn : 0 ≤ m * r_M := mul_nonneg hm0 hr0
  have hsq : (m * r_M) ^ 2 ≤ ((10 : ℝ)⁻¹ ^ 6 * (4 / 100)) ^ 2 :=
    pow_le_pow_left₀ hnn hprod 2
  calc
    (m * r_M) ^ 2 ≤ ((10 : ℝ)⁻¹ ^ 6 * (4 / 100)) ^ 2 := hsq
    _ < 2 * (10 : ℝ)⁻¹ ^ 15 := by norm_num

/-- Kronecker spatial metric `δ_{ij}` on `Fin 3`. -/
def spatialDelta (i j : Fin 3) : ℝ := if i = j then 1 else 0

/-- Full `3 × 3` spatial tensor contraction `∑_{i,j ∈ Fin 3} g_{ij} h_{ij}`. -/
def spatialContract3 (g h : Fin 3 → Fin 3 → ℝ) : ℝ :=
  g 0 0 * h 0 0 + g 0 1 * h 0 1 + g 0 2 * h 0 2 +
  g 1 0 * h 1 0 + g 1 1 * h 1 1 + g 1 2 * h 1 2 +
  g 2 0 * h 2 0 + g 2 1 * h 2 1 + g 2 2 * h 2 2

/-- Temporal projector component `q^{00} = g^{00} + (A^0)²` vanishes for `g^{00} = -1, A^0 = 1`. -/
theorem r3_temporal_projector_zero : (-1 : ℝ) + (1 : ℝ) ^ 2 = 0 := by
  norm_num

/-- Any traceless `3 × 3` spatial tensor perturbation `h` has vanishing contraction
against the spatial projector `δ^{ij}` on FRW/Minkowski (`#186` Route R3). -/
theorem r3_spatial_projector_tt_orthogonality (h : Fin 3 → Fin 3 → ℝ)
    (htraceless : h 0 0 + h 1 1 + h 2 2 = 0) :
    spatialContract3 spatialDelta h = 0 := by
  unfold spatialContract3 spatialDelta
  have h01 : ¬ ((0 : Fin 3) = 1) := by decide
  have h02 : ¬ ((0 : Fin 3) = 2) := by decide
  have h10 : ¬ ((1 : Fin 3) = 0) := by decide
  have h12 : ¬ ((1 : Fin 3) = 2) := by decide
  have h20 : ¬ ((2 : Fin 3) = 0) := by decide
  have h21 : ¬ ((2 : Fin 3) = 1) := by decide
  simp only [ite_true, h01, h02, h10, h12, h20, h21, ite_false, one_mul, zero_mul, add_zero]
  exact htraceless

end ResNova.Nu6AndR3ScreeningBounds

#print axioms ResNova.Nu6AndR3ScreeningBounds.nu6SlopeGap_factorization
#print axioms ResNova.Nu6AndR3ScreeningBounds.nu6Cofactor_pos
#print axioms ResNova.Nu6AndR3ScreeningBounds.nu6_yprime_sixth_le
#print axioms ResNova.Nu6AndR3ScreeningBounds.nu6_yprime_sixth_eq_iff
#print axioms ResNova.Nu6AndR3ScreeningBounds.nu6_single_valued_threshold_iff
#print axioms ResNova.Nu6AndR3ScreeningBounds.nu6_golden_anchor_sixth
#print axioms ResNova.Nu6AndR3ScreeningBounds.c3_mass_screening_suppression
#print axioms ResNova.Nu6AndR3ScreeningBounds.r3_temporal_projector_zero
#print axioms ResNova.Nu6AndR3ScreeningBounds.r3_spatial_projector_tt_orthogonality

import Mathlib.Data.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic

/-!
# AeST Dragged-Branch Residual Exactness (Target D3 note 7 §34, algebraic core)

On the dragged/stealth AeST configuration `A_μ = -(1/Q₀) ∂_μ φ` with `|∂φ|² = -Q₀²`,
evaluated on Schwarzschild in Painlevé–Gullstrand form
`ds² = -dT² + (dr + v dT)² + r² dΩ²`, `v = √(2M/r)`, the eight Euler–Lagrange
residuals of `√(-g) L_AeST` were computed symbolically by the CAS harness
`exploration/d3_alpha/dragged_branch_exact_check.py` `[D]`. With the multiplier
`λ` fixed by the `A_t` equation, the residuals in closed form (extracted with
`Q₁` symbolic, 2026-12-14, transcription cross-checked against the harness's
`Q₁ = 1.1 Q₀` negative control) are:

    E_f   = K₂ r² (Q₁² − Q₀²)
    E_h   = 2 K₂ r² v (Q₁² − Q₀²)
    E_k   = K₂ r (2M Q₀² − 2M Q₁² + Q₀² r − 2 Q₀ Q₁ r + Q₁² r)
    E_s   = 2 K₂ (Q₀ − Q₁)²
    E_At  = E_Ar = E_λ = 0      (identically, for all Q₁)
    E_φ   = 6 K₂ r v (Q₀ − Q₁)

where `v` abbreviates the PG river-velocity combination `√2·√M·√(1/r) = √(2M/r)`.

## What this module proves `[thm]`

1. The velocity-combination identity `√2·√M·√(1/r) = √(2M/r)` (`pg_velocity_factor`),
   which validates the transcription variable `v`.
2. The exact factorization of every residual through the condensate deviation
   `(Q₀ − Q₁)` — matching the CAS `sp.factor` output — hence the vanishing of
   ALL eight residuals at the condensate minimum `Q₁ = Q₀` (`dragged_branch_exact_at_minimum`).
3. The NECESSITY direction: exactness of the dragged branch forces the condensate
   to sit at its minimum. The areal residual `E_s` alone is a witness
   (`exactness_forces_condensate_minimum`).
4. Sharpness: away from the minimum, `E_f`, `E_s`, `E_φ`, `E_h` are nonzero under
   positivity hypotheses — the cancellation is exact algebra, not a numerical accident.
5. Transcription of the multiplier `λ` fixed by the `A_t` equation and its
   normalization at the minimum.

## What this module does NOT prove

* The Euler–Lagrange variation itself. The residual EXPRESSIONS are transcribed
  from the CAS harness `[D]`; the variational calculus that produces them is not
  re-derived in Lean. What becomes `[P]` here is the algebraic exactness core:
  given the transcribed residuals, the cancellation at `Q₁ = Q₀` is exact and
  necessary, with machine-checked factorizations.
* Any Einstein-tensor or field-equation statement, any PPN derivation, and the
  branch-selection question (D7 `[O]`). On the held branch none of this applies.
-/

namespace ResNova.AeSTDraggedBranchExactness

open Real

/-! ## The five potentially nonzero Euler–Lagrange residuals of the dragged
configuration, transcribed from the CAS output with `Q₁` symbolic.
`v` denotes the PG river velocity combination `√2·√M·√(1/r)`. -/

/-- Metric `g_tt` equation residual. -/
def residF (K2 Q0 Q1 r : ℝ) : ℝ := K2 * r ^ 2 * (Q1 ^ 2 - Q0 ^ 2)

/-- Metric `g_tr` equation residual. -/
def residH (K2 Q0 Q1 r v : ℝ) : ℝ := 2 * K2 * r ^ 2 * v * (Q1 ^ 2 - Q0 ^ 2)

/-- Metric `g_rr` equation residual. -/
def residK (K2 Q0 Q1 r M : ℝ) : ℝ :=
  K2 * r * (2 * M * Q0 ^ 2 - 2 * M * Q1 ^ 2 + Q0 ^ 2 * r - 2 * Q0 * Q1 * r + Q1 ^ 2 * r)

/-- Areal (`g_θθ`) equation residual. -/
def residS (K2 Q0 Q1 : ℝ) : ℝ := 2 * K2 * (Q0 - Q1) ^ 2

/-- Scalar `φ` equation residual. -/
def residPhi (K2 Q0 Q1 r v : ℝ) : ℝ := 6 * K2 * r * v * (Q0 - Q1)

/-- The vector `A_t`, vector `A_r` and constraint `λ` residuals vanish
identically for every `Q₁` in the CAS output; transcribed as zero. -/
def residAt : ℝ := 0

def residAr : ℝ := 0

def residLam : ℝ := 0

/-! ## The velocity-combination identity validating `v` -/

/-- The combination `√2·√M·√(1/r)` appearing in the raw CAS output is exactly the
Painlevé–Gullstrand river velocity `√(2M/r)`. This seals the transcription of
`E_h` and `E_φ` into the velocity variable `v`. -/
theorem pg_velocity_factor (M r : ℝ) (hM : 0 ≤ M) (_hr : 0 < r) :
    Real.sqrt 2 * Real.sqrt M * Real.sqrt (1 / r) = Real.sqrt (2 * M / r) := by
  have h1 : Real.sqrt (2 * M / r) = Real.sqrt 2 * Real.sqrt (M * (1 / r)) := by
    rw [show (2:ℝ) * M / r = 2 * (M * (1 / r)) from by ring,
        Real.sqrt_mul (show (0:ℝ) ≤ 2 by norm_num)]
  rw [h1, Real.sqrt_mul hM]
  exact mul_assoc _ _ _

/-! ## Exact factorizations through the condensate deviation -/

/-- `E_f` factors through the condensate deviation (CAS factored form:
`-K₂ r² (Q₀ − Q₁)(Q₀ + Q₁)`). -/
theorem residF_factored (K2 Q0 Q1 r : ℝ) :
    residF K2 Q0 Q1 r = -K2 * r ^ 2 * (Q0 - Q1) * (Q0 + Q1) := by
  unfold residF; ring

/-- `E_h` factors through the condensate deviation. -/
theorem residH_factored (K2 Q0 Q1 r v : ℝ) :
    residH K2 Q0 Q1 r v = -2 * K2 * r ^ 2 * v * (Q0 - Q1) * (Q0 + Q1) := by
  unfold residH; ring

/-- `E_k` factors exactly as the CAS `sp.factor` form
`K₂ r (Q₀ − Q₁)(2M(Q₀ + Q₁) + r(Q₀ − Q₁))`. -/
theorem residK_factored (K2 Q0 Q1 r M : ℝ) :
    residK K2 Q0 Q1 r M = K2 * r * (Q0 - Q1) * (2 * M * (Q0 + Q1) + r * (Q0 - Q1)) := by
  unfold residK; ring

/-- `E_s` is a perfect square in the condensate deviation. -/
theorem residS_factored (K2 Q0 Q1 : ℝ) :
    residS K2 Q0 Q1 = 2 * K2 * (Q0 - Q1) ^ 2 := rfl

/-- `E_φ` is LINEAR in the condensate deviation — the scalar equation feels
the displacement from the minimum at first order. -/
theorem residPhi_factored (K2 Q0 Q1 r v : ℝ) :
    residPhi K2 Q0 Q1 r v = 6 * K2 * r * v * (Q0 - Q1) := rfl

/-! ## Exactness at the condensate minimum -/

/-- All eight dragged-branch residuals vanish identically at the condensate
minimum `Q₁ = Q₀`. This is the exact algebraic core of the stealth cancellation:
the AeST contributions to every field equation — including the `g_tr` and `φ`
equations carrying the nonzero free-fall expansion `θ = -(3/2)√(2M/r³)` —
disappear not approximately but as polynomial identities. -/
theorem dragged_branch_exact_at_minimum (K2 Q0 r M v : ℝ) :
    residF K2 Q0 Q0 r = 0 ∧
    residH K2 Q0 Q0 r v = 0 ∧
    residK K2 Q0 Q0 r M = 0 ∧
    residS K2 Q0 Q0 = 0 ∧
    residPhi K2 Q0 Q0 r v = 0 ∧
    residAt = 0 ∧ residAr = 0 ∧ residLam = 0 := by
  unfold residF residH residK residS residPhi residAt residAr residLam
  refine ⟨?_, ?_, ?_, ?_, ?_, rfl, rfl, rfl⟩ <;> ring

/-! ## Necessity: exactness forces the minimum -/

/-- The areal residual is a witness for the necessity direction: if the dragged
branch is exact (`E_s = 0`) and the condensate coupling is nontrivial (`K₂ ≠ 0`),
then the condensate must sit exactly at its minimum `Q₁ = Q₀`. No other residual
is needed for this direction. -/
theorem exactness_forces_condensate_minimum {K2 Q0 Q1 : ℝ} (hK2 : K2 ≠ 0)
    (h : residS K2 Q0 Q1 = 0) : Q1 = Q0 := by
  unfold residS at h
  have h1 : (Q0 - Q1) ^ 2 = 0 := by
    rcases mul_eq_zero.mp h with h2 | h2
    · exfalso; exact hK2 (by linarith)
    · exact h2
  have h2 : Q0 - Q1 = 0 := by
    by_contra hne
    exact (pow_ne_zero 2 hne) h1
  linarith

/-- Contrapositive sharpness for the areal residual: off the minimum, `E_s ≠ 0`. -/
theorem residS_ne_zero_off_minimum {K2 Q0 Q1 : ℝ} (hK2 : K2 ≠ 0) (hQ : Q0 ≠ Q1) :
    residS K2 Q0 Q1 ≠ 0 := by
  unfold residS
  exact mul_ne_zero (mul_ne_zero (by norm_num : (2:ℝ) ≠ 0) hK2)
    (pow_ne_zero 2 (sub_ne_zero.mpr hQ))

/-! ## Sharpness: off-minimum residuals are nonzero under positivity -/

/-- `E_f` is nonzero off the minimum for positive condensate values. -/
theorem residF_ne_zero_off_minimum {K2 Q0 Q1 r : ℝ}
    (hK2 : K2 ≠ 0) (hr : r ≠ 0) (hQ0 : 0 < Q0) (hQ1 : 0 < Q1) (hQ : Q0 ≠ Q1) :
    residF K2 Q0 Q1 r ≠ 0 := by
  unfold residF
  have hfac : Q1 ^ 2 - Q0 ^ 2 = (Q1 - Q0) * (Q1 + Q0) := by ring
  rw [hfac]
  apply mul_ne_zero (mul_ne_zero hK2 (pow_ne_zero 2 hr))
  exact mul_ne_zero (sub_ne_zero.mpr (Ne.symm hQ)) (by positivity : Q1 + Q0 ≠ 0)

/-- `E_φ` is nonzero off the minimum when the river velocity is nonzero
(linear order in the deviation — the scalar residual turns on first). -/
theorem residPhi_ne_zero_off_minimum {K2 Q0 Q1 r v : ℝ}
    (hK2 : K2 ≠ 0) (hr : r ≠ 0) (hv : v ≠ 0) (hQ : Q0 ≠ Q1) :
    residPhi K2 Q0 Q1 r v ≠ 0 := by
  unfold residPhi
  exact mul_ne_zero (mul_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num : (6:ℝ) ≠ 0) hK2) hr) hv)
    (sub_ne_zero.mpr hQ)

/-- `E_h` is nonzero off the minimum under positivity. -/
theorem residH_ne_zero_off_minimum {K2 Q0 Q1 r v : ℝ}
    (hK2 : K2 ≠ 0) (hr : r ≠ 0) (hv : v ≠ 0) (hQ0 : 0 < Q0) (hQ1 : 0 < Q1) (hQ : Q0 ≠ Q1) :
    residH K2 Q0 Q1 r v ≠ 0 := by
  unfold residH
  have hfac : Q1 ^ 2 - Q0 ^ 2 = (Q1 - Q0) * (Q1 + Q0) := by ring
  rw [hfac]
  refine mul_ne_zero (mul_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num : (2:ℝ) ≠ 0) hK2)
    (pow_ne_zero 2 hr)) hv) ?_
  exact mul_ne_zero (sub_ne_zero.mpr (Ne.symm hQ)) (by positivity : Q1 + Q0 ≠ 0)

/-! NOTE on `E_k`: its last factor `2M(Q₀+Q₁) + r(Q₀−Q₁)` is sign-indefinite, so
`E_k` CAN vanish at isolated off-minimum radii. This does not weaken exactness:
the areal residual `E_s` obstructs the cancellation everywhere off the minimum.
Recorded here as a scope fact, not a theorem gap. -/

/-! ## Multiplier transcription -/

/-- The multiplier `λ` fixed by the `A_t` equation on the dragged configuration,
transcribed from the CAS solution. NOT derived in Lean: the `A_t` equation is a
variational output `[D]`; only the algebraic normalization is machine-checked. -/
noncomputable def lamDragged (K2 KB cY Q0 Q1 r v : ℝ) : ℝ :=
  Q0 * (3 * v * (KB - 2) + 2 * r * (2 * K2 * (Q1 - Q0) + (2 - KB + cY) * Q0)) / (2 * r)

/-- At the condensate minimum the multiplier loses its `K₂` dependence and
reduces to the linear-theory form. -/
theorem lamDragged_at_minimum (K2 KB cY Q0 r v : ℝ) :
    lamDragged K2 KB cY Q0 Q0 r v =
      Q0 * (3 * v * (KB - 2) + 2 * r * (2 - KB + cY) * Q0) / (2 * r) := by
  unfold lamDragged; ring

/-! ## Scope markers -/

/-- The Euler–Lagrange variation producing the residuals is re-derived in Lean. -/
def eulerLagrange_variation_in_lean : Prop := False

/-- Branch selection (D7): whether spiral galaxies sit on the dragged branch. -/
def branch_selection_determined : Prop := False

theorem no_eulerLagrange_in_lean : ¬ eulerLagrange_variation_in_lean :=
  fun h => nomatch h

theorem branch_selection_open : ¬ branch_selection_determined :=
  fun h => nomatch h

#print axioms pg_velocity_factor
#print axioms dragged_branch_exact_at_minimum
#print axioms exactness_forces_condensate_minimum
#print axioms residS_ne_zero_off_minimum
#print axioms residF_ne_zero_off_minimum
#print axioms residH_ne_zero_off_minimum
#print axioms residPhi_ne_zero_off_minimum

end ResNova.AeSTDraggedBranchExactness

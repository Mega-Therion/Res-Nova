import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# T8.7 — FLRW/de Sitter quadratic mode pullback (Bridge 001I Open #2)

Uses the T8.1 kinematic scaffold (`k_phys = k/a`, `H = ȧ/a`) to write
**candidate** FLRW/de Sitter replacements of the Minkowski live-quadratic
mode formulas from Bridge 001I:

* `c_s² = b/(K₂ K_B)`, `M² = b Q₀² / K_B`
* Minkowski: `ω_X² = c_s² k² + M²`, `ω_Y² = 0`
* FLRW pullback candidates: same with `k ↦ k_phys`
* de Sitter marker: `k_phys = k_comov · e^{−H t}` (formal exponential factor)
* friction marker: `δ̈ + 3 H δ̇ + ω² δ` (presence only)

**Critical scope:** these are kinematic/pullback scaffolds from the Minkowski
001I spectrum. They are **not** a derivation of the FLRW quadratic Hamiltonian
by expanding the live reduced action on an FLRW background.

`0 sorry`. **No** FLRW/de Sitter stability or runaway verdict.
-/

noncomputable section

namespace ResNova.AeSTFLRWQuadraticModes

/-! ## Minkowski live-quadratic parameters (Bridge 001I) -/

def bOf (KB : ℝ) : ℝ := 2 - KB

def cs2 (b K2 KB : ℝ) : ℝ := b / (K2 * KB)

def M2 (b Q0 KB : ℝ) : ℝ := b * Q0 ^ 2 / KB

def omegaX2_minkowski (cs2Val M2Val k : ℝ) : ℝ :=
  cs2Val * k ^ 2 + M2Val

def omegaY2_minkowski : ℝ := 0

theorem omegaY2_eq : omegaY2_minkowski = 0 := rfl

theorem omegaX2_pos_of
    {cs2Val M2Val k : ℝ}
    (hcs : 0 < cs2Val) (hM : 0 < M2Val) (_hk : 0 ≤ k) :
    0 < omegaX2_minkowski cs2Val M2Val k := by
  unfold omegaX2_minkowski
  have hk2 : 0 ≤ k ^ 2 := sq_nonneg k
  have h1 : 0 ≤ cs2Val * k ^ 2 := mul_nonneg hcs.le hk2
  linarith

/-! ## T8.1 kinematic pullbacks -/

def kPhys (a k_comov : ℝ) : ℝ := k_comov / a

def hubble (aDot a : ℝ) : ℝ := aDot / a

/-- Candidate FLRW propagating dispersion: Minkowski formula at `k_phys`. -/
def omegaX2_FLRW_candidate (cs2Val M2Val a k_comov : ℝ) : ℝ :=
  omegaX2_minkowski cs2Val M2Val (kPhys a k_comov)

theorem omegaX2_FLRW_eq (cs2Val M2Val a k_comov : ℝ) :
    omegaX2_FLRW_candidate cs2Val M2Val a k_comov =
      cs2Val * (k_comov / a) ^ 2 + M2Val := by
  unfold omegaX2_FLRW_candidate omegaX2_minkowski kPhys
  ring

/-- Nonpropagating sector remains `ω_Y² = 0` under pullback (marker). -/
def omegaY2_FLRW_candidate : ℝ := 0

theorem omegaY2_FLRW_eq : omegaY2_FLRW_candidate = 0 := rfl

/-- Minkowski `C₀` pullback candidate at `k_phys` (T8.1 / T7.5). -/
def C0_pullback (K2 Q0 a k_comov : ℝ) : ℝ :=
  -((K2 * Q0 ^ 2) /
    (8 * (kPhys a k_comov) ^ 2 *
      ((kPhys a k_comov) ^ 2 + K2 * Q0 ^ 2)))

theorem C0_pullback_neg_of
    {K2 Q0 a k_comov : ℝ}
    (hK2 : 0 < K2) (hQ : Q0 ≠ 0) (ha : 0 < a) (hk : 0 < k_comov) :
    C0_pullback K2 Q0 a k_comov < 0 := by
  unfold C0_pullback kPhys
  have hkphys : 0 < k_comov / a := div_pos hk ha
  have hnum : 0 < K2 * Q0 ^ 2 :=
    mul_pos hK2 (sq_pos_of_ne_zero hQ)
  have hden : 0 <
      8 * (k_comov / a) ^ 2 * ((k_comov / a) ^ 2 + K2 * Q0 ^ 2) := by
    have h8 : (0 : ℝ) < 8 := by norm_num
    have hk2 : 0 < (k_comov / a) ^ 2 := sq_pos_of_pos hkphys
    have hsum : 0 < (k_comov / a) ^ 2 + K2 * Q0 ^ 2 := by positivity
    exact mul_pos (mul_pos h8 hk2) hsum
  exact neg_neg_of_pos (div_pos hnum hden)

/-! ## de Sitter kinematic marker -/

/-- Formal de Sitter scale-factor factor `e^{−H t}` stored as a positive real
`expFactor` (Lean does not expand the series here). -/
def kPhys_dS (k_comov expFactor : ℝ) : ℝ := k_comov * expFactor

theorem kPhys_dS_pos {k_comov expFactor : ℝ}
    (hk : 0 < k_comov) (he : 0 < expFactor) :
    0 < kPhys_dS k_comov expFactor :=
  mul_pos hk he

/-- Candidate dS dispersion using `k_phys_dS`. -/
def omegaX2_dS_candidate (cs2Val M2Val k_comov expFactor : ℝ) : ℝ :=
  omegaX2_minkowski cs2Val M2Val (kPhys_dS k_comov expFactor)

/-! ## Hubble-friction ODE marker (presence only) -/

/-- Linear friction template `δ̈ + 3 H δ̇ + ω² δ` — coefficient shapes only. -/
def frictionCoeff (H : ℝ) : ℝ := 3 * H

theorem frictionCoeff_eq (H : ℝ) : frictionCoeff H = 3 * H := rfl

def hubbleFrictionPresent : Prop := True

/-! ## Epistemic ledger -/

/-- Was the FLRW quadratic Hamiltonian derived from the live reduced action
on an FLRW background in this slice? Explicitly **no**. -/
def flrw_quadratic_hamiltonian_derived : Prop := False

/-- Global FLRW/de Sitter stability claimed? Explicitly **no**. -/
def flrw_stability_claimed : Prop := False

/-- Global FLRW/de Sitter runaway / instability claimed? Explicitly **no**. -/
def flrw_instability_claimed : Prop := False

/-- Minkowski `C₀` auto-transfers as an FLRW mode coefficient? **no**. -/
def minkowski_C0_is_flrw_mode_coeff : Prop := False

theorem no_flrw_hamiltonian_derived : ¬ flrw_quadratic_hamiltonian_derived :=
  fun h => nomatch h

theorem no_flrw_stability : ¬ flrw_stability_claimed :=
  fun h => nomatch h

theorem no_flrw_instability : ¬ flrw_instability_claimed :=
  fun h => nomatch h

theorem no_C0_as_flrw_mode : ¬ minkowski_C0_is_flrw_mode_coeff :=
  fun h => nomatch h

theorem t87_ledger :
    hubbleFrictionPresent ∧
    omegaY2_FLRW_candidate = 0 ∧
    ¬ flrw_quadratic_hamiltonian_derived ∧
    ¬ flrw_stability_claimed ∧
    ¬ flrw_instability_claimed ∧
    ¬ minkowski_C0_is_flrw_mode_coeff :=
  ⟨trivial, rfl,
   no_flrw_hamiltonian_derived,
   no_flrw_stability,
   no_flrw_instability,
   no_C0_as_flrw_mode⟩

end ResNova.AeSTFLRWQuadraticModes

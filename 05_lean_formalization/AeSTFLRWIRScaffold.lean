import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# T8.1 — FLRW kinematic IR scaffold (Bridge 001I/001J open #2/#6)

Minkowski IR diagnostics (`C₀(k)`, `k_crit`, Appendix-B kernels) are **not**
automatically valid on an expanding background. This module seals the
kinematic replacement rules and the explicit non-transfer statement:

* physical wavenumber `k_phys = k_comov / a` for scale factor `a > 0`;
* Hubble rate `H = ȧ / a` (formal quotient; positivity when `ȧ, a > 0`);
* Minkowski nonpropagating coefficient `C₀(k)` evaluated at `k_phys` is a
  *candidate pullback*, not a proved FLRW mode coefficient;
* friction / Hubble-drag terms exist in linearised FLRW scalars (marker);
* **no** FLRW stability verdict.

`0 sorry`. Full FLRW quadratic mode analysis is T8.7.
-/

noncomputable section

namespace ResNova.AeSTFLRWIRScaffold

/-- Scale factor `a(t)` (or `a(η)`); must be positive. -/
abbrev ScaleFactor := ℝ

/-- Comoving wavenumber (Fourier label on the spatial slice). -/
abbrev KComov := ℝ

/-- Physical / proper wavenumber on an expanding background. -/
def kPhys (a k_comov : ℝ) : ℝ := k_comov / a

theorem kPhys_eq (a k_comov : ℝ) : kPhys a k_comov = k_comov / a := rfl

theorem kPhys_rescale {a k_comov : ℝ} (ha : 0 < a) (hk : 0 < k_comov) :
    0 < kPhys a k_comov :=
  div_pos hk ha

/-- Hubble rate `H = ȧ / a`. -/
def hubble (aDot a : ℝ) : ℝ := aDot / a

theorem hubble_eq (aDot a : ℝ) : hubble aDot a = aDot / a := rfl

theorem hubble_pos {aDot a : ℝ} (ha : 0 < a) (had : 0 < aDot) :
    0 < hubble aDot a :=
  div_pos had ha

/-- Minkowski `C₀(k)` from T7.5 / Bridge 001I (pullback candidate only). -/
def C0_minkowski (K2 Q0 k : ℝ) : ℝ :=
  -((K2 * Q0 ^ 2) / (8 * k ^ 2 * (k ^ 2 + K2 * Q0 ^ 2)))

/-- Candidate FLRW pullback: evaluate Minkowski `C₀` at `k_phys`.
This is **not** the FLRW mode coefficient until T8.7 derives it. -/
def C0_pullback_candidate (K2 Q0 a k_comov : ℝ) : ℝ :=
  C0_minkowski K2 Q0 (kPhys a k_comov)

theorem C0_pullback_eq (K2 Q0 a k_comov : ℝ) :
    C0_pullback_candidate K2 Q0 a k_comov =
      C0_minkowski K2 Q0 (k_comov / a) := by
  rfl

/-- Explicit non-identification: `k_phys ≠ k_comov` whenever `a ≠ 1`,
`k_comov ≠ 0`, and `a ≠ 0`. -/
theorem kPhys_ne_kComov_of_a_ne_one {a k_comov : ℝ}
    (ha : a ≠ 1) (hk : k_comov ≠ 0) (ha0 : a ≠ 0) :
    kPhys a k_comov ≠ k_comov := by
  unfold kPhys
  intro h
  have h1 : k_comov = k_comov * a := by
    calc
      k_comov = (k_comov / a) * a := (div_mul_cancel₀ k_comov ha0).symm
      _ = k_comov * a := by rw [h]
  have : (1 : ℝ) = a :=
    mul_left_cancel₀ hk (by simpa using h1)
  exact ha this.symm

/-- Hubble-friction marker for linearised FLRW scalars (presence only). -/
def hubbleFrictionMarker : Prop := True

theorem hubble_friction_present : hubbleFrictionMarker := trivial

/-! ## Epistemic non-claims -/

/-- Minkowski `C₀` does **not** auto-transfer to FLRW. -/
def minkowski_C0_auto_transfers_to_FLRW : Prop := False

theorem no_auto_transfer : ¬ minkowski_C0_auto_transfers_to_FLRW :=
  fun h => nomatch h

/-- FLRW/de Sitter quadratic stability is not claimed here (T8.7). -/
def flrw_quadratic_stability_claimed : Prop := False

theorem no_flrw_stability_verdict : ¬ flrw_quadratic_stability_claimed :=
  fun h => nomatch h

theorem epistemic_status :
    hubbleFrictionMarker ∧
    ¬ minkowski_C0_auto_transfers_to_FLRW ∧
    ¬ flrw_quadratic_stability_claimed :=
  ⟨trivial, no_auto_transfer, no_flrw_stability_verdict⟩

end ResNova.AeSTFLRWIRScaffold

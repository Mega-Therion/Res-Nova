import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T18.3 — Canonical pullback `φ = k² P_Y / D²` `[D]`

Source: radial-constraint integrability script (λ_s=0 live branch).
With `D = 2k² + b μ²`, `χ = P_Y/(2D)`, `α = b μ² P_Y / (2 Q₀ D²)`,

`φ := χ - Q₀ α = k² P_Y / D²`.

**Physical ontology (R14):** `P_Y` is the live canonical momentum conjugate
to the Y-channel; `χ,α` are intermediate ADM/canonical chart fields;
`φ` is the AeST scalar perturbation recovered by the live canonical
transformation. `k` is comoving wavenumber; `μ² = 2 K₂ Q₀² / b` mass
scale; `b = 2 - K_B`. Regime: linearized Fourier mode, λ_s=0 branch.
Observable: reconstructed scalar matches the algebraic map used in
Bridge 001M/N. Units: Fourier amplitudes (chart-dependent).

`0 sorry`. ¬nonlinear IFT. ¬full curved Acal.
-/

noncomputable section

namespace ResNova.AeSTCanonicalPullbackPhi

def D (k b mu2 : ℝ) : ℝ := 2 * k ^ 2 + b * mu2
def chi (PY Dval : ℝ) : ℝ := PY / (2 * Dval)
def alpha (b mu2 PY Q0 Dval : ℝ) : ℝ :=
  b * mu2 * PY / (2 * Q0 * Dval ^ 2)
def phi (chiVal Q0 alphaVal : ℝ) : ℝ := chiVal - Q0 * alphaVal

theorem phi_equals_k2_PY_over_D2
    (k b mu2 PY Q0 : ℝ) (hQ : Q0 ≠ 0) (_hD : D k b mu2 ≠ 0) :
    phi (chi PY (D k b mu2)) Q0 (alpha b mu2 PY Q0 (D k b mu2)) =
      k ^ 2 * PY / (D k b mu2) ^ 2 := by
  unfold phi chi alpha D
  field_simp [hQ]
  ring

/-- Concrete witness: k=1, b=1, mu2=1, PY=2, Q0=1 → D=3, φ=2/9. -/
theorem witness_phi :
    phi (chi 2 (D 1 1 1)) 1 (alpha 1 1 2 1 (D 1 1 1)) =
      (1 : ℝ) ^ 2 * 2 / (D 1 1 1) ^ 2 := by
  have hQ : (1 : ℝ) ≠ 0 := by norm_num
  have hD : D (1 : ℝ) 1 1 ≠ 0 := by
    unfold D; norm_num
  simpa using phi_equals_k2_PY_over_D2 1 1 1 2 1 hQ hD

def nonlinear_IFT_claimed : Prop := False
theorem no_IFT : ¬ nonlinear_IFT_claimed := fun h => nomatch h

theorem t183_ledger :
    phi (chi 2 (D 1 1 1)) 1 (alpha 1 1 2 1 (D 1 1 1)) =
      (1 : ℝ) ^ 2 * 2 / (D 1 1 1) ^ 2 ∧
    ¬ nonlinear_IFT_claimed :=
  ⟨witness_phi, no_IFT⟩

end ResNova.AeSTCanonicalPullbackPhi

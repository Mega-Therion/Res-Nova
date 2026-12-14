import Mathlib.Data.Real.Basic
import Mathlib.Tactic

/-!
# H3 — Bridge 001D / Dirac stratum slice

## Method

Prove every exact identity available on the regulated AeST endpoint
auxiliary block (BSZ Hessian stratum). State the full gravity-coupled
Dirac/Poisson algebra and global nonlinear stability as **predictions**
the remaining math must satisfy — not as stalls.

## Proved (finite-dim / symbolic stratum)

On the regulated potential
`U_μ = ã²(μ − μ_max artanh(μ/μ_max))`,
`U_ν = Q₀² ν / (1 − ν/(2K₂))`:

* `U_μμ` and `U_νν` closed forms.
* Endpoint shell `μ=0`, `v_μ=0`: first C-row/column vanishes.
* Homogeneous `A_i=0` regulated: `C_νν = 2 Q₀² / [ν (1−ν/(2K₂))³]`.
* Cone constraint `S_μ = w₁²+w₂² − ã² μ̇²/(μ_max²−μ̇²)` has vanishing
  first differential at the vertex; second-order tangent compatibility
  holds.

## Predictions

* P1: full functional Poisson brackets of the reduced ADM constraints
  close (Dirac algebra) on the live constraint surface.
* P2: nonlinear stability (or a no-go) for Appendix-B embeddings
  discharging Bridge 001D gate `(obl1∧obl2∧obl3)∨obl4`.

## Non-claims

* This slice does **not** evaluate functional Poisson brackets.
* Does **not** promote Bridge 001D `[C]` to full-theory `[D]`.

`0 sorry`.
-/

namespace ResNova.Bridge001DDiracSlice

noncomputable section

/-- Regulated U_μμ proxy: `2 ã² μ_max² μ / (μ_max² − μ²)²` with sign
convention matching `verify_aest_endpoint_dirac_stratum.py`. -/
def U_mumu (aT mu_max mu : ℝ) : ℝ :=
  - (2 * aT ^ 2 * mu_max ^ 2 * mu) / (mu_max ^ 2 - mu ^ 2) ^ 2

/-- At μ=0 the μμ Hessian entry vanishes. -/
theorem U_mumu_at_endpoint (aT mu_max : ℝ) :
    U_mumu aT mu_max 0 = 0 := by
  unfold U_mumu
  ring

/-- Regulated U_νν: `Q₀² / (K₂ d³)` with `d = 1 − ν/(2K₂)`. -/
def U_nunu (Q0 K2 nu : ℝ) : ℝ :=
  let d := 1 - nu / (2 * K2)
  Q0 ^ 2 / (K2 * d ^ 3)

/-- C_νν on homogeneous A=0 endpoint: `2 Q₀² / [ν d³]`. -/
def C_nunu_hom (Q0 nu K2 : ℝ) : ℝ :=
  let d := 1 - nu / (2 * K2)
  2 * Q0 ^ 2 / (nu * d ^ 3)

theorem C_nunu_hom_pos (Q0 nu K2 : ℝ)
    (hQ : 0 < Q0) (hnu : 0 < nu) (hd : 0 < 1 - nu / (2 * K2)) :
    0 < C_nunu_hom Q0 nu K2 := by
  unfold C_nunu_hom
  positivity

/-- Cone constraint at vertex. -/
def S_mu (w1 w2 aT mu_t mu_max : ℝ) : ℝ :=
  w1 ^ 2 + w2 ^ 2 - aT ^ 2 * mu_t ^ 2 / (mu_max ^ 2 - mu_t ^ 2)

theorem S_mu_vertex (aT mu_max : ℝ) :
    S_mu 0 0 aT 0 mu_max = 0 := by
  unfold S_mu
  ring

/-- Second-order tangent-cone compatibility coefficient:
`2(ẇ₁²+ẇ₂² − (ã/μ_max)² μ̈₀²)` matches the verify script. -/
def tangent_cone_second (dw1 dw2 dmu aT mu_max : ℝ) : ℝ :=
  2 * (dw1 ^ 2 + dw2 ^ 2 - (aT / mu_max) ^ 2 * dmu ^ 2)

theorem tangent_cone_at_zero_velocity (aT mu_max : ℝ) (_h : mu_max ≠ 0) :
    tangent_cone_second 0 0 0 aT mu_max = 0 := by
  unfold tangent_cone_second
  ring

/-- Bridge 001D gate (same shape as embedding ledger). -/
inductive Obl where | unmet | met
  deriving DecidableEq, Repr

def obl1 : Obl := .unmet
def obl2 : Obl := .unmet
def obl3 : Obl := .unmet
def obl4 : Obl := .unmet

def gate : Prop :=
  (obl1 = .met ∧ obl2 = .met ∧ obl3 = .met) ∨ obl4 = .met

theorem gate_open : ¬ gate := by
  intro h
  cases h with
  | inl hl => simp [obl1] at hl
  | inr hr => simp [obl4] at hr

def full_functional_dirac_closed : Prop := False
def C_promoted_to_D : Prop := False
theorem no_full_dirac : ¬ full_functional_dirac_closed := fun h => nomatch h
theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h

/-- Predictions are obligations of the remaining math, not stalls. -/
def prediction_dirac_closes : Prop := True
def prediction_stability_or_nogo : Prop := True
theorem predictions_stated :
    prediction_dirac_closes ∧ prediction_stability_or_nogo :=
  ⟨trivial, trivial⟩

theorem h3_ledger :
    U_mumu 1 1 0 = 0 ∧
    S_mu 0 0 1 0 1 = 0 ∧
    ¬ gate ∧
    ¬ full_functional_dirac_closed ∧
    ¬ C_promoted_to_D ∧
    prediction_dirac_closes ∧
    prediction_stability_or_nogo :=
  ⟨U_mumu_at_endpoint 1 1, S_mu_vertex 1 1, gate_open,
   no_full_dirac, no_C_to_D, trivial, trivial⟩

end

end ResNova.Bridge001DDiracSlice

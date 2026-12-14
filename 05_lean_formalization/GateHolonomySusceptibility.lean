import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic

/-!
# The gate as a normalised holonomy, and κ as its susceptibility

Formalises the substrate calculation of `HAMILGRANGIAN_CANONICAL.tex`
§`sec:substrate-holonomy` (2026-09-24).

## Creation frame — read before citing

**The question this answers.** The corpus carried, since 2026-07-22, the
conjecture `θ = ln 2 + α_fs · κ(θ)` ("gate = one-bit floor + EM coupling ×
coherence ceiling"), with an owed calculation: show the `U(1)` fibre contributes
a magnetoelectric coupling with susceptibility *exactly* `κ`. This file proves
the algebraic core of that claim.

**The geometry being encoded (NOT proved here).** The live substrate
`V₂(ℝ³)` is the set of orthonormal 2-frames in `ℝ³`; since `e₃ = e₁ × e₂` is
determined it is `SO(3) ≅ ℝP³`, and `(e₁,e₂) ↦ e₁ ∈ S²` exhibits it as the unit
tangent bundle `UT(S²)`, a `U(1)` bundle of Euler number 2. By Gauss–Bonnet,
Levi-Civita holonomy around a loop bounding area `Ω` is a rotation by `Ω`, and
for a cone of half-angle `φ`, `Ω = 2π(1 − cos φ)`. The gate is then *defined* as
holonomy per full turn, `θ := Ω/2π = 1 − cos φ`.

**Inputs that are NOT derived (this file proves identities, not physics):**

1. **The identification `θ := Ω/2π`** — that the corpus's gate IS this
   normalised holonomy. `[conj]`
2. **Gauss–Bonnet holonomy = enclosed area** — standard, cited, not formalised
   here. `[C]`
3. **That `α_fs` is an angle increment in radians** — the one genuinely physical
   step, and the sharpest remaining gap. NOT used anywhere below. `[O]`
4. **Why the base point is `φ₀ = arccos(1 − ln 2)`** — unexplained. `[O]`

**What IS proved below** is the substitution's consequence: under `θ = 1 − cos φ`
the corpus's independently-defined `κ(θ) = √(θ(2−θ))` equals `sin φ`, equals
`dθ/dφ`, and is the unique function with that property on the relevant range.
The cap-area normalization is explicit as well: once the standard spherical-cap
formula `A = 2πr²(1 − cos φ)` is encoded, `θ` is exactly the cap area measured
in units of the hemisphere area `2πr²`, the radius cancels in the solid-angle
normalization, and `φ = arccos(1 − θ)` is the inverse translation back from gate
fraction to cone half-angle. The spherical measure formula is standard imported
geometry encoded as a definition; it is not derived from measure theory here.

**Non-claims.** No bundle theory, no connection, no curvature, no `α_fs`, no
physical ontology. The words "holonomy" and "susceptibility" name the intended
reading; the theorems are real-analysis identities. Do not cite this as a
derivation of `θ`, of `α_fs`, or of the numerical value `0.7`.

**Scope note.** The document this supports also records (`rem:thetaprov`) that
`θ = 7/10` is *adopted*, not forced — its cited dimension-ratio provenance fails
audit. Nothing here selects a numerical `θ`.

## Contents

* `kappa`                  — `κ(θ) = √(θ(2−θ))`, the two-channel union amplitude
* `kappa_sq`               — `κ² = 1 − (1−θ)²` (the union probability)          `[thm]`
* `pythagorean`            — `κ(θ)² + (1−θ)² = 1`                               `[thm]`
* `kappa_gate_eq_sin`      — `κ(1 − cos φ) = sin φ` for `φ ∈ [0,π]`             `[thm]`
* `susceptibility_eq_kappa`— `d/dφ (1 − cos φ) = κ(1 − cos φ)`                  `[thm]`
* `kappa_unique`           — any `f` with `f(1−cos φ) = sin φ` agrees with `κ`  `[thm]`
* `capArea` / `hemisphereArea` — the cap as `θ` times the hemisphere area `2πr²`
* `normalizedSolidAngle_eq_gate` — `(A/r²)/(2π) = θ`, with the radius cancelled
* `coneHalfAngleFromGate`  — inverse translation `φ = arccos(1 − θ)`            `[thm]`
* `kappa_eq_sin_coneHalfAngleFromGate` — the ceiling read through that inverse   `[thm]`
-/

namespace ResNova.GateHolonomy

open Real

noncomputable section

/-! ## 0. Definitions -/

/-- The two-channel union amplitude `κ(θ) = √(θ(2−θ))`, defined in the corpus by
`κ² = P(at least one of two independent channels aligned)`. -/
def kappa (θ : ℝ) : ℝ := Real.sqrt (θ * (2 - θ))

/-- The gate as normalised holonomy: `θ(φ) = Ω/2π = 1 − cos φ`. -/
def gate (φ : ℝ) : ℝ := 1 - Real.cos φ

/-! ## 1. The union reading -/

/-- `κ² = 1 − (1−θ)²`: the probability that at least one of two independent
channels, each aligning with probability `θ`, aligns. -/
theorem kappa_sq {θ : ℝ} (h0 : 0 ≤ θ) (h2 : θ ≤ 2) :
    kappa θ ^ 2 = 1 - (1 - θ) ^ 2 := by
  have hnn : 0 ≤ θ * (2 - θ) := mul_nonneg h0 (by linarith)
  rw [kappa, Real.sq_sqrt hnn]
  ring

/-- **Pythagorean form.** `κ(θ)² + (1−θ)² = 1`: with `κ = sin φ` the loop radius
and `1−θ = cos φ` its height, this is the unit sphere. -/
theorem pythagorean {θ : ℝ} (h0 : 0 ≤ θ) (h2 : θ ≤ 2) :
    kappa θ ^ 2 + (1 - θ) ^ 2 = 1 := by
  rw [kappa_sq h0 h2]; ring

/-! ## 2. The gate is the solid angle, and κ is the sine -/

/-- The gate lies in `[0,2]`, so `κ ∘ gate` is always defined. -/
theorem gate_mem (φ : ℝ) : 0 ≤ gate φ ∧ gate φ ≤ 2 := by
  constructor
  · have := Real.cos_le_one φ; unfold gate; linarith
  · have := Real.neg_one_le_cos φ; unfold gate; linarith

/-- **`κ(1 − cos φ) = sin φ`** for `φ ∈ [0,π]`, where `sin φ ≥ 0`.

This is the substitution's content: the corpus's `κ`, defined from a union
probability, is the sine of the cone half-angle. -/
theorem kappa_gate_eq_sin {φ : ℝ} (h0 : 0 ≤ φ) (hπ : φ ≤ π) :
    kappa (gate φ) = Real.sin φ := by
  have hs : 0 ≤ Real.sin φ := Real.sin_nonneg_of_nonneg_of_le_pi h0 hπ
  have hpy : Real.sin φ ^ 2 + Real.cos φ ^ 2 = 1 := Real.sin_sq_add_cos_sq φ
  have : gate φ * (2 - gate φ) = Real.sin φ ^ 2 := by
    unfold gate; nlinarith [hpy]
  rw [kappa, this, Real.sqrt_sq hs]

/-! ## 3. The susceptibility -/

/-- **The claim that was owed.** The derivative of the gate with respect to the
cone half-angle is exactly `κ` evaluated at that gate:
`dθ/dφ = κ(θ)`, for every `φ ∈ [0,π]`.

This is an identity in `φ`, not a numerical coincidence at one point. -/
theorem susceptibility_eq_kappa {φ : ℝ} (h0 : 0 ≤ φ) (hπ : φ ≤ π) :
    HasDerivAt gate (kappa (gate φ)) φ := by
  have hc : HasDerivAt gate (- -Real.sin φ) φ :=
    (Real.hasDerivAt_cos φ).const_sub 1
  rw [neg_neg] at hc
  rw [kappa_gate_eq_sin h0 hπ]
  exact hc

/-- Derivative form, for rewriting. -/
theorem deriv_gate {φ : ℝ} (h0 : 0 ≤ φ) (hπ : φ ≤ π) :
    deriv gate φ = kappa (gate φ) :=
  (susceptibility_eq_kappa h0 hπ).deriv

/-- **Uniqueness.** Any `f` satisfying `f (1 − cos φ) = sin φ` on `[0,π]` agrees
with `κ` there. So `κ` is not one choice among many — the geometry forces it. -/
theorem kappa_unique (f : ℝ → ℝ)
    (hf : ∀ φ : ℝ, 0 ≤ φ → φ ≤ π → f (gate φ) = Real.sin φ)
    {φ : ℝ} (h0 : 0 ≤ φ) (hπ : φ ≤ π) :
    f (gate φ) = kappa (gate φ) := by
  rw [hf φ h0 hπ, kappa_gate_eq_sin h0 hπ]

/-- The loop radius/height decomposition: `κ = sin φ` and `1 − θ = cos φ`. -/
theorem height_eq_cos (φ : ℝ) : 1 - gate φ = Real.cos φ := by
  unfold gate; ring



/-! ## 4. Cap area: the `2πr²` normalization -/

/-- Area of a hemisphere of radius `r`: `2πr²`. -/
def hemisphereArea (r : ℝ) : ℝ := 2 * Real.pi * r ^ 2

/-- Area of the spherical cap cut out by cone half-angle `φ` on a sphere of
radius `r`: `A = 2πr²(1 − cos φ)`. This is the standard cap-area formula encoded
as a definition, not a measure-theoretic derivation. -/
def capArea (r φ : ℝ) : ℝ := 2 * Real.pi * r ^ 2 * gate φ

/-- The gate is the cap area measured in units of the hemisphere area. -/
theorem capArea_eq_gate_mul_hemisphereArea (r φ : ℝ) :
    capArea r φ = gate φ * hemisphereArea r := by
  unfold capArea hemisphereArea
  ring

/-- Conversely, dividing cap area by hemisphere area returns the gate. -/
theorem capArea_div_hemisphereArea_eq_gate {r φ : ℝ} (hr : r ≠ 0) :
    capArea r φ / hemisphereArea r = gate φ := by
  have hden : hemisphereArea r ≠ 0 := by
    unfold hemisphereArea
    exact mul_ne_zero (mul_ne_zero (by norm_num : (2:ℝ) ≠ 0) Real.pi_ne_zero) (pow_ne_zero 2 hr)
  rw [capArea_eq_gate_mul_hemisphereArea]
  field_simp [hden]

/-- The sphere radius cancels in the solid-angle normalization:
`A/r² = 2π(1 − cos φ)`. -/
theorem solidAngle_eq_two_pi_gate {r φ : ℝ} (hr : r ≠ 0) :
    capArea r φ / r ^ 2 = 2 * Real.pi * gate φ := by
  unfold capArea
  field_simp [Real.pi_ne_zero, pow_ne_zero 2 hr]

/-- Normalizing the solid angle by one full turn returns the gate:
`(A/r²)/(2π) = 1 − cos φ`. -/
theorem normalizedSolidAngle_eq_gate {r φ : ℝ} (hr : r ≠ 0) :
    (capArea r φ / r ^ 2) / (2 * Real.pi) = gate φ := by
  rw [solidAngle_eq_two_pi_gate hr]
  field_simp [Real.pi_ne_zero]

/-- At `φ = π/2` the cap is exactly a hemisphere, hence the area `2πr²`. -/
theorem capArea_half_pi_eq_hemisphereArea (r : ℝ) :
    capArea r (Real.pi / 2) = hemisphereArea r := by
  unfold capArea hemisphereArea gate
  rw [Real.cos_pi_div_two]
  ring

/-- Same inversion as `capArea_div_hemisphereArea_eq_gate`, written with the gate
on the left: `θ` is a fraction of hemisphere area. -/
theorem gate_eq_capArea_fraction {r φ : ℝ} (hr : r ≠ 0) :
    gate φ = capArea r φ / hemisphereArea r := by
  rw [capArea_div_hemisphereArea_eq_gate hr]

/-- Inverse translation from a normalized cap fraction/gate value to the cone
half-angle that produces it. -/
def coneHalfAngleFromGate (θ : ℝ) : ℝ := Real.arccos (1 - θ)

/-- Forward round trip: the cone angle recovered from `θ` has gate `θ`. -/
theorem gate_coneHalfAngleFromGate {θ : ℝ} (h0 : 0 ≤ θ) (h2 : θ ≤ 2) :
    gate (coneHalfAngleFromGate θ) = θ := by
  unfold gate coneHalfAngleFromGate
  have hx1 : -1 ≤ 1 - θ := by linarith
  have hx2 : 1 - θ ≤ 1 := by linarith
  rw [Real.cos_arccos hx1 hx2]
  ring

/-- Backward round trip: recovering the angle from `gate φ` returns `φ` on the
principal cone range `[0,π]`. -/
theorem coneHalfAngleFromGate_gate {φ : ℝ} (h0 : 0 ≤ φ) (hπ : φ ≤ Real.pi) :
    coneHalfAngleFromGate (gate φ) = φ := by
  unfold coneHalfAngleFromGate gate
  have hrewrite : 1 - (1 - Real.cos φ) = Real.cos φ := by ring
  rw [hrewrite, Real.arccos_cos h0 hπ]

/-- The ceiling read through the inverse cap translation is the sine of the cone
half-angle. This repackages `kappa_gate_eq_sin` as a theorem about `θ` itself. -/
theorem kappa_eq_sin_coneHalfAngleFromGate {θ : ℝ} (h0 : 0 ≤ θ) (h2 : θ ≤ 2) :
    kappa θ = Real.sin (coneHalfAngleFromGate θ) := by
  calc
    kappa θ = kappa (gate (coneHalfAngleFromGate θ)) := by
      congr 1
      exact (gate_coneHalfAngleFromGate h0 h2).symm
    _ = Real.sin (coneHalfAngleFromGate θ) :=
      kappa_gate_eq_sin (Real.arccos_nonneg _) (Real.arccos_le_pi _)


/-! ## 5. Conditional ADCCL threshold band

The physical identification of this module's kappa with the ADCCL chiral invariant
chi is not assumed or proved here. The next result is only the exact real-algebra
consequence of the conditional premise kappa(theta) >= 1/sqrt(2).
-/

/-- The exact square of the geometric threshold. -/
theorem one_over_sqrt_two_sq :
    (1 / Real.sqrt 2) ^ 2 = (1 / 2 : ℝ) := by
  rw [div_pow, one_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]

/-- A symmetric two-sided interval is equivalent to the corresponding
absolute-value square bound. -/
theorem theta_band_iff_square {θ c : ℝ} (hc : 0 ≤ c) :
    (1 - c ≤ θ ∧ θ ≤ 1 + c) ↔ (1 - θ) ^ 2 ≤ c ^ 2 := by
  constructor
  · rintro ⟨hlo, hhi⟩
    have hxlo : -c ≤ 1 - θ := by linarith
    have hxhi : 1 - θ ≤ c := by linarith
    nlinarith
  · intro hs
    constructor
    · by_contra h
      have hx : 0 < (1 - θ) - c := by linarith
      have hy : 0 < (1 - θ) + c := by linarith [hc]
      have hprod := mul_pos hx hy
      nlinarith
    · by_contra h
      have hx : 0 < c - (1 - θ) := by linarith
      have hy : 0 < -((1 - θ) + c) := by linarith
      have hprod := mul_pos hx hy
      nlinarith

/-- Conditional O8 theorem. On 0 <= theta <= 2, the premise
kappa(theta) >= 1/sqrt(2) is equivalent to the two-sided band
1 - 1/sqrt(2) <= theta <= 1 + 1/sqrt(2).

This proves the band from the assumed inequality; it does not establish
kappa = chi, does not independently measure chi, and does not select theta = 0.70.
-/
theorem kappa_ge_invsqrt2_iff_theta_band {θ : ℝ}
    (h0 : 0 ≤ θ) (h2 : θ ≤ 2) :
    1 / Real.sqrt 2 ≤ kappa θ ↔
      1 - 1 / Real.sqrt 2 ≤ θ ∧ θ ≤ 1 + 1 / Real.sqrt 2 := by
  let c : ℝ := 1 / Real.sqrt 2
  have hc : 0 < c := by
    dsimp [c]
    positivity
  have hc_nonneg : 0 ≤ c := le_of_lt hc
  have hc_sq : c ^ 2 = 1 / 2 := by
    dsimp [c]
    exact one_over_sqrt_two_sq
  have hk_nonneg : 0 ≤ kappa θ := by
    unfold kappa
    positivity
  have hk_sq : kappa θ ^ 2 = 1 - (1 - θ) ^ 2 := kappa_sq h0 h2
  constructor
  · intro h
    have hprod : 0 ≤ (kappa θ - c) * (kappa θ + c) :=
      mul_nonneg (sub_nonneg.mpr h) (add_nonneg hk_nonneg hc_nonneg)
    have hsq : c ^ 2 ≤ kappa θ ^ 2 := by nlinarith
    have htheta : (1 - θ) ^ 2 ≤ c ^ 2 := by
      rw [hc_sq, hk_sq] at hsq
      linarith
    have hband := (theta_band_iff_square hc_nonneg).2 htheta
    simpa [c] using hband
  · intro hband
    have htheta : (1 - θ) ^ 2 ≤ c ^ 2 :=
      (theta_band_iff_square hc_nonneg).1 (by simpa [c] using hband)
    have hsq : c ^ 2 ≤ kappa θ ^ 2 := by
      rw [hc_sq, hk_sq]
      linarith
    by_contra h
    have hgt : 0 < c - kappa θ := by linarith
    have hsum : 0 < c + kappa θ := add_pos_of_pos_of_nonneg hc hk_nonneg
    have hprod := mul_pos hgt hsum
    nlinarith

#print axioms one_over_sqrt_two_sq
#print axioms theta_band_iff_square
#print axioms kappa_ge_invsqrt2_iff_theta_band

/-! ## 5. Axiom audit -/

#print axioms kappa_sq
#print axioms pythagorean
#print axioms gate_mem
#print axioms kappa_gate_eq_sin
#print axioms susceptibility_eq_kappa
#print axioms deriv_gate
#print axioms kappa_unique
#print axioms height_eq_cos
#print axioms capArea_eq_gate_mul_hemisphereArea
#print axioms capArea_div_hemisphereArea_eq_gate
#print axioms solidAngle_eq_two_pi_gate
#print axioms normalizedSolidAngle_eq_gate
#print axioms capArea_half_pi_eq_hemisphereArea
#print axioms gate_eq_capArea_fraction
#print axioms gate_coneHalfAngleFromGate
#print axioms coneHalfAngleFromGate_gate
#print axioms kappa_eq_sin_coneHalfAngleFromGate

end

end ResNova.GateHolonomy

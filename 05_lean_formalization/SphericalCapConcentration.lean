import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Tactic
import GateHolonomySusceptibility

/-!
# Spherical cap measure concentration: first machine-checked rungs

Geometric measure concentration on the unit sphere `Sⁿ ⊂ ℝⁿ⁺¹`, built on the cap
geometry already machine-checked in `GateHolonomySusceptibility.lean` (gate
`φ ↦ 1 − cos φ`, cap area `2Real.pir²(1 − cos φ)`, hemisphere area `2Real.pir²`).

## The object

For the unit `n`-sphere, write the polar exponent `m = n − 1` and the polar angle
`θ` from the north pole. The surface measure of `Sⁿ` in polar coordinates is
`sinᵐθ dθ × σ(Sⁿ⁻¹)`, so the polar cap of half-angle `φ` carries the fraction

  `polarCapFraction m φ = (∫₀^φ sinᵐθ dθ) / (∫₀^Real.pi sinᵐθ dθ)`.

Every theorem below is a statement about that ratio of **interval integrals**, i.e.
genuine one-dimensional Lebesgue measure, not an algebraic inequality renamed. The
reduction of the `n`-dimensional surface measure to this one-dimensional integral is
the standard polar-coordinate factorisation; it is taken as a `[C]` input (see
"Walls" below), not reproved here.

## Rung 1(a) — exact closed forms `[P]`

* `polarCapFraction_zero`: `m = 0` (circle `S¹`, arc): `φ/Real.pi`.
* `polarCapFraction_one`: `m = 1` (`S²`, area): `(1 − cos φ)/2`.
* `polarCapFraction_two`: `m = 2` (`S³`, volume-of-surface): `(φ − sin φ cos φ)/Real.pi`.
* `polarCapFraction_one_eq_half_gate`: the `S²` form is **exactly half** the
  cap/hemisphere normalisation `gate φ = 1 − cos φ` already proved in
  `GateHolonomySusceptibility` — the consistency check between the full-sphere
  reading and the cap/hemisphere reading.
* `capArea_fraction_fullSphere`: the same consistency stated on the existing
  geometric objects `capArea`, `hemisphereArea` (a cap is that fraction of the whole
  sphere's area).

## Rung 1(b) — monotone shrinkage in dimension `[P]`

* `polarCapFraction_half_pi`: at `φ = Real.pi/2` the fraction is exactly `1/2` for every
  `m` — the hemisphere is always half the sphere (uses the reflection symmetry
  `θ ↦ Real.pi − θ`).
* `polarCapFraction_antitone_succ`: for `0 ≤ φ ≤ Real.pi/2`, increasing the polar exponent
  never increases the cap fraction, `F(m+1)(φ) ≤ F(m)(φ)`.
* `polarCapFraction_antitone_dim`: hence `F` is antitone in the polar exponent on
  `[0, Real.pi/2]`.

The proof of the successor step is elementary and does **not** use Fubini: with
`A(m) = ∫₀^φ sinᵐ` and `B(m) = ∫₀^{Real.pi/2} sinᵐ`, the ratio `A/B` shrinks because
`sin` is increasing on `[0, Real.pi/2]`, so on `[0, φ]` we have `sin^{m+1} ≤ sin φ · sinᵐ`
while on `[φ, Real.pi/2]` we have `sin φ · sinᵐ ≤ sin^{m+1}`. Multiplying the two
pointwise bounds by the (nonnegative) complementary integrals gives
`A(m+1)(B(m) − A(m)) ≤ A(m)(B(m+1) − A(m+1))`, which rearranges to
`A(m+1)B(m) ≤ A(m)B(m+1)`.

## Rung 1(c) — exponential-in-dimension decay `[P]`

* `sphereIntegral_ge`: `(Real.pi/2)(√2/2)ᵐ ≤ ∫₀^Real.pi sinᵐ` (the integrand is at least
  `(√2/2)ᵐ` on the middle half `[Real.pi/4, Real.pi/2]`).
* `polarCapFraction_geometric_bound`: for `0 ≤ φ ≤ Real.pi/4`,

    `polarCapFraction m φ ≤ (2φ/Real.pi) · (√2 sin φ)ᵐ`.

  The base `√2 sin φ` is `< 1` exactly when `φ < Real.pi/4`, so this is genuine geometric
  decay in the polar exponent, with an explicit constant.
* `polarCapFraction_tendsto_zero`: consequently, for `0 ≤ φ < Real.pi/4` the cap fraction
  tends to `0` as `m → ∞`. This is the honest concentration statement available at
  this reach: the mass of the sphere within angle `φ` of any fixed axis vanishes.

## Rung 2 fragment — toward orthogonality of random directions `[P]`, partial

* `polarCapFraction_tendsto_zero` above is the concentration half of Rung 2 stated
  for the cap measure: directions crowd toward the equator, i.e. toward cosine `0`.
* `sphere2_mean_cos_sq`: on `S²` the mean of `cos²θ` is exactly `1/3`, the `n = 2`
  instance of the classical `1/(n+1)` second moment that drives that crowding.

The general-`n` statement `E[cos²] = 1/(n+1)` and the product-measure (two
independent directions) statement are **not** proved here; see the walls.

## Walls (mapped, not hidden)

1. **Polar-coordinate factorisation `[C]`.** That the `n`-sphere's surface measure
   is `σ(Sⁿ⁻¹) · sinᵐθ dθ` with `m = n − 1` is standard geometry, taken as imported
   mathematics. Mathlib does not carry a ready-made spherical-coordinate
   Jacobian for `Sⁿ`; this module therefore works with the one-dimensional polar
   integral, which is what the factorisation reduces every cap question to.
2. **Sharp isoperimetric concentration `[O]` here.** Lévy's spherical isoperimetric
   inequality (cap fraction `≤ exp(−nφ²/2)` for `φ ≤ Real.pi/2`) is the sharp statement.
   It is not in Mathlib and is not proved here. The geometric bound above is valid
   only for `φ ≤ Real.pi/4` and decays like `(√2 sin φ)ᵐ`, which is slower than Lévy's
   rate; the gap between the two is exactly the gap between an elementary slice
   estimate and Lévy's theorem.
3. **Full range `φ ∈ [Real.pi/4, Real.pi/2)` `[O]` here.** The decay proof uses the crude
   denominator floor `(√2/2)ᵐ`, which is useless past `Real.pi/4`. Extending decay to the
   whole range needs Wallis-type asymptotics for `∫₀^Real.pi sinᵐ` or Lévy's theorem;
   neither is landed here.
4. **Probabilistic form `[O]` here.** No probability space of random directions is
   constructed, no independence is asserted, and no almost-sure statement is made.
   The theorems are statements about the normalised surface measure of a
   deterministic geometric set.

## Non-claims

* No physical, cosmological or cognitive content. In particular this module says
  nothing about `κ`, the gate's provenance, or any measured threshold; it is pure
  sphere geometry, and the interpretation layer lives elsewhere.
* No claim that the elementary bound here is sharp, or that it implies Lévy
  concentration.
* No claim about the exact value of the cap fraction for `m ≥ 3`.
-/

noncomputable section

open MeasureTheory intervalIntegral

namespace ResNova.SphericalCap

/-! ## 0. The polar cap integral and the cap fraction -/

/-- `∫₀^φ sinᵐθ dθ`: the unnormalised polar cap integral at polar exponent `m`. -/
def capIntegral (m : ℕ) (φ : ℝ) : ℝ := ∫ θ in (0 : ℝ)..φ, Real.sin θ ^ m

/-- `∫₀^Real.pi sinᵐθ dθ`: the total polar integral (the sphere's area up to the
constant `σ(Sⁿ⁻¹)`). -/
def sphereIntegral (m : ℕ) : ℝ := ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ ^ m

/-- `∫₀^{Real.pi/2} sinᵐθ dθ`: the hemisphere's polar integral. -/
def hemiIntegral (m : ℕ) : ℝ := ∫ θ in (0 : ℝ)..(Real.pi / 2), Real.sin θ ^ m

/-- The polar cap fraction of the unit `n`-sphere at polar exponent `m = n − 1`
and cap half-angle `φ`. -/
def polarCapFraction (m : ℕ) (φ : ℝ) : ℝ := capIntegral m φ / sphereIntegral m

/-! ## 1. Basic positivity and the hemisphere splitting -/

private lemma intervalIntegrable_sin_pow (m : ℕ) (a b : ℝ) :
    IntervalIntegrable (fun θ : ℝ => Real.sin θ ^ m) volume a b :=
  (Real.continuous_sin.pow m).intervalIntegrable a b

theorem sphereIntegral_pos (m : ℕ) : 0 < sphereIntegral m := by
  have h := integral_sin_pow_pos m
  simpa [sphereIntegral] using h

/-- The reflection `θ ↦ Real.pi − θ` identifies the second half of the polar integral
with the first: `∫_{Real.pi/2}^{Real.pi} sinᵐ = ∫₀^{Real.pi/2} sinᵐ`. -/
theorem integral_sin_pow_half_pi_eq (m : ℕ) :
    (∫ θ in (Real.pi / 2)..Real.pi, Real.sin θ ^ m) = hemiIntegral m := by
  have h := intervalIntegral.integral_comp_sub_left (fun θ : ℝ => Real.sin θ ^ m) Real.pi
    (a := Real.pi / 2) (b := Real.pi)
  have hb : Real.pi - Real.pi / 2 = Real.pi / 2 := by ring
  simp only [Real.sin_pi_sub, sub_self, hb] at h
  simpa [hemiIntegral] using h

/-- The sphere's polar integral is twice the hemisphere's. -/
theorem sphereIntegral_eq_two_mul_hemi (m : ℕ) :
    sphereIntegral m = 2 * hemiIntegral m := by
  have hsplit : sphereIntegral m =
      hemiIntegral m + ∫ θ in (Real.pi / 2)..Real.pi, Real.sin θ ^ m := by
    rw [sphereIntegral, hemiIntegral,
      ← intervalIntegral.integral_add_adjacent_intervals
        (intervalIntegrable_sin_pow m 0 (Real.pi / 2)) (intervalIntegrable_sin_pow m (Real.pi / 2) Real.pi)]
  rw [hsplit, integral_sin_pow_half_pi_eq]
  ring

theorem hemiIntegral_pos (m : ℕ) : 0 < hemiIntegral m := by
  have h1 := sphereIntegral_eq_two_mul_hemi m
  have h2 := sphereIntegral_pos m
  linarith

/-! ## 2. Rung 1(a): exact closed forms in low dimension -/

/-- `m = 0`, the circle `S¹`: the cap is an arc of length `φ`, so the fraction is
`φ/Real.pi`. -/
theorem polarCapFraction_zero (φ : ℝ) : polarCapFraction 0 φ = φ / Real.pi := by
  simp [polarCapFraction, capIntegral, sphereIntegral]

/-- `m = 1`, the 2-sphere `S²`: the cap fraction is `(1 − cos φ)/2`. -/
theorem polarCapFraction_one (φ : ℝ) :
    polarCapFraction 1 φ = (1 - Real.cos φ) / 2 := by
  have h1 : capIntegral 1 φ = 1 - Real.cos φ := by
    simp only [capIntegral, pow_one]
    rw [integral_sin, Real.cos_zero]
  have h2 : sphereIntegral 1 = 2 := by
    simp only [sphereIntegral, pow_one]
    rw [integral_sin, Real.cos_zero, Real.cos_pi]
    norm_num
  rw [polarCapFraction, h1, h2]

/-- `m = 2`, the 3-sphere `S³`: the cap fraction is `(φ − sin φ cos φ)/Real.pi`. -/
theorem polarCapFraction_two (φ : ℝ) :
    polarCapFraction 2 φ = (φ - Real.sin φ * Real.cos φ) / Real.pi := by
  have h1 : capIntegral 2 φ = (φ - Real.sin φ * Real.cos φ) / 2 := by
    rw [capIntegral, integral_sin_sq, Real.sin_zero, Real.cos_zero]
    ring
  have h2 : sphereIntegral 2 = Real.pi / 2 := by
    rw [sphereIntegral, integral_sin_sq, Real.sin_zero, Real.cos_zero, Real.sin_pi,
      Real.cos_pi]
    ring
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  rw [polarCapFraction, h1, h2]
  field_simp

/-- **Consistency with the existing cap/hemisphere normalisation.** The `S²` cap
fraction of the full sphere is exactly half the `gate φ = 1 − cos φ` of
`GateHolonomySusceptibility`, which is the cap fraction of a *hemisphere*. -/
theorem polarCapFraction_one_eq_half_gate (φ : ℝ) :
    polarCapFraction 1 φ = GateHolonomy.gate φ / 2 := by
  rw [polarCapFraction_one, GateHolonomy.gate]

/-- The same consistency check stated on the existing geometric objects: a cap of
half-angle `φ` covers `polarCapFraction 1 φ` of the whole sphere's area, and the
whole sphere's area is `2 × hemisphereArea`. -/
theorem capArea_fraction_fullSphere {r φ : ℝ} (hr : r ≠ 0) :
    GateHolonomy.capArea r φ / (2 * GateHolonomy.hemisphereArea r)
      = polarCapFraction 1 φ := by
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  rw [polarCapFraction_one, GateHolonomy.capArea, GateHolonomy.hemisphereArea,
    GateHolonomy.gate]
  field_simp

/-! ## 3. Rung 1(b): monotone shrinkage in dimension -/

/-- The hemisphere is always exactly half the sphere, at every polar exponent. -/
theorem polarCapFraction_half_pi (m : ℕ) :
    polarCapFraction m (Real.pi / 2) = 1 / 2 := by
  have hW : sphereIntegral m = 2 * hemiIntegral m := sphereIntegral_eq_two_mul_hemi m
  have hA : capIntegral m (Real.pi / 2) = hemiIntegral m := rfl
  have hp : hemiIntegral m ≠ 0 := ne_of_gt (hemiIntegral_pos m)
  rw [polarCapFraction, hA, hW]
  field_simp

/-- Pointwise slice bound: on `[0, φ]` with `φ ≤ Real.pi/2`, raising the power of `sin`
costs at most a factor `sin φ`. -/
theorem capIntegral_succ_le_sin_mul (m : ℕ) {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ ≤ Real.pi / 2) :
    capIntegral (m + 1) φ ≤ Real.sin φ * capIntegral m φ := by
  have hsinφ_nn : 0 ≤ Real.sin φ := Real.sin_nonneg_of_nonneg_of_le_pi h0 (hφ.trans (by linarith [Real.pi_pos]))
  have hmono : capIntegral (m + 1) φ
      ≤ ∫ θ in (0 : ℝ)..φ, Real.sin φ * Real.sin θ ^ m := by
    refine integral_mono_on h0 (intervalIntegrable_sin_pow (m + 1) 0 φ) ?_ ?_
    · exact (continuous_const.mul (Real.continuous_sin.pow m)).intervalIntegrable 0 φ
    · intro θ hθ
      obtain ⟨hθ0, hθφ⟩ := hθ
      have hsinθ_nn : 0 ≤ Real.sin θ :=
        Real.sin_nonneg_of_nonneg_of_le_pi hθ0 (hθφ.trans (hφ.trans (by linarith [Real.pi_pos])))
      have hsin : Real.sin θ ≤ Real.sin φ :=
        Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith [Real.pi_pos]) hφ hθφ
      calc Real.sin θ ^ (m + 1) = Real.sin θ ^ m * Real.sin θ := by ring
        _ ≤ Real.sin θ ^ m * Real.sin φ := mul_le_mul_of_nonneg_left hsin (pow_nonneg hsinθ_nn m)
        _ = Real.sin φ * Real.sin θ ^ m := by ring
  rwa [intervalIntegral.integral_const_mul] at hmono

/-- Complementary slice bound on the hemisphere tail `[φ, Real.pi/2]`: there `sin` is at
least `sin φ`, so the higher power is at least `sin φ` times the lower one. -/
theorem hemiIntegral_sub_capIntegral_succ_ge (m : ℕ) {φ : ℝ} (h0 : 0 ≤ φ)
    (hφ : φ ≤ Real.pi / 2) :
    Real.sin φ * (hemiIntegral m - capIntegral m φ)
      ≤ hemiIntegral (m + 1) - capIntegral (m + 1) φ := by
  have htail : ∀ k : ℕ, hemiIntegral k - capIntegral k φ
      = ∫ θ in φ..(Real.pi / 2), Real.sin θ ^ k := by
    intro k
    rw [hemiIntegral, capIntegral,
      ← intervalIntegral.integral_add_adjacent_intervals
        (intervalIntegrable_sin_pow k 0 φ) (intervalIntegrable_sin_pow k φ (Real.pi / 2))]
    ring
  rw [htail m, htail (m + 1), ← intervalIntegral.integral_const_mul]
  refine integral_mono_on hφ
    ((continuous_const.mul (Real.continuous_sin.pow m)).intervalIntegrable φ (Real.pi / 2))
    (intervalIntegrable_sin_pow (m + 1) φ (Real.pi / 2)) ?_
  · intro θ hθ
    obtain ⟨hθ1, hθ2⟩ := hθ
    have hsinθ_nn : 0 ≤ Real.sin θ :=
      Real.sin_nonneg_of_nonneg_of_le_pi (h0.trans hθ1) (hθ2.trans (by linarith [Real.pi_pos]))
    have hsin : Real.sin φ ≤ Real.sin θ :=
      Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith [Real.pi_pos]) hθ2 hθ1
    calc Real.sin φ * Real.sin θ ^ m ≤ Real.sin θ * Real.sin θ ^ m :=
          mul_le_mul_of_nonneg_right hsin (pow_nonneg hsinθ_nn m)
      _ = Real.sin θ ^ (m + 1) := by ring

/-- The ratio of cap integral to hemisphere integral is antitone in the polar
exponent on `[0, Real.pi/2]`. -/
theorem capRatio_antitone_succ (m : ℕ) {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ ≤ Real.pi / 2) :
    capIntegral (m + 1) φ / hemiIntegral (m + 1) ≤ capIntegral m φ / hemiIntegral m := by
  have hB0 : 0 < hemiIntegral m := hemiIntegral_pos m
  have hB1 : 0 < hemiIntegral (m + 1) := hemiIntegral_pos (m + 1)
  have hA0 : 0 ≤ capIntegral m φ :=
    integral_nonneg h0 fun θ hθ =>
      pow_nonneg (Real.sin_nonneg_of_nonneg_of_le_pi hθ.1
        (hθ.2.trans (hφ.trans (by linarith [Real.pi_pos])))) m
  have hstep1 := capIntegral_succ_le_sin_mul m h0 hφ
  have hstep2 := hemiIntegral_sub_capIntegral_succ_ge m h0 hφ
  have htail0 : hemiIntegral m - capIntegral m φ
      = ∫ θ in φ..(Real.pi / 2), Real.sin θ ^ m := by
    rw [hemiIntegral, capIntegral,
      ← intervalIntegral.integral_add_adjacent_intervals
        (intervalIntegrable_sin_pow m 0 φ) (intervalIntegrable_sin_pow m φ (Real.pi / 2))]
    ring
  have hT0 : 0 ≤ hemiIntegral m - capIntegral m φ := by
    rw [htail0]
    exact integral_nonneg hφ fun θ hθ =>
      pow_nonneg (Real.sin_nonneg_of_nonneg_of_le_pi (h0.trans hθ.1)
        (hθ.2.trans (by linarith [Real.pi_pos]))) m
  have hprod1 : capIntegral (m + 1) φ * (hemiIntegral m - capIntegral m φ)
      ≤ Real.sin φ * capIntegral m φ * (hemiIntegral m - capIntegral m φ) :=
    mul_le_mul_of_nonneg_right hstep1 hT0
  have hprod2 : Real.sin φ * (hemiIntegral m - capIntegral m φ) * capIntegral m φ
      ≤ (hemiIntegral (m + 1) - capIntegral (m + 1) φ) * capIntegral m φ :=
    mul_le_mul_of_nonneg_right hstep2 hA0
  rw [div_le_div_iff₀ hB1 hB0]
  nlinarith [hprod1, hprod2, hB0, hB1, hA0]

/-- **Monotone shrinkage.** Raising the polar exponent by one never increases the
cap fraction, for `0 ≤ φ ≤ Real.pi/2`. -/
theorem polarCapFraction_antitone_succ (m : ℕ) {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ ≤ Real.pi / 2) :
    polarCapFraction (m + 1) φ ≤ polarCapFraction m φ := by
  have hW0 : sphereIntegral m = 2 * hemiIntegral m := sphereIntegral_eq_two_mul_hemi m
  have hW1 : sphereIntegral (m + 1) = 2 * hemiIntegral (m + 1) :=
    sphereIntegral_eq_two_mul_hemi (m + 1)
  have hp0 : hemiIntegral m ≠ 0 := ne_of_gt (hemiIntegral_pos m)
  have hp1 : hemiIntegral (m + 1) ≠ 0 := ne_of_gt (hemiIntegral_pos (m + 1))
  have hratio := capRatio_antitone_succ m h0 hφ
  rw [polarCapFraction, polarCapFraction, hW1, hW0]
  have h2 : capIntegral (m + 1) φ / (2 * hemiIntegral (m + 1))
      = (capIntegral (m + 1) φ / hemiIntegral (m + 1)) / 2 := by
    field_simp
  have h3 : capIntegral m φ / (2 * hemiIntegral m)
      = (capIntegral m φ / hemiIntegral m) / 2 := by
    field_simp
  rw [h2, h3]
  linarith

/-- Antitonicity in the polar exponent, for any two exponents. -/
theorem polarCapFraction_antitone_dim {k m : ℕ} {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ ≤ Real.pi / 2)
    (h : k ≤ m) : polarCapFraction m φ ≤ polarCapFraction k φ := by
  induction h with
  | refl => exact le_rfl
  | step _ ih => exact (polarCapFraction_antitone_succ _ h0 hφ).trans ih

/-! ## 4. Rung 1(c): geometric decay in the polar exponent -/

/-- Numerator bound: on `[0, φ]` the integrand is at most `sinᵐφ`. -/
theorem capIntegral_le_angle_mul_sin_pow (m : ℕ) {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ ≤ Real.pi / 2) :
    capIntegral m φ ≤ φ * Real.sin φ ^ m := by
  have h : capIntegral m φ ≤ ∫ _θ in (0 : ℝ)..φ, Real.sin φ ^ m := by
    refine integral_mono_on h0 (intervalIntegrable_sin_pow m 0 φ) intervalIntegrable_const ?_
    intro θ hθ
    obtain ⟨hθ1, hθ2⟩ := hθ
    have hsin : Real.sin θ ≤ Real.sin φ :=
      Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith [Real.pi_pos]) hφ hθ2
    exact pow_le_pow_left₀
      (Real.sin_nonneg_of_nonneg_of_le_pi hθ1 (hθ2.trans (hφ.trans (by linarith [Real.pi_pos]))))
      hsin m
  rw [intervalIntegral.integral_const] at h
  simpa using h

/-- Denominator floor: the integrand is at least `(√2/2)ᵐ` on the middle half
`[Real.pi/4, Real.pi/2]`, so the total polar integral is at least `(Real.pi/2)(√2/2)ᵐ`. -/
theorem sphereIntegral_ge (m : ℕ) :
    (Real.pi / 2) * (Real.sqrt 2 / 2) ^ m ≤ sphereIntegral m := by
  have hpi := Real.pi_pos
  have hbase_nn : 0 ≤ Real.sqrt 2 / 2 := by positivity
  have hmid : (Real.pi / 4) * (Real.sqrt 2 / 2) ^ m
      ≤ ∫ θ in (Real.pi / 4)..(Real.pi / 2), Real.sin θ ^ m := by
    have hconst : (Real.pi / 4) * (Real.sqrt 2 / 2) ^ m
        = ∫ _θ in (Real.pi / 4)..(Real.pi / 2), (Real.sqrt 2 / 2) ^ m := by
      rw [intervalIntegral.integral_const]
      simp
      ring
    rw [hconst]
    refine integral_mono_on (by linarith) intervalIntegrable_const
      (intervalIntegrable_sin_pow m (Real.pi / 4) (Real.pi / 2)) ?_
    intro θ hθ
    obtain ⟨hθ1, hθ2⟩ := hθ
    have hsin : Real.sqrt 2 / 2 ≤ Real.sin θ := by
      have h4 : Real.sin (Real.pi / 4) ≤ Real.sin θ :=
        Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith) hθ2 hθ1
      rwa [Real.sin_pi_div_four] at h4
    exact pow_le_pow_left₀ hbase_nn hsin m
  have hsplit : hemiIntegral m
      = (∫ θ in (0 : ℝ)..(Real.pi / 4), Real.sin θ ^ m)
        + ∫ θ in (Real.pi / 4)..(Real.pi / 2), Real.sin θ ^ m := by
    rw [hemiIntegral,
      ← intervalIntegral.integral_add_adjacent_intervals
        (intervalIntegrable_sin_pow m 0 (Real.pi / 4)) (intervalIntegrable_sin_pow m (Real.pi / 4) (Real.pi / 2))]
  have hleft_nn : 0 ≤ ∫ θ in (0 : ℝ)..(Real.pi / 4), Real.sin θ ^ m :=
    integral_nonneg (by linarith) fun θ hθ =>
      pow_nonneg (Real.sin_nonneg_of_nonneg_of_le_pi hθ.1 (by linarith [hθ.2, hpi])) m
  have hhemi : (Real.pi / 4) * (Real.sqrt 2 / 2) ^ m ≤ hemiIntegral m := by
    rw [hsplit]; linarith
  have hW := sphereIntegral_eq_two_mul_hemi m
  rw [hW]
  linarith

/-- **Geometric decay.** For `0 ≤ φ ≤ Real.pi/4` the cap fraction is at most
`(2φ/Real.pi)(√2 sin φ)ᵐ`; the base is `< 1` for every `φ < Real.pi/4`. -/
theorem polarCapFraction_geometric_bound (m : ℕ) {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ ≤ Real.pi / 4) :
    polarCapFraction m φ ≤ (2 * φ / Real.pi) * (Real.sqrt 2 * Real.sin φ) ^ m := by
  have hpi := Real.pi_pos
  have hφ' : φ ≤ Real.pi / 2 := by linarith
  have hnum := capIntegral_le_angle_mul_sin_pow m h0 hφ'
  have hden := sphereIntegral_ge m
  have hdenpos := sphereIntegral_pos m
  have hsinφ_nn : 0 ≤ Real.sin φ := Real.sin_nonneg_of_nonneg_of_le_pi h0 (by linarith)
  have hbase_nn : 0 ≤ Real.sqrt 2 / 2 := by positivity
  have hdpos : 0 < (Real.pi / 2) * (Real.sqrt 2 / 2) ^ m := by
    have h1 : (0:ℝ) < Real.sqrt 2 / 2 := by positivity
    have h2 := pow_pos h1 m
    nlinarith [Real.pi_pos]
  have hkey : capIntegral m φ / sphereIntegral m
      ≤ (φ * Real.sin φ ^ m) / ((Real.pi / 2) * (Real.sqrt 2 / 2) ^ m) :=
    div_le_div₀ (mul_nonneg h0 (pow_nonneg hsinφ_nn m)) hnum hdpos hden
  refine hkey.trans_eq ?_
  have hsqrt2 : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have hprod : (Real.sqrt 2 / 2) * Real.sqrt 2 = 1 := by
    rw [div_mul_eq_mul_div, hsqrt2]; norm_num
  have hden_ne : ((Real.pi / 2) * (Real.sqrt 2 / 2) ^ m) ≠ 0 := ne_of_gt hdpos
  have hpne : Real.pi ≠ 0 := Real.pi_ne_zero
  rw [div_eq_iff hden_ne]
  have hpow2 : (Real.sqrt 2 * Real.sin φ) ^ m * (Real.sqrt 2 / 2) ^ m
      = Real.sin φ ^ m := by
    rw [← mul_pow]
    have h1 : (Real.sqrt 2 * Real.sin φ) * (Real.sqrt 2 / 2) = Real.sin φ := by
      nlinarith [hprod]
    rw [h1]
  have hexp : (2 * φ / Real.pi) * (Real.sqrt 2 * Real.sin φ) ^ m
        * ((Real.pi / 2) * (Real.sqrt 2 / 2) ^ m)
      = φ * ((Real.sqrt 2 * Real.sin φ) ^ m * (Real.sqrt 2 / 2) ^ m) := by
    field_simp
  rw [hexp, hpow2]

/-- The cap fraction is nonnegative for a nonnegative cap angle. -/
theorem polarCapFraction_nonneg {m : ℕ} {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ ≤ Real.pi) :
    0 ≤ polarCapFraction m φ := by
  have hA : 0 ≤ capIntegral m φ :=
    integral_nonneg h0 fun θ hθ =>
      pow_nonneg (Real.sin_nonneg_of_nonneg_of_le_pi hθ.1 (hθ.2.trans hφ)) m
  exact div_nonneg hA (le_of_lt (sphereIntegral_pos m))

/-- **Exponential-in-dimension decay.** For `0 ≤ φ < Real.pi/4` the cap fraction tends to
`0` as the polar exponent grows without bound. -/
theorem polarCapFraction_tendsto_zero {φ : ℝ} (h0 : 0 ≤ φ) (hφ : φ < Real.pi / 4) :
    Filter.Tendsto (fun m : ℕ => polarCapFraction m φ) Filter.atTop (nhds 0) := by
  have hpi := Real.pi_pos
  have hsin_lt : Real.sin φ < Real.sqrt 2 / 2 := by
    have h4 : Real.sin φ < Real.sin (Real.pi / 4) :=
      Real.sin_lt_sin_of_lt_of_le_pi_div_two (by linarith) (by linarith) hφ
    rwa [Real.sin_pi_div_four] at h4
  have hbase_nn : 0 ≤ Real.sqrt 2 * Real.sin φ :=
    mul_nonneg (Real.sqrt_nonneg 2) (Real.sin_nonneg_of_nonneg_of_le_pi h0 (by linarith))
  have hbase_lt : Real.sqrt 2 * Real.sin φ < 1 := by
    have hs : Real.sqrt 2 * (Real.sqrt 2 / 2) = 1 := by
      nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)]
    nlinarith [hsin_lt, Real.sqrt_nonneg 2]
  have hlim : Filter.Tendsto (fun m : ℕ => (2 * φ / Real.pi) * (Real.sqrt 2 * Real.sin φ) ^ m)
      Filter.atTop (nhds 0) := by
    have h := tendsto_pow_atTop_nhds_zero_of_lt_one hbase_nn hbase_lt
    simpa using h.const_mul (2 * φ / Real.pi)
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hlim ?_ ?_
  · intro m; exact polarCapFraction_nonneg h0 (by linarith)
  · intro m; exact polarCapFraction_geometric_bound m h0 (le_of_lt hφ)

/-! ## 5. Rung 2 fragment: the `S²` second moment of the cosine -/

/-- On `S²` the mean of `cos²θ` against the uniform surface measure is exactly
`1/3`: the `n = 2` instance of the classical `1/(n+1)` orthogonality moment. -/
theorem sphere2_mean_cos_sq :
    (∫ θ in (0 : ℝ)..Real.pi, Real.cos θ ^ 2 * Real.sin θ)
      / (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = 1 / 3 := by
  have h1 : (∫ θ in (0 : ℝ)..Real.pi, Real.cos θ ^ 2 * Real.sin θ) = 2 / 3 := by
    have hfun : (fun θ : ℝ => Real.cos θ ^ 2 * Real.sin θ)
        = fun θ : ℝ => Real.sin θ * Real.cos θ ^ 2 := by
      funext θ; ring
    rw [hfun, integral_sin_mul_cos_sq]
    norm_num [Real.cos_zero, Real.cos_pi]
  have h2 : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = 2 := by
    rw [integral_sin]
    norm_num [Real.cos_zero, Real.cos_pi]
  rw [h1, h2]
  norm_num

#print axioms polarCapFraction_zero
#print axioms polarCapFraction_one
#print axioms polarCapFraction_two
#print axioms polarCapFraction_one_eq_half_gate
#print axioms capArea_fraction_fullSphere
#print axioms polarCapFraction_half_pi
#print axioms polarCapFraction_antitone_succ
#print axioms polarCapFraction_antitone_dim
#print axioms polarCapFraction_geometric_bound
#print axioms polarCapFraction_tendsto_zero
#print axioms sphere2_mean_cos_sq

end ResNova.SphericalCap

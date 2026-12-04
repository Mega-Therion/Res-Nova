import Mathlib.RingTheory.PowerSeries.Order
import Mathlib.RingTheory.PowerSeries.Trunc
import Mathlib.Data.Set.Countable

/-!
# Balanced Arithmetic — the `k[[X]]` valuation template [P skeleton]

Follow-up rung to BLK-1930 (balanced arithmetic, commits `51123ab0` /
`ec976599`): the proposed formal-power-series template, formalized as
far as mathlib's `PowerSeries` API reaches without new theory.

Slot map — every entry below is a proved fact `[P]`; the *identification*
of these slots with the balanced-arithmetic vocabulary stays `[A]`/`[I]`:

| balanced arithmetic              | `R⟦X⟧` valuation template                    |
|----------------------------------|----------------------------------------------|
| station ∈ ℕ, unbounded           | `PowerSeries.order : R⟦X⟧ → ℕ∞`             |
| composition IS addition          | `order_mul` / `orderHom` (stations add)      |
| resolution Trit → Bit            | `constantCoeff : R⟦X⟧ →+* R` (eval at X = 0) |
| held = infinitesimal zero        | `{f | 1 ≤ f.order}` = `ker constantCoeff` = `(X)` |
| bounded counter (finite)         | `PowerSeries.trunc n` → `R[X]`, degree < n   |
| countable interior, # = ℵ₀       | monomials `X^n`, `Set.countable_range`       |

Non-claims `[O]`: that any physical carrier IS `R⟦X⟧`; the μ₁₂-grading
action on monomials; the quantized-vs-continuum Cantor fault line in
this language; the water-phase denotation is interpretive `[I]` only.
-/

namespace BalancedArithmeticValuation

open PowerSeries
open scoped PowerSeries

set_option linter.unusedSectionVars false

variable {R : Type*} [CommRing R] [IsDomain R]

/-! ## Station: the X-adic valuation -/

/-- **Station adds under composition.** The X-adic order is additive
    under multiplication: held content multiplies, stations add — the
    valuation template's form of "composition IS addition," parallel to
    `BookLabel` composition being literal `+` at the bookkeeping layer.
    [P] -/
theorem station_adds (f g : R⟦X⟧) : (f * g).order = f.order + g.order :=
  PowerSeries.order_mul f g

/-- The order packaged as a monoid homomorphism `(R⟦X⟧, ·) →* (ℕ∞, +)`:
    station is a valuation, not merely a function. [P] -/
noncomputable def station_is_valuation : R⟦X⟧ →* Multiplicative ℕ∞ :=
  PowerSeries.orderHom

/-- **Station of the n-th counter configuration.** The monomial `X^n`
    has order exactly `n`: station counts powers of `X`. The map
    `n ↦ X^n` indexes the countable monomial interior of the template.
    [P] -/
theorem station_monomial (n : ℕ) : ((X : R⟦X⟧) ^ n).order = n :=
  PowerSeries.order_X_pow n

/-- **Station is unbounded.** `order f = ⊤` iff `f = 0`: only the zero
    series reaches the ceiling of `ℕ∞`, and every nonzero series has a
    finite station — "station unbounded" made precise. [P] -/
theorem station_unbounded (f : R⟦X⟧) : f.order = ⊤ ↔ f = 0 :=
  PowerSeries.order_eq_top

/-- **Station is divisibility depth.** `X^n ∣ f` iff every coefficient of
    `f` below degree `n` vanishes: the order is the index of the first
    nonzero coefficient — station counts how deep the series sits inside
    the maximal ideal `(X)`. [P] -/
theorem station_depth (n : ℕ) (f : R⟦X⟧) :
    (X : R⟦X⟧) ^ n ∣ f ↔ ∀ m < n, PowerSeries.coeff m f = 0 :=
  PowerSeries.X_pow_dvd_iff

/-! ## Resolution: evaluation at X = 0 -/

/-- **Resolution is a ring homomorphism.** `constantCoeff` is evaluation
    at `X = 0` — it reads off the constant term, a ring map
    `R⟦X⟧ →+* R`. Resolution forgets all positive-degree content; many
    series share a constant term, so the map is many-to-one, the
    template's shadow of `no_injective_resolution`. [P] -/
noncomputable def resolution_is_ringHom : R⟦X⟧ →+* R :=
  PowerSeries.constantCoeff

/-- Resolution kills the generator: `constantCoeff X = 0` — `X` itself
    is infinitesimal, invisible to evaluation at zero. [P] -/
theorem resolution_kills_generator :
    PowerSeries.constantCoeff (X : R⟦X⟧) = 0 :=
  PowerSeries.constantCoeff_X

/-- Resolution is many-to-one: `X` and `0` both resolve to `0` but are
    distinct — the template's `3 → 2` read-off failure. [P] -/
theorem resolution_not_injective :
    ¬ Function.Injective (PowerSeries.constantCoeff (R := R)) := by
  intro h
  have h0 : PowerSeries.constantCoeff (X : R⟦X⟧) =
      PowerSeries.constantCoeff (0 : R⟦X⟧) := by
    rw [map_zero, PowerSeries.constantCoeff_X]
  exact PowerSeries.X_ne_zero (h h0)

/-- **Held = positive station = resolution's kernel.** A series has
    order ≥ 1 — divisible by `X`, "infinitesimal" in the maximal ideal —
    iff its constant coefficient vanishes, iff resolution kills it. The
    held ideal of the template is `ker constantCoeff = (X)`. [P] -/
theorem held_iff_order_pos (f : R⟦X⟧) :
    1 ≤ f.order ↔ f.constantCoeff = 0 :=
  PowerSeries.one_le_order_iff_constCoeff_eq_zero

/-- Same held ideal, divisibility form: `X ∣ f` iff `f` resolves to `0`.
    [P] -/
theorem held_iff_X_dvd (f : R⟦X⟧) :
    (X : R⟦X⟧) ∣ f ↔ f.constantCoeff = 0 :=
  PowerSeries.X_dvd_iff

/-- **Resolved states sit at station zero.** `order f ≠ 0` iff
    `constantCoeff f = 0`: a series is invisible to positive station iff
    resolution sees it — the poles (order 0, fully resolved) against held
    (order ≥ 1, or ⊤ for the zero series). [P] -/
theorem station_nonzero_iff_held (f : R⟦X⟧) :
    f.order ≠ 0 ↔ f.constantCoeff = 0 :=
  PowerSeries.order_ne_zero_iff_constCoeff_eq_zero

/-! ## The bounded counter: truncation -/

/-- **Bounded counter.** `trunc n` projects a series onto its degree
    `< n` polynomial part — the shadow of the quotient `R⟦X⟧/(X^n)`:
    a finite counter with `n` stations. [P] -/
theorem bounded_counter_degree (n : ℕ) (f : R⟦X⟧) :
    (PowerSeries.trunc n f).degree < n :=
  PowerSeries.degree_trunc_lt f n

/-- **The bounded counter composes faithfully below its cutoff.** For
    `d < n`, the degree-`d` coefficient of a product depends only on the
    `n`-truncations of the factors: composition in the bounded counter is
    correct up to station `n` — truncation is a ring map modulo `X^n`.
    [P] -/
theorem bounded_counter_composition {d n : ℕ} (f g : R⟦X⟧) (h : d < n) :
    PowerSeries.coeff d (f * g) =
      PowerSeries.coeff d
        ((PowerSeries.trunc n f : R⟦X⟧) * (PowerSeries.trunc n g : R⟦X⟧)) :=
  PowerSeries.coeff_mul_eq_coeff_trunc_mul_trunc f g h

/-! ## Countable interior -/

/-- **Countable monomial counter.** The configurations `X^n` are indexed
    by ℕ — countable — the `k[[X]]` shadow of `#LoopCounter = ℵ₀`
    (BLK-1930 item b): the held state's interior is countably infinite
    in the valuation template as well. [P] -/
theorem monomial_counter_countable :
    (Set.range fun n : ℕ => (X : R⟦X⟧) ^ n).Countable :=
  Set.countable_range _

#print axioms station_adds
#print axioms station_is_valuation
#print axioms station_monomial
#print axioms station_unbounded
#print axioms station_depth
#print axioms resolution_is_ringHom
#print axioms resolution_kills_generator
#print axioms resolution_not_injective
#print axioms held_iff_order_pos
#print axioms held_iff_X_dvd
#print axioms station_nonzero_iff_held
#print axioms bounded_counter_degree
#print axioms bounded_counter_composition
#print axioms monomial_counter_countable

end BalancedArithmeticValuation

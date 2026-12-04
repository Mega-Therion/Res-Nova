import Mathlib.RingTheory.PowerSeries.Order
import Mathlib.RingTheory.PowerSeries.Trunc
import Mathlib.Data.Set.Countable
import Mathlib.Data.Countable.Basic
import Mathlib.Data.Finsupp.Single
import Mathlib.Data.Finsupp.Encodable
import Mathlib.SetTheory.Cardinal.Basic
import Mathlib.SetTheory.Cardinal.Continuum
import Mathlib.SetTheory.Cardinal.Order
import Mathlib.Algebra.Field.ZMod
import BalancedArithmetic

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
open FirstRung
open BalancedArithmetic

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

/-! ## The tropical layer: `order` takes values where `min`/`+` live -/

/-- **Station of a sum: the ultrametric inequality [P].**
    `min (order φ) (order ψ) ≤ order (φ + ψ)` — adding series can only
    cancel leading terms, never produce a deeper station than the
    shallower operand. On the tropical layer `(ℕ∞, min, +)` that
    `order` takes values in, series addition is governed by `min`: the
    min/max gates of balanced arithmetic live here. [P] -/
theorem station_add_min_le (φ ψ : R⟦X⟧) :
    min φ.order ψ.order ≤ (φ + ψ).order :=
  PowerSeries.min_order_le_order_add φ ψ

/-- **Distinct depths add exactly [P].** When the summands sit at
    different stations no cancellation is possible and
    `order (φ + ψ) = min` holds with equality — the tropical law is
    exact off the diagonal. [P] -/
theorem station_add_eq_min_of_ne (φ ψ : R⟦X⟧)
    (h : φ.order ≠ ψ.order) :
    (φ + ψ).order = φ.order ⊓ ψ.order :=
  PowerSeries.order_add_of_order_ne φ ψ h

/-! ## The bounded counter as a quotient: nilpotency [P] -/

/-- **The bounded counter is nilpotent [P].** In the quotient
    `R⟦X⟧/(X^N)` — the finite-horizon shadow of the valuation template —
    the class of `X` satisfies `X^N = 0`: every station at or beyond the
    cutoff is exactly zero. A finite horizon forces exact information
    loss; this is the `k[[X]]/(X^N)` quotient made literal. [P] -/
theorem stationQuotient_nilpotent (N : ℕ) :
    (Ideal.Quotient.mk (Ideal.span {(X : R⟦X⟧) ^ N}) (X : R⟦X⟧)) ^ N = 0 := by
  rw [← map_pow, Ideal.Quotient.eq_zero_iff_mem]
  exact Ideal.mem_span_singleton.mpr (dvd_refl _)

/-- **Coefficients below the cutoff are faithful [P].** If two series
    agree in `R⟦X⟧/(X^N)` they agree on every coefficient below station
    `N`: the bounded counter sees exactly the first `N` stations and
    nothing beyond — finite-horizon resolution is lossless where it can
    still see. [P] -/
theorem stationQuotient_coeff_below {φ ψ : R⟦X⟧} {N : ℕ}
    (h : Ideal.Quotient.mk (Ideal.span {(X : R⟦X⟧) ^ N}) φ =
         Ideal.Quotient.mk (Ideal.span {(X : R⟦X⟧) ^ N}) ψ)
    {n : ℕ} (hn : n < N) :
    PowerSeries.coeff n φ = PowerSeries.coeff n ψ := by
  rw [Ideal.Quotient.eq] at h
  rw [Ideal.mem_span_singleton, PowerSeries.X_pow_dvd_iff] at h
  have h2 := h n hn
  rw [map_sub] at h2
  exact sub_eq_zero.mp h2

/-! ## The coefficient layer is `ZMod 3`: `balAdd` is `𝔽₃` addition [P] -/

section TritDigits

/-- The trit states as digits of `ZMod 3`: `neg ↦ 2`, `held ↦ 0`,
    `pos ↦ 1` — held is the zero coefficient. [P] -/
def tritDigit : Trit → ZMod 3
  | .neg => 2
  | .held => 0
  | .pos => 1

/-- **`balAdd` is `ZMod 3` addition [P].** Under the digit map the trit
    composition law is literally addition in `𝔽₃`: the state layer of
    balanced arithmetic is the coefficient field of the valuation
    template — the orthogonal-layers prediction, machine-checked. [P] -/
theorem balAdd_eq_zmod3_add : ∀ a b : Trit,
    tritDigit (balAdd a b) = tritDigit a + tritDigit b := by
  decide

/-- Negation is `ZMod 3` negation: the poles are the `±1` coefficients
    and held is `0`. [P] -/
theorem tritDigit_balNeg : ∀ a : Trit,
    tritDigit (balNeg a) = -tritDigit a := by
  decide

/-- The digit map is injective: distinct trits are distinct
    coefficients. [P] -/
theorem tritDigit_injective : Function.Injective tritDigit := by
  decide

/-- The digit map is surjective: every coefficient of `𝔽₃` is a trit
    state — the state layer and the coefficient field have the same
    three elements. [P] -/
theorem tritDigit_surjective : Function.Surjective tritDigit := by
  decide

/-- The digit map is a bijection `Trit ≃ ZMod 3`. [P] -/
theorem tritDigit_bijective : Function.Bijective tritDigit :=
  ⟨tritDigit_injective, tritDigit_surjective⟩

/-- The transport equivalence: balanced-arithmetic states ARE the
    `𝔽₃` coefficients of the valuation template. [P] -/
noncomputable def tritEquivZMod3 : Trit ≃ ZMod 3 :=
  Equiv.ofBijective tritDigit tritDigit_bijective

end TritDigits

/-! ## The cardinality split: countable syntax, continuum semantics [P] -/

/-- Power series are determined by their coefficients:
    `R⟦X⟧ ≃ (ℕ → R)` — a series IS its coefficient stream. [P] -/
noncomputable def powerSeriesEquiv : R⟦X⟧ ≃ (ℕ → R) where
  toFun f n := PowerSeries.coeff n f
  invFun g := PowerSeries.mk g
  left_inv f := by
    ext n
    show PowerSeries.coeff n (PowerSeries.mk (fun m => PowerSeries.coeff m f)) =
      PowerSeries.coeff n f
    exact PowerSeries.coeff_mk n _
  right_inv g := by
    funext n
    show PowerSeries.coeff n (PowerSeries.mk g) = g n
    exact PowerSeries.coeff_mk n g

/-- **The continuum of behaviors [P].** For the coefficient field
    `k = ZMod 2`, `#k[[X]] = 𝔠`: coefficient streams `ℕ → k` are
    continuum-many — the *semantics* of the valuation template is the
    continuum, even though its syntax below is countable. [P] -/
theorem card_powerSeries_zmod2 :
    Cardinal.mk ((ZMod 2)⟦X⟧) = Cardinal.continuum := by
  rw [Cardinal.mk_congr (powerSeriesEquiv (R := ZMod 2))]
  rw [Cardinal.mk_pi, Cardinal.prod_const]
  simp only [Cardinal.lift_id']
  have h2 : Cardinal.mk (ZMod 2) = 2 := by
    simp [Cardinal.mk_fintype, ZMod.card]
  rw [h2, Cardinal.mk_eq_aleph0 ℕ]
  exact Cardinal.two_power_aleph0

/-- **The countable syntax [P].** Finitely-supported `ZMod 2`-coefficient
    streams — the polynomial shadow `k[X]` sitting inside `k[[X]]` — are
    countable: descriptions are countable even though the behaviors
    they approximate are continuum-many. The Cantor fault line is a
    level distinction: countable syntax, continuum semantics. [P] -/
theorem card_polyShadow_zmod2 :
    Cardinal.mk (ℕ →₀ (ZMod 2)) = Cardinal.aleph0 := by
  haveI : Countable (Fin 2) :=
    Function.Embedding.countable ⟨Fin.val, fun a b h => Fin.ext h⟩
  haveI : Countable (ZMod 2) :=
    Countable.of_equiv (Fin 2) (ZMod.finEquiv 2).toEquiv
  haveI : Infinite (ℕ →₀ (ZMod 2)) := by
    apply Infinite.of_injective (fun n => Finsupp.single n (1 : ZMod 2))
    intro a b h
    by_cases hab : a = b
    · exact hab
    · exfalso
      have h2 := congrArg (fun f => f a) h
      rw [Finsupp.single_eq_same, Finsupp.single_eq_of_ne hab] at h2
      exact absurd h2 (by decide)
  exact Cardinal.mk_eq_aleph0 _

/-! ## The state layer inside the template: constants are a retract [P] -/

/-- Resolution reads constant series back exactly: `constantCoeff` is a
    retraction onto the constant subring — it forgets the interior but
    not the state. [P] -/
theorem resolution_retracts_constants (a : R) :
    PowerSeries.constantCoeff (PowerSeries.C a : R⟦X⟧) = a :=
  PowerSeries.constantCoeff_C a

/-- The constant subring is a section of resolution: `C` embeds `R`
    into `R⟦X⟧` and `constantCoeff` projects back — the state layer is
    a retract of the valuation template. [P] -/
theorem constant_series_is_section :
    Function.LeftInverse (⇑(PowerSeries.constantCoeff (R := R)))
      (⇑(PowerSeries.C (R := R))) :=
  fun a => PowerSeries.constantCoeff_C a

/-- **Poles sit at station zero [P].** A nonzero constant series has
    order `0`: fully resolved, no held content — the template's image
    of a resolved state. [P] -/
theorem station_const_of_ne_zero (a : R) (ha : a ≠ 0) :
    (PowerSeries.C a).order = 0 := by
  rw [← PowerSeries.monomial_zero_eq_C_apply]
  simpa using PowerSeries.order_monomial_of_ne_zero 0 a ha

/-- **Held-as-zero sits at station `⊤` [P].** The zero constant series
    has order `⊤`: maximal station, infinite depth — the `ℵ₀ = 0`
    identification in valuation language. [P] -/
theorem station_const_zero :
    (PowerSeries.C (0 : R)).order = ⊤ := by
  rw [map_zero]
  exact PowerSeries.order_zero

/-- **Composition on the state layer IS series addition [P].**
    Transported to constant series, `balAdd` is literally addition in
    `(ZMod 3)⟦X⟧`: the state layer composes exactly as the template's
    coefficient layer does — the tropical `min`-law governs general
    series addition, while on constants (all at station `0` or `⊤`)
    the `𝔽₃` law shows through. [P] -/
theorem balAdd_eq_const_series_add : ∀ a b : Trit,
    PowerSeries.C (tritDigit (balAdd a b)) =
      PowerSeries.C (tritDigit a) + PowerSeries.C (tritDigit b) := by
  intro a b
  rw [balAdd_eq_zmod3_add a b, map_add]

/-- **The station of a state [P].** Poles (`pos`, `neg`) sit at station
    `0` — resolved; `held` sits at station `⊤` — the zero series,
    infinite depth. Station reads the state layer directly. [P] -/
theorem station_of_state (a : Trit) :
    (PowerSeries.C (tritDigit a) : (ZMod 3)⟦X⟧).order =
      if tritDigit a = 0 then ⊤ else 0 := by
  haveI : Fact (Nat.Prime 3) := ⟨by decide⟩
  by_cases h : tritDigit a = 0
  · rw [if_pos h, h, map_zero]
    exact PowerSeries.order_zero
  · rw [if_neg h]
    exact station_const_of_ne_zero _ h

/-- The positive pole sits at station `0`. [P] -/
theorem station_trit_pos :
    (PowerSeries.C (tritDigit .pos) : (ZMod 3)⟦X⟧).order = 0 := by
  rw [station_of_state]
  have h : ¬ tritDigit .pos = 0 := by decide
  rw [if_neg h]

/-- The negative pole sits at station `0`. [P] -/
theorem station_trit_neg :
    (PowerSeries.C (tritDigit .neg) : (ZMod 3)⟦X⟧).order = 0 := by
  rw [station_of_state]
  have h : ¬ tritDigit .neg = 0 := by decide
  rw [if_neg h]

/-- Held sits at station `⊤`. [P] -/
theorem station_trit_held :
    (PowerSeries.C (tritDigit .held) : (ZMod 3)⟦X⟧).order = ⊤ := by
  rw [station_of_state]
  have h : tritDigit .held = 0 := rfl
  rw [if_pos h]

/-- **Resolution forgets the interior, not the state [P].** Reading a
    state's constant series through `constantCoeff` and back through
    `tritEquivZMod3` recovers the state exactly: resolution is lossy on
    the full template but lossless on the state layer. [P] -/
theorem resolution_recovers_state : ∀ a : Trit,
    tritEquivZMod3.symm (PowerSeries.constantCoeff
      (PowerSeries.C (tritDigit a) : (ZMod 3)⟦X⟧)) = a := by
  intro a
  rw [PowerSeries.constantCoeff_C]
  show tritEquivZMod3.symm (tritEquivZMod3 a) = a
  exact tritEquivZMod3.symm_apply_apply a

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
#print axioms station_add_min_le
#print axioms station_add_eq_min_of_ne
#print axioms stationQuotient_nilpotent
#print axioms stationQuotient_coeff_below
#print axioms tritDigit
#print axioms balAdd_eq_zmod3_add
#print axioms tritDigit_balNeg
#print axioms tritDigit_injective
#print axioms tritDigit_surjective
#print axioms tritDigit_bijective
#print axioms tritEquivZMod3
#print axioms powerSeriesEquiv
#print axioms card_powerSeries_zmod2
#print axioms card_polyShadow_zmod2
#print axioms resolution_retracts_constants
#print axioms constant_series_is_section
#print axioms station_const_of_ne_zero
#print axioms station_const_zero
#print axioms balAdd_eq_const_series_add
#print axioms station_of_state
#print axioms station_trit_pos
#print axioms station_trit_neg
#print axioms station_trit_held
#print axioms resolution_recovers_state

end BalancedArithmeticValuation

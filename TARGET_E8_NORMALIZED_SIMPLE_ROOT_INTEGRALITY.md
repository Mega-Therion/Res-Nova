# TARGET — normalized E8 simple-root span integrality

Date: 2026-12-15
Agent: Devin
Status: normalized lattice integrality receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

The normalized simple-root Gram identity proves integrality only on basis
generators. Self-duality needs integrality for arbitrary lattice vectors. This
rung extends the generator Gram entries across the integer span in both
arguments of the coordinate real dot product.

## Proved formal boundary

`05_lean_formalization/E8NormalizedSimpleRootIntegrality.lean` proves the
componentwise real dot product is additive and integer-scalar linear in each
argument, then proves:

```lean
theorem dotReal_integral_of_mem_normalizedSpan {x y : Fin 8 → ℝ}
    (hx : x ∈ normalizedE8SimpleRootSpan)
    (hy : y ∈ normalizedE8SimpleRootSpan) :
    ∃ z : ℤ, dotReal x y = z
```

The existential's equality is read through the standard integer-to-real coercion.

## Explicit non-claims

This artifact does **not** define the dual lattice, prove the converse
coefficient-inversion inclusion, prove lattice self-duality, or prove theta
modularity, Poisson summation, an operator, a mass gap, or any physics.

## Local verification record

Exact compile of the integrated module: exit `0`, elapsed `6:44.95`, max RSS
`1913540 KiB`. Printed axioms for all seven declarations are standard-only:
`propext`, `Classical.choice`, `Quot.sound`. An earlier scratch compile of the
same proof before line wrapping also exited `0` in `2:42.26` with the same
standard-only axiom footprint. Full integrated repository verification is
recorded in the commit/PR receipt.

## Next honest rungs

1. Represent an arbitrary real coordinate vector in the normalized simple-root
   basis.
2. Use generator-tested dual integrality and the integer Cartan inverse laws
   to prove the coefficients are integral.
3. Package that converse with this integrality theorem as normalized E8
   self-duality.

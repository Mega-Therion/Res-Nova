# TARGET — normalized E8 coordinate self-duality

Date: 2026-12-16
Agent: Devin
Status: normalized lattice self-duality receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

Span integrality shows that inner products of normalized simple-root lattice
vectors are integers. The converse needs the Cartan inverse: integrality
against the eight generators forces the basis coefficients to be integers.

## Proved formal boundary

`05_lean_formalization/E8NormalizedLatticeSelfDuality.lean` proves:

```lean
theorem mem_normalizedSpan_of_forall_generator_dot_integral {y : Fin 8 → ℝ}
    (h : ∀ i, ∃ z : ℤ, dotReal (normalizedSimpleRootRealBasis i) y = z) :
    y ∈ normalizedE8SimpleRootSpan
```

It also proves that the generator test defines the same set as the coordinate
dual, and therefore:

```lean
theorem normalizedE8SimpleRootSpan_eq_dual :
    (normalizedE8SimpleRootSpan : Set (Fin 8 → ℝ)) = normalizedE8Dual

theorem normalizedE8LatticeRealImage_eq_dual :
    normalizedE8LatticeRealImage = normalizedE8Dual
```

`normalizedE8Dual` is the set of real coordinate vectors whose `dotReal` inner
product with every element of `normalizedE8SimpleRootSpan` is an integer. The
image theorem uses the merged normalized transport chain. The span is the
merged covolume-`1` span.

## Explicit non-claims

This artifact does **not** prove theta modularity, Poisson summation,
`Theta_E8 = E4`, an operator, a mass gap, or any physics.

## Next honest rungs

Theta modularity and the identification `Theta_E8 = E4` remain open. They are
not consequences of this lattice equality.

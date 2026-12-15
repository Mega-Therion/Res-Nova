# TARGET — normalized E8 simple-root Gram matrix

Date: 2026-12-15
Agent: Devin
Status: normalized Gram/coefficient receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

Normalized self-duality requires generator-level integrality of inner products.
The normalized simple-root Gram identity is the exact input: inner products of
normalized simple-root basis vectors are the integer Cartan entries.

## Proved formal boundary

`05_lean_formalization/E8NormalizedSimpleRootGram.lean` defines componentwise
`dotReal` and proves:

- the unscaled simple-root basis coordinate sum is the cast of the corpus
  integer simple-root dot product;
- `dotReal (normalizedSimpleRootRealBasis i) (normalizedSimpleRootRealBasis j)
  = (cartanE8 i j : ℝ)`.

## Explicit non-claims

This artifact does **not** prove lattice self-duality, define the dual lattice,
extend integrality across the integer span, use the Cartan inverse coefficient
argument, or prove theta modularity/Poisson summation/an operator/mass gap/any
physics.

## Local verification record

Exact-file compile (source SHA-256
`54c475926714e630d3372f24c56e5dab8785cb043d1ccb8cafb535e21b358695`):

```text
exit: 0
elapsed: 246.33s
maxrss: 2476320 KB
'ResNova.E8NormalizedSimpleRootGram.simpleRootRealBasis_apply' depends on axioms: [propext, Classical.choice, Quot.sound]
'ResNova.E8NormalizedSimpleRootGram.simpleRootRealBasis_dot_eq_cast' depends on axioms: [propext, Classical.choice, Quot.sound]
'ResNova.E8NormalizedSimpleRootGram.normalizedSimpleRootRealBasis_dot_eq_cartan' depends on axioms: [propext, Classical.choice, Quot.sound]
```

The compile was run on a byte-identical copy in the warm Res-Nova Lean cache
(same source hash as the committed file). A full integrated `lake build` was
not separately completed locally because the host was memory/swap-starved by
unrelated batch builds; the authoritative integrated verification is the PR
`lean-gate`, which runs `lake build` followed by all registered targets.

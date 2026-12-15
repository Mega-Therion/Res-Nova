# TARGET — inverse-free E8 Cartan inverse laws

Date: 2026-12-15
Agent: Devin
Status: integer matrix-inverse receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

The next self-duality rung needs integer inverse laws for the E8 Cartan matrix,
but it does not need explicit inverse entries. Since `E8CartanDeterminant`
already proves `det cartanE8 = 1` over `ℤ`, mathlib's nonsingular-inverse
machinery can supply an inverse matrix directly over `ℤ` through determinant
unit inversion.

This module therefore records the smallest useful inverse-free artifact before
the inner-product/dual-lattice bookkeeping rung.

## Proved formal boundary

`05_lean_formalization/E8CartanInverseLaws.lean` proves:

- `cartanE8_det_isUnit : IsUnit (Matrix.det cartanE8)`;
- `cartanE8_mul_inverse : cartanE8 * cartanE8⁻¹ = 1` over `ℤ`;
- `cartanE8_inverse_mul : cartanE8⁻¹ * cartanE8 = 1` over `ℤ`.

No inverse entries are computed or displayed. The inverse is mathlib's
noncomputable nonsingular matrix inverse, certified by the determinant-unit
proof.

## Explicit non-claims

This artifact does **not** prove:

- normalized E8 lattice self-duality or define the dual lattice;
- the normalized simple-root Gram matrix identity;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any operator, spectral gap, mass gap, or physical interpretation.

## Verification boundary

A green compile certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the printed declarations. It does not certify
self-duality or any analytic/physical interpretation.

## Local verification record

Dependency artifact compile (`E8CartanDeterminant.lean`, needed because the shared
worktree cache lacked its `.olean`):

```text
exit: 0
elapsed: 693.82s
maxrss: 1944428 KB
axioms: [propext, Classical.choice, Quot.sound] for every printed declaration
```

Exact-file compile of this module (source SHA-256
`b282970069fb428d29b55861b71da5b07427f0ad89e758df9d348060cc899c7b`):

```text
exit: 0
elapsed: 200.56s
maxrss: 2431220 KB
'E8CartanInverseLaws.cartanE8_det_isUnit' depends on axioms: [propext, Classical.choice, Quot.sound]
'E8CartanInverseLaws.cartanE8_mul_inverse' depends on axioms: [propext, Classical.choice, Quot.sound]
'E8CartanInverseLaws.cartanE8_inverse_mul' depends on axioms: [propext, Classical.choice, Quot.sound]
```

The compile was run on a byte-identical copy in the warm Res-Nova Lean cache
(same source hash as the committed file). A full integrated `lake build` was
not separately completed locally because the host was memory/swap-starved by
unrelated batch builds; the authoritative integrated verification is the PR
`lean-gate`, which runs `lake build` followed by all registered targets.

## Next honest rungs

1. Define coordinate real dual membership and prove generator-tested
   integrality extends across the normalized integer span.
2. Use these inverse laws to show dual coefficients are integral.
3. Package the two inclusions as normalized E8 self-duality.

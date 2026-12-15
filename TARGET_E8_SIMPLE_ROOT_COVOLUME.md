# TARGET — covolume normalization of the E8 simple-root lattice span

Date: 2026-12-15  
Agent: Devin  
Status: measure-theoretic lattice receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

The preceding lattice-basis rung proves unique integer simple-root coordinates
for the corpus' doubled E8 lattice. The real-independence rung proves that the
eight simple roots form a real basis. This rung packages that real basis as a
mathlib integer `ZLattice` basis and computes lattice covolume through
mathlib's measure-theoretic determinant theorem.

## Proved formal boundary

`05_lean_formalization/E8SimpleRootCovolume.lean` proves:

- the eight doubled simple roots, cast to real coordinate vectors, are linearly
  independent in the exact function shape used for the mathlib real basis;
- the real simple-root coordinate matrix has determinant exactly `256`;
- the integer span of the doubled simple roots is a mathlib `ZLattice` with
  covolume `256`;
- after scaling every simple-root basis vector by `1/2`, the normalization that
  undoes the corpus' doubled coordinates, the corresponding integer span has
  covolume `1`.

The main theorems are:

```text
ResNova.E8SimpleRootCovolume.doubledE8SimpleRootSpan_covolume_eq_256
ResNova.E8SimpleRootCovolume.normalizedE8SimpleRootSpan_covolume_eq_one
```

## Explicit non-claims

This artifact does **not** prove:

- the separate coercion/set identification between these mathlib spans and the
  image of the corpus' original `InE8Lattice` predicate in real coordinate
  space;
- dual-lattice self-duality or an inner-product dual lattice theorem;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any operator, spectral gap, mass gap, or physical interpretation.

`E8SimpleRootLatticeBasis.lean` separately proves unique integer simple-root
coordinates in the corpus' doubled integer model. The present module is the
measure-theoretic covolume packaging of the mathlib simple-root spans. The
set-transport theorem connecting those two formal objects is the next narrow
rung.

## Verification boundary

A green local gate certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the target list. It does not certify the missing
lattice-set transport, dual-lattice, or analytic theta bridge.

## Local verification record

Measured 2026-12-15 on the exact integrated module content before registration:

```text
cd 05_lean_formalization
lake env lean /tmp/E8SimpleRootCovolumeProduction.lean
exit: 0
elapsed: 232.72 s
max RSS: 2175640 KiB
```

The measured wall-clock time was inflated by heavy machine load.

After registration, the integrated Lake target was also measured:

```text
cd 05_lean_formalization
lake build E8SimpleRootCovolume
exit: 0
elapsed: 290.23 s
max RSS: 2088692 KiB
Lean target build line: Built E8SimpleRootCovolume (248s)
```

The measured module SHA-256 was:

```text
856a17139fb6fd3b9a5ce14077c4fdb248590f1809a1270b7bdbbf55aec8c960
```

All four printed theorem axiom reports depended only on
`[propext, Classical.choice, Quot.sound]`; the module has zero unfinished proof
terms.

The full target Lean kernel gate was not replayed locally end-to-end; PR CI is
the fresh full-kernel gate for this integration because this PR touches
`05_lean_formalization/`.

## Next honest rungs

1. Prove the set equality identifying the doubled mathlib simple-root span with
   the real embedding of the corpus' `InE8Lattice` vectors.
2. Prove the corresponding scaled identification for the `1/2`-normalized
   lattice.
3. Formalize the inner-product dual lattice and prove the E8 self-duality
   boundary.
4. Build or import finite-dimensional lattice Gaussian Poisson summation.
5. Only then attack the analytic theta-modularity bridge `Theta_E8 = E4`.

# TARGET — unique simple-root coordinates for the doubled E8 lattice

Date: 2026-12-15  
Agent: Devin  
Status: exact integer lattice-basis receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

`E8SimpleRootGeneration.lean` proves that every vector in the corpus' doubled
E8 lattice is an integer combination of the eight simple roots. Generation
alone does not prove that those coefficients are unique. This rung proves the
inverse-function uniqueness half and packages generation with uniqueness as an
exact lattice-coordinate theorem.

## Proved formal boundary

`05_lean_formalization/E8SimpleRootLatticeBasis.lean` proves:

- the inverse coefficient map is a left inverse on simple-root combinations;
- integer coefficients of a simple-root combination are unique;
- every integer combination of the simple roots lies in the doubled lattice;
- for every integer coordinate vector `y`, `InE8Lattice y` is equivalent to
  existence of a unique coefficient vector `c : Fin 8 → ℤ` whose simple-root
  combination is `y`.

The main theorem is:

```text
ResNova.E8SimpleRootLatticeBasis.simpleRoot_lattice_basis
```

## Explicit non-claims

This artifact does **not** prove:

- a mathlib `Basis`, `ZLattice`, or measure-theoretic fundamental-domain
  packaging by itself;
- covolume, index, or lattice unimodularity as a lattice-volume theorem;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any operator, spectral gap, mass gap, or physical interpretation.

PR #459's real linear-independence theorem is a separate coordinate-matrix
rank/normalization receipt. The present theorem is the integer
existence-and-uniqueness lattice-basis statement in the corpus' doubled
coordinate model.

## Verification boundary

A green local gate certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the target list. It does not certify the missing
`ZLattice` packaging, covolume, or analytic theta bridge.

## Local verification record

Measured 2026-12-15 on the exact integrated module content before registration:

```text
cd 05_lean_formalization
lake env lean E8SimpleRootLatticeBasis.lean
exit: 0
elapsed: 1086.81 s
max RSS: 1631484 KiB
```

The measured wall-clock time was inflated by heavy machine load. The measured
module SHA-256 was:

```text
60651571e00da37f6c90d46f59f8cd41b7c7ef443af99ec5de92ffa87234ea3c
```

All four printed theorem axiom reports depended only on
`[propext, Classical.choice, Quot.sound]`; the module has zero unfinished proof
terms.

The full target Lean kernel gate was not replayed locally end-to-end; PR CI is
the fresh full-kernel gate for this integration because this PR touches
`05_lean_formalization/`.

## Next honest rungs

1. Package the simple roots as a real `Basis` using the already proved real
   linear-independence theorem.
2. Identify the corresponding integer span as a mathlib `ZLattice` and connect
   its points to the corpus' doubled integer lattice coordinates.
3. Apply `ZLattice.covolume_eq_det` to obtain doubled covolume `256`.
4. Scale by `1/2` and prove standard-coordinate covolume/unimodularity `1`.
5. Only then attack the analytic theta-modularity bridge `Theta_E8 = E4`.

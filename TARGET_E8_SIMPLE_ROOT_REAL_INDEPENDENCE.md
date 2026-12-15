# TARGET — real independence of the E8 simple roots

Date: 2026-12-15  
Agent: Devin  
Status: exact algebraic linear-independence receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

Constructive generation says that every vector in the corpus' doubled E8
lattice is an integer combination of the eight simple roots. Generation alone
does not prove that the simple roots are independent. This rung proves the
independence half of the lattice-basis boundary directly from exact coordinate
matrix arithmetic.

## Proved formal boundary

`05_lean_formalization/E8SimpleRootRealIndependence.lean` proves:

- the explicit `8 × 8` integer matrix whose columns are the doubled simple
  roots has determinant exactly `256`;
- the same matrix cast to the real numbers is nonsingular;
- therefore the eight doubled simple roots are linearly independent over `ℝ`.

The main theorem is:

```text
ResNova.E8SimpleRootRealIndependence.simpleRootReal_linearIndependent
```

## Explicit non-claims

This artifact does **not** prove:

- constructive lattice generation by itself;
- a packaged integer `Basis` or `ZLattice` identification;
- covolume, index, or lattice unimodularity as a lattice-volume theorem;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any operator, spectral gap, mass gap, or physical interpretation.

The determinant `256 = 2^8` is a normalization fact about the doubled
coordinate realization. It must not be quoted as the covolume of the standard
undoubled E8 lattice.

## Verification boundary

A green local gate certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the target list. It does not certify the missing
lattice packaging, covolume, or analytic theta bridge.

## Local verification record

Measured 2026-12-15 on the integrated repository module content:

```text
cd 05_lean_formalization
lake env lean /tmp/E8SimpleRootRealIndependenceExact.lean
exit: 0
elapsed: 403.04 s
max RSS: 2183432 KiB
```

The temporary input was a byte-for-byte copy of
`05_lean_formalization/E8SimpleRootRealIndependence.lean`; both had SHA-256
`bc802708d20b85c491c67cfbabfb8589e8e2b72ba9a05d9276e839fc8d2fe170` at measurement
time. All five printed theorem/lemma reports depended only on
`[propext, Classical.choice, Quot.sound]`; the module has zero unfinished proof
terms.

Repository checks measured on the same tree before commit:

```text
bash scripts/local_gate.sh                 LOCAL GATE: PASS, exit 0
python3 check_target_inventory.py          PASS — 346 Lean targets
python3 check_manuscript_inventory.py      RESULT: PASS
python3 scripts/grounding_audit.py --check GROUNDING CHECK: PASS
git diff --check                           exit 0
```

The full 346-target Lean kernel gate was not replayed locally end-to-end; PR CI
is the fresh full-kernel gate for this integration because this PR touches
`05_lean_formalization/`.

## Next honest rungs

1. Merge or rebase this rung with constructive simple-root generation.
2. Package integer generation plus independence as a formal lattice-basis or
   `ZLattice` theorem.
3. Prove the normalized covolume/index boundary as a separate lattice-volume
   theorem.
4. Only then attack the multivariable Poisson/theta-modularity bridge.

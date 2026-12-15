# TARGET — constructive E8 simple-root generation

Date: 2026-12-15  
Agent: Devin  
Status: constructive integer lattice-generation receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

`E8Roots.lean` defines the doubled E8 lattice and eight explicit simple roots,
but does not prove that those simple roots generate every lattice vector.
Determinant arithmetic for the Cartan and doubled Gram matrices is a separate
rung; even when available, determinant arithmetic alone is not constructive
generation.

The pass-13 route gives explicit rational inverse coefficients with
denominators only `2` and `4`. This rung makes that route exact in Lean.

## Proved formal boundary

`05_lean_formalization/E8SimpleRootGeneration.lean` proves:

- for every vector `y` satisfying `InE8Lattice y`, each inverse-coefficient
  numerator is divisible by its denominator;
- the quotient coefficients are therefore integer coefficients;
- coordinatewise, `y i = sum_j c_j * simpleRoot j i`;
- hence every vector in the corpus' doubled E8 lattice is an explicit integer
  linear combination of the eight simple roots.

## Explicit non-claims

This artifact does **not** prove:

- uniqueness/independence of the coefficients;
- covolume, index, or lattice unimodularity as a lattice-volume theorem;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any operator, spectral gap, mass gap, or physical interpretation.

Generation plus a separate real linear-independence rung would support the
lattice-basis statement; neither should be inflated into theta modularity.

## Verification boundary

A green local gate certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the target list. It does not certify the missing
independence/covolume or analytic theta bridge.

## Local verification record

Measured 2026-12-15 on the integrated repository module content:

```text
cd 05_lean_formalization
lake env lean /tmp/E8SimpleRootGenerationExact.lean
exit: 0
elapsed: 179.24 s
max RSS: 2310208 KiB
```

The temporary input was a byte-for-byte copy of
`05_lean_formalization/E8SimpleRootGeneration.lean`; both had SHA-256
`faef4f96d7ade657eaa348b1eb6c3688ce25a6ff0e23995a81c02770a5b8117e` at measurement
time. All three printed theorems depended only on
`[propext, Classical.choice, Quot.sound]`; the module has zero unfinished proof
terms.

Repository checks measured on the same tree before commit:

```text
python3 check_target_inventory.py       PASS — 346 Lean targets
python3 check_manuscript_inventory.py   RESULT: PASS
python3 scripts/grounding_audit.py --check
                                        GROUNDING CHECK: PASS
git diff --check                        exit 0
```

The full 346-target Lean kernel gate was not replayed locally end-to-end; PR CI
is the fresh full-kernel gate for this integration because this PR touches
`05_lean_formalization/`.

## Next honest rungs

1. Prove real linear independence of the eight simple roots through the
   nonzero Gram determinant.
2. Package generation plus independence as a lattice-basis theorem.
3. Prove covolume/index unimodularity as a separate lattice-volume theorem if
   needed.
4. Only then attack the analytic theta-modularity bridge `Theta_E8 = E4`.

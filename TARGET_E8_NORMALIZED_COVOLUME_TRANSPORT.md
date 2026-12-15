# TARGET — normalized covolume/transport for the corpus E8 lattice

Date: 2026-12-15
Agent: Devin
Status: normalized lattice-set transport receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

The merged covolume rung constructed the mathlib `ZLattice` simple-root spans
and proved covolume `256` in doubled coordinates and covolume `1` after the
standard `1/2` scaling. The merged transport rung identified a separately
constructed simple-root span with the corpus' doubled lattice image. This rung
canonicalizes that transport over the covolume module's span and proves the
missing half-scaled lattice-set transport theorem directly.

The implementation deliberately avoids a dependent typeclass rewrite across
two independently constructed namespace objects. `E8SimpleRootLatticeTransport`
now reuses the covolume module's simple-root vector, real basis, and doubled
integer span as the canonical objects.

## Proved formal boundary

`05_lean_formalization/E8SimpleRootNormalizedTransport.lean` proves:

- each normalized simple-root basis vector is exactly `1/2` times the
  corresponding doubled simple-root basis vector;
- the normalized simple-root integer span is exactly the `1/2` pointwise
  scaling of the doubled simple-root integer span;
- the normalized simple-root integer span is exactly the half-scaled
  coordinatewise real image of the corpus' doubled E8 lattice:

```text
(normalizedE8SimpleRootSpan : Set (Fin 8 → ℝ)) =
  (fun x => (1/2 : ℝ) • x) ''
    (realVecOfIntVec '' {y | InE8Lattice y})
```

The main theorem is:

```text
ResNova.E8SimpleRootNormalizedTransport.normalizedE8SimpleRootSpan_eq_scaledLatticeRealImage
```

Together with the already merged covolume theorem

```text
normalizedE8SimpleRootSpan_covolume_eq_one
```

this connects the standard-normalized corpus lattice image to the covolume-`1`
mathlib simple-root span. This target does not introduce a new measure or a
new covolume theorem for the raw image set; the connection is through the
proved set equality.

## Explicit non-claims

This artifact does **not** prove:

- dual-lattice self-duality or an inner-product dual lattice theorem;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any operator, spectral gap, mass gap, or physical interpretation.

It also does not prove the explicit Cartan inverse-entry certificate. The next
self-duality rung may instead use mathlib's integer nonsingular-inverse laws
directly from the already proved Cartan determinant `1`.

## Verification boundary

A green local gate certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the target list. It does not certify self-duality,
analytic theta modularity, or any physical interpretation.

## Local verification record

Canonicalized transport pre-build measured before the normalized module:

```text
cd 05_lean_formalization
lake build E8SimpleRootLatticeTransport
exit: 0
elapsed: 123.48 s
max RSS: 2454232 KiB
Lean target build line: Built E8SimpleRootLatticeTransport (112s)
```

Canonicalized transport exact-file compile before the normalized module:

```text
cd 05_lean_formalization
lake env lean E8SimpleRootLatticeTransport.lean
exit: 0
elapsed: 65.45 s
max RSS: 3200216 KiB
```

Normalized module exact-file compile after registration:

```text
cd 05_lean_formalization
lake env lean E8SimpleRootNormalizedTransport.lean
exit: 0
elapsed: 97.66 s
max RSS: 2726780 KiB
```

All three printed normalized-transport theorem axiom reports depended only on
`[propext, Classical.choice, Quot.sound]`; the module has zero unfinished proof
terms.

Registered integrated build:

```text
cd 05_lean_formalization
lake build E8SimpleRootNormalizedTransport
exit: 0
elapsed: 106.32 s
max RSS: 2647436 KiB
result: Build completed successfully (3266 jobs)
```

The integrated build replayed the canonicalized covolume/transport chain and
built `E8SimpleRootNormalizedTransport` in 93 s. Its three printed axiom
reports again depended only on `[propext, Classical.choice, Quot.sound]`.

Repository checks before commit:

```text
cd 05_lean_formalization
python3 check_target_inventory.py
PASS — 353 Lean targets; lakefile, gate, and on-disk modules agree

python3 check_manuscript_inventory.py
RESULT: PASS

cd ..
bash scripts/local_gate.sh
exit: 0
elapsed: 179.02 s
LOCAL GATE: PASS
```

`git diff --check` also exited `0` before commit.

## Next honest rungs

1. Formalize the integer nonsingular-inverse consequences of Cartan
   determinant `1`.
2. Define the coordinate real dual lattice and prove normalized E8
   self-duality through the inverse-Cartan coefficient argument.
3. Build or import finite-dimensional lattice Gaussian Poisson summation.
4. Only then attack the analytic theta-modularity bridge `Theta_E8 = E4`.

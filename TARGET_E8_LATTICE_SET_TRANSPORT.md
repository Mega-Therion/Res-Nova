# TARGET — transport the E8 simple-root span back to the corpus lattice

Date: 2026-12-15
Agent: Devin
Status: lattice-set transport receipt `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

The lattice-basis rung proves unique integer simple-root coordinates for the
corpus' doubled E8 lattice. The covolume rung packages the same simple roots as
mathlib real/integer lattice spans. Those were separate formal objects. This
rung supplies the missing set-level transport theorem in the doubled coordinate
model.

## Proved formal boundary

`05_lean_formalization/E8SimpleRootLatticeTransport.lean` proves:

- the eight doubled simple roots, cast to real coordinate vectors, are linearly
  independent in the exact function shape used for the mathlib real basis;
- casting an integer simple-root combination coordinatewise into the reals is
  the corresponding integer-coefficient sum of mathlib simple-root basis
  vectors;
- the integer span of the doubled simple roots in real coordinate space is
  exactly the coordinatewise real embedding of the corpus' doubled E8 lattice:

```text
(doubledE8SimpleRootSpan : Set (Fin 8 → ℝ)) =
  realVecOfIntVec '' {y | InE8Lattice y}
```

The main theorem is:

```text
ResNova.E8SimpleRootLatticeTransport.doubledE8SimpleRootSpan_eq_latticeRealImage
```

## Explicit non-claims

This artifact does **not** prove:

- covolume by itself;
- normalized `1/2`-scaled transport;
- dual-lattice self-duality or an inner-product dual lattice theorem;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any operator, spectral gap, mass gap, or physical interpretation.

It also does not alter the covolume artifact now present in main. A later
integration module should import both artifacts and prove the namespace-object
alignment before transporting covolume or attacking normalized/self-duality
rungs.

## Verification boundary

A green local gate certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the target list. It does not certify covolume,
self-duality, analytic theta modularity, or any physical interpretation.

## Local verification record

Measured 2026-12-15 on the exact integrated module content before registration:

```text
cd 05_lean_formalization
lake env lean E8SimpleRootLatticeTransport.lean
exit: 0
elapsed: 159.40 s
max RSS: 2417184 KiB
```

After registration, the integrated Lake target was also measured:

```text
cd 05_lean_formalization
lake build E8SimpleRootLatticeTransport
exit: 0
elapsed: 170.46 s
max RSS: 2307876 KiB
Lean target build line: Built E8SimpleRootLatticeTransport (152s)
```

The measured module SHA-256 was:

```text
6050a8d55d7ddd1dead1e30248117e301cc2df66945f2deef64bb6268f8e84b2
```

All three printed theorem axiom reports depended only on
`[propext, Classical.choice, Quot.sound]`; the module has zero unfinished proof
terms.

Registration checks measured on the integrated branch:

```text
python3 check_target_inventory.py
PASS — 351 Lean targets; lakefile, gate, and on-disk modules agree

python3 check_manuscript_inventory.py
RESULT: PASS
inventory: 147 module(s) on disk

python3 scripts/grounding_audit.py --check
GROUNDING CHECK: PASS

bash scripts/local_gate.sh
exit: 0
elapsed: 164.07 s
max RSS: 165952 KiB
LOCAL GATE: PASS
```

The full target Lean kernel gate was not replayed locally end-to-end; PR CI is
the fresh full-kernel gate for this integration because this PR touches
`05_lean_formalization/`.

## Next honest rungs

1. Integrate this transport theorem with the covolume namespace objects after
   this transport branch lands.
2. Prove the corresponding `1/2`-normalized lattice-set transport theorem.
3. Formalize the inner-product dual lattice and prove the E8 self-duality
   boundary.
4. Build or import finite-dimensional lattice Gaussian Poisson summation.
5. Only then attack the analytic theta-modularity bridge `Theta_E8 = E4`.

# TARGET — E8 Cartan determinant receipt

Date: 2026-12-15  
Agent: Devin  
Status: finite exact matrix algebra `[P]`; adjacent receipt, canon unchanged

## Why this rung exists

`E8Roots.lean` already proves the finite E8 root-system core in doubled integer
coordinates: lattice closure, evenness, root classification, exactly 240 roots,
reflection closure, explicit simple roots, and the entrywise Gram/Cartan relation
`dot (simpleRoot i) (simpleRoot j) = 4 * cartanE8 i j`.

That file explicitly deferred the Cartan determinant. Passes 8 and 9 of the
number-theory bridge audit identified the correct ladder:

1. prove `det(cartanE8) = 1` as finite integer arithmetic;
2. only later prove simple-root linear independence and lattice generation;
3. only after those lattice rungs state E8 unimodularity as a lattice theorem;
4. treat theta-series modularity as a separate analytic problem.

This artifact executes only rung 1, together with the immediate Gram-determinant
consequence. It does not skip to rung 3.

## Proved formal boundary

`05_lean_formalization/E8CartanDeterminant.lean` is intended to prove:

- `Matrix.det cartanE8 = 1`, hence that determinant is nonzero;
- the doubled simple-root Gram matrix, as a matrix, is `(4 : ℤ) • cartanE8`;
- its determinant is `4^8 = 65536`.

The determinant computation uses mathlib's kernel-checkable `eval_det`
certificate path. No unchecked native computation or custom axiom is used.
No matrix inverse theorem is asserted in this narrow rung.

## Explicit non-claims

This artifact does **not** prove:

- that the eight simple roots span the doubled E8 lattice over `Z`;
- E8 lattice unimodularity as a lattice-theoretic statement;
- root/basis covolume `256` directly;
- theta-series modularity, Poisson summation, or `Theta_E8 = E4`;
- any spectral operator, mass gap, or physical interpretation.

The determinant facts are exact finite integer matrix algebra only.

## Verification boundary

A green local gate certifies Lean elaboration, zero unfinished proof terms, and
standard axiom footprint for the target list. It does not certify the missing
lattice-generation theorem or any physical claim.

## Local verification record

Measured on 2026-12-15 in `/tmp/rn-e8det`:

- `lake env lean E8CartanDeterminant.lean`: exit `0`, elapsed `496.86s`,
  maximum RSS `2211056` KiB. All five printed theorem axiom lines depended only
  on `[propext, Classical.choice, Quot.sound]`.
- `python3 check_target_inventory.py`: `PASS — 344 Lean targets`.
- `python3 check_manuscript_inventory.py`: `RESULT: PASS`.
- `python3 verify_e8_cartan_bridge.py`: `PASS`.
- `bash scripts/local_gate.sh`: exit `0`, `LOCAL GATE: PASS`.
- `git diff --check`: exit `0`.

The full 344-target `verify_all_proofs.sh` was not replayed locally because this
machine was heavily oversubscribed and swapping; the earlier attempt was stopped
and is not evidence. The baseline commit `dcb07667` already has a green post-merge
`lean-gate` on GitHub (`verify` run `49479302791`). This branch changes no existing
Lean module; it adds one adjacent module and its registration. PR CI remains the
fresh full-gate check and must be green before the artifact is called gate-green.

## Next honest rungs

1. Define the simple-root basis matrix and prove its covolume/determinant
   exactly in doubled coordinates.
2. Characterize the index of the doubled E8 lattice inside `Z^8` from its
   parity/congruence definition.
3. Compare indices or solve coefficient integrality to prove simple-root
   generation.
4. Only then state lattice unimodularity, and only much later attack analytic
   theta modularity.

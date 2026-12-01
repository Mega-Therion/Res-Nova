# ChyrenLogic build state — 2026-08-24

Supersedes `LEAN_BUILD_STATE_2026-08-23.md`. Written from build output, not from a manifest.

## Result: root builds, 23 modules compile, 2 excluded on purpose

For the first time, `ChyrenLogic.olean` itself exists — the root aggregation, not just
individually-checked files:

```
lake build ChyrenLogic
-> Build completed successfully (8406 jobs)
find .lake/build/lib/lean -name '*.olean' -path '*ChyrenLogic/*' | wc -l   -> 23
grep -c '^import ChyrenLogic\.' ChyrenLogic.lean                          -> 23
```

Yesterday's blocker was pure machine resource contention (7 GB RAM, elaboration killed
repeatedly at 30+ min). Once the box's memory pressure cleared (a set of leaked/duplicate
background processes — five redundant SonarQube MCP servers, a stale MEGA daemon — were
killed, freeing swap from 8.3 GB used to 3 GB), the same build completed in 1418s (~24 min)
with the same content.

## What changed since 2026-08-23 (19 modules)

Four modules that were excluded for genuine reasons are now fixed and importing:

| module | was | now |
|---|---|---|
| `_ax_deco` | referenced `YettParadigm.Decoherence.T2_eq_two_T1`, undefined | fixed: namespace is `Yett.Decoherence`, not `YettParadigm.Decoherence` — a typo, not a missing module |
| `SecondOrderTorsionEntropy` | syntax errors at 31, 37 | `λ` was used as a plain variable name, which collides with Lean 4's reserved lambda-binder token; renamed to `lam` |
| `TorsionfulModularHamiltonian` | unsolved goals 48, 54; `linarith` fails 113; syntax error 128 | three real tactic fixes (`field_simp` ordering, `ring` alone sufficing for a numerator-zero case, a `positivity` call needing an explicit nonneg fact) — **and** one theorem, `cartan_trace_dirac`, was mathematically unprovable as literally stated: its two hypotheses were redundant (substituting one into the other gave `0=0` for any value of the conclusion's variable, so `linarith` correctly refused to close it). Fixed by correcting the hypothesis sign to make the derivation genuine, not by finding a tactic that pushes through anyway. |
| `SpectralGap` | cloud copy failed against current Mathlib: instance synthesis at 74:31/74:61, type mismatch at 75:17 | a correct rewrite already existed elsewhere in the repo (`Research_and_Data/02_Documents/ars_magna_2026-07-10/formal_lean/SpectralGap.lean`), using `eigenvalues₀`/`eigenvalues₀_antitone` — the genuinely ordered Mathlib API — instead of the unordered, arbitrarily-reindexed `eigenvalues` the old file relied on. Copied in rather than re-derived. |

## Still excluded, and why — not a technicality

`YangMillsMeters` and `StiefelSpectralGap` are **not** included, and fixing their Lean syntax
would be the wrong move even though it's mechanically possible for at least one of them
(`StiefelSpectralGap`'s Mathlib-path errors are fixable — `ContinuousLinearMap.Basic` was
renamed to `Module.Spaces.ContinuousLinearMap` upstream). The actual reason: both files
target `StiefelManifold 240 58000` — the big-dimension Stiefel frame that
`reference_triality_supersedes_bigdim` (memory) records as **superseded** by Cartan Triality
on `V_2(R^3)`, per RY's 2026-08-23 correction. `StiefelSpectralGap.lean` also independently
has 15+ Mathlib-version-skew errors of its own (Fin-numeral typeclass failures, unknown
identifiers, a bare syntax error, unsolved goals) — but that's not why it's excluded. It's
excluded because making it compile would make a retired hypothesis pass, which reads as
evidence and isn't.

## HedgehogSoldering — still proved, unchanged from 2026-08-23

`hedgehog_spatial_stress_isotropic` remains proved, `anisotropic_stress` remains wired to
`spatial_stress` rather than hardcoding the theorem's conclusion, sabotage-test still holds.
No changes this session.

## A real, pre-existing structural bug found and fixed along the way

`ChyrenLogic.lean` interleaved `/-! ... -/` doc comments between two separate `import` blocks
(lines ~24-64 documenting the exclusions, sitting between the "known-missing" import group and
the "quarantined" import group). Lean 4 requires every `import` in a file to be contiguous at
the very top — this structure has never actually compiled as a root; the 2026-08-23 audit only
individually type-checked files with `lake env lean <file>`, which doesn't touch the root file
at all, so this was never exercised until today's first successful `lake build ChyrenLogic`.
Fixed by moving all import lines (active and commented-out candidates alike) into one
contiguous block, with the documentation moved after.

## Not checked

Same as 2026-08-23: `mega.nz` search for newer copies of `StiefelSpectralGap`/`YangMillsMeters`
against the current (non-superseded) substrate was not attempted, since those two files target
a substrate this session confirmed is retired — there is nothing to search cloud backups for.

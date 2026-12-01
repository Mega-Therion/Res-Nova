# ChyrenLogic build state — 2026-08-23

Written from build output, not from a manifest. Every number below has a
command behind it.

## Result: 19 modules compile, 6 do not

`.olean` artifacts are the evidence. Lean emits one **only** on a successful,
error-free compile, so their presence is the proof — not a count of files on
disk, which is what the previous "17/17 modules sorry-free" line was reporting.

```
find .lake/build/lib -name '*.olean' -path '*ChyrenLogic/*' | wc -l   -> 19
grep -c '^import ChyrenLogic\.' ChyrenLogic.lean                      -> 19
```

## How the count moved

| state | modules |
|---|---|
| claimed before | 17 "sorry-free" (files on disk; library did not build at all) |
| after honest scoping | 13 |
| after cloud recovery | **19** |

The library previously failed outright — `ChyrenLogic.lean` imported 35 modules
while 17 files existed, so `lake build` died on
`no such file or directory: ChyrenLogic/MuProjection.lean`. A root that cannot
build is not a library, and nothing downstream of it was verified.

## Recovered from cloud backup

`gdrive:Chyren_Archive/PC_OFFLOAD_2026-07-14/Research_and_Data/lean_offload/ChyrenLogic/`
supplied `Decoherence`, `Phase`, `Stiefel`, `Threshold`, `Ordering`,
`MuInterpolation`, `SpectralGap`, `T14Axioms`, `T14Constructor`, `TensionProof`,
`ThetaStar`, `YettMillennium`. `MuProjection` came from the published Res-Nova
artifact.

**Only files absent locally were copied. No local file was overwritten**, and
that rule was load-bearing:

- cloud `Basic.lean` **contains a `sorry`**; the local one does not
- cloud `MuInterpolation.lean` contains a `sorry` that was already discharged

Restoring by filename match would have silently re-opened closed holes. The
cloud is a backup of the same tree, one snapshot older — established by reading
the files, not by reading the directory names.

## The 6 that do not compile, with reasons

| module | reason |
|---|---|
| `SpectralGap` | cloud copy fails against current Mathlib: failed instance synthesis at 74:31 and 74:61, type mismatch at 75:17 |
| `StiefelSpectralGap` | depends on `SpectralGap` |
| `YangMillsMeters` | depends on `StiefelSpectralGap` |
| `_ax_deco` | references `YettParadigm.Decoherence.T2_eq_two_T1`, absent from the available `Decoherence.lean` |
| `SecondOrderTorsionEntropy` | syntax errors at 31 and 37 (unexpected token `λ`) |
| `TorsionfulModularHamiltonian` | unsolved goals at 48 and 54; `linarith` fails at 113; syntax error at 128 |

Each is commented out in `ChyrenLogic.lean` with its reason inline. The first
four are **version skew**, not broken mathematics — the proofs were written
against an older Mathlib. The last two are broken on their own contents, and
notably were never in the original import list: the library quietly built
without them while the "17 modules" count included them.

## HedgehogSoldering — proved, and no longer vacuous

`hedgehog_spatial_stress_isotropic` carried the repo's only `sorry`. It is now
proved (`lake env lean ChyrenLogic/HedgehogSoldering.lean` -> exit 0).

The more important fix: `anisotropic_stress` was **defined** as
`δ_ij(-½f²) − δ_ij·isotropic_pressure`, hardcoding the conclusion of the
unproved theorem and never referencing `spatial_stress`. So
`anisotropic_stress_vanishes` — the theorem behind the paper's *"identically
vanishing anisotropic stress (π_ij = 0)"* — was proving `X − X = 0`. It passed
`ring` while the physics sat in a `sorry` one theorem above.

It now reads `spatial_stress f i j − δ_ij·isotropic_pressure f` and rewrites
through the isotropy theorem. **Sabotage-tested:** deleting the
`rw [hedgehog_spatial_stress_isotropic]` line gives `unsolved goals`, exit 1;
restoring gives exit 0. The dependency is real.

## Root aggregation: pending, and not a verification step

`ChyrenLogic.olean` has not been produced. `ChyrenLogic.lean` is 19 `import`
lines and contains no proofs — compiling it links modules, it does not check
them. It has been elaborating for 30+ minutes on a machine with 7 GB total RAM
and ~0 free, which is the binding constraint.

**Do not report the library as building until that lands.** The 19 modules are
individually verified; the aggregate is not yet.

## Not checked

`mega.nz` — `mega-ls` returns "Not logged in." The four version-skewed modules
may have newer copies there. Given the pattern, expect the same skew, but that
is a guess and is labelled as one.

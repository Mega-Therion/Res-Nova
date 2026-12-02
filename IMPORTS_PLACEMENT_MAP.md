# Imports placement map (2026-12-01)

Rule (Vesper, BLK-1723): papers go to res-extensa. Lean modules, preregistrations, ledgers and receipts go to Res-Nova. Platform code, data and media stay in Chyren. Civic code stays in Nova-Conscientia.
`imports/` is quarantine. Nothing there is canon, and gates neither scan it nor let it satisfy a citation.

| Block | Source | Destination | Status |
|---|---|---|---|
| 240 Lean modules | Chyren@49fc11d | Res-Nova `imports/chyren_2026-12-01/lean/` | quarantine |
| 43 records (preregs, ledgers, receipts, audits) | Chyren@49fc11d | Res-Nova `imports/chyren_2026-12-01/records/` | quarantine |
| RH_P4_FORMALIZATION (40 modules) | Chyren | **removed 2026-12-01** (RY: no progress, not worth carrying). Did not build against the pinned Mathlib. Still in Chyren history. | removed |
| ars_magna `*_Complete` files (6) + lean_offload NavierStokes (1) | Chyren | **removed 2026-12-01**: circular (each assumes its own conjecture as an axiom). Still in Chyren history. | removed |
| Navier_Stokes_2026-11 (4), Master_Equation_Spine (3) | Chyren | `imports/.../lean/` | quarantine, awaiting triage |
| 426 papers + 515 research docs | Chyren@49fc11d | res-extensa `imports/chyren_2026-12-01/` | quarantine |
| 32 papers (A–M, res-nova, euclid-predictions) | Auroboryai@faed572 | res-extensa `imports/auroboryai_2026-12-01/` | quarantine (Typst re-renders left at source) |
| dual_channel_action / anti_drift / topology_graph | Nova-Conscientia core | stays | civic translation of the Res-Nova action, not physics source |
| aeon `formal/LeanCore` (12) | aeon | stays | system invariants (circuit breaker, mesh, reranker), not Res-Nova physics |
| 4leibniz, RYTT proofs, MVPC-X fixtures | own repos | stay | separate projects |

Promotion path: quarantine → candidate (builds) → `[D]` → one theorem at a time to `[P]` in `05_lean_formalization/`, with its provenance line retained.

## Triage outcome (2026-12-01)

- **Promoted** into `05_lean_formalization/` (adjacent, not Table 2) after a clean CI build against the pinned Mathlib (verify run 46609251671). The four master-equation-spine modules are AQUALWeakForm, GalaxyLawInverse and MasterEquationSpec (formerly the imported MasterEquationCore). The rest are AqualDispersionLandmarks, CovariantDualScalarSeesaw, ITT_Definitions, ITT_Lensing, RebuildSheet01, ShadowLadderStreams, TraceWindowChirality, ThreeBridges, SON_Casimir, GeometrodynamicaFormal, ThetaFixedPoint, ChiralMirror and TriScaleDynamicalFractal. That makes 16 in total.
- **Failed to build** on the pinned Mathlib and were dropped: MuProjectionCapacity and UnifiedInvariants.
- **Dropped** from the quarantine. That covers 9 name-collisions with canon (canon kept: the imported copies were older forks or Millennium-claim variants), 52 files with `sorry`, files with axioms, the Zenodo-upload duplicates, Millennium/RH/P-vs-NP/Yang-Mills/BSD material, AI-architecture and Chyren-system modules, and scaffolding (lakefiles, Main, test stubs). Every dropped file remains in Chyren history.
- **Navier_Stokes_2026-11:** removed with the whole NS lane (RY, 2026-12-01). The vendored Mathlib `Defs.lean` was not corpus work. Archive tag `archive/navier-stokes-lane-2026-12-01`.
- **Records** (`imports/chyren_2026-12-01/records/`) stay as provenance.

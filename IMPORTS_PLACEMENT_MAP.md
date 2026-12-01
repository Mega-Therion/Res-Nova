# Imports placement map (2026-12-01)

Rule (Vesper, BLK-1723): papers go to res-extensa. Lean modules, preregistrations, ledgers and receipts go to Res-Nova. Platform code, data and media stay in Chyren. Civic code stays in Nova-Conscientia.
`imports/` is quarantine. Nothing there is canon, and gates neither scan it nor let it satisfy a citation.

| Block | Source | Destination | Status |
|---|---|---|---|
| 240 Lean modules | Chyren@49fc11d | Res-Nova `imports/chyren_2026-12-01/lean/` | quarantine |
| 43 records (preregs, ledgers, receipts, audits) | Chyren@49fc11d | Res-Nova `imports/chyren_2026-12-01/records/` | quarantine |
| RH_P4_FORMALIZATION (40 modules, 0 sorry, 0 axiom) | Chyren | Res-Nova `imports/.../lean/RH_P4_FORMALIZATION/` | **candidate** `[O]`, **does not build** against the pinned Mathlib (CI run 46585758112, 2026-12-01: type mismatches, unsolved goals and failed rewrites in Archimedean, Admissible, DivisorSign, DigammaReTwo, FiniteHeight, FunctionalLogDeriv, HorizontalVanish, DivisorIntegral, OffLineSign and others). It was written against a different Mathlib. Port it, then build, then `[D]` |
| ars_magna `*_Conditional.lean` (6) + lean_offload NavierStokes (1) | Chyren | same tree, renamed from `*_Complete` | **killed** `[X]` as proofs (headline result is an `axiom`); usable only as conditional derivations |
| Navier_Stokes_2026-11 (4), Master_Equation_Spine (3) | Chyren | `imports/.../lean/` | quarantine, awaiting triage |
| 426 papers + 515 research docs | Chyren@49fc11d | res-extensa `imports/chyren_2026-12-01/` | quarantine |
| 32 papers (A–M, res-nova, euclid-predictions) | Auroboryai@faed572 | res-extensa `imports/auroboryai_2026-12-01/` | quarantine (Typst re-renders left at source) |
| dual_channel_action / anti_drift / topology_graph | Nova-Conscientia core | stays | civic translation of the Res-Nova action, not physics source |
| aeon `formal/LeanCore` (12) | aeon | stays | system invariants (circuit breaker, mesh, reranker), not Res-Nova physics |
| 4leibniz, RYTT proofs, MVPC-X fixtures | own repos | stay | separate projects |

Promotion path: quarantine → candidate (builds) → `[D]` → one theorem at a time to `[P]` in `05_lean_formalization/`, with its provenance line retained.

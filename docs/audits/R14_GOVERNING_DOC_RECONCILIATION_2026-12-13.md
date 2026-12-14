# R14 governing-document reconciliation

**Date:** 2026-12-13  
**Base commit:** `d19e8943eade35fea725088e70020798f11fe55c`  
**Branch:** `safa/r14-physical-ontology-docs-blk3010`  
**Governing authority:** `RULINGS.md`, R14 (2026-12-12).

## Purpose

Remove live governing prose that conflicts with R14 or could be read as allowing a machine-checked theorem to stand in for a physical proof. Preserve the epistemic distinction: Lean verifies the encoded mathematical inference; the physical claim must additionally satisfy the R14 bridge and evidence requirements.

## Files reconciled

| File | Reconciliation |
| --- | --- |
| `README.md` | Replaces “certifies mathematics, never physical ontology” with the R14 ledger and physical-bridge requirements; clarifies the `[P]` legend. |
| `book/chapters/ch14-machine-checked-physics.md` | Rewrites the Leaf Node description so every proof has an ontology-ledger record and formal correctness cannot promote an unmapped physical claim. Removes the stale “seventeen modules” count. |
| `AGENT_COVENANT.md` | Makes R14 authoritative over older prose and requires a ledger row for every proof/result. |
| `CORPUS_DEPENDENCY_MAP.md` | Replaces “independent of physical ontology” and “zero physical ontology” language with the separate formal-proof and physical-mapping gates. |
| `docs/REPO_PROMOTION.md` | Requires a physical referent, observables, units, regime, laws, derivation, and falsifier before a physical claim is promoted. |
| `docs/EPISTEMIC_TIER_LEGEND.md` | Clarifies that epistemic tags and physical-ontology status are separate axes; tightens `[P]` and `[arith]`. |

The already-correct current controls were retained: `RULINGS.md` R14, `.agents/rules/res_nova_epistemic_bounds.md`, and the physical mapping/claim/proof ledgers.

## Interpretation enforced

1. Every proof and claimed result receives a proof-ledger record.
2. A physical claim needs an identified physical system and referent; operational definitions; dimensions and units; regime and boundary/initial conditions; a governing law or constitutive bridge; a derivation to the consequence; and an observable test or falsifier.
3. `[P]` continues to mean that the encoded mathematical inference is machine-checked. It does not, by itself, certify a physical claim.
4. A result with no intended physical referent is labelled `PURE-MATH` and is not physical evidence. A `PARTIAL`, `DEFINITION-ONLY`, `UNMAPPED`, or `QUARANTINED` entry cannot support a completed physical conclusion.
5. Mapping alone does not make a theory true. Empirical status, action-level derivation, stability, and independent validation remain separate obligations.

## Coverage boundary — not a completion claim

The current `PHYSICAL_ONTOLOGY_MAPPING_2026-12-12.md` reports 502 named theorem/lemma declarations in 57 Lean modules. Its own status table reports 274 `PARTIAL`, 139 `PURE-MATH`, 57 `DEFINITION-ONLY`, and 32 `QUARANTINED` rows, with no `MAPPED` rows reported. It explicitly states that the audit is partial and does not cover the entire 302-module gated repository.

The separate BLK-3006 inventory pass reported a 32-module Safa lane and only 337 theorem declarations counted across 32 modules, with the remaining 270 modules still uncounted because the source inventory was unavailable/rate-limited. These are different audit snapshots and scopes; their counts must not be added or represented as one reconciled census. The exact source inventory for the assigned Safa lane still needs recovery before that lane can be certified complete.

## Preserved historical/scope artifacts

- `mvpc_manifests/D3.1.json` was not edited. Its “No physical ontology certified” sentence is retained as the dated scope boundary of that historical theorem receipt; this reconciliation does not rewrite the old receipt. Any present physical use must be covered by a current R14 proof-ledger row.
- The chiral formalization files (`ChiralCrackSketch.lean`, `ChiralPartner.lean`, `ChiralResidue.lean`), `GateHolonomySusceptibility.lean`, and `ADJACENT_MODULES.txt` retain their local non-claim/scope statements. Those statements prevent an abstract or finite-dimensional proof from being passed off as a physical bundle, gauge field, or mechanism. They are not governing permission to skip R14.
- Archived manuscripts, versioned release receipts, and already deposited publications were not edited. Corrections are made in current governing documents and this dated audit record.

## Validation required

- Search current main/branch for the retired governing phrases and verify that the six live documents now point to R14.
- Run the repository's documentation/claim consistency workflow and full CI on this branch.
- Independently review the wording and source scope under Muse's verification role.
- Recover the exact BLK-3006 assigned inventory, reconcile the 32-module Safa lane, and continue closing the 274 partial proof rows and the remaining gated modules. This PR does not claim those physics closures have been completed.

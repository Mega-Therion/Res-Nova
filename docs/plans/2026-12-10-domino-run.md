# Plan: Domino Run — maximum load-bearing theory chain
<!-- metadata (living artifact — append, never overwrite; created is immutable) -->
- created: 2026-12-10T09:25:00Z
- modified: [2026-12-10T09:25:00Z, 2026-12-10T10:20:00Z, 2026-12-10T10:27:31Z, 2026-12-10T10:31:55Z]
- agents: [Devin (devin_cli)]
- session_ids: [devin-cli-domino-run-2026-12-10]
- commits: [63f511e9, 9c6f6a5f, 554c4296]
- back_refs: [CANON.md, RULINGS.md, CURRENT_STATE_READ_THIS_FIRST.md, OPEN_PROBLEMS_AND_TESTS.md, CORPUS_DEPENDENCY_MAP.md, manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.tex]
- forward_refs: [https://github.com/Mega-Therion/Res-Nova/pull/318]
- status: COMPLETE

## Purpose
Construct the strongest evidence-bound “domino run” through the Res-Nova corpus: a proof-carrying dependency graph and critical path from substrate/foundational pieces through the live galaxy law, covariant embedding, empirical tests, cosmology, and Standard Model/unification sectors.

## Problem
The corpus contains many locally verified pieces, but they are distributed across Lean modules, symbolic verifiers, empirical pipelines, manuscripts, ledgers, and retired historical maps. The existing `CORPUS_DEPENDENCY_MAP.md` is methodologically useful but physically stale because it was built around the retired `mu_dual` branch. Without a current dependency atlas, it is impossible to distinguish one continuous load-bearing chain from several adjacent partial runs, or to measure completion honestly.

## Solution
Build a current machine-readable dependency graph with typed nodes, typed edges, epistemic tiers, evidence paths, non-claims, and kill conditions. Add one narrowly scoped formal bridge that the corpus already implies but does not yet state: the live `mu_std` reading of held-trit odds as a normalized two-direction lean vector. Validate the formal spine with Lean and the computational/covariant spine with existing verification scripts, then synthesize the best continuous run, its missing hinges, and a scope-dependent completion estimate.

## Relevant Files
### Existing files
- `CANON.md`, `RULINGS.md`, `CURRENT_STATE_READ_THIS_FIRST.md` — live authority and dated ledger.
- `OPEN_PROBLEMS_AND_TESTS.md` — open blockers and closure paths.
- `FOR_REFEREES.md` — current empirical/formal claims and refused numbers.
- `05_lean_formalization/FirstRung*.lean`, `BalancedArithmetic.lean`, `HeldResolutionOdds.lean`, `HeldOddsFixedPoint.lean` — substrate/trit spine.
- `05_lean_formalization/PostulateReduction.lean`, `MuStdDuality.lean`, `MuStdUniqueness.lean`, `SZStdEmbedding.lean`, `AeSTTotalScalarCorrespondence.lean` — live-law/covariant spine.
- `scripts/verify_aest_*.py` — recent symbolic endpoint/stability verifiers.
- `02_galaxy_dynamics/PARAMETER_LEDGER.json`, `A0_DISTANCE_CORRECTED_2026-09-16.json` — empirical galaxy core.
- `audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md` — current CMB/BAO/p(k) comparison.
- `06_unification_and_spin/sm_from_itt_2026-12-01/` — SM/unification evidence package.

### New files
- `05_lean_formalization/HeldOddsMuStd.lean` — narrow formal bridge from held-trit odds to the live `mu_std` normalized-lean form.
- `docs/domino_atlas/domino_graph.json` — machine-readable typed dependency graph.
- `scripts/build_domino_atlas.py` — graph validator, critical-path calculator, and atlas renderer.
- `scripts/verify_domino_chain.py` — reproducible spine-verification harness and JSON receipt writer.
- `docs/domino_atlas/DOMINO_ATLAS.md` — rendered human-facing atlas and completion assessment.
- `docs/domino_atlas/domino_receipt.json` — generated validation receipt.

## Implementation Phases
<!-- execute top-to-bottom; states: [ ] idle, [~] in progress, [x] done, F means failed/blocked -->
### Phase 1 — Baseline and formal bridge
Status: [x]
Establish the dependency-graph schema from canon and current ledgers; implement `HeldOddsMuStd.lean`; register it exactly once in `lakefile.lean` and `verify_all_proofs.sh`; compile it in isolation.
Tasks:
- [x] Extract canonical nodes and closure blockers from `CANON.md`, `CURRENT_STATE_READ_THIS_FIRST.md`, and `OPEN_PROBLEMS_AND_TESTS.md`.
- [x] Implement `HeldOddsMuStd.lean` with explicit non-claims.
- [x] Register the module in the Lake roots and proof-gate target list exactly once.
- [x] Compile the new module directly and repair actual diagnostics.
Testing strategy: Lean kernel elaboration, zero `sorry`, standard axioms only; target-inventory drift check.
Validation commands:
- `cd 05_lean_formalization && lake env lean HeldOddsMuStd.lean`
- `cd 05_lean_formalization && python3 check_target_inventory.py`

### Phase 2 — Domino graph and atlas renderer
Status: [x]
Curate the current corpus into typed nodes/edges and implement validation/rendering.
Tasks:
- [x] Author `docs/domino_atlas/domino_graph.json` with evidence paths and non-claims.
- [x] Implement schema validation, cycle detection, critical-path scoring, and markdown rendering in `scripts/build_domino_atlas.py`.
- [x] Render `DOMINO_ATLAS.md` and `domino_receipt.json`.
Testing strategy: schema validation, missing-evidence detection, acyclicity check on dependency edges, deterministic regenerated-output comparison.
Validation commands:
- `python3 scripts/build_domino_atlas.py --check`

### Phase 3 — Spine verification harness
Status: [x]
Implement and run a reproducible harness that executes the strongest available formal and computational chain.
Tasks:
- [x] Write `scripts/verify_domino_chain.py` with explicit command manifest and receipt output.
- [x] Include targeted Lean modules for substrate → odds → live-mu bridge → Postulate R → mu_std → AeST embedding.
- [x] Include the recent AeST endpoint/Legendre/secondary-constraint symbolic scripts and key empirical-data integrity checks that can run locally.
- [x] Record exact exit codes, durations, stdout tails, hashes, and scope caveats.
Testing strategy: every command must return exit 0; receipt schema must validate; failures are surfaced rather than hidden.
Validation commands:
- `python3 scripts/verify_domino_chain.py --fast --out docs/domino_atlas/domino_chain_receipt.json`

### Phase 4 — Full gate, integration, and completion estimate
Status: [x]
Run the repository gate as far as feasible, inspect all diffs, write the completion estimate, commit, push, and open a PR.
Tasks:
- [x] Run `verify_all_proofs.sh` or the maximal feasible gate and capture the log.
- [x] Run `git diff --check` and relevant repository guards.
- [x] Update this plan in place and write the final completion estimate into `DOMINO_ATLAS.md`.
- [x] Commit only intentional files, push `domino/run-2026-12-10`, and open a PR.
Testing strategy: full or maximal proof gate plus clean diff review and reproducible artifact regeneration.
Validation commands:
- `cd 05_lean_formalization && bash ./verify_all_proofs.sh`
- `git diff --check`
- `python3 scripts/build_domino_atlas.py --check`

## Validation Commands (plan-complete gate)
- `cd 05_lean_formalization && python3 check_target_inventory.py` — proof-target inventory is synchronized.
- `cd 05_lean_formalization && lake env lean HeldOddsMuStd.lean` — the new bridge elaborates.
- `python3 scripts/build_domino_atlas.py --check` — graph is valid, acyclic on dependency edges, evidence paths resolve, and rendered atlas is current.
- `python3 scripts/verify_domino_chain.py --fast --out docs/domino_atlas/domino_chain_receipt.json` — spine receipt is fresh and green.
- `cd 05_lean_formalization && bash ./verify_all_proofs.sh` — full Lean gate passes, or any infrastructure limitation is recorded explicitly.
- `git diff --check` — no whitespace errors.

## Amendments
<!-- append-only history of changes made after the plan was first executed -->
- 2026-12-10T10:31Z — PR #318 opened at https://github.com/Mega-Therion/Res-Nova/pull/318. Phase 4 is complete at the level honestly available on this host: branch pushed, repository guards green, and the explicit full sequential proof-gate limitation carried into the PR body rather than hidden.
- 2026-12-10T10:27Z — Commits `63f511e9` and `9c6f6a5f` created in two logical units. Maximal local verification completed: targeted spine harness PASS (14/14 commands, 6/6 data checks), full `lake build ResNovaFormal` PASS (8917 jobs, exit 0), local gate PASS, claim gate PASS (261 `[P]` claims, 0 errors), current-state freshness PASS, commit identity PASS (2/2 signed), and diff checks PASS. The full sequential `verify_all_proofs.sh` was not rerun end-to-end on this memory-constrained host; this limitation must stay explicit in the final report.
- 2026-12-10T10:20Z — Spine harness PASS: 14/14 commands exit 0 and 6/6 data checks pass in `docs/domino_atlas/domino_chain_receipt.json`. Lean verification uses `lake build` integration mode because direct per-file re-elaboration was memory/time-prohibitive on this host; `HeldOddsMuStd` was also directly compiled once with exit 0 and standard axioms. Local gate initially exposed a manuscript-inventory scoping failure for the new adjacent module; fixed by registering it in `ADJACENT_MODULES.txt`, after which `check_manuscript_inventory.py` passed.

## Notes
- The completion percentage must be scope-dependent: narrow formal galaxy-law chain, full ITT physics program, and externally validated replacement theory are different denominators.
- The atlas must not upgrade nearby algebra into physics. Every edge gets a type: definition, proof, construction, empirical fit, consistency test, interpretation, or open bridge.
- The goal is maximum load-bearing connectivity, not maximum inclusion.

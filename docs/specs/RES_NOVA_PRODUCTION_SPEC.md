# RES NOVA — Definitive Production Specification (Parts A–E)

## Part A: Product Definition, Surfaces & Governance Boundaries

### 1. Core Thesis & Zero-Fabrication Rule
RES NOVA is an open foundational physics research program formalized in Lean 4 (302 gated modules on live main, {{CENSUS.THEOREMS_SUBSTANTIVE}} substantive theorems, {{CENSUS.DEFINITIONS}} definition-only declarations, 0 sorry in gated imports) authored by R.W. Yett. It investigates a formal derivation chain from a trit/information-tension floor (First Rung) and balanced arithmetic (ℵ₀ = 0 strictly as internal notation inside balanced arithmetic, not an assertion in standard ZFC set theory) to galaxy-scoped AeST gravity (leaving General Relativity verbatim outside galaxies), E₈/SO(10) algebraic structure, chirality, horizon cosmology, and Standard Model observables.
Zero-Fabrication & Live-Census Binding Rule:
Every UI count, metric, timestamp, commit SHA, Lean toolchain version, file path, and identifier rendered in production must bind directly to CI-emitted census artifacts (census.json, resnova-manifest.json, KILL_REGISTRY.json). Hardcoded numeric facts are restricted strictly to the two verified invariants: 302 gated modules on main and 79 existing Zenodo records under Yett, R.W.. All other counts use {{CENSUS.*}} tokens or explicit [ILLUSTRATIVE EXAMPLE — NOT LIVE CENSUS DATA] tags.
10-Second Orientation: Any physicist, mathematician, or layperson landing on RES NOVA immediately sees: (a) live census counts split by epistemic tier ([P], [P-COND], [D], [E-PROSP], [E-RETRO], [C], [O], [X]), (b) physical-ontology mapping counts (MAPPED, PARTIAL, UNMAPPED, PURE-MATH, DEFINITION-ONLY, QUARANTINED) plus DISPUTED overlay counts under the 2026-12-12 Ruling, (c) pre-registered Euclid DR1 forecasts (LOCKED — AWAITING DATA), and (d) public tombstones (mu_dual).
Two-Click Hostile-Referee Verification: From the landing table, Click 1 opens /claim/{{CLAIM_ID}} (propagated tier, physical mapping, assumption ledger, kill criterion); Click 2 expands Inspect Lean Proof & Kernel Axioms (exact Lean 4 lines, #print axioms trace, commit SHA, Zenodo DOI).

### 2. Target Audiences & Safeguards
| Audience | Primary Attack Vector | Entry Surface | Hardened Safeguard |
|---|---|---|---|
| Hostile Referee / Physicist | "Are you smuggling Solar System GR violations, inflating tiers via conjectures, or disguising post-hoc fits as predictions?" | Landing Census → Claim Inspector → Kernel Receipt | AeST strictly domain-scoped (GR verbatim outside galaxies); weakest-link tier propagation; [E] split into [E-PROSP] vs. [E-RETRO]. |
| Formal Mathematician / Lean Auditor | "Are sorry, custom axioms, contradictory hypotheses, True goals, or rfl-only definitions inflating theorem counts?" | Git Forge / Claim Inspector → Kernel Audit | 0 sorry CI gate; raw #print axioms (propext, Classical.choice, Quot.sound only); automated vacuity/triviality flags; DEFINITION-ONLY suppression. |
| Methodological Skeptic | "Are falsified claims silently deleted or reworded after data release?" | Public Errata & Kill Registry (/kills) | mu_dual rendered as a permanent [X] KILLED tombstone with errata DOI and automatic downstream quarantine cascade. |
| Curious Layperson / Journalist | "Does 'Proved in Lean' mean physics has been experimentally proved true?" | Landing Explorer + Epistemic Translation Strip | Persistent banner explicitly separates deductive validity from stated axioms ([P]) from observational confirmation ([E]) and physical grounding (MAPPED). |

### 3. The Five Canonical Surfaces & Anti-Goals
| Surface | Canonical Role | Source of Truth | Mutation Policy |
|---|---|---|---|
| 1. Git Forge Repository ({{GIT_FORGE_HOST — OWNER DECISION PENDING}}) | Execution engine: 302 gated Lean 4 modules, lakefile.lean, lean-toolchain, CI audit gates, claim YAML manifests. | Protected main branch (signed commits). | Append-only for locked hashes; PRs fail CI on sorry, forbidden axioms, or unmapped physics claims. |
| 2. Proof Explorer Web UI | Commercial verification interface: claim inspector, assumption ledger, dependency DAG, prediction scoreboard, paper companions. | Static build from CI-verified resnova-manifest.json. | Read-only reflection of tagged main releases; zero manual CMS/DB overrides. |
| 3. Locked Predictions Ledger | Pre-registered quantitative forecasts (Euclid DR1) sealed prior to external data release. | RFC 8785 JCS SHA-256 + OpenTimestamps (.ots) + Zenodo DOI. | Immutable once locked. Post-data outcomes append to RESOLUTIONS.json only after human-signed adjudication. |
| 4. Errata & Kill Registry | Public tombstone ledger of falsified claims (mu_dual) and downstream quarantines. | KILL_REGISTRY.json + Lean quarantine tags. | Never deleted. Killed claims remain indexed, searchable, and badged [X] KILLED. |
| 5. Zenodo Paper Series | Archival publications (Yett, R.W., 79 existing records; 5-paper batches deposited simultaneously when gate-clean). | Zenodo DOIs cross-linked to Git commit SHAs. | Immutable versioned DOIs; 5-paper batch release blocked until 100% of referenced claims pass CI gates. |

What RES NOVA Deliberately Is NOT: Not prose-over-proof; not "definition dressed as proof" (DEFINITION-ONLY and rfl-only lemmas excluded from [P] totals); not a conflation of [P] mathematical deduction with [E] experimental confirmation; not a post-hoc curve-fitting showcase ([E-RETRO] explicitly separated from [E-PROSP]); not a mutable wiki; and not a modification of Solar System or binary pulsar GR.

## Part B: Formal Epistemic Semantics, Design System & Screen Specifications

### 1. Claim ↔ Theorem (M:N) Mapping, Tier Propagation & Vacuity Guards
Many-to-Many (M:N) Entity Separation: Physical Claims (claims/**/*.yaml) and Lean 4 Declarations (build/declarations.json) are distinct entities. One physical claim links to zero or more Lean theorems, explicit hypothesis parameters (h : ...), an optional deterministic Numerical Bridge (bridge_sha256), and a 4-field Physical Referent Mapping. Landing counters report {{CENSUS.CLAIMS}} physical claims separately from {{CENSUS.THEOREMS_SUBSTANTIVE}} substantive Lean theorems and {{CENSUS.DEFINITIONS}} definition-only declarations.
Weakest-Link Tier Propagation:
- Upstream [X] KILLED → forces downstream claim to [X-INHERITED] + ontology QUARANTINED.
- Upstream [C] CONJECTURED / [O] OPEN / registered custom axiom → caps downstream proof at [P-COND] (CONDITIONAL PROOF), listing every unproved dependency and custom axiom in the Assumption Ledger.
- Every (h : ...) hypothesis binder in the theorem telescope is extracted and displayed in the Assumption Ledger.
Vacuity & Triviality Guards:
- VACUOUS-GOAL: Goal reduces via whnf to True, PUnit, or Unit (excluded from [P] totals).
- TRIVIAL-DEF: Proof term reduces solely to rfl / Eq.refl or definitional unfolding (classified DEFINITION-ONLY).
- CONTRADICTORY-HYP-FLAG: Flags potentially inconsistent hypotheses for review and blocks [P] promotion until cleared.

### 2. Dual-Axis Badges + DISPUTED Overlay (2026-12-12 Ruling)
Every claim displays Axis A (Epistemic Tier) + Axis B (Physical-Ontology Status) + optional Dispute Overlay:
Axis A — Epistemic Tiers:
- [P] PROVED: Deduced in Lean 4 (0 sorry, standard axioms {propext, Classical.choice, Quot.sound} only, non-vacuous, non-rfl-only, zero unproved upstream dependencies).
- [P-COND] CONDITIONAL PROOF: Deduced in Lean 4, conditional on [C] conjectures, registered custom axioms, or explicit hypotheses in the Assumption Ledger.
- [D] DERIVED: Derived from [P] theorems via a deterministic numerical bridge or explicit domain approximation.
- [E-PROSP] EMPIRICAL (PROSPECTIVE): Pre-registered via RFC 8785 SHA-256 + Bitcoin-confirmed .ots + Zenodo DOI before data release, and confirmed via human-signed resolution.
- [E-RETRO] EMPIRICAL (RETRODICTIVE): Benchmarked against data already public at derivation time (explicitly displays free parameter count k).
- [C] CONJECTURED | [O] OPEN | [X] KILLED (permanent tombstone, e.g., mu_dual).
Axis B — Physical-Ontology Status (6 Mutually Exclusive Values):
- MAPPED: All 4 referent fields populated (named physical referent, observable symbol + units, explicit domain boundary including GR verbatim outside galaxies, named measurement catalog/instrument).
- PARTIAL: Named referent and regime boundary present, but missing quantitative observable calibration or measurement protocol.
- UNMAPPED: Formal physics claim lacking physical referent mapping (hard-blocked from Zenodo batch publication).
- PURE-MATH: Pure arithmetic/algebraic theorem making no standalone physical claim.
- DEFINITION-ONLY: Lean def/structure/abbrev or rfl-only unfolding (excluded from [P] theorem totals).
- QUARANTINED: Isolated due to upstream [X] KILLED dependency or failed CI audit.
Independent Overlay — ⚠ DISPUTED MAPPING (disputed: boolean):
DISPUTED is not a 7th ontology status; it is an independent boolean overlay (dispute_records.length > 0) rendered alongside MAPPED or PARTIAL whenever an external referee files a structured Mapping Challenge, linking both the author's mapping rationale and the challenger's critique.

### 3. Screen-by-Screen Wireframes & Accessibility (WCAG 2.2 AA)
Design tokens are defined verbatim in web/tokens.css. All badges pair color with text codes ([P], [E-PROSP], [E-RETRO], [X]), word labels, and geometric glyphs (✓, ⑂, ◉, ◎, ✕, ⚠), meeting [contrast ratios flattened in extraction] contrast for reading text and [badges].

Screen 1: Landing & Live Epistemic Telemetry (/)
```
+---------------------------------------------------------------------------------------------------+
| RES NOVA  [{{RELEASE_TAG}}]   Claims   Lean Declarations   Predictions   Kills (mu_dual falsified 2026-09-12)  [⌘K] |
+---------------------------------------------------------------------------------------------------+
| FORMAL FOUNDATIONAL PHYSICS IN LEAN 4                                    [CI GATE: {{GATE_STATUS}}]|
| 302 gated modules on live main · 0 sorry in gated imports · Galaxy-scoped AeST (GR verbatim else) |
| Epistemic Guide: [P] = Deductive proof in Lean | MAPPED = Bound to observable | [X] = Killed     |
| [ Audit Strongest [P]+MAPPED Claims ]   [ Inspect Locked Predictions ]   [ View Killed Tombstones]|
+-----------------------------------+-----------------------------------+---------------------------+
| CLAIM CENSUS ({{CENSUS.CLAIMS}})  | PHYSICAL ONTOLOGY (2026-12-12)    | LEAN DECLARATION AUDIT    |
| [P] Unconditional: {{CENSUS.P}}   | MAPPED (Observable): {{ONT.MAP}}  | Gated Modules: 302        |
| [P-COND] Conditional:{{CENSUS.PC}}| PARTIAL:             {{ONT.PART}} | Substantive Thms:{{THM.SUB}}|
| [D] Derived:       {{CENSUS.D}}   | UNMAPPED (Blocked):  {{ONT.UNMAP}}| Pure-Math Thms: {{THM.MATH}}|
| [E-PROSP] Confirmed:{{CENSUS.EP}} | PURE-MATH:           {{ONT.MATH}} | Definition-Only:{{THM.DEF}} |
| [E-RETRO] Known-Fit:{{CENSUS.ER}} | DEFINITION-ONLY:     {{ONT.DEF}}  | Vacuous/Trivial:{{THM.TRIV}}|
| [C] Conjectured:   {{CENSUS.C}}   | QUARANTINED:         {{ONT.QUAR}} | Sorry in Gated: 0         |
| [X] Killed:        {{CENSUS.X}}   | Overlay DISPUTED:    {{ONT.DISP}} |                           |
+-----------------------------------+-----------------------------------+---------------------------+
| STRONGEST VERIFIED PHYSICAL CLAIMS (Sorted by [P] + MAPPED + Blast Radius; Definitions Excluded)  |
| {{CLAIM_1.ID}} | {{CLAIM_1.TITLE}} | [P] | MAPPED | {{N}} linked thms | Kill Spec -> View         |
+---------------------------------------------------------------------------------------------------+
| PUBLIC TOMBSTONES (NEVER DELETED): mu_dual ({{KILL_MU_DUAL.ID}}) [X] KILLED · {{DEP}} Quarantined |
+---------------------------------------------------------------------------------------------------+
```

Screen 2: Claim Inspector (/claim/:id — Desktop 65%/35% Split, Mobile Sticky Bottom Bar)
Top Guardrail Banners (Before Title): [X] KILLED tombstone banner (with kill date, errata DOI, quarantined dependents); ⚠ DISPUTED MAPPING split-view banner (if disputed == true); DEFINITION-ONLY zero-proof-weight banner; [E-RETRO] known-data parameter banner; and OpenTimestamps anchor status badge (OTS: BITCOIN-CONFIRMED (Block #{{BTC_HEIGHT}}) vs. OTS: PENDING CALENDAR ATTESTATION — NOT YET BITCOIN-ANCHORED).
Primary Column (65%): Identity & Propagated Badges → Physical Referent Mapping Table (4 required fields + galactic scope boundary) → Linked Lean 4 Theorems & Numerical Bridge (M:N) → Pre-Registered Kill Criterion → Click 2 Target (Inspect Lean Proof & Kernel Axioms) with tabs for Lean 4 Source + line permalink, verbatim #print axioms output, and offline verification receipt.
Sticky Right Rail (35%): Assumption & Blast-Radius Ledger showing weakest-link tier calculation, every (h : ...) hypothesis binder, non-standard axioms (if any), and downstream dependent claims.

Screens 3–6: Explorer (/explore), Proof Atlas (/graph), Predictions Scoreboard (/predictions), Kills (/kills) & Paper Companions (/papers)
- /explore + ⌘K: Excludes DEFINITION-ONLY and TRIVIAL-DEF by default (Include Definitions ({{THM.DEF}}) toggle available); separates [E-PROSP] from [E-RETRO]; includes Disputed Overlay Only filter.
- /graph (Interactive Proof Atlas): Client-side DAG + WCAG-accessible Tabular Tree Outline toggle with 3 deterministic lenses: Axiom-to-Observable Backbone, Definition & Vacuity Dimmer, and Kill Cascade Simulator.
- /predictions (Live Prediction Scoreboard): Lists Euclid DR1 forecasts (LOCKED — AWAITING DATA) with RFC 8785 canonical JSON, SHA-256, .ots status (PENDING CALENDAR ATTESTATION vs. BITCOIN-CONFIRMED), and Zenodo DOI. Zero auto-resolution: external data feeds never flip a prediction; resolution requires appending a human-signed entry to predictions/RESOLUTIONS.json (dataset DOI + deterministic comparison script hash + cryptographic signature by R.W. Yett) while locked bytes remain immutable.
- /kills & /papers: /kills indexes all [X] KILLED tombstones (mu_dual). /papers indexes all 79+ Zenodo records (Yett, R.W.), showing a live audit table of every \rnclaim{...} inside each PDF so post-deposit kills/quarantines are immediately visible.

## Part C: Production Hardening, Kernel Audit, Ontology Pipeline & Zenodo Batch Release

### 1. Kernel Environment Walker (lake exe resnova-audit) & Dead-Gate Canary Suite
Toolchain & Import Lock: lean-toolchain pinned; lake-manifest.json checked via git diff --exit-code after build (lake update forbidden in CI); scripts/check_gated_imports.py verifies every non-Scratch/, non-Canary/ .lean file is imported in ResNova/Gated.lean (302 modules).
Kernel Extraction (Audit/EnvWalker.lean): Walks the compiled Lean Environment over .olean artifacts ([TARGET — NOT YET BENCHMARKED: <2s incremental .olean reload, <4s walk; verify Lean 4 metaprogramming API names against pinned lean-toolchain in M1]), emitting build/census.json, build/declarations.json, and build/deps.json:
- Classifies defnInfo/inductInfo/ctorInfo/recInfo/quotInfo as DEFINITION-ONLY.
- Runs kernel axiom collection on every thmInfo; any sorryAx fails CI (SORRY_DETECTED); any axiom outside {propext, Classical.choice, Quot.sound} fails CI (FORBIDDEN_AXIOM) unless registered in claims/axioms.yaml (which downgrades downstream claims to [P-COND]).
- Deconstructs hypothesis telescopes (h : ...) into the Assumption Ledger, extracts constant dependency cones, and flags VACUOUS-GOAL (whnf reduces to True/Unit) and TRIVIAL-DEF (rfl-only proof).
Dead-Gate Canary Suite (ResNova/Canary/, excluded from ResNova/Gated.lean):
- Canary/PlantedSorry.lean (sorry in theorem) → CI asserts exit 1 (SORRY_DETECTED).
- Canary/PlantedAxiom.lean (axiom canary_magic : False) → CI asserts exit 1 (FORBIDDEN_AXIOM).
- Canary/PlantedVacuous.lean (True := trivial and def) → CI asserts VACUOUS-GOAL + DEFINITION-ONLY classification (0 substantive [P]).
- Canary/PlantedUnmapped.json (UNMAPPED physics claim) → CI asserts exit 1 (RELEASE_BLOCKED).

### 2. Baseline Census Update Protocol (census.lock.json & Signed Acknowledgment)
scripts/check_census_diff.py blocks any PR where [P] substantive theorem count drops or MAPPED regresses unless accompanied by a signed acknowledgment file census-ack/{{PR_OR_TAG}}.json:
```json
{
  "ack_id": "{{ACK_ID}}",
  "author": "R.W. Yett",
  "signed_commit_sha": "{{COMMIT_SHA}}",
  "reason_type": "KILL_ERRATA | REFACTOR_DEDUPLICATION | SCOPE_DOWNGRADE",
  "linked_kill_ids": ["{{KILL_ID_OR_EMPTY}}"],
  "delta_summary": "{{EXPLICIT_EXPLANATION_OF_COUNT_CHANGE}}"
}
```
Only commits signed by the repository owner's authorized SSH/GPG signing key (allowed_signers) may modify census.lock.json or add census-ack/*.json records.

### 3. Physical-Ontology Pipeline (2026-12-12 Ruling) & OpenTimestamps Trust Model
302-Module Triage Waves: scripts/seed_ontology_stubs.py auto-classifies DEFINITION-ONLY and PURE-MATH declarations and emits UNMAPPED YAML stubs for physics claims. Authoring proceeds in 4 waves: Wave 1 (quarantine dependents of mu_dual, falsified 2026-09-12), Wave 2 (claims cited in the 5-paper Zenodo batch), Wave 3 (Euclid DR1 predictions + [E-RETRO] benchmarks), Wave 4 (remaining physics modules).
OpenTimestamps (.ots) Trust Model & UI States:
RFC 8785 JSON Canonicalization (JCS) produces deterministic bytes → SHA-256 → ots stamp.
Two Distinct UI States: Upon initial submission to public OTS calendar servers, a proof is in PENDING CALENDAR ATTESTATION state (relies on calendar server inclusion promise; UI explicitly badges OTS: PENDING — NOT YET BITCOIN-ANCHORED). Once ots upgrade succeeds after Bitcoin block confirmation (~1–2 hours), the upgraded .ots file is committed and the UI upgrades the badge to OTS: BITCOIN-CONFIRMED (Block #{{BTC_HEIGHT}}) (trustless cryptographic proof-of-existence). Dual-anchored with a Zenodo pre-registration deposit.

### 4. Zenodo 5-Paper Batch Deposit & Post-Deposit Kill Policy
Pre-Deposit Gate (scripts/check_zenodo_batch.py): Parses \rnclaim{...} across all 5 LaTeX manuscripts; blocks deposit if any cited claim is UNMAPPED, QUARANTINED, [X] KILLED, uses sorryAx, uses prospective framing for [E-RETRO], or omits galactic scope bounds on gravity claims.
Atomic Batch Deposit: Reserves 5 Zenodo DOIs via REST API, embeds reserved DOIs + signed Git commit SHA into title pages, publishes all 5 simultaneously, and commits zenodo/RECORDS.json (79 + 5 records).
Post-Deposit Kill: Never deletes or overwrites published Zenodo DOIs; publishes a standalone Errata DOI (isSupplementTo / obsoletes) and issues a v2 concept-DOI update while preserving v1 untouched.

## Part D: Full-Potential Roadmap & Single-Builder Implementation Plan

### 1. Full-Potential Capability Matrix
| Horizon | Capability | Mechanism & Safeguards |
|---|---|---|
| BUILD-NOW | Interactive Proof Atlas (/graph) | Static client-side DAG + WCAG outline view from deps.json with Backbone, Definition Dimmer, and Kill Cascade lenses. Zero new trust assumptions. |
| BUILD-NOW | Human-Adjudicated Prediction Scoreboard (/predictions) | Static ledger comparing JCS-locked forecasts against external datasets; never auto-resolves from feeds; requires human-signed RESOLUTIONS.json entry. |
| BUILD-NOW | Machine-Checked Paper Companions (/papers) | Live audit tables for all 79+ Zenodo records cross-linked via zenodo/RECORDS.json to current Lean & kill-registry states. |
| BUILD-NEXT | Formalization Bounties (/bounties) | Open [C]/[O] targets reusing CI gates (0 sorry, standard axioms only, vacuity check, definitional/alpha-equivalence (isDefEq) target Prop match so trivial binder renames do not reject valid proofs). {{BOUNTY_PAYMENT_PLACEHOLDER — OWNER DECISION PENDING}}. |
| BUILD-NEXT | Verifier Course Path (/learn) | Guided 4-module walkthrough over live /claim/:id pages and local resnova-audit CLI verification. |
| RESEARCH-BET | Lean ↔ Symbolic Bridge Checker | Verifies AST & interval equivalence between Lean expressions and numerical bridge scripts. Kill Test: Cut if coverage <80% on 20 [D] claims or CI overhead >120s. |
| RESEARCH-BET | Bounded SMT Hypothesis Fuzzer | Tests hypothesis telescopes for subtle contradictions. Kill Test: Cut if false-positive rate >5% or CI overhead >60s. |

### 2. Single-Builder Milestones, Acceptance Tests & Risk Register
- M0 (Toolchain, Import Lock & KILL_REGISTRY.json): Pin lean-toolchain, freeze lake-manifest.json, generate ResNova/Gated.lean (302 modules), lock mu_dual in KILL_REGISTRY.json. Test: python3 scripts/check_gated_imports.py && lake build ResNova.Gated && git diff --exit-code lake-manifest.json.
- M1 (Kernel Environment Walker & Dead-Gate Canaries): Implement Audit/EnvWalker.lean (resnova-audit) + 4 canary fixtures in ResNova/Canary/ + branch protection. Test: python3 scripts/run_canary_suite.py && lake exe resnova-audit ResNova.Gated --out-census build/census.json.
- M2 (Ontology Waves 1–2 & RFC 8785 / OTS Prediction Locks): Quarantine mu_dual dependents (Wave 1), map 5-paper batch claims (Wave 2), lock Euclid DR1 predictions + ots upgrade to Bitcoin confirmation. Test: python3 scripts/validate_ontology.py && python3 scripts/verify_predictions_lock.py && ots verify predictions/locks/*.ots.
- M3 (Ontology Waves 3–4, Docs & Static Explorer RC): Complete Waves 3–4, commit README.md + CONTRIBUTING.md, build static Proof Explorer. Test: npm run build:explorer && npx playwright test tests/two-click-referee.spec.ts tests/a11y-wcag.spec.ts.
- M4 (Public Launch, Dispute Intake & Offline Bundle): Enable mapping-challenge issue template, publish resnova-verify-{{RELEASE_TAG}}.tar.gz + .sha256, deploy static site with CSP headers. Test: Offline sha256sum -c + lake exe resnova-audit --verify-against build/census.json.
- M5 (Gate-Clean 5-Paper Zenodo Batch Deposit): Verify 0 UNMAPPED / 0 QUARANTINED across 5 manuscripts, tag main, publish 5 DOIs atomically, commit zenodo/RECORDS.json. Test: python3 scripts/check_zenodo_batch.py && python3 scripts/verify_zenodo_crosslinks.py.
Top-5 Risks: (1) Dead CI Gate → mitigated by mandatory 4-fixture canary suite on every PR; (2) Single-builder bottleneck on 302-module mapping → mitigated by seed_ontology_stubs.py auto-classifying DEFINITION-ONLY/PURE-MATH + 4-wave prioritization; (3) Retrodictions misread as predictions → mitigated by [E-PROSP]/[E-RETRO] split + \rnretro LaTeX gate + human-signed resolution ceremony; (4) Vacuous/rfl count inflation → mitigated by whnf/isRflProof exclusion + Assumption Ledger; (5) Zenodo PDF drift after post-deposit kill → mitigated by /papers live audit companions + standalone Errata DOI + v2 concept-DOI updates.

## Part E: Not Yet True Ledger (Mandatory Pre-Launch Verification & Owner Sign-Off Items)
Every item below is not yet implemented or verified in production and must be resolved or explicitly tracked prior to claiming completion:
| ID | Unverified / Pending Item | Current Status | Resolution / Owner Sign-Off Requirement |
|---|---|---|---|
| NYT-01 | Lean 4 Metaprogramming API & CLI Flags (CollectAxioms.collect, Meta.forallTelescopeReducing, env.constants.map₂, Expr.getUsedConstants, lake env --no-build) | VERIFY AGAINST PINNED TOOLCHAIN | Verify exact module imports (Lean.CollectAxioms, Lean.Meta.Basic) and lake CLI flags against the exact version in lean-toolchain during M1 before finalizing Audit/EnvWalker.lean. |
| NYT-02 | Audit Walker Performance Targets (<2s incremental .olean reload, <4s walk over 302 modules) | UNMEASURED DESIGN TARGET | Benchmark actual wall-clock runtime on 302 modules in M1 and bind measured timings into census.json. |
| NYT-03 | Live Census Counts ({{CENSUS.THEOREMS_SUBSTANTIVE}}, {{CENSUS.DEFINITIONS}}, {{CENSUS.CLAIMS}}, {{ONT.*}}) | UNBOUND TEMPLATE TOKENS | Generated solely by lake exe resnova-audit and validate_ontology.py in M1–M3; zero hand-estimated numbers permitted. |
| NYT-04 | Git Forge Host Selection (GitHub Actions syntax used as reference implementation) | OWNER DECISION PENDING | R.W. Yett to confirm primary Git forge host (GitHub vs. self-hosted Forgejo/Gitea + GitHub mirror) before M0. |
| NYT-05 | Repository & Archival License | OWNER DECISION PENDING | R.W. Yett to select exact code license (e.g., Apache-2.0 or MIT) and manuscript/data license (e.g., CC-BY-4.0) to replace {{LICENSE_PLACEHOLDER}} in README.md. |
| NYT-06 | Dispute Review SLA (14 calendar days) & Governance Policies | POLICY PROPOSAL — AWAITING SIGN-OFF | R.W. Yett to ratify or adjust the proposed 14-day review SLA for ⚠ DISPUTED MAPPING challenges and allowed_signers keys for census-ack/*.json. |
| NYT-07 | Euclid DR1 Observational Confirmation | LOCKED — AWAITING EXTERNAL DATA | Pre-registered predictions are sealed awaiting Euclid DR1 release and human-signed resolution; none are [E-PROSP] confirmed yet. |
| NYT-08 | 302-Module Physical-Ontology Mapping Completion | IN PROGRESS (2026-12-12 RULING) | Waves 1–4 mapping across all 302 modules remain to be executed and validated in M2–M3. |
| NYT-09 | Formalization Bounty Payment & Escrow Terms | OWNER DECISION PENDING | Funding, escrow, and legal payout rules to be specified by R.W. Yett prior to enabling /bounties (Build-Next). |

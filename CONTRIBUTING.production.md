# Contributing & External Verification Guide — RES NOVA

RES NOVA enforces strict machine-checked epistemic hygiene across all `302` gated Lean 4 modules, claim manifests, locked predictions, and kill registries. Every pull request is evaluated by automated CI gates before merge.

---

## 1. Local Environment & Offline Audit Setup

1. **Install Toolchain:** Install `elan` and ensure `lean --version` matches [`lean-toolchain`](lean-toolchain) verbatim. Do not run `lake update` in routine PRs (`lake-manifest.json` must remain unchanged).
2. **Build Gated Modules & Auditor:**
   ```bash
   lake build ResNova.Gated resnova-audit
   ```
3. **Verify Dead-Gate Canaries:** Confirm your local environment rejects planted defects:
   ```bash
   python3 scripts/run_canary_suite.py
   ```
4. **Run Full Environment Walk & Ontology Validation:**
   ```bash
   lake exe resnova-audit ResNova.Gated \
     --out-census build/census.json \
     --out-decls build/declarations.json \
     --out-deps build/deps.json
   python3 scripts/validate_ontology.py --claims claims/ --decls build/declarations.json --kills KILL_REGISTRY.json
   ```

---

## 2. Requirements for New Claims (`claims/**/*.yaml`)

Every new formal or physical claim added to `claims/` must validate against [`claims/schema/claim.schema.json`](claims/schema/claim.schema.json):

1. **Immutable `claim_id` & Domain:** Assign a unique `claim_id` and valid `domain` enum. Once merged to `main`, a `claim_id` is never reused or deleted.
2. **Verified Lean 4 Declarations (`linked_declarations`):** Every referenced Lean constant must exist in `build/declarations.json`, pass with `0` `sorry` (`sorryAx` absent), and use only standard Lean axioms (`propext`, `Classical.choice`, `Quot.sound`) unless explicitly registered in `claims/axioms.yaml`.
3. **Physical-Ontology Classification (`2026-12-12` Ruling):**
   * Physics claims must populate all 4 `physical_mapping` fields: `referent_name`, `observable_symbol`, `units`, `domain_scope_boundary` (gravitational claims **must** explicitly confirm that General Relativity holds verbatim outside galaxies), and `measurement_catalog_or_instrument`.
   * Pure mathematical theorems without standalone physical referents must be marked `PURE-MATH`.
   * Definitions (`def`, `structure`, `abbrev`) and `rfl`-only unfoldings must be marked `DEFINITION-ONLY` and are excluded from `[P]` theorem totals.
4. **Pre-Registered Kill Criterion (`kill_criterion`):** Every empirical or physical claim must specify a concrete, falsifiable `condition` prior to merge.
5. **Retrodictive Parameter Disclosure:** Any `[E-RETRO]` benchmark against pre-existing data must declare `free_parameters_count` ($k \ge 0$).

---

## 3. Baseline Census Updates (`census.lock.json`)

CI rejects any PR where substantive `[P]` counts drop or `MAPPED` claims regress unless:
1. A signed acknowledgment record `census-ack/{{ACK_ID}}.json` is committed explaining the delta (`KILL_ERRATA`, `REFACTOR_DEDUPLICATION`, or `SCOPE_DOWNGRADE`), and
2. The commit updating `census.lock.json` is cryptographically signed by an authorized key in `.github/allowed_signers`.

---

## 4. Pre-Registering Predictions & Appending Resolutions

1. **Locking Before Data Release:** Serialize the prediction payload using RFC 8785 JSON Canonicalization (JCS), compute its `SHA-256` digest, stamp with OpenTimestamps (`ots stamp`), and upgrade the `.ots` file after Bitcoin block confirmation (`ots upgrade`) so the proof transitions from `PENDING CALENDAR ATTESTATION` to `BITCOIN-CONFIRMED`.
2. **Post-Data Adjudication:** Never edit a locked entry in `predictions/LOCKED_PREDICTIONS.json`. Append observational outcomes to `predictions/RESOLUTIONS.json` with the external dataset DOI, deterministic comparison script SHA-256, and owner signature.

---

## 5. External Referee Mapping Challenges & Soundness Reports

* **Challenging a Physical Mapping:** Open an issue using the `mapping-challenge` template citing the `claim_id`, `formal_symbol`, `observable_symbol`, and technical objection. Valid challenges attach the `⚠ DISPUTED MAPPING` overlay (`disputed: true`) until resolved (`{{DISPUTE_SLA_POLICY — OWNER SIGN-OFF PENDING: 14-day target SLA}}`).
* **Reporting a Soundness or Scope Defect:** Open a `soundness-bug` issue with a minimal Lean 4 counterexample or scope violation trace. Confirmed defects trigger immediate `QUARANTINED` status and a permanent tombstone entry in [`KILL_REGISTRY.json`](KILL_REGISTRY.json).

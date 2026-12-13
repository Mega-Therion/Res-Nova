> **Track:** `TRACK_I` | **Author:** Ryan W. Yett (`Mega-Therion`) | **ORCID:** `0009-0001-1303-7190`
> **Epistemic Fencing:** `[P]` Proved · `[D]` Derived · `[E]` Empirical · `[O]` Open · `[X]` Falsified

# Res-Nova

<p align="center">
  <img src="assets/readme_hero_banner.svg" alt="Res Nova — Geometrically Ordered Dynamics, Folio I">
</p>

<p align="center">
  <img src="assets/badges/badge_lean4_P.svg" alt="[P] Lean 4 — 0 sorry">
  <img src="assets/badges/badge_qumond_D.svg" alt="[D] QUMOND">
  <img src="assets/badges/badge_sparc175_E.svg" alt="[E] SPARC-175">
  <img src="assets/badges/badge_kms_O.svg" alt="[O] Horizon KMS">
  <img src="assets/badges/badge_retired_X.svg" alt="[X] Retired">
</p>

<p align="left">
  <a href="https://github.com/Mega-Therion/Res-Nova/actions/workflows/verify.yml"><img src="https://github.com/Mega-Therion/Res-Nova/actions/workflows/verify.yml/badge.svg" alt="Verify CI"></a>
  <a href="https://github.com/Mega-Therion/Res-Nova/actions/workflows/verify.yml"><img src="https://img.shields.io/badge/Lean%204-verified-6f42c1?style=flat-square&logo=lean&logoColor=white" alt="Lean 4 Verified"></a>
  <a href="https://doi.org/10.5281/zenodo.21539453"><img src="https://img.shields.io/badge/Zenodo-10.5281%2Fzenodo.21539453-024dad?style=flat-square&logo=doi&logoColor=white" alt="Zenodo concept DOI"></a>
  <a href="https://res-nova-atlas.vercel.app"><img src="https://img.shields.io/badge/Research%20Atlas-res--nova-0070f3?style=flat-square&logo=safari&logoColor=white" alt="Res Nova Atlas"></a>
  <a href="https://huggingface.co/datasets/ChyRho/res-nova"><img src="https://img.shields.io/badge/Hugging%20Face-ChyRho%2Fres--nova-FFD21E?style=flat-square&logo=huggingface&logoColor=black" alt="Hugging Face Dataset"></a>
  <a href="https://orcid.org/0009-0001-1303-7190"><img src="https://img.shields.io/badge/ORCID-0009--0001--1303--7190-A6CE39?style=flat-square&logo=orcid&logoColor=white" alt="ORCID"></a>
  <a href="https://www.linkedin.com/in/r-w-yett/"><img src="https://img.shields.io/badge/LinkedIn-R.W._Yett-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn"></a>
  <a href="https://x.com/_chyrho_"><img src="https://img.shields.io/badge/X-@__ChyRho__-000000?style=flat-square&logo=x&logoColor=white" alt="X"></a>
</p>

Technical manuscript, formal verification, and reproducibility package.

## For reviewers — start here

A shorter map, including what the two `06_` directories are, is [`docs/WHERE_TO_START.md`](docs/WHERE_TO_START.md).

| | |
| :--- | :--- |
| [`FRONT.md`](FRONT.md) | The four blocks: imported Standard Model, general relativity in the high-acceleration regime, the galaxy law as an axiom, and the null-seam yield. Closed channels are listed there. The dated claim ledger remains [`CURRENT_STATE_READ_THIS_FIRST.md`](CURRENT_STATE_READ_THIS_FIRST.md). |
| [`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md) | Governing scope ruling (R.W. Yett, 2026-11-21): `μ_std` with measured `a₀` is the galaxy law scored on galaxies; Cassini `Q₂` is not a gate on `μ_std`, `a₀`, or SPARC (Erratum `E-16`). |
| [`RESULTS.md`](RESULTS.md) | The core numbers. `./reproduce_core_results.sh` regenerates them and the other headline files from the official SPARC data and checks them against the commit: five files byte for byte, and three optimizer or bootstrap outputs to a stated tolerance (a₀ 10⁻¹², two fit outputs 10⁻⁸). It runs offline from a verified copy of the data. |
| [`CHECKS.md`](CHECKS.md) | Every outside reproduction or critique, confirming or breaking. |
| [`CURRENT_STATE_READ_THIS_FIRST.md`](CURRENT_STATE_READ_THIS_FIRST.md) | The current status of every physics claim. Its verification date is enforced by CI against the newest physics change. |
| [`PEER_REVIEW_READINESS.md`](PEER_REVIEW_READINESS.md) | The twelve research targets, each scored and decomposed. |
| [`docs/EPISTEMIC_TIER_LEGEND.md`](docs/EPISTEMIC_TIER_LEGEND.md) | The canonical claim tags. Where any other legend disagrees, this one wins. |
| [`FOR_REFEREES.md`](FOR_REFEREES.md) | Referee-facing notes. |
| [`05_lean_formalization/verify_all_proofs.sh`](05_lean_formalization/verify_all_proofs.sh) | The Lean 4 gate. 98/98 targets passing in CI (`lean-gate`, 2026-11-21): no `sorry`, standard axioms only. |
| [`assurance/claims.json`](assurance/claims.json) | The machine-readable claim registry, gated in CI. |
| [`research-hub/`](research-hub/) | Source for the Research Atlas web app, merged here 2026-10-03 from the former `res-nova-research-hub` repository. |

## Where this stands

The theory starts in Geometrically Ordered Dynamics and Information Tension: a constitutional Stiefel subspace, and a balanced trit carried by holonomy. Res-Nova keeps the downstream galactic record of that geometry. Around one measured scale the turnover is \(\mu(x)=x/\sqrt{1+x^2}\). That function is the record. It is not the source, and writing its integral as a kinetic density does not derive it. The horizon formula does not track the galaxies, so it is not where the scale comes from. The dual-channel force law leaves a shove the planets do not have, so it is not a solar-system law. A screen that would make one formula hold up close is not in either action. Those are limits on the galactic record. They are not the identity of the theory.

## What this repository is — and is not

Res-Nova is the only public home of claims about the physical world. Notes in Chyren stay in the workshop until they name a catalog, a measurement, or a physical model and are promoted here. Nova-Conscientia may borrow a formula as code. That borrowing is not a result of this repository. See [`docs/REPO_PROMOTION.md`](docs/REPO_PROMOTION.md).

Res-Nova is a research program in modified gravity tested in the open:
- It tests a MOND-type galactic interpolating law (`μ_std`) and its covariant completion (Skordis–Złośnik AeST) against real catalogs. These are SPARC (175 galaxies / 3,391 points for the `a₀` extraction; 171 galaxies / 3,375 points for the matched parameter ledger), the RC100 and MUSE-DARK III high-redshift samples, X-COP galaxy clusters (12 clusters), and Planck 2018 `plik_lite` + DESI DR2 BAO cosmology. In the high-acceleration regime (local, solar-system, and intra-galactic interior), ordinary Newtonian gravity and GR hold (`OUTSIDE_GALAXIES.md`, [`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md)); the Cassini external-field quadrupole is a solar-system measurement and is not a gate on `μ_std`, `a₀`, or SPARC.
- It records what the data reject as well as what survives.
- It machine-checks the mathematics in Lean 4.

**What is proved.** `[P]` means that the encoded mathematical proposition is machine-checked from its stated definitions and assumptions. The tag alone does not complete a physical claim. Under R14 (`RULINGS.md`), every proof and claimed result must have a record in the physical-ontology proof ledger. A physics mapping identifies the actual system and referent, operational meaning, dimensions and units, regime and boundary/initial conditions, governing laws or constitutive relations, the derivation to the claimed consequence, and an observable test or falsifier. Until that bridge is complete, the associated physical conclusion remains `[O]` or `[C]` as appropriate; it is not promoted by a Lean proof. Results with no intended physical referent are recorded explicitly as `PURE-MATH` and cannot be used as physical evidence. See [`PHYSICAL_ONTOLOGY_MAPPING_2026-12-12.md`](PHYSICAL_ONTOLOGY_MAPPING_2026-12-12.md) and [`PHYSICAL_ONTOLOGY_PROOF_LEDGER_2026-12-12.csv`](PHYSICAL_ONTOLOGY_PROOF_LEDGER_2026-12-12.csv).

**What was killed.** Each `[X]` is kept with its date:
- μ = x/(1+x), which leaves a constant anomalous acceleration `≈ a₀` when extended into the solar system (2026-09-12, retired);
- the 20-point high-z table, with its void results (2026-09-27);
- lepton and quark mass "predictions". The Lean modules fit measured masses; they do not predict them. The ledger was corrected and status notices were added to the legacy manuscripts on 2026-10-03. `ARS_MAGNA_THE_LAW_OF_GOD` now lives in `archive/legacy_root/`. The Navier–Stokes notes live in the same directory. `05_lean_formalization/NavierStokesScope.lean` is an alignment-threshold lemma, not a regularity proof;
- on 2026-11-21, the agent-written joint `Cassini × SPARC` gate (and solar-system screening chase for `μ_std`) was withdrawn ([`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md), Erratum `E-16`).

**What is open.** Each `[O]`:
- AeST branch selection (D7). A proposed no-go from an exploratory non-linear solver is **not adopted**.
- The 2π in the a₀ ≈ cH₀/2π anchor, which is declared, not proved.
- a₀(z), where the real high-z data are inconclusive.
- Cluster outskirts & non-linear structure formation (D5/D10): unscreened hydrostatic AeST dust overshoots X-COP at `R_200` `[X]`; the two-domain `R_500`-core truncation leaves four residual clusters (`A2029`, `A2319`, `A3266`, `ZwCl1215`) `[D]`.

**What this is not.** It is not a claim to have overturned general relativity or ΛCDM. It is not parameter-free: it declares two irreducible inputs, the a₀ scale and the choice of interpolating function.

**How it polices itself.** CI fails on:
- an inconsistent claim registry;
- a retired construction reappearing on a live surface;
- a stale current-state file;
- a Lean target with a `sorry` or a non-standard axiom;
- a formal module cited by a manuscript with no stated physical meaning, or two modules claiming the same one.

Corrections are recorded with dates, never applied silently. Example: on 2026-10-03 a copy-paste defect was found in [`docs/grounding_ledger.yaml`](docs/grounding_ledger.yaml), where 59 modules shared one physical denotation. It was repaired from git history, and a check now fails the build if it recurs.

## How this was built

R.W. Yett directs the research. Much of the code and prose was written with AI coding assistants; those commits carry `Co-Authored-By` trailers. Claims rest on the scripts, data and Lean builds in this repository, not on model judgments. Some older documents are AI-generated self-assessments (a build "certificate", a manuscript verification report, a notation and peer-review report); they are kept under `archive/legacy_root/` as records of the process and are not evidence.

## AI Safety & Scalable Oversight Utility

Res-Nova is a live demonstration of *falsifiable, machine-checkable scientific claims*. Every quantitative result in the manuscript is registered in a structured claim registry (`scripts/validate_claim_registry.py`) and gated by a Lean 4 proof target inventory (`05_lean_formalization/`). The CI pipeline runs daily and on every push, executing:

- **Claim consistency checks** — automated detection of internal contradictions across the claim registry
- **Lean 4 formal gate** — `05_lean_formalization/verify_all_proofs.sh` builds every target and fails on any compiler-reported `sorry` or non-standard axiom; `lake build` alone is not the gate
- **MVPC-X conformance judgment** — an independent claim-consumer replays the rendered claim bundle against a formal judge, catching evaluator-gaming and vacuous proofs

This architecture is directly applicable to **scalable oversight** and **interpretability auditing**: the same claim-registry and formal-gate pattern can bound the behavior of AI systems whose outputs make mathematical or logical assertions. The reproducibility package (Zenodo DOI `10.5281/zenodo.21539453`) provides a self-contained, citable artifact for replication.

## Citation

**Canonical citation** — cite the concept DOI when you mean the work. It always
resolves to the newest version.

> Yett, R. W. (2026). *Res Nova: Geometrically Ordered Dynamics and Information
> Tension.* Zenodo. https://doi.org/10.5281/zenodo.21539453

| | |
| :--- | :--- |
| Author | R.W. Yett |
| ORCID | [0009-0001-1303-7190](https://orcid.org/0009-0001-1303-7190) |
| Repository | [Mega-Therion/Res-Nova](https://github.com/Mega-Therion/Res-Nova) |
| Concept DOI (always latest) | [10.5281/zenodo.21539453](https://doi.org/10.5281/zenodo.21539453) |
| Current version DOI | [10.5281/zenodo.23130663](https://doi.org/10.5281/zenodo.23130663) |
| Current repository tag | `v1.9.0` |

### Version history

Zenodo mints a separate DOI for each published version and links the lineage.
Earlier DOIs remain valid and resolvable; they are the historical record, not
errors. The version family under concept `10.5281/zenodo.21539453` is:

| Version DOI | Version | Date |
| :--- | :--- | :--- |
| [23130663](https://doi.org/10.5281/zenodo.23130663) | current | 2026-10-04 |
| [22079177](https://doi.org/10.5281/zenodo.22079177) | superseded | 2026-08-24 |
| [21660856](https://doi.org/10.5281/zenodo.21660856) | 5.0.0 | 2026-07-28 |
| [21623111](https://doi.org/10.5281/zenodo.21623111) | 4.0.0 | 2026-07-27 |
| [21583646](https://doi.org/10.5281/zenodo.21583646) | earlier | — |
| [21544746](https://doi.org/10.5281/zenodo.21544746) | earlier | — |
| [21539454](https://doi.org/10.5281/zenodo.21539454) | earlier | — |

### Release archives

The GitHub release archives are a **separate** lineage from the manuscript. They
record the state of this repository at a tag, not the text of the paper:

| | |
| :--- | :--- |
| Release concept DOI | [10.5281/zenodo.21969120](https://doi.org/10.5281/zenodo.21969120) |
| Latest archived release | [10.5281/zenodo.23444890](https://doi.org/10.5281/zenodo.23444890) (`v1.7.0`) |

The repository is currently at `v1.9.0`, so the newest tags are not yet archived.
Do not cite a release archive when you mean the paper.

The authoritative list of every DOI in this project is
[`docs/publication_registry.yaml`](docs/publication_registry.yaml), generated
from DataCite and enforced by
[`scripts/audit_publication_metadata.py`](scripts/audit_publication_metadata.py).

![Res-Nova Evidence Atlas Lifecycle](visualizer/evidence-atlas-lifecycle.svg)

## Overview

Res-Nova houses the foundational physics manuscript on Geometrically Ordered Dynamics and Information Tension, accompanied by an explicit claim-evidence ledger, formal Lean inventories, cosmological and galactic sector analyses, and reproducibility harnesses.

## System Role & Boundaries

- **Technical Manuscript & Scientific Corpus**: Primary source repository for theory exposition, derivations, and observational comparisons.
- **Evidence Ledger**: Explicitly documents assumptions, derivation paths, and falsifiability criteria. A claim's presence in the ledger records auditability—it does not substitute for empirical consensus.
- **RYTT Boundary (Issue #48)**: Selected manuscript passages are supplied to RYTT strictly as benchmark corpora. Res-Nova does not fork or embed the RYTT compiler.
- **Auditor Boundary (Issue #50)**: Produces `evidence/v1/claim-ledger.json` for independent verification by MVPC-X. Res-Nova does not maintain the verification engine.

## Active Workstreams

- **Issue #50**: Evidence Atlas v1 — machine-readable versioned claim registry with commit-pinned provenance and fail-closed reproducibility gates (`evidence/v1/claim-ledger.json`).
- **Issue #48**: Supply Res-Nova manuscript text as RYTT benchmark fixtures only.

## Acceleration Scale

The working value is the μ_std (x/√(1+x²)) extraction over all 175 SPARC galaxies / 3391 points,
with per-galaxy Υ_disk, Υ_bulge and distance-factor nuisance priors and a bootstrap over galaxies
(`02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json`, treatment T1):

`a0 = 1.1607 \times 10^{-10}\,\mathrm{m\,s^{-2}}`, bootstrap 68% `[1.059, 1.232] \times 10^{-10}`, 95% `[0.972, 1.295] \times 10^{-10}`

The 78 galaxies whose distances do not assume H0 (treatment T3) give `1.1631 \times 10^{-10}`.

**SUPERSEDED 2026-09-17 (do not quote as current):** `a0 = (1.116 \pm 0.128_{stat} \pm 0.097_{syst}) \times 10^{-10}`, a 171-galaxy pre-audit fit under `tau(g) = 1/2 + sqrt(1/4 + a0/g)`, which is the inverse of the retired simple μ, μ_dual = x/(1+x) (`02_galaxy_dynamics/A0_MEASUREMENT.json`, kept for provenance).

`a0` is an **empirical acceleration scale**. It is numerically close to `cH0/2pi`;
that closeness is an observation, **not** a derivation, and must not be quoted as one.

Under the same μ_std, the tier-0 median reduced χ² is 11.08 for that horizon anchor
and 9.93 for the literature value 1.2×10⁻¹⁰ m s⁻²
(`02_galaxy_dynamics/PARAMETER_LEDGER.json`, 3375 points). The horizon anchor fits
worse. At tier 1, with 374 shared nuisances free, the medians are 3.36 and 3.41
(`02_galaxy_dynamics/SPARC_TIER1_ANCHOR_COMPARISON.md`). The anchor is not
distinguished once those nuisances are free, and it is not ruled out.
The fixed point in that comparison is the galaxy scale. \(cH(z)\) is the
quantity that moves with expansion (`04_cosmology/GALAXY_ANCHOR_HORIZON.md`). Lean checks the algebra of what was encoded. It does not decide this
comparison. The cosmology tests so far are consistent, tied, or inconclusive.
None is a confirmed new prediction.

**SUPERSEDED** (do not quote as current): the earlier 176-parameter in-sample
headline `chi^2/N_g = 2.92` with `a0 = (9.433 \pm 0.050) \times 10^{-11}`. That error
bar treated 3391 radial points as independent, and the old 5-fold CV leaked a
single global `a0` into every test fold.

## Epistemic Standards

Claim tags follow [`docs/EPISTEMIC_TIER_LEGEND.md`](docs/EPISTEMIC_TIER_LEGEND.md), the canonical legend:

| tag | meaning |
| :-- | :-- |
| `[P]` | **Proved**: the encoded theorem is checked by Lean, with no `sorry` and only approved axioms. A physical use must separately satisfy R14 and have a complete ontology/observable mapping. |
| `[D]` | **Derived** here by an explicit, checkable argument (not machine-checked). |
| `[E]` | **Empirical**: a measurement or comparison against a named dataset. |
| `[C]` | **Cited** from the published literature (DOI given). |
| `[conj]` | **Conjectured**: believed, not derived. |
| `[A]` | **Axiom**: assumed, with the reason stated. |
| `[O]` | **Open**: no result either way; what is missing is stated. |
| `[X]` | **Killed**: falsified, retracted or superseded, with date and reason. |

`[D*]`, `[P/O]` and `[arith]` are defined in the legend. A compound `[P/O]` must always say which part is which.

The machine-readable claim registry (`assurance/claims.json`) records each claim's state:
- **`derived`**: Supported by explicit mathematical derivation and checked assumptions.
- **`empirically_supported`**: Correlated with identified observational datasets (e.g. SPARC, JWST) within defined scope.
- **`conditional`**: Dependent on unresolved model choices or theoretical assumptions.
- **`proposal` / `open`**: Active hypotheses, open problems, or pending calculations.
- **`refuted`**: Preserved contradiction records; never silently discarded.

## Verification & Reproducibility

```bash
# Run local quality and claim gate
bash scripts/local_gate.sh

# Validate claim registry consistency
python scripts/validate_claim_registry.py
python scripts/check_claim_consistency.py
```

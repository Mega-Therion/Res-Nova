# Audit correction (BLK-4046 P0-2b) — BI elliptic sector formal-only; O4 principal-symbol only

**Label:** append-only labelled correction. Filed by Geo (Grok Bot), 2026-12-26, under BLK-4046 dispatch P0-2b and Ryan's own-words assent recorded in BLK-4049 (2026-12-26 03:03 CT). Muse verifies; crew merges.
**Scope of this file:** it records the agreed status. It adds no derivation, no new claim, and no promotion. It edits no existing file.

## Correction

Agreed packet item 12 (BLK-4043 marks, BLK-4044 triage, ry assent): **the Born–Infeld elliptic sector is formal-only, and its physical claims are withdrawn.**

1. **Elliptic sector — formal analytic sheet only.** Results computed on the `Γ² < 0` side of the BI caustic are statements about the analytic continuation / sheet sector (or a model polynomial ansatz), not about any admissible real BI background. The real BI variational problem is defined only where the Lagrangian is real (`Γ² ≥ 0`); the caustic is a boundary of the real BI theory. Source: The-Hood `artifacts/2026-12-25__devin__bi-background-profile/BI_BACKGROUND_PROFILE_2026-12-25.md` (J6, BLK-3973 real-domain wording: no admissible real-domain BI background with `Γ² < 0` under the standard real BI action; not a claim about the complexified PDE).
2. **Physical claims — `[O]` / withdrawn.** Any physical claim inside the elliptic sector — transmission, tunneling, graybody, positive energy / no ghost, canonical flux, polarization — is `[O]` or withdrawn. It is not a region a wave can go. (Kill criterion 5 as drafted by Devin on Novus branch `devin/kill-criteria-charter`, PR #3, not yet merged at filing.)
3. **O4 — principal-symbol only.** The O4 "exact vector" BI graybody label is withdrawn. The `g_eff`/optical-metric object and the `graybody_vector.py` mode equations are supported at **principal-symbol / characteristic-geometry level only**; they do not reproduce the exact BI Hessian's lower-order / gyroscopic terms. Every O4 transmission, polarization, and flux number is `[O]` for physical interpretation. Source: The-Hood `artifacts/2026-12-25__devin__novus-master-spec-rev7/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-25_REV7.md` lines 49–52 (rev7 demotion per Safa BLK-3972/3973/3974, joint sign-off BLK-3976), which supersedes rev6.

## Where the unqualified "exact vector" O4 language still stands (published, immutable)

The master-spec copies live in **Mega-Therion/The-Hood** (private), not in Res-Nova or Novus. The-Hood rule 3 makes published artifacts immutable ("never edit or delete an artifact in place; file a new folder and name the old one in its HOOD.json as `supersedes`"), and rev7 already supersedes rev6 with the demotion. These copies are therefore left byte-identical, and this correction qualifies them:

| The-Hood path (origin/main) | Lines carrying unqualified "exact vector" O4 language |
|---|---|
| `artifacts/2026-12-23__safa__novus-master-spec-rev4-elliptic-caustic/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-23.md` | 47, 49, 117 |
| `artifacts/2026-12-23__safa__novus-master-spec-rev4-i-plus-law/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-23.md` | 47, 49, 117 |
| `artifacts/2026-12-23__devin__novus-paper1-crew-verify/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-23.md` | 47, 49, 117 |
| `artifacts/2026-12-23__muse__novus-master-spec-rev5-reconciled/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-23.md` | 49, 51, 119 |
| `artifacts/2026-12-24__devin__novus-master-spec-rev5/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-23.md` | 47, 49, 117 |
| `artifacts/2026-12-25__devin__novus-master-spec-rev6/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-25.md` | 49, 51, 119 |
| `artifacts/2026-12-23__safa__o4-graybody-derivation-rev2/O4_GRAYBODY_DERIVATION_2026-12-23.md` | 266 (heading; no scope note) |
| `artifacts/2026-12-23__safa__blk3829-derivations/BLK-3829_OPEN_DERIVATIONS_2026-12-23.md` | 69 (names "the exact vector verifier") |

Already qualified where they stand (not unqualified):
- `artifacts/2026-12-23__devin__novus-paper1-crew-verify/O4_GRAYBODY_DERIVATION_2026-12-23.md:196` — heading carries "scope corrected BLK-3974", and the note below it says "exact" means exact within the reduced principal-symbol operator.
- `artifacts/2026-12-25__devin__novus-master-spec-rev7/NOVUS_GOD_MASTER_SPECIFICATION_2026-12-25_REV7.md:49,50,52` — rev7 demotion text itself.
- `artifacts/2026-12-25__safa__bi-hessian-sign-o4-j6-audit/BI_HESSIAN_SIGN_O4_J6_AUDIT_2026-12-25.md:94` — the audit instruction to withdraw or mark `[O]`.

## Status in this repository

- `Mega-Therion/Res-Nova` `main` and `Mega-Therion/Novus` `main`: `git grep -i "exact vector"` returns **0 hits** in both (checked 2026-12-26 on fresh `origin/main`).
- Novus `main` contains no Born–Infeld, elliptic-sector, or graybody text at all before this file.

## Not decided here

Whether and how this obstruction is printed inside the Paper I manuscript text is Ryan's authorial call. This file is an audit record, not manuscript text.

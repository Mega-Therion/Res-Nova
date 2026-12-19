# Receipt — Res Nova unified monograph draft

**Date:** 2026-12-19
**Workspace written:** `/tmp/grok-res-nova-monograph` only.
**Source tree (read-only):** `/home/mega/Chyren/res-nova`
**Not done:** no `git commit`, no `git push`, no secret read, no environment-token print, no file created or edited under `/home/mega/Chyren/res-nova` or anywhere else outside this workspace. No Lean build, no SPARC refit, no cosmology script re-run, no checker re-run. A green gate is not claimed.

## Commands run

All commands were read-only Python over the source tree. Exit codes are the process exit codes.

1. Inventory count (top-level Lean files, a first adjacent-module parse that under-counted commented lines, receipt target lines, a first `verify_all_proofs.sh` target count, grounding-ledger tier regex, `git rev-parse HEAD`, `git status --porcelain`).

   Exit code: **0**

   Printed: `top_level_lean 370`; `adjacent_listed 39` (parser bug: it required the line to end in `.lean`, so commented entries were dropped; superseded by command 2); `receipt_targets_verified_field 391`; `receipt_target_lines 391`; `receipt_unique 391`; `verify_TARGETS 391 unique 375`; `grounding_modules 230`; tiers `ARITH 182`, `STRUCT 48`; `HEAD 0 8283081740cd6dff6217d8c835c76ea245ebc2c0`; `status_porcelain_count 0`; `status_exit 0`.

2. Recount of adjacent-module tokens, lakefile backtick roots in the first `roots := #[...]` block, duplicate `TARGETS` names, manuscript digit occurrences, disk-versus-receipt set difference, and `git log -1`.

   Exit code: **0**

   Printed: adjacent `223` entries, `217` unique, 6 repeated names; lakefile first-block backticks `126` (the non-greedy regex stops at the first `]`, so this is not a full root census); verify items `391` with `375` unique and 16 names doubled; `disk_not_in_receipt 1` (`lakefile.lean` only, once `lakefile.lean` is excluded from the module set the extra set is empty — command 3); `receipt_not_on_disk 22` before subdirectory resolution; log subject `K(Q): early-era instability adjudicated — survives two-species + radiation`; commit time `2026-12-19 12:39:00 -0600`; `log_exit 0`.

3. List of the 22 receipt targets absent as top-level `*.lean` files.

   Exit code: **0**

   All 22 names are under `05_lean_formalization/ChyrenLogic/`.

4. Existence check of those 22 paths, plus a header scan of `04_cosmology/kq_aest_background_fit.py`.

   Exit code: **0**

   Printed: `exist 22 / 22`. The script header names the compressed likelihood CHW Planck distance priors + DESI DR2 BAO + Pantheon+, fixed background `(h, omega_m, omega_b) = (0.68021, 0.30676, 0.0224513)` from the \(\ln 2\) O3 file, and states that the perturbation sector is not evaluated there.

`git status` and `git log` / `git rev-parse` were read-only. No commit, push, or write was issued to the source repository.

## Files read

Read in full, or through the end of the returned range when the file ended inside the requested window:

- `docs/EPISTEMIC_TIER_LEGEND.md`
- `docs/T8_9_HH_CUBIC_STRUCTURE.md`
- `docs/T8_8_LIVE_QUADRATIC_BRACKETS.md`
- `docs/T7_6_LIVE_QUADRATIC_HAMILTONIAN.md`
- `docs/H3_BRIDGE001D_DIRAC_SLICE.md`
- `docs/NOTATION_COLLISION_LEDGER.md`
- `docs/COUNTS.md` (census dated 2026-09-29; used only with that date)
- `docs/audits/R14_GOVERNING_DOC_RECONCILIATION_2026-12-13.md`
- `docs/grounding_ledger.yaml` (header plus a full-file tier count; individual `denotes` bodies were not all read)
- `publication/notation_table.tex`
- `FRONT.md`
- `MONOGRAPH_NAMED_OPENS_2026-12-17.md` (111 lines, entire file in the read)
- `README.md` (through the epistemic-standard and verification section, about line 234)
- `RULINGS.md` from the R12 heading through R14 (not the earlier rulings)
- `CURRENT_STATE_READ_THIS_FIRST.md` from the “Why this file exists” section (line 774) through the 2026-09-16 audit-cycle block, plus targeted greps of later dated entries (Q^4 Gate 1, X-COP Gate 2, dispersion rows). The file is larger than one read; undated middle spans were not line-read.
- `res_nova_manuscript.tex`: preamble and abstract through the dual-channel opening; covariant-completion and retired-action opening; cosmology live sector and the Lean-section opening; the \(a_0\) measurement section; open-item lines located by search (O5 X-COP, O6 Lean count). Not every section.
- `OPEN_PROBLEMS_AND_TESTS.md` through the start of the D5 nonlinear-structure section (line 200). Later open items in that file were not line-read.
- `COMMON_ACTION_SPEC_2026-12-17.md` through the start of the stability section (line 100).
- `TARGET_D6_RELATIVISTIC_STABILITY.md` through the ghost-free heading (the live banner and the 2026-09-27 closure). The body below the banner analyzes retired \(F_{\mathrm{dual}}\) and was not used as live physics.
- `TARGET_D8_TENSOR_SPEED.md` by search hits only (the file is 119 lines; a later offset read was past EOF).
- `02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json` through the T3 block (line 70).
- `audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md` through the acoustic-peak table (line 80). The \(P(k)\) ratio table was not read past its header.
- `04_cosmology/KQ_FLRW_DISPERSION_2026-12-19.md` (entire returned file)
- `04_cosmology/KQ_FLRW_EARLY_TWOSPECIES_2026-12-19.md` (entire returned file)
- `04_cosmology/KQ_CANDIDATE_SPEC_2026-12-19.md` (entire returned file)
- `04_cosmology/KQ_K2_INTERVAL_V2_2026-12-19.md` (entire returned file)
- `04_cosmology/KQ_WINDOW_REFINE_2026-12-19.md` first 40 lines
- `04_cosmology/kq_aest_background_fit.py` header lines selected by the scan in command 4
- `05_lean_formalization/LEAN_RECEIPT.txt` header (toolchain, Mathlib pin, `targets-verified: 391`, first target names) plus a full target-line count
- `05_lean_formalization/ADJACENT_MODULES.txt` first 200 lines, plus the token count in command 2
- `05_lean_formalization/lakefile.lean` opening (package, Mathlib pin, start of `roots`) via the recount script
- `manuscripts/2026-12-19-two-input-monograph/two_input_monograph.tex` through the start of the stellar-integral derivation (line 120)
- `manuscripts/2026-12-19-twopi-winding/twopi_winding_note.tex` through the S1–S3 finding (line 80)
- `manuscripts/EQUATION_TO_EVIDENCE_LEDGER.md` through the 2026-12-09 refresh heading (line 40)

Directory listings (not file bodies): repository root, `docs/`, `manuscripts/`, `publication/`, and this workspace.

Searches that returned no galaxy result: `NGC 4550`, `NGC4550`, `counter-rotat`, `counter rotating`, including `data/sparc` and `book/`. Search for `docs/T8_10_H3P2_GAUGE_FIXED_HAMILTONIAN.md` and for `T8_10` / `H3-P2` filenames: the H3-P2 phrase occurs inside `docs/T8_9_HH_CUBIC_STRUCTURE.md` as future work. No T8.10 note is in `docs/`.

A typesetter skill file outside the repository was opened and not used as a source of numbers.

## Files created

- `/tmp/grok-res-nova-monograph/RES_NOVA_UNIFIED_MONOGRAPH.md`
- `/tmp/grok-res-nova-monograph/RECEIPT.md` (this file)

Pre-existing workspace entries (`err.log`, `out.jsonl`, `prompt.txt`, `res-nova`) were not modified.

## Unresolved caveats

- `docs/T8_10_H3P2_GAUGE_FIXED_HAMILTONIAN.md` is absent. H3-P2 is the next Dirac step named in T8.9, not a completed note. The monograph does not invent its result.
- No NGC 4550 counter-rotating-disk bound is in the tree. None is stated.
- The manuscript’s Lean paragraph still says 388 targets and `targets-verified: 388`. The receipt file says 391, and the target lines count to 391. `verify_all_proofs.sh` lists 391 entries of which 16 bare names appear twice (375 unique strings). Those duplicates are the `ChyrenLogic/` modules also named without the directory. `ADJACENT_MODULES.txt` has 6 repeated names. `docs/COUNTS.md` still says 30 and 65. None of these were “corrected” in the source tree.
- `docs/NOTATION_COLLISION_LEDGER.md` says 70% of theorems are `ARITH`. The grounding file’s module field, counted here, is 182 `ARITH` and 48 `STRUCT` out of 230 entries (0.791). Different denominators. Left as a conflict.
- `A0_DISTANCE_CORRECTED_2026-09-16.json` is the canon card (`1.1606685226039266e-10`, 175 / 3391) and its header still has `legacy_buggy_fd: true`. The 2026-12-03 current-state diagnostic quotes `1.1807e-10` on a different harness and says the canon card is unchanged. Neither harness was re-run.
- The \(Q^4\) Planck `plik_lite` + DESI DR2 numbers (\(\Delta\chi^2 = +1.82\) and \(+1.98\)) and the \(K(Q)\) profiled background \(\Delta\chi^2\) (about \(-3.3\) to \(-1.0\) on the compressed CHW+DESI+Pantheon+ likelihood) are different tests. The fixed-\(\ln 2\) surface is \(\Delta\chi^2 \ge +6.2\). \(\Omega_\Lambda=\ln 2\) stays `[O]`.
- The tip commit’s early-time instability survives two-species radiation in linear theory (`g = +25.45` per e-fold at the recorded window; \(\ln\mathrm{-amp}\approx 59.8\)). The source tags the physical reading `[O]`. It was not upgraded to a kill or a survival of the late-time fit.
- X-COP unscreened hydrostatic AeST at \(R_{200}\) stays `[X]`. High-\(z\) \(a_0(z)\) stays `[O]`.
- Checker exit codes printed inside T7.6 / T8.8 / T8.9 / the K(Q) notes are those notes’ own claims. They were not reproduced in this session.
- Long files were read in the ranges listed above. A sentence that lives only in an unread span is not in the monograph.

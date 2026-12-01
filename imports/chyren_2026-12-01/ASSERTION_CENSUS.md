# ASSERTION CENSUS - first run (2026-12-01)

Tool: scripts/check_assertion_census.py. It distinguishes three failure modes.
CIRCULAR means an axiom assumes an OPEN problem. Citing a PROVED theorem as an axiom
(modularity, Kolyvagin, Gross-Zagier, Mazur, Serrin) is normal formalization practice and is
scored SCAFFOLD, not circular. My first version conflated the two; this is the corrected one.

## Result: 358 files scanned
CLEAN 331, CIRCULAR 13, HOLLOW 2, SCAFFOLD 12.

Canon 05_lean_formalization: zero circular files. The gated kernel is clean of this pattern.
Every finding sits in the quarantine.

## The circular set
- RiemannHypothesis_CorrespondenceSketch.lean: axiom `riemann_hypothesis_ASSUMED`
- P_vs_NP_CorrespondenceSketch.lean: axiom `p_neq_np_ASSUMED`
- RiemannHypothesis_Complete.lean: assumes the open result among six axioms
- P_vs_NP_Complete.lean, Hodge_Complete.lean, BSD_Complete.lean: same pattern
- StiefelSpectralGap.lean: axiom `yang_mills_gap_equals_stiefel_gap`
- YettParadigm.lean: axioms `navier_stokes_smoothness`, `riemann_zeta_zeros`, `hodge_cycles_algebraic`

## The finding that matters most
YettParadigm.lean sits in 04_Publications_and_Outreach/ZENODO_UPLOAD_FILES and assumes three open
problems as axioms. Staging that for a Zenodo version would publish three Millennium problems as
proved, in a file that says so only in an axiom name.

Credit where due: two files literally name their axiom `_ASSUMED`. The author knew. The file names
(`Complete`) then contradicted the contents, and the file name is what a reader sees first.

## Rule going forward
1. An axiom assuming an open problem is CIRCULAR regardless of how many lemmas follow.
2. A file may not be named Complete, Final, Proven or Solution while carrying axioms or sorry.
3. Anything in a publication staging directory is held to both rules before any Zenodo version.
4. Proved theorems may be axiomatized, and must be named as such in the file header.

## Next
Wire this into CI as report-only (--fail-on-circular off), then flip it on once the Zenodo staging
directory is cleaned. Do not publish from that directory until then.

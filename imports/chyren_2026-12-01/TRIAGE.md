# TRIAGE - imported Chyren Lean and papers (2026-12-01)

Adjudication performed by Vesper on the quarantine at imports/chyren_2026-12-01/.
240 Lean modules and 426 papers were examined for whether they constitute proofs.

## KILLED: the six "Complete" files
ars_magna_2026-07-10/framework_solutions/lean/ contains six files named for Millennium problems.
Every one of them assumes its own result as an axiom:

- P_vs_NP_Complete.lean:230  `axiom p_neq_np : P ≠ NP`
- RiemannHypothesis_Complete.lean:181  `axiom riemann_hypothesis`
- BSD_Complete.lean, Hodge_Complete.lean, NavierStokes_Complete.lean, YangMills_Complete.lean: same pattern

Sorry counts: BSD 9, Hodge 10, NavierStokes 10, P_vs_NP 12, RH 9, YangMills 8. Axiom counts: 3 to 10 each.

Verdict: [X] as proofs. A file that axiomatizes the theorem it claims to prove is circular, regardless of
how many lemmas follow. They remain usable as CONDITIONAL derivations ("if RH, then ..."), which is a
legitimate genre, but the file names and the "Complete" suffix must not survive. Do not cite these as results.

## PROMOTED TO CANDIDATE: RH_P4_FORMALIZATION
- 40 modules, 701 theorems and lemmas
- 0 sorry, 0 axiom, 39 modules import Mathlib
- Real analytic number theory: Gamma non-vanishing, riemannXi differentiability, digamma bounds,
  Borel step majorants, disk majorants, strip estimates

This is the most serious formalization in the quarantine by a wide margin, and it is the opposite of the
ars_magna pattern: it builds toward a result instead of assuming it.

Verdict: [O] until compiled. It has no lakefile and no lean-toolchain, so it cannot be built as shipped.
Next step is a lakefile plus toolchain pin, then a full build. Only after a clean build does any module
promote to [D], and only after review does any theorem become [P].

## CONTEXT: sorry census
64 of the 240 imported modules contain sorry. The rest are either complete, trivial, or library glue.

## Gate state
Claim gate restored with the seedling rule and claim-bearing scope only:
- Chyren 3_research/tools/check_claim_gate.py @da901e5e2d
- res-extensa scripts/check_claim_gate.py @9099139197
[S] lines are skipped entirely; promotion [S] -> [P] is the only point the gate applies.

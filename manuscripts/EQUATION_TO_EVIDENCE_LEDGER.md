# Equation-to-evidence ledger — publication gate

**State:** Initial ledger assembled from the canonical current-state record (last verified there: 2026-10-21). Not an independent reproduction. Update with pinned commit, exact commands, logs, and reviewers before submission.

| Claim / object | Current status | Evidence recorded in repository | What this evidence establishes | Remaining gate |
|---|---|---|---|---|
| Standard interpolation \(\mu_{std}(x)=x/\sqrt{1+x^2}\) | [D] / formal core partly [P] | Lean theorem named `MuStdUniqueness.theorem_A_constitutive`; `MuStdFoundations`; current-state record | Formal result for the stated mathematical proposition under theorem assumptions | Verify theorem-to-manuscript correspondence and include assumptions |
| Primitive \(F_{std}(x)=\frac12[x\sqrt{1+x^2}-\operatorname{arsinh}x]\) with \(F' = x\mu_{std}\) | [D] | Analytic differentiation; convex-duality work note / associated tests | Variational primitive identity for the constitutive law | Include exact conventions, dimensions, and reproducible symbolic/numerical check |
| Convex conjugate / inverse mapping | [D] | Derived parametric expressions and floating-point spot checks reported in research notes | Mathematical duality identity on the specified monotone branch | Re-run tests and distinguish a scalar constitutive dual from a physical Hamiltonian |
| SPARC Tier 0, \(\mu_{std}\) | [C] | Current state reports MOND 9.93 vs G.O.D. 11.08; generated tables / parameter ledger | Current benchmark record favors MOND under this tier | Clean-environment reproduction; state metric, masks, exact commands, uncertainties |
| SPARC Tier 1, \(\mu_{std}\) | [C] | Current state reports MOND 3.36 vs G.O.D. 3.41; aggregate 6.09 vs 6.03 | Near tie in the reported aggregate | Reproduce; clarify aggregation and statistical significance; no superiority claim yet |
| Current parameter count | [C] | Current state: 374 = 171 disk M/L + 32 bulge M/L + 171 gas-distance factors | Recorded budget definition | Verify generated benchmark table uses this budget and state which parameters are active per tier |
| SPARC sample and NFW comparison | [C] | `RESULTS.md`: 171/175 galaxies, 3,375 points; NFW Tier 1 median 1.92 with 716 parameters vs 374 for each \(\mu_{std}\) row | NFW has lower reported Tier-1 median with 342 additional parameters; this is not a matched-complexity claim | Reproduce pipeline; report parameter budget and model-selection caveats |
| Spherical AeST scalar/total-law correspondence | [D] for derived mapping; branch choice [O] | `AEST_TOTAL_SCALAR_CORRESPONDENCE_2026-10-14.md`, 26 checks per current-state record | Parametric correspondence and static ghost conditions under stated assumptions | Resolve D7/D9 choice; do not conflate scalar-channel function and total acceleration law |
| D7/D9 normalization and action selection | [O] | Current-state record notes \(a_0\) vs \(\tilde a_0=(1+\lambda_s)a_0\), and no selection rule choosing D7 branch | Identifies a live convention/branch ambiguity | Freeze one action, dimensions, normalization, metric variation and boundary terms |
| QUMOND-level Cassini check for selected screening | [C] at surrogate level | Muse/Block report for \(\nu_6\) route; current state documents separate tidal-screen analyses | A particular quasistatic calculation meets a numerical criterion | Does not establish full covariant-theory Cassini pass; own-theory C2/C3 and full action required |
| C2 spherical anchor / C3 axisymmetric own-theory solution | [O] / pending | Block handoff identifies these as next gates | No final result asserted here | Run with frozen inputs; save residuals, convergence, solver logs and machine-readable output; independent rerun |
| Tidal screen with preregistered \(C=0\) | [X] | `OORT_TORQUE_2026-10-16.md` and `SCREENED_C_SOLUTIONS.json` cited by current-state record | Current record says preregistered branch fails Oort-cloud criterion | Preserve as failed branch; do not erase with later parameter choices |
| Tidal screen with working \(C\approx0.579124707982253\) | [C] / [O] | Current-state record reports several follow-up comparisons and labels \(C\) tuned, not derived | Some comparisons improve at an additional declared input | Count parameter honestly; independent reproduce; pass all constraints without retuning; derive \(C\) or keep phenomenological |
| One-field environmental \(\chi\) screen | [O] | Current-state record reports incompatible required environmental values and worsened SPARC fit under own-field variant | Tested construction does not solve both environmental demands | No promotion without a new derivation and full tests |
| GW170817 tensor speed / matter coupling | [O] pending full model | Current-state record discusses cone coincidence for matter on \(g\), and strong bound on disformal matter-metric term | Constrains candidate couplings in stated setup | Derive from the exact canonical action and show branch-wide result |
| High-redshift \(a_0(z)\) trend | [O] | Current-state record notes pressure-support scale sensitivity and unresolved systematics | Not a secure prediction at present | Keep outside core manuscript pending decisive independent analysis |
| HDE / \(\ln2\) cosmological branch | [X] for the tested late-time edge; \(\ln2\) [O] | Current-state record reports \(\Delta\chi^2=+46.3\) against \(\Lambda\)CDM under the fixed CMB block and DESI DR2 exclusion of phantom-crossing window | Tested edge fails stated criterion; coefficient remains underived | Do not advertise as a success; separate paper only if new evidence changes verdict |
| ITT curvature claim | [O] | Not established by galaxy-sector evidence | No validated bridge currently asserted | Require action, normalization, variation, conservation, weak-field limit and independent test |
| Warp-drive / TTEY route | [O] | Current-state record says proposed massive double-well scalar is separate and not derived by galaxy action | The galaxy-sector NEC result does not provide the needed exotic-energy source | Exclude from this manuscript unless separate field existence and energy accounting are derived |

## Release rules

1. No claim is upgraded by prose alone. Each row needs a pinned source commit and exact evidence artifact.
2. Keep [P], [D], [C], [O], and [X] distinctions in the manuscript.
3. A pass on a surrogate equation is not a pass for the covariant model.
4. Do not mix branches or parameters across tests.
5. Report every failed preregistered test and all post-hoc changes.
6. If C2/C3 or full covariant constraints remain open, publish only a narrower benchmark/variational paper with explicit limitations.

---

## Refresh — 2026-12-09 (devin_cli, publication-track completion)

The rows above govern the variational/SPARC manuscript and remain in force.
This refresh adds the evidence rows for the December batch papers. Pinned
receipts: canon gate `scripts/check_canon.py` exit 0 (2026-12-09); builds
verified on current trees the same day.

| Claim / equation | Tier | Pinned evidence | What it establishes | What it does not / release gate |
|---|---|---|---|---|
| First Rung pass/compose rule; balanced trits {−1,0,+1}, x+x+x=0 | [P] for the algebra; [conj]/[O] for the continuation corridor | `manuscripts/2026-12-03-first-rung-monograph/` xelatex ×2 exit 0 (2026-12-09); proof inventory in-repo | A compact algebraic kernel is machine-checked | The corridor/analytic continuation is hypothesis-lane; no upgrade by prose; paired conceptual relation to Balanced Arithmetic documented in both papers |
| Balanced Arithmetic interaction laws; canonical honest scan | [P] for tested laws; scan null result is a negative result | interaction tests exit 0 (2026-12-09); `manuscripts/2026-12-04-balanced-arithmetic/` xelatex ×2 exit 0 | The tested interaction layer typechecks; the canonical scan found no solutions, reported as such | The scan's null result is not evidence of absence beyond the scanned family; ⊕ is adopted [A], not derived from the First Rung (R10 boundary stated in-text) |
| I.T.T. chiral band: |κ − 1/√2| ≤ (δρ)²/2 from |x| ≤ x²/2 | [P] | `manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.tex`; Lean band lemmas; canon gate exit 0 | The band is elementary algebra machine-checked | Does not measure ρ or select a value of κ |
| I.T.T. a₀ working measurement 1.1607×10⁻¹⁰ m/s², bootstrap [0.972, 1.295]×10⁻¹⁰ | [D] | `02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json` treatment T1, re-read 2026-12-02 | The scale is measured, not fitted per galaxy | No dataset selects the horizon value; horizon reading is a consistency observation only [O] |
| I.T.T. horizon KMS matching a = cH with 2π cancelling | [P] algebra | `HorizonScale.lean` in gate | Machine-checked algebra | The thermal-period 2π in a₀ = cH₀/2π is open [O]; the coincidence is not a derivation |
| E8 → SO(10) branching: 248 = 45 ⊕ 120 ⊕ 16 ⊕ 16̄ ⊕ 1 with four-16/four-anti-16 spinor count | [P] | `hood/artifacts/2026-12-06__muse__branching-paper-package/E8Branching/` lake build exit 0, 3005 jobs, zero sorry, standard axioms only; `#print axioms` verified 2026-12-09; paper pdflatex ×2 exit 0, 5pp | The branching arithmetic and spinor census are machine-checked | Weight-level formalization only: it establishes the representation arithmetic, not a physical embedding of the Standard Model; must ship framed as formalization-of-record |
| Two-hands selection: z²⁵ symmetry, K=2 favored among tested K | [P] for symmetry algebraic checks; [O] for K | I.T.T. manuscript §selection; canon R-series | The one-loop coefficient is real for every tested K ≥ 2 | K=2 is a conjecture: the vacuum consists of uncontracted loops; analytic continuation is a hypothesis [conj]; reading capacity N ln 3 as achieved throughput is forbidden [X] |

## Refresh release rules

7. Batch papers ship with their tier ledger visible in-text; no tier inflation at deposit time.
8. The E8 branching paper is pdflatex; the successor series is xelatex — release checklists must name the engine per paper.
9. Superseded Zenodo DOIs in bibliographies are permanent correct citations of supersession; sibling DOI cross-references are optional post-deposit mechanics, never a gate.

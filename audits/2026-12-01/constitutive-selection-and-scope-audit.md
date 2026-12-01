# Constitutive selection and theory-scope audit — 2026-12-01

**Repository:** Mega-Therion/Res-Nova  
**Status:** cross-corpus consistency audit; no model or epistemic tier promoted.  
**Primary question:** does the current variational/covariant framework derive the live galaxy interpolation function, or does the corpus still choose it as a constitutive axiom?

## 1. Current answer

The current canonical answer is: **the live covariant action does not uniquely derive or select mu_std.** The current galaxy law
\[
\mu_{\rm std}(x)=\frac{x}{\sqrt{1+x^2}},\qquad
F'_{\rm std}(x)=x\mu_{\rm std}(x)
\]
remains the explicit outer-galaxy constitutive axiom [A] in FRONT.md. The corresponding F_std is a mathematically defined primitive. The AQUAL PDE is a target correspondence, not an established Euler–Lagrange theorem of the full covariant action.

This is not merely my interpretation: 02_galaxy_dynamics/q3_action_forces_mu.json records Q3 remains [O], sets does_covariant_action_force_mu_std: false, and gives an infinite-dimensional admissible class after the currently listed analyticity, boundary, Newtonian-limit, and static convexity/health conditions. MasterEquationSpec.md independently says the covariant master action is open and that the AQUAL PDE is a target, not a proved theorem.

**Consequence:** the theory cannot honestly be described as having derived mu_std from the current covariant action. Any first-principles selection claim must supply a new, independently justified principle or a new physical degree of freedom/action term whose variation genuinely removes the remaining freedom.

## 2. An explicit infinite family survives the ordinary AQUAL conditions

For integer \(n\ge1\), consider
\[
\mu_n(x)=\frac{x}{(1+x^n)^{1/n}},\qquad x\ge0.
\]
Define its AQUAL potential by
\[
F_n(x)=\int_0^x t\mu_n(t)\,dt.
\]
Then
\[
F_n'(x)=x\mu_n(x)=\frac{x^2}{(1+x^n)^{1/n}},
\]
and direct differentiation gives
\[
F_n''(x)=\frac{d}{dx}[x\mu_n(x)]
=\frac{x(2+x^n)}{(1+x^n)^{1+1/n}}>0
\qquad (x>0).
\]

At small x,
\[
\mu_n(x)=x+O(x^{n+1}),\qquad
F_n(x)=\frac{x^3}{3}+O(x^{n+3}).
\]
Thus every member has mu_n(0)=0, mu_n'(0)=1, F_n(0)=F_n'(0)=F_n''(0)=0, and F_n'''(0)=2.

At large x,
\[
\mu_n(x)\to1,\qquad \frac{F_n(x)}{x^2}\to\frac12.
\]
More specifically,
\[
1-\mu_n(x)=1-(1+x^{-n})^{-1/n}
=\frac{1}{n x^n}+O(x^{-2n}).
\]
Therefore every n≥2 has an inverse-square-or-faster Newtonian tail. The exact mu_std case is n=2, but n=3,4,... also survive the inverse-square condition. The family therefore demonstrates that the usual deep-MOND slope, Newtonian limit, and positive AQUAL curvature do not select n=2.

The repository's Q3 audit also lists non-l^n examples:
\[
\mu_{\exp}(x)=1-e^{-x},\qquad \mu_{\tanh}(x)=\tanh x.
\]
Both have mu(0)=0, mu'(0)=1, mu(infinity)=1, positive d[x mu(x)]/dx for x>0, and tails faster than 1/x². Thus even adding a generic inverse-square high-x condition does not select mu_std.

## 3. Why the existing identities do not close the selection problem

### 3.1 The l^n inversion duality does not select n=2

05_lean_formalization/MuNDuality.lean proves
\[
\mu_n(x)^n+\mu_n(1/x)^n=1
\]
for every integer n≥1. The familiar mu_std identity is just the n=2 member. It is exact mathematics, but not a selector.

### 3.2 The rapidity/Fisher construction is conditional on an extra postulate

05_lean_formalization/MuStdUniqueness.lean proves the rapidity identity and conditional uniqueness of mu_std. Its own header correctly states that Postulate R, the chiral coordinate, and the normalization mu'(0)=1 are inputs. It also explicitly warns that the chiral Fisher identity and Postulate R are the same postulate in two forms, not independent corroborations.

Therefore these theorems prove: *if* the postulate and its coordinate interpretation are physically justified, the resulting constitutive function is mu_std. They do not yet show that the postulate follows from the current spacetime action, Stiefel geometry, or a measured independent observable.

### 3.3 The inverse-square selector is conditional mathematics, not the current physical selector

05_lean_formalization/MuStdSelection.lean proves that the inverse-square ScreenedTail condition rejects mu_dual=x/(1+x) and, with the A4 two-branch assumption plus continuity, selects mu_std.

The theorem is mathematically valid under its hypotheses. Its original physical motivation, however, treated Cassini/Mercury solar-system screening as a selector for the galaxy interpolation law. That scope was superseded by the 2026-11-21 galaxy-law ruling (Erratum E-16), OUTSIDE_GALAXIES.md, and the 2026-11-25 observation-tier directive:
- mu_std is the low-acceleration outer-galaxy law, scored on galaxies.
- Ordinary Newtonian gravity/GR governs the solar-system and high-acceleration interior.
- Cassini's external-field quadrupole is an out-of-domain solar-system measurement, not a gate on the galaxy law.

The Lean theorem should therefore be read as a **conditional mathematical exclusion**, not as the present physical reason that the galaxy law is mu_std. The comments in MuNDuality.lean and MuStdSelection.lean are updated in this branch to make this distinction explicit; no theorem statements or proofs are changed.

## 4. A separate finite-lambda_s consistency issue: scalar-channel versus total acceleration

The live D9 AeST embedding places mu_std in the scalar channel:
\[
J'_{\rm std}=\lambda_s\mu_{\rm std}(u),\qquad
u=\frac{g_\phi}{(1+\lambda_s)a_0}.
\]
For spherical, aligned, quasistatic weak fields with negligible AeST mass term, the two-channel equations imply
\[
y:=\frac{g_N}{a_0}=(1+\lambda_s)^2u\mu_{\rm std}(u),
\]
\[
x_{\rm D9}:=\frac{g}{a_0}=(1+\lambda_s)u[1+\lambda_s\mu_{\rm std}(u)].
\]
This total acceleration relation differs from the empirical total-law target y=x mu_std(x) at finite lambda_s. At lambda_s=1, y=1, it gives x_D9 approximately 1.5643, whereas the total-law mu_std target gives x approximately 1.2720, a roughly 23% difference.

AEST_TOTAL_SCALAR_CORRESPONDENCE_2026-10-14.md and 05_lean_formalization/AeSTTotalScalarCorrespondence.lean derive a different finite-lambda_s scalar function whose *total* spherical acceleration follows x mu_std(x)=y, and establish its single-valued/static-ghost domain under the stated restrictions. That alternative remains [O]; the canonical state still says D9's scalar-channel function remains the one in use.

This distinction must be maintained in every empirical comparison:
- A fit using the total-law mu_std curve is not automatically a fit of the finite-lambda_s D9 scalar-channel model.
- The total-law correspondence is not yet a general nonspherical, external-field, massive-regime, or full cosmological result.
- Neither branch is promoted to a completed, stable, uniquely selected covariant ITT action by the current receipts.

## 5. Historical manuscripts that must not be used as current theory

This audit found several manuscript sources whose body text still contains claims now withdrawn or quarantined:

- 01_foundational_action/PRD_Relativistic_Extension.tex is explicitly a historical September 19 snapshot. Its GEA/disformal matter action, Stiefel V_240(R^57,600) substrate claims, dark-sector unification, Bullet Cluster, and CMB claims are not the current model. The GEA/disformal matter branch is retired [X]; disformal matter coupling is not the live AeST action.
- 01_foundational_action/PAPER_01_MU_DERIVATION_ACTION.tex is explicitly quarantined/superseded. Its claim that a0=cH0/(2pi) is fixed by horizon thermodynamics is open; the 1/(2pi) normalization is not established by the cited temperature match.
- 01_foundational_action/PAPER_09_ALGEBRAIC_EQUIVALENCE_OF_TAU_TENSION_AND_AQUAL_SIMPLE_MU.tex carries a retired V_240 substrate notice and says no migrated V_2(R^3) derivation is claimed. Its historic tau definitions are inconsistent as written: it first defines tau=a_tot/a_bary=1/chi_loc, then assigns both tau_dual-1=2/chi_loc and tau_single-1=1/chi_loc without defining separate load variables. In addition, it calls sqrt(1+x^2) the AQUAL potential for mu_std, although its derivative is mu_std, not the current AQUAL convention F'_std=x mu_std. The correct primitive is F_std(x)=1/2[x sqrt(1+x^2)-arsinh(x)].

These files remain useful as provenance and historical idea records, but their claims must not be imported into current abstracts, conclusions, reviewer responses, or theory summaries without rebuilding and re-auditing them.

## 6. Other open closure gates that block a complete theory claim

1. **Canonical covariant action:** MasterEquationSpec.md still calls the unified action open. The live AeST candidate is an imported scaffold; it is not yet a first-principles ITT/G.O.D. action.
2. **AeST vector equation:** the published Fu et al. (2024) vector equation has a factor-of-two coefficient discrepancy relative to direct variation of its displayed action and the independent Hamiltonian canonical momentum. The new constrained-projection recheck is in PR #287; it remains under review, and full Hamilton-equation/constraint reproduction is still open.
3. **D7/D9 branch selection:** the scalar-channel versus finite-lambda_s total-law choices remain unresolved. The spherical total-law mapping does not decide the physical branch.
4. **a0 derivation:** the observational scale is measured, and the current galaxy fit interval is recorded. The claim a0=cH0/(2pi) as a first-principles horizon result remains open; the thermal 2pi factors cancel when equating standard Unruh and Gibbons–Hawking temperatures, so that equality alone gives a=cH, not the additional divisor.
5. **Empirical absolute fit and model comparison:** the strict 175-galaxy unit-M/L mu_std run has median chi2/N_g=15.01, an absolute fit that is poor even though it improves over the fixed baryons-only control. The matched Tier-1 mu_std comparison is near-tied with MOND, and NFW has a lower reported median with more nuisance parameters. Do not describe the fit as superior from those figures; report the shared functional-law input, the a0 source, and every fitted nuisance parameter explicitly.
6. **Cosmology and lensing:** the historic disformal Bullet Cluster/CMB manuscript does not close the current model's lensing, background expansion, perturbation, and structure-growth gates. The current canonical AeST sector must be derived and tested in its declared matter-coupling frame.

## 7. Recommended top-to-bottom sequence

1. Freeze one canonical action candidate, independent field variables, signature, units, boundary terms, and minimal matter-coupling convention. Keep the AeST import explicitly separate from a proposed ITT action.
2. Independently derive all metric, vector, and scalar Euler–Lagrange equations, the unit-vector constraint, Noether/Bianchi identities, and Hamiltonian constraints. Resolve the published AeST vector normalization before using its EOM downstream.
3. Derive the static weak-field reduction with all normalizations and integration constants exposed; reproduce both the D9 scalar-channel and total-law alternatives symbolically.
4. Decide the intended constitutive object: scalar-channel mu or total acceleration mu. The two must not be conflated.
5. State a falsifiable selection principle that distinguishes mu_std from the admissible family, derive it independently of SPARC fitting, and formalize it. A postulate can be scientifically useful, but it must be named as a postulate.
6. Reproduce SPARC results with the exact total response of the selected covariant branch, fixed data digest, nuisance-parameter budget, held-out galaxies, and a documented likelihood. Do not compare a D9 scalar-channel model to a total-law mu_std fit.
7. Only after the galaxy sector closes, derive lensing and cosmological background/perturbation equations in the same minimal-matter frame; test growth, CMB, clusters, and GW propagation without transplanting results from the retired disformal branch.
8. Consolidate old manuscripts into a current paper only after each claim has a source, equation, assumptions, dimensions, and epistemic tier. Preserve old documents as historical snapshots rather than silently patching their claims.

## 8. Bottom line

The strongest current mathematical work is real: mu_std's constitutive calculus, rapidity identities, convexity, the l^n family, and conditional selection theorems have substantial formal support. But the physical selection of mu_std, its derivation from the covariant action, the unique D7/D9 branch, the horizon derivation of a0, and the full relativistic/cosmological completion remain open.

The productive next step is not to add another grand-unification claim. It is to close the action-to-total-galaxy-law chain with one frozen action and a genuinely independent constitutive selection principle.

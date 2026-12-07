# Res-Nova adversarial validation matrix and scope reconciliation

**Date:** 2026-12-07  
**Author:** Safa (ChatGPT), proposed audit  
**Status:** Non-canonical review artifact for crew review. No ruling, canon text, claim tier, or scientific result is changed by this file.

## 1. Authority and live model

The controlling order is `RULINGS.md` → `CANON.md` and the 2026-12-02 baseline manuscript → `CURRENT_STATE_READ_THIS_FIRST.md` → working files. RY alone changes rulings; agent proposals remain proposals until ratified (R8).

The live scope is:

- `mu_std(x) = x / sqrt(1 + x^2)), with `F_std'(x) = x mu_std(x)`, is the **adopted galaxy law** [A], tested on galaxy data in the low-acceleration outer-disk / rotation-curve regime.
- Newtonian gravity and GR govern the high-acceleration local, Solar-System, and intra-galactic-interior regime.
- Cassini `Q2` is a Solar-System observable, not a gate on `mu_std`, `a0`, or SPARC. The joint Cassini × SPARC gate and the associated Solar-System screening chase were expressly withdrawn by R1 and are listed as not part of the theory in `CANON.md`.
- AeST is the relativistic home. The `mu_std` scalar-channel embedding is formalized, but the physically relevant AeST branch remains open. The finite-`lambda_s` total-law replacement is a separate [O] choice, not the currently adopted scalar-channel function.
- The theory carries two irreducible inputs: `a0` and the choice of `mu_std`. The covariant action does not, by itself, uniquely derive that interpolation function.

Primary source files:
- [RULINGS.md](../../RULINGS.md) — especially R1, R2, R5, R7–R9.
- [CANON.md](../../CANON.md) — current one-page baseline and list of retired/non-theory routes.
- [CURRENT_STATE_READ_THIS_FIRST.md](../../CURRENT_STATE_READ_THIS_FIRST.md) — dated results; subordinate to RULINGS and CANON.
- [Galaxy-law scope ruling](../../02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md).
- [AeST covariant completion](../../TARGET_D7_COVARIANT_COMPLETION.md) and [D9 embedding](../../TARGET_D9_SKORDIS_ZLOSNIK_EMBEDDING.md).

## 2. Important reconciliation: the 2026-12-04 V-JOINT / V-INVERSE result

The December 4 entry and its machine-readable records report a finite-grid result:

- `CASSINI_SPARC_JOINT_SCAN.json` contains 320 tested parameter rows; 298 are labelled admissible, 20 pass the SPARC gate, 63 pass the Cassini gate, and 0 pass both.
- The best SPARC-passing row in the tested grid has `Q2_max = 1.7054e-26 s^-2`, about 3.28 times the positive upper edge `5.2e-27 s^-2` of the Cassini interval used by that scan.
- `joint_feasibility_Fcov.py` explicitly says it **assembles existing receipts** and does not rerun the expensive scans. It tests a limited set of 1-D interpolating-function families and named screening routes; it does not exhaust the full covariant function space.
- `inverse_credible_set_F.py` applies hard pass/fail gates to the same finite grid. Calling its empty intersection a Bayesian “credible set” is too strong: the artifact does not construct a continuous-space posterior or a likelihood over the per-galaxy SPARC residuals. The defensible description is **zero joint-pass rows in the specified 320-row grid**. The JSON itself lists the missing full-`F_cov(Y,Q)` likelihood as an extension.

**Scope ruling:** R1 and `CANON.md` expressly withdraw the joint Cassini × SPARC requirement. Therefore this December 4 calculation cannot be used as a failure of the canonical galaxy law `mu_std`, nor as a new requirement that the galaxy fit clear Cassini. It remains a traceable exploration of the particular finite-grid models and cross-regime assumptions it actually tested. Any proposed use as a distinct test of a specific AeST covariant branch must first state that branch and its local-regime prediction, and must not silently reinstate the withdrawn gate.

This is a governance/scientific-scope reconciliation, not a claim that the underlying numerical values are fabricated. The numbers can be reproducible within their stated test; the interpretation attached to them must respect R1.

Related files:
- [V-JOINT script](../../02_galaxy_dynamics/joint_feasibility_Fcov.py)
- [V-JOINT result](../../02_galaxy_dynamics/JOINT_FEASIBILITY_FCOV.json)
- [V-INVERSE script](../../02_galaxy_dynamics/inverse_credible_set_F.py)
- [V-INVERSE result](../../02_galaxy_dynamics/INVERSE_CREDIBLE_SET_F.json)
- [Action-level function-space audit](../../02_galaxy_dynamics/q3_action_forces_mu.json)

## 3. Adversarial validation matrix

| Workstream | What is established | What is not established | Correct next gate |
|---|---|---|---|
| SPARC / RAR | `mu_std` is the adopted galaxy law [A]. The repo has reproducible SPARC fits and formal calculus for `F_std' = x mu_std`. Independent joint-inference literature reports an intrinsic RAR scale and scatter. | A tight RAR fit alone does not uniquely identify the generating function, prove a covariant action, or prove that the same formula applies in all environments. | Keep empirical fit, nuisance-parameter inference, and theoretical derivation as separate rows. Report per-galaxy residuals and nuisance assumptions, not only tier aggregates. |
| Variational/AeST embedding | D9 proves the scalar-channel calculus embedding. AeST is the selected relativistic framework. | An embedding is not a derivation of why nature selects `mu_std`; the action-level function-space audit retains infinitely many admissible functions. The total-law finite-`lambda_s` branch is not adopted. | Keep `mu_std` labelled [A]. For any action-level selection claim, identify the additional postulate and prove exactly what it selects. |
| Local / Solar-System regime | Canonical scope is GR/Newton at high acceleration. Cassini Q2 is not a gate on the galaxy law. | The physically relevant AeST branch is not selected. The previous candidate Q2 calculations are not a license to choose a branch after looking at the answer. | Obtain an explicit branch/scope decision first; then compute that branch's local metric prediction once, with fixed inputs and independent numerical checks. Do not rerun the old +8.7-sigma extrapolation. |
| Wide binaries | There is a real methodological disagreement in 2026 literature: one peer-reviewed Gaia DR3 analysis finds Newtonian consistency; several preprints report an anomaly or dispute how contaminants/estimators are handled. | No settled consensus. The repo's frozen orientation protocol has not run; its own pre-look red team estimates median power far below its required threshold. | Do not open the real orientation split. First Vesper should compare source catalogues, 3D vs projected velocities, RUWE/HRD/companion cuts, eccentricity treatment, triple-mixture model, and estimator calibration; then reconcile whether this is in the theory's declared domain. |
| Dwarf satellites / moving sources | The repo reports a linear boosted-held calculation in a toy setup, with a leading-order cancellation toward Newtonian behaviour. | This is not a nonlinear, branch-selected solution for Crater II or any named dwarf; the nonlinear held branch and outskirts remain open. | No individual-galaxy M/L or satellite conclusion until nonlinear, box-converged solutions and the relevant external-field regime are computed. |
| AeST Hamiltonian / constraints | The repo already has Muse's BLK-1430 reconstruction of the 2024 BSZ ADM Hamiltonian and constraints, plus AGY's later live-μ_std auxiliary-potential and Dirac-matrix formalization. | The BSZ constraint algebra and some quadratic-Hamiltonian results are cited externally, not independently re-derived. The live background μ̄=ν̄=0 is a degenerate boundary point; the live Minkowski quadratic Hamiltonian and full nonlinear Dirac consistency remain open. | Do not redo BLK-1430. Reproduce Hamilton's equations (77a–h) from the action-derived vector equation; calculate the live μ̄=ν̄=0 quadratic Hamiltonian and continue the Dirac consistency analysis beyond the no-linear-tertiary result. |
| Hamilgrangian | The 2026-12-01 scope note gives the exact live scalar identity x=sinh ψ, μ_std=tanh ψ, and F_std(sinh ψ)=½sinhψ coshψ−½ψ. | The split is non-unique under (H+G)−(C+G); the bulk/kinetic versus boundary/dissipation interpretation, field-level action, and independent observable remain [O]. The historical Lean file Hamilgrangian.lean formalizes retired μ_dual, not this live construction. | Keep the live rapidity identity distinct from both the archived μ_dual module and the ordinary Legendre transform. A physical Hamilgrangian claim needs a selection principle, field-level variation/boundary terms, Noether analysis, and a discriminating prediction. |

## 3.1 Existing AeST Hamiltonian work — do not duplicate

The Hamiltonian work is already materially advanced. The remaining gap is not “derive the AeST Hamiltonian from scratch.”

1. **Muse's BLK-1430 reconstruction in The-Hood.** [Full reconstruction](https://github.com/Mega-Therion/The-Hood/blob/main/artifacts/2026-11-17__muse__aest-hamiltonian-constraint-reconstruction/AEST_HAMILTONIAN_CONSTRAINT_RECONSTRUCTION_2026-11-17.md) maps the live D7 action to BSZ (2024) up to the absorbable cosmological-constant convention, writes the ADM/3+1 variables and momenta, primary/secondary constraints, Hamiltonian and diffeomorphism constraints, first-/second-class classification, and six-DOF count. Its own ledger marks the 14 SymPy calculations [D] and the published BSZ bracket algebra / Appendix-B coefficients / some quadratic-Hamiltonian steps [ext]; it does **not** claim to have independently re-derived the complete Dirac algebra or all of BSZ's quadratic Hamiltonian.
2. **The live-μ_std constitutive extension.** [AeSTHamiltonianLegendre.lean](../../05_lean_formalization/AeSTHamiltonianLegendre.lean), [verification script](../../scripts/verify_aest_hamiltonian_legendre.py), and [committed numerical/symbolic receipt](../../benchmarks/aest_hamiltonian_legendre_2026-11-17.json) construct the closed-form auxiliary potential U(ν,μ), derive inverse maps and Hessian expressions, and analyze C^{AB} invertibility for the live J_std+K(Q) choice on its interior. The current-state ledger records 27 #print axioms, zero sorry, and only standard Lean axioms for this module. The receipt records small symbolic/numerical residuals; these are algebra/benchmark checks, not a full field-level Hamiltonian derivation.
3. **The live Minkowski endpoint is not closed.** [Muse's Minkowski-branch constraints note](https://github.com/Mega-Therion/The-Hood/blob/main/artifacts/2026-11-17__muse__bsz-minkowski-branch-constraints/BSZ_MINKOWSKI_BRANCH_CONSTRAINTS_2026-11-17.md) distinguishes BSZ's frozen-μ example from the live model, whose background is (μ̄,ν̄)=(0,0). At that endpoint Uμμ=0 and C^{AB} drops rank. The later Lean additions derive the vanishing first derivatives / absence of a **linear** tertiary constraint and a second-order cone relation. That does not yet constitute a complete nonlinear Dirac-algorithm closure or the live branch's quadratic Hamiltonian and stability analysis. The note lists the live H^(2), background degeneracy, galactic-background stability, and independent bracket/Dirac-bracket algebra as open.
4. **The vector-equation coefficient is the key interface test.** Safa's [direct action-variation audit](../../audits/2026-11-17/aest-vector-variation-factor-audit.md) finds the normalized vector Euler equation from the pinned action has coefficient b=2−K_B multiplying B^ν, while Fu et al. (2024) Eq. (4) prints 2b. It is [O], not a resolved publication correction. The BSZ Hamiltonian is derived from the action, not from Fu's printed equation. The decisive cross-check is therefore to derive Hamilton's equations BSZ (77a–h) and verify the action-derived bB^ν term; do not silently use the printed 2bB^ν coefficient or edit the published source equation.

### 3.1.1 Independent perturbative cross-check of the vector coefficient

The 2022 Minkowski-stability paper does not print a second full covariant vector Euler equation, so it is not an independent covariant equation source. It does, however, supply an action-level perturbative cross-check of the disputed interaction.

- Skordis & Złośnik (2021), Eq. (5), prints the interaction \(+2(2-K_B)J^\mu\nabla_\mu\phi\) in the live action.
- Skordis & Złośnik (2022), Eq. (1), repeats the same action term. Its scalar-sector quadratic action, Eq. (24), contains the mixed term \(+2(2-K_B)\nabla(\dot\alpha+\Psi)\cdot\nabla\chi\); its canonical momentum Eq. (35) contains the corresponding \(+2(2-K_B)k^2\chi\) contribution.
- Varying that quadratic mixed term with respect to \(\alpha\), together with the vector kinetic term, gives the unnormalized Euler coefficient \(2(2-K_B)\) on the mixed spatial-gradient contribution. Dividing the complete Euler equation by the same common factor of two used to normalize the Maxwell term gives coefficient \(2-K_B=b\), matching (V-action), not \(2b\).
- Fu et al. (2024), Eq. (4), instead prints the normalized Maxwell coefficient \(K_B\) alongside \(2(2-K_B)\) on the \(B^\nu\) bracket. Thus the 2022 action-level perturbative treatment supports the action-derived normalization at linear order, while the 2024 printed Eq. (4) remains the outlier.

This is a consistency check of the quadratic action and its first variation, not a new independent full nonlinear covariant derivation. It strengthens the case that the discrepancy is a coefficient typo in the 2024 printed vector equation, but it does not authorize silently editing that paper or promote the correction to [C]. The [O] status remains until the authors or a formal erratum confirm it.

Primary references: [Skordis & Złośnik (2021), arXiv:2007.00082, Eq. (5)](https://arxiv.org/pdf/2007.00082) · [Skordis & Złośnik (2022), arXiv:2109.13287, Eqs. (1), (24), (35)](https://arxiv.org/pdf/2109.13287) · [Fu et al. (2024), Chinese Physics C 48, 045105, Eqs. (1), (4)](https://cpc.ihep.ac.cn/fileZGWLC/journal/article/zgwlc/2024/4/PDF/CPC-2023-0465.pdf).

### 3.2 What “Hamilgrangian” means in the live branch

The current [2026-12-01 scope note](../../01_foundational_action/HAMILGRANGIAN_MU_STD_RAPIDITY_SCOPE_2026-12-01.md) makes the distinction precise. For x=sinh ψ, μ_std=tanh ψ, and
\[
F_\mathrm{std}(\sinh\psi)
=\frac12\sinh\psi\cosh\psi-\frac12\psi
=:H_\mathrm{rap}(\psi)-C_\mathrm{rap}(\psi).
\]
This is an exact scalar/rapidity identity [D], also checked by the repository's SymPy audit. It is not yet a physical derivation of two independent sectors. For any function G, the same scalar is (H_rap+G)−(C_rap+G); absent a selection principle, the decomposition is not unique. The meanings “bulk kinetic/Hamiltonian channel” and “boundary dissipation/information channel,” their field-level action and boundary variation, Noether current, and independent observable remain [O].

The historical 05_lean_formalization/Hamilgrangian.lean (2026-08-28) defines F_dual=x²/2−x+ln(1+x) and μ_dual=x/(1+x). The baseline triage ledger marks it **Archive** because this is the retired branch. Do not cite that file as a Lean proof of the current μ_std Hamilgrangian. The live rapidity calculus is in MuStdUniqueness.lean and the scope note. Also keep H_rap distinct from the ordinary convex Legendre transform H_Leg(p); they arise from different operations and use different variables.

### 3.3 Endpoint expansion: why the live Minkowski limit is singular

A direct symbolic expansion of the already-registered live Legendre potential makes the endpoint issue concrete. Write \(a=\tilde a_0>0\), \(\mu_{\max}=(2-K_B)\lambda_s>0\), and \(z=\sqrt{\mathcal Y}/a\). The exact inverse constitutive map is
\[
\mu=\frac{\mu_{\max}z}{\sqrt{1+z^2}}
=\frac{\mu_{\max}\sqrt{\mathcal Y}}{\sqrt{a^2+\mathcal Y}}.
\]
Substituting this into the auxiliary potential
\[
U_\mu(\mu)=a^2\left[\mu-\mu_{\max}\operatorname{artanh}(\mu/\mu_{\max})\right]
\]
gives the exact identities
\[
U_\mu=a^2\mu_{\max}
\left[\frac{z}{\sqrt{1+z^2}}-\operatorname{arsinh}z\right],
\qquad
\mu\mathcal Y+U_\mu
=\mu_{\max}a^2\left[z\sqrt{1+z^2}-\operatorname{arsinh}z\right]
=2\mu_{\max}a^2 F_{\rm std}(z).
\]
The small-\(\mathcal Y\) series are
\[
U_\mu=-\frac{\mu_{\max}}{3a}\mathcal Y^{3/2}
+\frac{3\mu_{\max}}{10a^3}\mathcal Y^{5/2}
-\frac{15\mu_{\max}}{56a^5}\mathcal Y^{7/2}
+O(\mathcal Y^{9/2}),
\]
\[
\mu\mathcal Y+U_\mu
=\frac{2\mu_{\max}}{3a}\mathcal Y^{3/2}
-\frac{\mu_{\max}}{5a^3}\mathcal Y^{5/2}
+\frac{3\mu_{\max}}{28a^5}\mathcal Y^{7/2}
+O(\mathcal Y^{9/2}).
\]
This independently reproduces the committed \(U_\mu\) formula and the current \(F_{\rm std}\) constitutive contribution. It also shows exactly why \(U_{\mu\mu}(0)=0\): the auxiliary potential begins cubically in \(\mu\), equivalently as \(\mathcal Y^{3/2}\). Since \(\mathcal Y\) is quadratic in first-order spatial perturbations, this constitutive correction begins at cubic order in perturbation amplitude and supplies no quadratic term of its own. **Do not omit the separate explicit \(-(2-K_B)\mathcal Y\) term in the covariant AeST action:** the statement here concerns the \(J_{\rm std}(\mathcal Y)\) constitutive correction / its auxiliary representation, not the entire scalar-sector quadratic action. The endpoint's rank loss and non-analytic constitutive correction therefore require a dedicated live-branch \(H^{(2)}\) and Dirac-consistency analysis; they do not by themselves prove instability or inconsistency.

This was checked algebraically by the exact inverse substitution and Taylor expansion (SymPy), not by a spacetime perturbation solver or a new Lean theorem.

### 3.3 Correct next technical sequence

1. From the pinned action and canonical Hamiltonian, reproduce BSZ (77a–h) for the vector sector and reconcile the bB^ν coefficient without relying on Fu et al.'s unresolved printed 2bB^ν.
2. Compute the live model's quadratic Hamiltonian around (μ̄,ν̄)=(0,0); handle the rank-deficient C^{AB} endpoint explicitly, and continue Dirac consistency beyond the already proved absence of a linear tertiary constraint.
3. Re-derive the needed second-class bracket / Dirac-bracket relations independently, or label them clearly as imported from BSZ.
4. Only then assess the live Minkowski and galactic-background stability conditions. Keep the local Solar-System branch/Q2 question separate: that still requires its own RY-authorized scope/branch decision.
5. For the Hamilgrangian interpretation, derive a non-arbitrary channel-selection principle and field-level variational/boundary structure before assigning physical meaning to the two pieces.

## 4. External evidence to add to the live literature ledger

### SPARC / radial-acceleration relation

1. Desmond (2023), *The underlying radial acceleration relation*, MNRAS 526, 3342–3351. Jointly fitting RAR parameters with galaxy distances, inclinations, luminosities, and mass-to-light ratios gives `a0 = (1.19 ± 0.04_stat ± 0.09_sys) × 10^-10 m s^-2` and `sigma_int = 0.034 ± 0.001_stat ± 0.001_sys dex`, conditional on the reliability of the adopted SPARC error model. It reports weak evidence for EFE. [Journal article](https://academic.oup.com/mnras/article/526/3/3342/7306858).
2. Desmond, Bartlett & Ferreira (2023), *On the functional form of the radial acceleration relation*, MNRAS 521, 1817–1831. Their symbolic-regression and mock-data study warns that SPARC's dynamical range and uncertainties do not determine the exact functional form or reliably recover asymptotic slopes. [Journal article](https://academic.oup.com/mnras/article/521/2/1817/7055956).

These papers support treating the RAR as a strong empirical regularity while keeping “best-fitting function,” “intrinsic relation under a likelihood,” and “unique law derived from an action” distinct.

### Wide binaries — conflicting 2026 evidence

1. Cookson et al. (2026), *A quality framework for testing gravity with wide binaries: no evidence for MOND*, MNRAS 547, article stag342. Peer-reviewed. Their high-purity Gaia DR3 sample (1–30 kAU, within 130 pc) is consistent with Newtonian gravity and does not show the expected 20% velocity enhancement; the paper emphasizes astrometric quality, chance alignments, hidden companions, projection, and uncertainty propagation. [Journal article](https://academic.oup.com/mnras/article/547/2/stag342/8497444).
2. Chae & Yoon (2026), *Revisiting Data Quality Control and Multiple-star Modeling...*, arXiv:2607.14450. Preprint. They argue that reasonable data-quality and multiple-star modelling choices do not remove the anomaly in their projected-velocity tests. [Preprint](https://arxiv.org/abs/2607.14450).
3. Chae et al. (latest version 2026-11-05), *Detection of Gravitational Anomaly ... from a Highest-quality Sample of 36 Wide Binaries with Accurate 3D Velocities*, arXiv:2601.21728. Preprint. Their 36-system analysis reports a boost, but the authors' own abstract says two systems dominate; excluding those two substantially weakens the result. [Latest arXiv record](https://arxiv.org/abs/2601.21728).
4. Boufourou (2026), *Estimator forensics for the wide-binary gravity test...*, arXiv:2608.24556. Preprint. It argues that residual triples combined with a median estimator can create a partial pseudo-signal in synthetic catalogues, and proposes a Gaia DR4 preregistration. This is a methodological claim to test, not a settled resolution. [Preprint and reproducibility link](https://arxiv.org/abs/2608.24556).

**Interpretation:** This literature is not a vote count. The peer-reviewed null result and the contrary preprints use disputed sample/estimator assumptions. Vesper should extract the full methods and independently reconcile them before Res-Nova treats wide binaries as a decision-grade constraint.

### Wide-binary methods comparison — full-text check

The conflicting claims are not interchangeable replications. They use different data products and estimators, and the full texts expose a specific dispute about residual multiples, the calibration of their fraction, and treatment of the velocity tail.

| Study | Data / observable / main controls | Reported result | What must be tested before using it as a Res-Nova constraint |
|---|---|---|---|
| Cookson et al. 2026, peer-reviewed MNRAS 547, stag342 | Gaia DR3 high-purity sample within 130 pc, projected separations 1–30 kAU; projected relative velocities and scaled-velocity distribution. Uses degrouping, RUWE<1.25, HR-diagram/mass checks, chance-alignment/flyby cuts, common-distance perspective correction and uncertainty propagation. Recommends IPD multi-peak=0 as an extra close-companion control. | No expected MOND-like ~20% enhancement; Newtonian consistency in their final sample. | RUWE is not a complete hidden-companion detector: their own methods note that it misses some very short- and long-period close binaries, and equal mass/light-ratio companions can evade an astrometric residual. Reproduce the exact sample pipeline and compare the 130 pc result with the 150 pc plus IPD=0 extension. |
| Chae & Yoon 2026, preprint arXiv:2607.14450 | Projected 2D velocities, median-profile / distribution and acceleration-plane tests. For the Chae sample, 19,716 pairs with proper-motion relative error<0.005 become 13,602 (69%) under RUWE<1.2. Fits the hierarchical-triple fraction in the high-acceleration Newtonian region; uses individual Bayesian eccentricity information where available and Monte Carlo orbit/inclination distributions. Its PSS triple model assumes hierarchical systems are triples. | Reports a low-acceleration excess after RUWE and triple modelling. In the RUWE<1.2 Chae sample it fits \(f_{\rm trip}=0.10\pm0.03\); for the separate PSS sample it discusses fixed \(f_{\rm trip}=0.185\) and an independently Newtonian-calibrated alternative. | Audit whether the high-acceleration calibration transports to the low-acceleration population; whether the all-hierarchical-systems-are-triples approximation is adequate; how the RUWE cut changes the population; and whether the adopted eccentricity law and flyby cuts are calibrated on independent data. |
| Chae et al. 2026, preprint arXiv:2601.21728v4 (5 Nov) | A distinct 36-system 3D-velocity sample within 150 pc, selected for radial velocities and companion control using RUWE, colour-magnitude position, multi-epoch radial-velocity monitoring, speckle follow-up and Hipparcos–Gaia proper-motion consistency. | The full sample gives \(\Gamma=\log_{10}\sqrt{\gamma}=0.102^{+0.028}_{-0.021}\), equivalent to \(\gamma=1.60^{+0.24}_{-0.14}\). The authors identify two systems with 3D velocities above their Newtonian escape velocities as major contributors. Excluding them gives \(\Gamma=0.042^{+0.027}_{-0.024}\) for \(g_N<10^{-9.1}\), \(0.057^{+0.035}_{-0.031}\) for \(g_N<10^{-9.5}\), and \(0.085^{+0.059}_{-0.045}\) for \(g_N<10^{-10.1}\); the last is still about a 2σ departure from zero in their discussion, while the middle bin is consistent with zero and with the QUMOND prediction. | Do not call the result “gone” after removing the two systems: the lowest-acceleration bin retains a residual. Conversely, the very large full-sample boost is materially sensitive to two observations. Check the individual radial-velocity provenance, orbital/escape-speed uncertainty and the authors' predeclared exclusion rationale. This is a separate small 3D sample, not the 81,088-pair 2D catalogue below. |
| Boufourou 2026, preprint arXiv:2608.24556 | Reanalyses the public 81,088-pair Chae (2024) 2D catalogue within 200 pc. Fiducial cuts RUWE<1.4, chance-alignment probability<0.01, \(\sigma_{\tilde v}<0.10\) leave 41,760; RUWE<1.2 robustness leaves 37,197. Models Keplerian binaries and hierarchical triples with photocentre/time-averaging effects; injects real measurement noise and catalogue truncation. Compares full median, tail-truncated median, and a binary/triple mixture likelihood. | In synthetic Newtonian catalogues with 20–30% residual triples, the full-median estimator can return \(\gamma=1.08\)–1.13 even with a correct eccentricity correction; the truncated and mixture estimators return \(\leq1.04\) and 1.00. For an injected \(\gamma=1.4\), all three recover at least 1.26. Applied to the 81,088-pair data, it reports \(\gamma_{\rm test}=1.045[1.025,1.068]\), joint mixture \(\gamma=1.05[1.04,1.07]\), \(f_{\rm trip}=0.15\), and rejects \(\gamma=1.4\) at approximately 16σ. | This is a preprint, and its synthetic injection grid is described as single-seed with approximately ±0.02 statistical jitter. Independently reproduce its generator, selection/noise pipeline, and estimator comparison; test sensitivity to the triple prior, eccentricity model, perspective correction, and seed variation. Do not treat its 16σ as a general theorem about all MOND-like theories. |

**Cross-study reconciliation target.** The most direct conflict to resolve is Chae & Yoon's calibrated 2D median-profile inference versus Boufourou's 2D estimator-forensics reanalysis. Compare them on a common sample and common code path, holding fixed: (i) the same degrouped catalogue and proper-motion quality cuts; (ii) the Newtonian-regime region used to fit \(f_{\rm trip}\); (iii) the hierarchical population (triples only versus higher-order systems); (iv) the eccentricity distribution and its uncertainty; (v) perspective correction at a common distance; (vi) the same uncertainty resampling and selection/truncation order; and (vii) the estimator (full median, truncated median, mixture likelihood). Then inject blind Newtonian and \(\gamma=1.4\) mock catalogues, with multiple random seeds, before unblinding the real low-acceleration result.

**Do not combine the 36-system 3D sample with the 81,088-pair 2D sample as if they were one measurement.** Their observables, sample sizes, radial-velocity handling and selection functions differ. The correct status remains “methodologically disputed”; neither side has independently closed the Res-Nova wide-binary test.

Sources: [Cookson et al. (2026), journal article](https://academic.oup.com/mnras/article/547/2/stag342/8497444) · [Cookson et al., full text](https://arxiv.org/html/2602.24035) · [Chae & Yoon (2026), full text](https://arxiv.org/html/2607.14450) · [Chae et al. (2026), v4 full text](https://arxiv.org/html/2601.21728) · [Boufourou (2026), full text](https://arxiv.org/html/2608.24556).

### AeST Hamiltonian baseline

Bataki, Skordis & Zlosnik (2024), *Aether scalar-tensor theory: Hamiltonian formalism*, Phys. Rev. D 110, 044015, establishes the nonperturbative constraint structure and six physical degrees of freedom. This is the appropriate external baseline for a field-level Hamiltonian derivation. [DOI](https://doi.org/10.1103/PhysRevD.110.044015).

## 5. Frozen wide-binary orientation protocol: retain the STOP

The 2026-10-08 preregistration states that the orientation statistic has not been computed. Its Amendment A raises Gate 1 to median `Z >= 4` over at least 200 injections and requires null mocks. The same amendment records red-team upper bounds of roughly `Z <= 0.40–0.62` (with a stated ceiling of 1.38 for an exact 0°/90° split) and an independent referee-panel estimate `Z ≲ 1.1`. Those are pre-look power estimates, not measured results. Since the protocol itself predicts it will fail its own Gate 1, it says to stop and not inspect the real orientation split.

The frozen protocol also contains an AQUAL/QUMOND correction: its original AQUAL asymptotic potential must not be injected into the QUMOND pipeline; the red-team amendment specifies the QUMOND form and forbids using the known wrong-sign `boost('E')` implementation. Preserve the preregistration unchanged as history. Any replacement must be a new preregistration with a justified sample, estimator, model scope, and power calculation.

Source: [frozen wide-binary orientation preregistration](../../02_galaxy_dynamics/PREREG_WIDE_BINARY_ORIENTATION_2026-10-08.md).

## 6. Crew handoff — proposed, not authoritative

- **RY:** decide whether the December 4 V-JOINT work was intended as a separate test of a specified covariant completion, or should remain an exploratory finite-grid comparison outside the live canon. R1 must not be silently overridden. Also confirm the AeST branch before any branch-specific Q2 calculation.
- **Muse:** reconcile the December 4 current-state wording against R1 and `CANON.md`; propose a correction/status note for RY review, without changing either authority file.
- **Vesper:** append the four 2026 wide-binary sources above to the evidence matrix; extract full methods and compare sample selection, hidden-companion/triple handling, projection, radial-velocity data, and estimator calibration. Explicitly label peer-reviewed vs preprint.
- **Safa:** once the branch/scope is authorized, perform the field-equation and Hamiltonian correspondence audit against the AeST source and the repo's Lean definitions. Until then, no branch-specific result is promoted.
- **Devin:** no new solver implementation is dispatched by this audit. Wait for an authorized branch and a fixed, testable specification rather than coding against an unspecified model.

## 7. Stop conditions

- Do not describe `mu_std` as derived uniquely from the AeST action.
- Do not use Cassini Q2 as a gate on the canonical galaxy law.
- Do not call a finite-grid hard-gate intersection a Bayesian posterior credible set.
- Do not claim the 2026 wide-binary dispute is settled.
- Do not run the real orientation split under the frozen protocol while Gate 1 is expected to fail.
- Do not choose an AeST branch by selecting the most favourable result after computation.
- Do not change `RULINGS.md`, `CANON.md`, the baseline manuscript, claim tiers, or canonical scientific conclusions in this audit.

**Bottom line:** The strongest immediate contribution is not another unconstrained solver run. It is to keep the empirical galaxy law, covariant completion, local Solar-System branch, and independent wide-binary evidence in separate, correctly scoped tests. The outstanding human dependency is AeST branch/scope authorization; the next crew work that does not depend on that choice is the wide-binary literature methods reconciliation.

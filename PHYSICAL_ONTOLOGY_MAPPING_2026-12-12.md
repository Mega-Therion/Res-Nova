# Res Nova — Physical Ontology Map and Proof Audit

**Date:** 2026-12-12  
**Governing rule:** R14, Physical ontology governs every proof (RULINGS.md).  
**Status:** Active audit / partial corpus coverage.  
**Machine-readable proof ledger:** PHYSICAL_ONTOLOGY_PROOF_LEDGER_2026-12-12.csv.

## 1. Purpose and governing standard

Res Nova is a physical research program. A derivation is not a completed physics proof merely because its symbolic or Lean steps are valid. Every mathematical result used to support a physical claim must be connected to a specified physical system.

For a claim to count as physically mapped, the record must identify:

1. **System and ontology:** the actual physical system and what each material variable represents.
2. **Operational meaning:** how quantities would be prepared, measured, inferred, or otherwise operationally defined.
3. **Dimensions and units:** dimensional assignments and normalization conventions, including dimensionless variables.
4. **Regime and assumptions:** field content, approximations, symmetry, boundary/initial conditions, and domain of validity.
5. **Physical bridge:** the action, field equation, conservation law, constitutive relation, or independently established physical law that connects the mathematics to the system.
6. **Consequence and test:** an observable prediction, empirical test, or clear criterion that could falsify the physical interpretation.

A formal theorem proves the encoded proposition from its encoded premises. It does not establish that the premises describe nature. Numerical agreement is data evidence, not an action-level derivation. A definition is not a derived law. A successful calculation on one sample does not establish a universal physical mechanism.

This map preserves the authority order in RULINGS.md: rulings first; then CANON.md with the baseline paper; then CURRENT_STATE_READ_THIS_FIRST.md; then supporting and historical material. It does not revise the user's rulings, the canon, or any deposited publication.

## 2. Scope and audit method

### 2.1 Completed tranche

The machine-readable ledger currently covers **502 named theorem/lemma declarations in 57 Lean modules**. Every row contains the module, theorem name, source path, source blob SHA, physical domain, referent, units, regime/assumptions, a test or kill criterion, status, and remaining physical bridge.

The mapped set includes 32 selected horizon, cosmology, rapidity and chiral-band modules, plus 25 core files covering First Rung/ITT/balanced arithmetic, μ_std and galaxy-law calculus, AeST scalar correspondence, and historical branches. Some modules sit at the intersection of these families; the count is by unique source module.

**Important inventory limitation:** BLK-3006 reports a 32-module Safa lane, but the workspace inventory file named in that dispatch (workspace/resnova-physical-ontology-mapping/inventory.csv) was not available through the connected repository/file search during this pass. The 32 filenames in this tranche were selected from current Lean module roots by domain and content. They are not represented as a verified byte-for-byte reproduction of Muse's original assigned list. Reconciliation to that source inventory is still required.

### 2.2 Current proof-row status

| Status | Rows | Meaning |
| --- | ---: | --- |
| PARTIAL | 274 | A physical referent can be identified, but at least one essential bridge, derivation, unit convention, operational definition, or falsifier remains incomplete. |
| PURE-MATH | 139 | A complete mathematical result with no physical ontology claimed by the source. It may remain valuable mathematics; it is not physical evidence. |
| DEFINITION-ONLY | 57 | The theorem reasons about a defined shape, coefficient, current, or model ansatz which has not been physically derived. It cannot support a physical mechanism by itself. |
| QUARANTINED | 32 | Historical or non-live branch material. It is indexed for provenance and must not be imported as current physical support without explicit branch promotion. |
| **Total** | **502** | **57 modules.** |

These labels are audit classifications, not replacements for the project's epistemic tags [P], [D], [E], [A], [C], [O], [X]. PARTIAL does not mean wrong; it means the physical proof obligation is not complete. PURE-MATH is not a defect where the work is intentionally abstract. QUARANTINED is not a verdict that historical mathematics is false; it prevents branch confusion.

## 3. Physical ontology by research sector

### 3.1 Galaxy dynamics: the live μ_std law

**Physical system.** A galaxy's baryonic matter distribution and gravitational field in the low-acceleration, outer-disk/rotation-curve regime.

**Variables.**
- g = |∇Φ|: magnitude of the relevant gravitational acceleration, SI units m s^-2.
- a0: adopted acceleration scale, SI units m s^-2.
- x = g/a0: dimensionless acceleration ratio.
- μ_std(x) = x/sqrt(1+x^2): dimensionless interpolating/constitutive response.
- F_std'(x) = x μ_std(x): the adopted AQUAL normalization convention.

**Current physical scope.** By R1, the galaxy law governs low-acceleration galactic scales and is scored on galaxy catalogs. Newtonian gravity and GR govern the high-acceleration solar-system and intra-galactic interior regimes. R12 says a host acceleration constant across a system is locally free fall; the system responds to the host tide, not to the constant host field as an argument of μ_std. Cassini's solar-system quadrupole is not a gate on the galaxy law.

**What is established.** The calculus of F_std, the response identity, convexity on its stated domain, and several scalar-channel correspondences are formalized. MuStdDuality proves reciprocal-function identities; MuNDuality proves a family identity but explicitly does not select n=2; GalaxyLawInverse proves existence/uniqueness of x μ_std(x)=y only after that algebraic relation is assumed. SPARC and other galaxy analyses supply empirical/data results under their stated samples and pipelines. The exact reported measurement and fit remain attached to their data artifacts; they are not upgraded by formal proofs.

**What is not established.** The shape μ_std is an adopted input [A], not yet selected by an independently derived physical principle. The scale a0 is a declared input [A]. Numerical consistency with cH0/(2π) does not derive the divisor or its mechanism. No derivation in this tranche turns the algebraic interpolation into a full empirical theory on its own.

**Required physical bridge.** Start from the live covariant action and matter coupling; vary it with respect to the physical fields; specify how the metric, scalar and vector/aether variables are normalized; derive the quasistatic galaxy equation and its source; show the Newtonian/high-acceleration limit; identify boundary conditions and conservation laws; then compare predictions to independently calibrated rotation curves, lensing, and other allowed low-acceleration observables. Keep the galaxy regime separate from solar-system tests as R1 requires.

### 3.2 AeST: covariant field content, constraints, and stability

**Physical system.** The live Aether Scalar Tensor (AeST) embedding: spacetime metric, unit timelike vector/aether field, scalar field, their couplings and matter sources. No additional field is to be invented. The symbol Y or calligraphic Y is an action-defined scalar invariant, not a free-standing physical substance.

**Required operational map.**
- Metric g_mu_nu: spacetime geometry; components dimensionless in standard coordinates, with signature and coordinate conventions stated.
- Vector/aether A^mu (or the action's exact notation): preferred timelike direction constrained by its unit-norm condition; specify normalization and constraint implementation.
- Scalar φ: the action's scalar degree of freedom; state its units and any rescaling by a0.
- K_B, K_1, K_2, λ_s, Q_0: couplings/background parameters with dimensions inherited from the normalized action. They cannot be treated as dimensionless by habit; each action convention must declare its dimensions.
- Scalar perturbation δφ, vector perturbation δA_i, spatial metric perturbation h_ij, canonical momenta, lapse and shift: perturbations and ADM variables tied to the chosen foliation and physical initial-value problem.

**What is established in the mapped core.** The μ_std quasistatic free-function derivative can be differentiated explicitly; the total scalar correspondence is constructed conditionally from stated D7 relations; the finite-coupling map has monotonicity/folding thresholds. The Issue 214 covariant-variation record reports symbolic variation checks for a specified Skordis–Złośnik action, including the static-spherical radial currents and the metric-basis stress-tensor chain rule. Its paired spherical BVP sweep is a [D] numerical calculation under that action/branch, but reports a negative condensate-density crossing around 229–230 kpc across several baryonic profiles. That is a physical quantity requiring its own stress-energy definition and energy/stability interpretation; the numerical crossing alone is not proof of an admissible physical condensate. The Issue 184 axisymmetric EFE record reports two-solver numerical convergence for specific AeST/AQUAL ansätze; its Cassini quadrupole values are out-of-domain extrapolations under R1, not a test of μ_std. The coupled 2×2 Fourier matrix file proves conditional algebraic determinant and root statements. The earlier radial constraint bridges give explicit linearized constraint checks in their stated setting.

**What remains open.** The physical origin/selection of the live action and its coupling values; the derivation of all constraints from the live action in each background; the full physical kinetic and gradient signs; characteristic cones and causal propagation; stability on FLRW; and the physical interpretation of asymptotic energy/charges. The finite-coupling SPARC profile is a restricted spherical/aligned/quasistatic/mass-negligible calculation; its own record says held-out data do not prefer the selected finite λ_s over λ_s=0 once the stated nuisance freedom is fitted.

**Required physical bridge.** Normalize the live action in SI or a clearly declared geometric-unit system. Derive Euler–Lagrange equations, primary/secondary constraints, constraint algebra, reduced Hamiltonian, and physical canonical variables. Derive the quadratic action after solving lapse/shift and vector constraints, rather than substituting a Minkowski coefficient into FLRW. Prove the correct GR/Newtonian limits and then compute observables in the exact same physical model.

### 3.3 FLRW/de Sitter cosmology

**Physical system.** A homogeneous expanding spacetime with scale factor a(t), Hubble rate H = adot/a, and scalar/vector/tensor perturbations about that background.

**Variables.**
- a(t): dimensionless scale factor under the usual normalization.
- H: s^-1.
- k_comov, k_phys = k_comov/a: inverse-length wave numbers.
- ω, mass-gap frequencies and friction coefficients: s^-1 or s^-2 as appropriate.
- Background scalar invariants and couplings: dimensions must be lifted from the live action rather than left implicit.

**What the formal tranche proves.** It proves kinematic substitutions and identities involving k_phys, H, the volume factor a^3, and candidate Hubble-friction coefficients. It records candidate kinetic pullbacks and recovers the Minkowski endpoint under their stated assumptions.

**What it explicitly does not prove.** The FLRW quadratic Hamiltonian derived from the live reduced action; the full lapse/shift constraint reduction; the correct coupled scalar/vector mode decomposition; a Mukhanov–Sasaki-type canonical variable; or a physical FLRW/de Sitter stability or instability verdict. The modules themselves preserve these boundaries. The required blocks are: (1) insert the FLRW background into the live reduced Hamiltonian, (2) expand the full perturbation action to quadratic order, (3) derive friction/redshift terms from the time-dependent measure and action, (4) solve the FLRW constraints, and (5) derive the physical-mode decomposition.

**Cosmological constant.** The Ω_Λ = ln 2 preregistered CMB+BAO+SN comparison is a data-consistency result [D]. The conjecture remains [O]. Fit consistency does not mean a covariant action or Friedmann constraint has derived the value.

**Required physical bridge.** Derive background Friedmann equations and their constraint from the live action, including matter/radiation and all boundary terms. Then derive the full second variation and constrained mode equations. Compare expansion history, CMB, BAO, supernova distances, structure growth and lensing using a fixed preregistered likelihood and nuisance model.

### 3.4 Horizon thermodynamics and the acceleration scale

**Physical system.** A uniformly accelerated detector in four-dimensional de Sitter spacetime, with proper acceleration a and background expansion rate H. Distinguish three quantities: the Minkowski Unruh temperature scale, the comoving de Sitter Gibbons–Hawking temperature, and the actual response temperature of an accelerated detector in de Sitter.

The separately defined scales are T_U^M = ħa/(2π c k_B) and T_GH = ħH/(2π k_B). Equating these two expressions is an exact algebraic scale comparison and gives a = cH because the common 2π cancels. It is not, by itself, thermal equilibrium of an accelerated detector in de Sitter: the two expressions refer to different background/observer settings.

For a uniformly accelerated detector in de Sitter, Deser and Levin derive the response-temperature relation
T_dS(a) = ħ/(2π c k_B) sqrt(a² + c²H²)
(Deser & Levin, 1997, DOI: 10.1088/0264-9381/14/9/003). Equivalently, T_dS(a)² = (T_U^M)² + T_GH². This reduces to T_GH for a = 0 and increases above it for nonzero acceleration. Res-Nova's Lean theorem `desitter_detector_temp_sq_eq_unruh_sq_add_gh_sq` formalizes the squared algebraic decomposition after taking this literature relation as input; it does not derive the detector response from the live Res-Nova action.

**Critical boundary.** The canonical relation a0 = cH0/(2π) remains an adopted scale input [A]; its physical origin remains open [O]. The scale-equality theorem `kms_cancellation_equilibrium` proves only that the separately defined Minkowski Unruh and comoving de Sitter GH expressions coincide iff a = cH. It does not describe detector equilibrium in de Sitter and does not derive a0. The de Sitter static-patch lapse vanishing at r = c/H (or r = 1/H in c=1 units) locates the horizon. Positivity of cH/(2π) does not derive its identity with a0. A one-radian cone, circle latitude tanh ψ = 1/(2π), corner-charge normalization, trace-anomaly scaling, and conical-Casimir shape functions are separate inputs/models; the mapped theorems do not force the required latitude.

**Required physical bridge.** To connect a0 to horizon physics, specify the physical observer/detector state, the actual spacetime and worldline, derive the relevant response from quantum fields on that background, and then derive—rather than insert—the constitutive link to the galaxy acceleration from the live covariant action. The detector formula in the cited literature is not a derivation of a0, and a numerical match or inverse calculation of H0 from an assumed a0 relation is not an independent derivation.


### 3.5 Chiral band, rapidity, and Fisher information

**Physical system currently formalized.** A mathematical/statistical construction involving binary probability p, chiral coordinate m = 2p−1, Bernoulli Fisher information, entropy curvature, and hyperbolic rapidity coordinates.

**Established mathematics.** The Bernoulli entropy curvature yields its Fisher-information denominator; changing to m gives the factor-four identity. The Gudermannian identities and rapidity parameterizations are exact. The R3 chiral-band inputs θ = 0.70 and κ = sqrt(0.91) ≈ 0.9539 are adopted rulings.

**Physical gap.** The statistical parameter p, chiral coordinate m, rapidity ψ, and AeST fields are not identified by algebra alone. No physical apparatus, state preparation, dynamical field equation, or experiment in these formal modules selects the Fisher-weighted response as the live gravitational law. The mathematical uniqueness results in μ_std are conditional on the stated Postulate R/chiral-coordinate/normalization premises. MuStdSelection's older ScreenedTail selector is conditional mathematics only: its original Cassini/screening physical premise was superseded by R1 and must not be cited as the present physical selection of μ_std. MuStdFoundations also derives c_parallel²=(x²+2)/(x²+1)>1 for a specified RAQUAL/P(X) scalar completion with a spacelike background. That conditional superluminal result is not the live AeST scalar-speed theorem and must not be transferred to AeST. Theorem A/B variants must not be counted as independent physical corroborations where the source says they encode the same postulate.

**Required physical bridge.** Identify a concrete physical state whose occupancy is p; state what observable estimates p; derive the chiral variable and its dynamics from the live action or a measured process; and demonstrate that the Fisher metric controls a physical response, not just the information geometry of a Bernoulli distribution.

### 3.6 First Rung: held trit, order, and free energy

**Physical system proposed.** A three-state register or physical degree of freedom with a definite/held state and a probabilistic mixture, compared at equal internal energy.

**Established mathematics/thermodynamic accounting.** The free-energy gap follows from F = E−k_B T S, with equal internal energy and the stated entropy assignments. The finite trit/bit results are combinatorial identities.

**Physical gap.** The finite trit file expressly makes no physical claim. FirstRungTension and FirstRungTensionMax prove binary-entropy identities; FirstRungGateChoice exhibits a distinct associative, commutative and idempotent ternary conjunction, so min/max is an adopted gate choice rather than a uniquely forced law. BalancedArithmetic and BalancedArithmeticValuation prove abstract Z/3 and formal-power-series/valuation correspondences; their mapping to a physical carrier remains adopted or open. TritInclusionExclusion and ApproximateTritSieve prove finite combinatorial identities, not physical information storage. The free-energy theorem's source does not identify a real register, material degree of freedom, preparation protocol, readout, reservoir, erasure protocol, or measured work. The accounting identity does not itself prove that any physical trit stores the proposed order.

**Required physical bridge.** Specify a three-state physical implementation, its Hamiltonian and energy degeneracies, state preparation and readout, thermal contact and bath temperature. Derive entropy and free-energy difference from its measured or independently characterized state probabilities. Test reversible preparation/erasure work and fluctuation bounds against k_B T ln2 τ(p).

### 3.7 Hamilgrangian / bulk-boundary interpretation

The live scalar identity F_std(sinh ψ) = ½ sinh ψ cosh ψ − ½ ψ is a valid reparameterization of the same constitutive potential. The mathematical split into two terms is not uniquely physical: adding the same function to both pieces leaves their difference unchanged. “Hamilgrangian” is a coined project term, not a standard Hamiltonian object. The interpretation of its two parts as independent bulk/kinetic and boundary/dissipative channels remains open until a field-level action selects the split, gives both sectors invariant meanings, and makes independent observable predictions.

### 3.8 Observation tier, lensing, and JWST

**Physical system.** Photons and gravitational waves propagate through spacetime geometry sourced by foreground and source systems; observations include redshift, flux, angular size, image positions, lensing magnification, convergence, shear and inferred luminosity/mass.

**Current user ruling.** The research program separates galaxy dynamics (the galaxy's own low-acceleration dynamics) from the observation tier (how signals from galaxies propagate to the observer). The optical-map construction is an open physical model, not a completed derivation.

**Existing constraints/data.** The observation-tier directive records the single-metric/GW-speed and distance-duality requirements. The formal ITT_Lensing module is only a conditional inequality: it assumes G_uv=κ(T_baryon+T_chi) and T_chi≥0, and defines the sourced component using that same sum; it does not derive a covariant T_chi from a live action. ITT_Definitions is a historical one-component disformal ansatz, not a full tensor metric or current physical photon-coupling model. The spectroscopic catalog records 50 spectra covering 48 unique physical galaxies at z_spec ≥ 10, with the highest listed confirmation at z = 14.4441. The optical-map document also records that its first P-OM-1 weak-lensing claim failed as initially written, a corrected mass-system v2 passed one registered test, and a blind KiDS-Legacy/GAMA run failed or was only conditionally acceptable under an alternate mass-system systematic; the observation model is therefore not a uniformly successful physical derivation. The old CEERS-93316 photometric high-redshift anchor is retired; spectroscopy places it at z = 4.912. The old “141.99 boost” must not be reused as a physical result. The O4 a0(z) test is recorded as CONFOUNDED, not confirmation of horizon scaling.

**Required physical bridge.** Start from null geodesics and the same metric that governs gravitational waves; derive lensing, flux conservation, angular-diameter/luminosity distance and magnification from the metric plus source/selection effects. State whether photon number is conserved and whether there is opacity. Define the geometry factor operationally. Predict a signal that differs from a dark-matter mass model, preregister the statistic and sample, and test against independent lensing, standard candles, BAO and (where available) gravitational-wave lensing.

### 3.9 Unification, spin, E8 and Standard Model claims

**Mathematical objects.** Lie groups/algebras, root systems, representation branching, Stiefel manifolds, Wilson lines, bundle data, and dimensionless Kerr spin/rapidity coordinates.

**Physical referents required.** To become physical claims these must map to a gauge group acting on specified fields, representations of actual particle states, a spacetime or compactification background, a normalized action, gauge couplings, symmetry breaking, anomaly cancellation, mass and mixing matrices, and scattering/decay observables.

**Current boundary.** The string-bridge note constrains the current formal result to finite E8 root-count/product/rank bookkeeping and Cartan/Gram matrix alignment against the pinned Mathlib E8 construction. It explicitly does not prove the E8 root-space identification/decomposition, dimension 248, simplicity, an E8 Lie-algebra isomorphism, or a compactified effective action. SO(3)/Stiefel geometry and other branching/counting identities are mathematical structures. None by itself establishes E8 as a gauge symmetry of nature, derives the Standard Model Lagrangian, reproduces measured couplings/masses, or identifies the constructed bundles with a physical compactification. The Kerr mapping ψ = artanh(a*) is an algebraic reparameterization; identifying the spin parameter with a Lorentz rapidity or deriving a universal spin ceiling requires a physical mechanism and is currently marked as not derived/tested. The corpus distinguishes the adopted chiral-band κ ≈ 0.9539 from the rejected χ_s ≈ 0.9561; these must not be conflated.

**Required physical bridge.** Specify the compactification geometry and fluxes; derive the gauge group, representations, chirality, anomaly cancellation, moduli stabilization, couplings and mass spectrum; compute observables and compare to Standard Model precision data. For Kerr, derive the proposed torque/back-reaction from stress-energy and field equations and compare with measured black-hole spins and accretion states. Root-count coincidences are not enough.

### 3.10 Empirical and computational result lanes

Data results must themselves map to the physical quantity being estimated and to the forward model:
- SPARC/galaxy fits: observed rotation velocities, distances, inclinations, baryonic mass models, nuisance parameters and selection cuts; the derived a0 remains a data estimate under the declared fit model.
- D5 N-body result: bounded enhancement inside the parametrized Vainshtein model and its exact simulation setup. It does not establish all nonlinear evolution or the live cosmological model.
- O3: Ω_Λ = ln2 is within the frozen likelihood threshold for the tested combinations; consistency is not a Friedmann-equation derivation.
- O4: high-redshift a0(z) comparison is confounded; it cannot be quoted as evidence for horizon scaling.
- Bullet-type offsets: the integral relation is data/kinematic bookkeeping conditional on identifying the lensing peak with the collisionless galaxy peak. That identification remains open; no action was varied in the record.

For every data row the physical ontology record should additionally cite the data release, sample definition, calibrations, likelihood, nuisance treatment, forward-model equation, software version, random seed where relevant, and exact output hash. Keep preregistered tests distinct from post-hoc exploration.

## 4. Highest-priority physical closure obligations

1. **One live covariant action.** State all fields, symmetries, units, couplings, matter coupling and boundary terms. Freeze one convention. Derive the complete equations by variation, not by inserting the desired constitutive function.
2. **Constraint and Hamiltonian closure.** Derive primary/secondary constraints, their class/algebra, reduced phase space, asymptotic charges and the physical energy generator. Map every canonical variable to a physical field degree of freedom.
3. **Galaxy-law derivation.** Show whether μ_std follows from the action and physical premises or remains an adopted phenomenological input. Do not describe the adopted input as a first-principles derivation.
4. **FLRW action-level perturbation analysis.** Complete all five missing blocks in §3.3, derive the physical mode equations and kinetic/gradient stability, then assess cosmological observables.
5. **Horizon scale.** Either derive the extra 2π from an explicit physical action/equilibrium mechanism or retain a0 as an adopted input with the divisor origin open.
6. **Optical/observation tier.** Derive the single-metric optical map from null geodesics, photon conservation and the live field equations; give a discriminating preregistered test.
7. **Physical ITT register.** Build and measure the proposed three-state system before claiming that the information/free-energy accounting describes a realized physical mechanism.
8. **SM/E8 and Kerr bridges.** Derive actual particle/gauge dynamics and black-hole back-reaction. Until then, keep representation-theoretic and kinematic results in their mathematical lane.

## 5. Rules for future proof promotion

- A Lean theorem can be [P] mathematically and still have a physical implication [O] or [C].
- [P] for a physical claim requires a named physical system, explicit ontology, units, assumptions, physical bridge, and derived consequence.
- [D] means reproducible data/computation; it does not by itself prove the proposed mechanism.
- [A] means adopted; it must remain visibly an input.
- [C] means conditional on stated physical or model premises.
- [O] means the physical bridge or claim remains open.
- [X] means contradicted/closed with date and evidence.
- PURE-MATH is an honest final classification for results whose only intended object is mathematics; do not invent a physical referent to avoid that label.
- DEFINITION-ONLY and QUARANTINED rows must not be used as physical support.
- Every new proof row must include its own source hash. If the source changes, regenerate/review the physical mapping.

## 6. Coverage and verification limitations

This is the largest directly verified mapping pass completed in this session, but it is **not yet the complete 302-module repository mapping**. It covers 57 modules / 502 theorem-lemma declarations. BLK-3006 assigns other module families to other agents, and the exact source inventory for the 32-module Safa lane was not accessible in this session. The remaining gated modules, Python proofs, numerical scripts, simulation outputs, manuscripts, and dataset/claim ledgers must receive the same treatment.

The proof declarations were inventoried from fetched source files and tied to blob SHAs. A separate claim-level ledger maps 16 major canonical/data/model claims to their source hashes, physical systems, units, status and falsifiers. This session did not run a fresh full Lean build or repository CI. It therefore makes no claim that all modules compile on the current commit, that all workflows pass, or that the model is physically validated. The ledger is an ontology/status map, not a replacement for proof checking, data reproduction, peer review or experiment.

## 7. Primary repository references

- RULINGS.md — governing R1–R14 authority.
- CANON.md — current adopted model and key status boundaries.
- CURRENT_STATE_READ_THIS_FIRST.md — dated current data/result ledger.
- OPEN_PROBLEMS_AND_TESTS.md — explicit physical open problems.
- 02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md — galaxy/high-acceleration scope split.
- 03_observer_jwst/OBSERVATION_TIER_DIRECTIVE_2026-11-25.md — observation-tier ruling.
- 03_observer_jwst/OPTICAL_MAP_v0_2026-11-25.md — open optical map and hard constraints.
- 04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.md and O4_JWST_A0Z_RECORD_2026-11-26.md — cosmological data outcomes and limits.
- PHYSICAL_ONTOLOGY_PROOF_LEDGER_2026-12-12.csv — theorem-level source-linked mapping.
- PHYSICAL_ONTOLOGY_CLAIM_LEDGER_2026-12-12.csv — source-linked physical mapping of 16 major claims/data products.


## Successor proof-ledger snapshot — 2026-12-13

This 2026-12-12 report remains a historical 502-row / 57-module mapping snapshot with its original status table and audit scope preserved. Its successor theorem ledger is `PHYSICAL_ONTOLOGY_PROOF_LEDGER_2026-12-13.csv`, which contains 514 rows across the same 57 source modules: 274 `PARTIAL`, 151 `PURE-MATH`, 57 `DEFINITION-ONLY`, and 32 `QUARANTINED`. The successor refreshes one stale `BalancedArithmetic.lean` source hash, adds eleven new PURE-MATH declarations, and maps the twelve `HorizonScale` declarations individually. It does not extend coverage to the still-uninventoried remainder of the 302-module gated corpus. See `docs/audits/R14_PHYSICAL_PROOF_LEDGER_REFRESH_2026-12-13.md`.

export type EvidenceStatus =
  | "derived"
  | "computed"
  | "cited"
  | "conditional"
  | "open"
  | "refuted"
  | "superseded";

export type StatusTone = "blue" | "amber" | "red" | "slate";

export const releaseState = {
  version: "Public atlas v0.4",
  researchRelease: "Res Nova · flagship v1.8.1 2026-12-03",
  commit: "c71e14b9",
  note: "Aligned on 2026-11-21 under 02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md (Erratum E-16) and OUTSIDE_GALAXIES.md: μ_std with measured a₀ (1.1607 × 10⁻¹⁰ m s⁻²) is the galaxy law scored on galaxies, while ordinary general relativity holds outside galaxies. The agent-written joint Cassini × SPARC gate and solar-system screening chase (working-C = 0.579, tidal x*, duality screen S, ν_6) are withdrawn; computed Saturn extrapolation values stay archived strictly as out-of-domain extrapolation measurements. Coupled AeST Q^4 + running λ_s(Q) passes the 626-bin Planck plik_lite + DESI DR2 BAO Boltzmann fit at 1.35σ (Δχ² = +1.82); unscreened hydrostatic AeST dust overshoots X-COP clusters at R_200 [X]; the Lean suite passes in CI with 0 sorry and standard axioms only; retracted-claim list matches assurance/claims.json (24/24). Updated 2026-11-25: Ω_Λ = ln 2 is consistent with Planck 2018 distance priors + DESI DR2 BAO + Pantheon+ or DES-Dovekie (Δχ² = 1.73 and 1.44 against free ΛCDM) and stays [O] as a conjectured horizon boundary condition; the ΩCDM status check is deposited as Zenodo 10.5281/zenodo.24530683. R.W. Yett's observation-tier directive separates the galaxy-level dynamics (the law above) from a geometric optical effect on how galaxies are observed; optical map v0 is written ([O]). Its first test, the KiDS-1000 weak-lensing RAR, failed as written (χ² = 52/7) and passes on re-test once lens baryons are put on the mass system a₀ was measured on (joint χ² = 17.8/14; early- and late-type galaxies agree); a blind test on new data is still owed. Updated 2026-12-03: the flagship is v1.8.1, 'the☉ry: Geometrically Ordered Dynamics' (Zenodo 10.5281/zenodo.24771223). The canon now has one fixed reference, with R.W. Yett's rulings first (RULINGS R5–R11). The Lean gate now covers the rolled-in import modules (197 roots). Pre-registered high-redshift tests find that a₀ does not track H(z) within RC100 (n = 1 disfavored at 2.9–4.1σ; n = 0 within 1.4σ); a z ≈ 5.6 JWST pair is inconclusive (N = 2). A stickiness test finds that denser galaxies get less boost at fixed acceleration (−3.2σ), and the hot-gas radial-slope test for early types FAILS as pre-registered. Later on 2026-12-03: put on one consistent distance scale, the measured a₀ matches cH₀/2π to within 1–5% (ratio 0.993 on the Planck scale, 1.046 on the distance-ladder scale); the earlier 11.4% gap came from comparing a ladder-scale a₀ with a Planck-scale anchor. The 2π itself stays [O]. In the Bundle I string model, the μ-term is now reduced to one computation: μ is proportional to one singlet field's value, and whether a flat vacuum carries μ is set by the rank of a single quartic form [O]. Updated 2026-12-04: the joint Cassini × SPARC feasibility question is now answered as a bound, not a point — under a uniform prior over the tested admissible μ family the joint credible set is EMPTY (best SPARC-fitting μ gives Q₂ ≈ 3.3× the Cassini band), and every isotropic, single-field, higher-derivative, and AeST-λ_s route is receipted dead; the only surviving direction is an unconstructed shear-selective operator [O]. The hub's observatory claims feed was resynced to assurance/claims.json (9 stale states corrected). On 2026-12-07, the Atlas snapshot pointer was advanced to main 1bcb817f; the manually summarized retracted-claim list was checked against assurance/claims.json and matches all 24 retracted IDs. On 2026-12-11, the Atlas snapshot pointer was advanced to main c71e14b9; the retracted-claim list was re-verified against assurance/claims.json (24/24 match, 62 total claims). This is metadata synchronization only; no scientific claim or RY ruling is promoted by this update.",
  links: {
    github: "https://github.com/Mega-Therion/Res-Nova",
    zenodo: "https://doi.org/10.5281/zenodo.21969121",
    orcid: "https://orcid.org/0009-0001-1303-7190",
    claimRegistry:
      "https://github.com/Mega-Therion/Res-Nova/blob/main/CLAIM_EVIDENCE_LEDGER.md",
    releaseManifest:
      "https://github.com/Mega-Therion/Res-Nova/blob/main/RELEASE_CHECKLIST.md",
  },
};

export const stats = [
  {
    value: "175",
    label: "SPARC galaxies in the T1 baseline",
    detail: "3,391 kinematic points",
  },
  {
    value: "98",
    label: "Lean targets in the current gate",
    detail: "98/98 in CI on 2026-11-21 (lean-gate, 0 sorry)",
  },
  { value: "6", label: "evidence states", detail: "from derived to refuted" },
  {
    value: "1",
    label: "research atlas",
    detail: "one place to read, inspect, and reproduce",
  },
];

export const pillars = [
  {
    id: "questions",
    index: "01",
    eyebrow: "The gap",
    title: "Where do the equations stop being enough?",
    description:
      "Res Nova begins with the places where established frameworks remain phenomenologically successful but conceptually or computationally incomplete: galaxy-scale dynamics, covariant completion, and the translation from mathematical structure to observation.",
    status: "open" as EvidenceStatus,
    tone: "amber" as StatusTone,
    links: ["Open problems", "Research timeline"],
  },
  {
    id: "theory",
    index: "02",
    eyebrow: "The construction",
    title: "A bridge from an effective action to measurable dynamics",
    description:
      "The live program studies a corrected interpolation branch, its weak-field behavior, and a genuine AeST covariant completion. The key distinction is not only what can be written down, but what survives the tests that follow.",
    status: "conditional" as EvidenceStatus,
    tone: "amber" as StatusTone,
    links: ["Theory map", "Evidence atlas"],
  },
  {
    id: "evidence",
    index: "03",
    eyebrow: "The test",
    title: "Every bridge must end at a checkable artifact",
    description:
      "Claims are paired with data, code, formal statements, literature, and explicit limitations. A result is never promoted merely because it appears in the corpus; its evidence status travels with it.",
    status: "computed" as EvidenceStatus,
    tone: "blue" as StatusTone,
    links: ["Data & methods", "Publications"],
  },
];

export const claims = [
  {
    id: "CLM-A0-01",
    status: "computed" as EvidenceStatus,
    tone: "blue" as StatusTone,
    domain: "galaxy dynamics",
    title: "T1 measures a₀ across all 175 SPARC galaxies",
    summary:
      "[D] The distance-corrected T1 baseline reports a₀ = 1.1607 × 10⁻¹⁰ m s⁻² across all 175 SPARC galaxies and 3,391 kinematic points, with a 95% interval [9.72, 12.95] × 10⁻¹¹. The non-flow T3 treatment is 1.16306 × 10⁻¹⁰ m s⁻². This is an empirical comparison object, not a derivation from horizon thermodynamics.",
    source:
      "02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json; A0_PREDICTION_AUDIT_2026-09-16.md",
    limitation:
      "The a₀ → H₀ inversion is ladder-covariant, not an independent prediction; maser-anchored geometric distances are the named path to independence.",
  },
  {
    id: "CLM-MU-01",
    status: "conditional" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "theory",
    title: "The surviving interpolation branch is μstd(x) = x / √(1 + x²)",
    summary:
      "The current state treats μstd as the live branch after the previous μdual(x) = x/(1+x) closure was falsified by its solar-system behavior. The structural uniqueness argument remains conditional on its stated postulates.",
    source:
      "TARGET_D1_SUPPLEMENT_MU_STD_REBUILD.md; TARGET_D2_SUPPLEMENT_MU_STD_UNIQUENESS.md",
    limitation:
      "A conditional uniqueness theorem does not explain why nature must choose the postulated structure.",
  },
  {
    id: "CLM-AEST-01",
    status: "conditional" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "covariant completion",
    title: "AeST is the live covariant completion under review",
    summary:
      "The corrected program uses a scalar-sector AeST action with minimal matter coupling. Tensor-speed and selected weak-field claims are separated from unresolved post-Newtonian, screening, and nonlinear cosmology work. In the spherical quasistatic limit, the scalar function whose total law is μ_std is single-valued and meets both static ghost conditions for λ_s < 11.28. D9's function stays the one in use.",
    source:
      "TARGET_D7_COVARIANT_COMPLETION.md; TARGET_D8_TENSOR_SPEED.md; AEST_TOTAL_SCALAR_CORRESPONDENCE_2026-10-14.md",
    limitation:
      "Downstream calculations inherited from the retired vector/disformal action are not current evidence. A stage-2 search proposed a no-go. That no-go was not adopted. D7 stays open.",
  },
  {
    id: "CLM-LEAN-01",
    status: "derived" as EvidenceStatus,
    tone: "blue" as StatusTone,
    domain: "formal verification",
    title: "Lean checks encoded mathematical statements, not physical adequacy",
    summary:
      "The formalization suite is a machine-checkable boundary around selected definitions and theorems. The repository explicitly records where assumptions enter as structure fields or hypotheses.",
    source: "05_lean_formalization/; THEORY_ASSUMPTION_AUDIT.md",
    limitation:
      "Elaboration and standard axiom footprints do not prove that the encoded definitions model nature.",
  },
  {
    id: "CLM-HORIZON-01",
    status: "conditional" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "horizon selection",
    title: "No principle yet selects the Hubble horizon for a₀",
    summary:
      "[O-sharp] Only the Hubble/apparent-horizon radius with the quasi-static temperature T = ħH/2π fits the distance-robust a₀. That temperature drops a term that is 0.24 today; keeping it (the Kodama–Hayward temperature) gives an excluded a₀, so the step is circular. a₀(z) decides: 1.79× (Hubble), 0.96× (Kodama) or 1.00× (Λ) at z = 1.",
    source: "HORIZON_SELECTION_AUDIT_2026-09-16.md",
    limitation:
      "A local galaxy-channel coupling to the global FLRW expansion remains open and must be tested by high-redshift data.",
  },
  {
    id: "CLM-A0Z-01",
    status: "open" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "redshift test",
    title: "The horizon-tied a₀(z) corollary is constrained, not excluded",
    summary:
      "[O] RC100 (100 galaxies, anchored on non-flow T3) misses both 2-bin 95% corollary intervals in opposite directions: a flat shape where H(z) rises, with Δχ² = 8.9–19.8 stat-only against the Hubble form. Verdict: CONSTRAINED, NOT EXCLUDED. Beam smearing is now tested: its allowed bias moves ln a₀ by at most −0.085 across z = 0.6–2.6, against +1.026 for the Hubble shape. The shape depends on the pressure-support correction: n = −0.28 at the published Burkert scale, and the Hubble shape enters the 95% interval only at three times that scale or more.",
    source:
      "A0_HIGHZ_MEASUREMENT_2026-09-16.md; A0_HIGHZ_COROLLARY_COMPARISON_2026-09-17.md; scripts/a0_highz_resolution_test.py; scripts/a0_highz_pressure_scale_test.py",
    limitation:
      "The live two-sided falsifier needs geometric cross-method calibration, an fDM prior independent of redshift, and a measured pressure-support scale. A first literature pass points to a correction below Burkert's, not three times above it.",
  },
  {
    id: "CLM-SPARC-TIER0",
    status: "computed" as EvidenceStatus,
    tone: "blue" as StatusTone,
    domain: "galaxy dynamics",
    title: "The horizon anchor fits SPARC worse than the literature a₀",
    summary:
      "[E] Under one μ_std, PARAMETER_LEDGER.json reports a tier-0 median reduced χ² of 11.08 for the horizon anchor and 9.93 for the literature a₀ = 1.2×10⁻¹⁰ m s⁻², on 3375 points. The comparison is the scale, not a second interpolating function.",
    source:
      "02_galaxy_dynamics/PARAMETER_LEDGER.json; 02_galaxy_dynamics/SPARC_MU_STD_RECOMPUTE_2026-09-12.md",
    limitation:
      "Tier 0 fixes distance and inclination. It is not the tier-1 nuisance fit, where the two medians are 3.36 and 3.41.",
  },
  {
    id: "CLM-CASSINI-01",
    status: "conditional" as EvidenceStatus,
    tone: "slate" as StatusTone,
    domain: "domain boundary",
    title: "Solar-system domain boundary: ordinary GR holds outside galaxies",
    summary:
      "Under 02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md (Erratum E-16) and OUTSIDE_GALAXIES.md (FRONT.md Blocks 2–3), μ_std(x) = x/√(1+x²) with measured a₀ is the galaxy law scored on galaxies, while ordinary general relativity holds outside galaxies (the solar system and vacuum light cones). The agent-written joint Cassini × SPARC gate and solar-system screening chase (duality screen S, tidal x*, Oort working-C = 0.579, ν_6) are withdrawn. Extrapolating the galaxy formula into the Milky Way external field at Saturn yields Q₂ = 15.4–19.9 × 10⁻²⁷ s⁻² against Park et al. (2026); those numbers remain archived strictly as out-of-domain extrapolation measurements marking where Block 3 stops, not as failures of the galaxy law.",
    source:
      "02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md; OUTSIDE_GALAXIES.md; FRONT.md; audits/2026-11-21/HILL_SPHERE_EFE_BVP.md; 02_galaxy_dynamics/CASSINI_EFE_QUADRUPOLE_2026-09-27.md",
    limitation:
      "Out-of-domain solar-system extrapolation measurement only; Cassini Q₂ is not a gate on μ_std, a₀, or SPARC, and μ_std is never retuned to move Saturn extrapolation numbers.",
  },
  {
    id: "CLM-MU-RETIRED",
    status: "superseded" as EvidenceStatus,
    tone: "red" as StatusTone,
    domain: "correction history",
    title: "μdual(x) = x/(1+x) is preserved as a falsified branch",
    summary:
      "The prior closure remains in the archive so the correction is auditable. It is not part of the live theory and must not be used to support current solar-system or redshift claims.",
    source: "CURRENT_STATE_READ_THIS_FIRST.md; CLAIM_EVIDENCE_LEDGER.md",
    limitation: "Historical presence is provenance, not endorsement.",
  },
];

export const claimRegistryState = {
  source: "CLAIM_EVIDENCE_LEDGER.md",
  release: releaseState.researchRelease,
  commit: releaseState.commit,
  snapshotDate: "2026-12-07",
  totalClaims: claims.length,
  statuses: {
    derived: claims.filter(claim => claim.status === "derived").length,
    computed: claims.filter(claim => claim.status === "computed").length,
    conditional: claims.filter(claim => claim.status === "conditional").length,
    open: claims.filter(claim => claim.status === "open").length,
    refuted: claims.filter(claim => claim.status === "refuted").length,
    superseded: claims.filter(claim => claim.status === "superseded").length,
  },
} as const;

/** Claims the registry (assurance/claims.json) marks `retracted`, summarized by hand.
 *  A test (retracted-claims.test.ts) fails if this list and the registry disagree. */
export const retractedClaims = [
  {
    id: "CLM-05",
    title: "The 382-parameter SPARC fit is not the current fit",
    detail:
      "It is historical. The matched Tier 1 comparison uses 374 nuisance parameters.",
  },
  {
    id: "CLM-12",
    title: "Padé[1/1] uniqueness of F_dual excludes μ_std (retired branch)",
    detail:
      "Retired 2026-11-18: Padé[1/1] minimality uniquely forces the falsified μ_dual = x/(1+x), placing irrational μ_std outside the class.",
  },
  {
    id: "CLM-13",
    title: "Fisher identity F'² I(μ) = x³ characterizes μ_dual only",
    detail:
      "Retired 2026-11-18: holds for μ_dual = x/(1+x) and fails for live μ_std by the factor x + √(1+x²).",
  },
  {
    id: "CLM-15",
    title: "The anti-drift gate u ≥ γ ⇔ χ ≥ θ is false",
    detail:
      "The steady-state coherence is not monotonic; θ is a ceiling on coherence, not a gate.",
  },
  {
    id: "CLM-D2-00",
    title: "First-principles Padé uniqueness selects μ_dual, not μ_std",
    detail:
      "Retired 2026-11-18: the four adopted postulates include Padé[1/1], which excludes μ_std; replaced by Postulate R (CLM-PR-01).",
  },
  {
    id: "CLM-D2-01",
    title: "Four-constraint F_dual uniqueness is retired",
    detail:
      "Retired 2026-11-18: internally valid theorem about μ_dual = x/(1+x), not the live μ_std galaxy law.",
  },
  {
    id: "CLM-D2-02",
    title: "Unique Padé[1/1] rational interpolation applies to μ_dual only",
    detail:
      "Retired 2026-11-18: μ_std is irrational and cannot arise from rational Padé[1/1] selection.",
  },
  {
    id: "CLM-D2-03",
    title: "Bayesian odds-ratio inverse μ(odds(p)) = p holds for μ_dual only",
    detail:
      "Retired 2026-11-18: fails for live μ_std everywhere except p = 0 and p = 1.",
  },
  {
    id: "CLM-D2-04",
    title: "TARGET_D2 Fisher-information identity selects μ_dual only",
    detail:
      "Retired 2026-11-18: identical to CLM-13; holds for retired μ_dual and fails for μ_std.",
  },
  {
    id: "CLM-D3-01",
    title: '"1137× below Cassini"',
    detail:
      "A category error: 1 − μ and γ − 1 are not comparable. The live figure is a MOND correction of about 2 × 10⁻⁸ at Earth.",
  },
  {
    id: "CLM-D3-03",
    title: "Vainshtein screening puts Q₂ 119× below the Cassini bound",
    detail:
      "Retracted 2026-09-30: computed with the retired F_dual action, and no GW170817-safe Vainshtein screen is available. Re-scoped 2026-11-21 (Erratum E-16): ordinary GR holds outside galaxies and Cassini Q₂ is not a gate on μ_std.",
  },
  {
    id: "CLM-D3-05",
    title: "γ = β = 1 with Cassini and MESSENGER margins",
    detail:
      "Void: derived for an Einstein-aether action that was not the AeST action.",
  },
  {
    id: "CLM-D5-02",
    title: "0.23% structure-growth suppression (F''/F' ≈ 0.00233)",
    detail:
      "Retired 2026-11-18: wrong derivative formula (off by 87×) evaluated on the deleted x₀ = 5.67 vector background.",
  },
  {
    id: "CLM-D6-03",
    title: "A strong-coupling scale of about 10⁻¹⁰ eV",
    detail:
      "A unit error. The correct scale is about 1.8 meV, a 110 μm range, which is lab-accessible.",
  },
  {
    id: "CLM-D7-01",
    title: "The RMOND action with F_dual is written and verified",
    detail:
      "Superseded 2026-09-12: written against a vector field, not the scalar AeST field.",
  },
  {
    id: "CLM-D7-02",
    title: "Background Friedmann equations are unmodified",
    detail:
      "Void 2026-09-12: the calculation it rested on does not apply under the corrected AeST action.",
  },
  {
    id: "CLM-D7-03",
    title: "Linear screening factor F″/F′ ≈ 0.00233",
    detail:
      "Void 2026-09-12: computed from a field the action does not contain.",
  },
  {
    id: "CLM-D7-05",
    title: "Natural O(1) couplings satisfy all constraints",
    detail:
      "Void 2026-09-12: those couplings do not exist in the corrected AeST action.",
  },
  {
    id: "CLM-D7-06",
    title: "Exact PPN γ, β for specific couplings",
    detail:
      "Superseded: γ = 1 follows from Ψ = Φ in the Skordis–Złośnik embedding, not from couplings.",
  },
  {
    id: "CLM-D9-01",
    title: "The D9 embedding normalization",
    detail:
      "Corrected 2026-09-12: a factor-of-2 prefactor disagreement, and ã₀ had been conflated with a₀.",
  },
  {
    id: "CLM-Z-R1",
    title: "κ = 0.9539 emerges from the theory",
    detail:
      "Retracted by the 2026-10-11 Zenodo audit: κ = √(θ(2 − θ)) at θ = 0.70 is an input relation, and ξ is tuned to it.",
  },
  {
    id: "CLM-Z-R2",
    title:
      "The acceleration relation is derived, and the SPARC fits use no per-galaxy freedom",
    detail:
      "Retracted by the 2026-10-11 Zenodo audit: μ is an irreducible input and the live comparison is the μ_std parameter ledger.",
  },
  {
    id: "CLM-Z-R3",
    title: "θ or χ equals 1/√2",
    detail:
      "Retracted by the 2026-10-11 Zenodo audit: θ = 0.70 is the settled input; 1/√2 is the band's lower wall.",
  },
  {
    id: "CLM-19",
    title: "The lepton and quark mass predictions",
    detail:
      "Withdrawn 2026-10-03: the Lean modules fit measured masses; they do not predict them.",
  },
];

export const workstreams = [
  {
    id: "foundations",
    label: "Foundations",
    short:
      "Definitions, assumptions, and the boundary of what is being claimed.",
    status: "conditional" as EvidenceStatus,
    progress: 72,
    color: "#79d7e8",
  },
  {
    id: "weak-field",
    label: "Weak-field dynamics",
    short:
      "Interpolation functions, AQUAL behavior, and galaxy-scale observables.",
    status: "computed" as EvidenceStatus,
    progress: 68,
    color: "#82aaff",
  },
  {
    id: "covariant",
    label: "Covariant completion",
    short:
      "AeST action, tensor speed, stability, and post-Newtonian constraints.",
    status: "conditional" as EvidenceStatus,
    progress: 46,
    color: "#f1b86a",
  },
  {
    id: "cosmology",
    label: "Cosmological sector",
    short:
      "Background and linear behavior, with nonlinear structure formation open.",
    status: "open" as EvidenceStatus,
    progress: 34,
    color: "#c49af7",
  },
  {
    id: "verification",
    label: "Formal verification",
    short:
      "Machine-checkable statements, target inventories, and assumption audits.",
    status: "derived" as EvidenceStatus,
    progress: 78,
    color: "#75d6a0",
  },
];

export const publications = [
  {
    type: "Canonical manuscript",
    year: "2026",
    title:
      "Dual-Channel Variational Closure, Covariant Completion, and a Reproducible SPARC Benchmark",
    summary:
      "The current manuscript lineage, undergoing correction and scope alignment around the live μstd/AeST state.",
    href: "https://github.com/Mega-Therion/Res-Nova",
    tag: "In correction",
  },
  {
    type: "Formalization",
    year: "2026",
    title: "Lean 4 verification suite and assumption audit",
    summary:
      "A machine-checkable layer for selected definitions and theorems, paired with explicit documentation of hypotheses.",
    href: "https://github.com/Mega-Therion/Res-Nova/tree/main/05_lean_formalization",
    tag: "Open source",
  },
  {
    type: "Research release",
    year: "2026",
    title: "Res Nova evidence and reproducibility corpus",
    summary:
      "Claims, datasets, verification runs, empirical scripts, correction records, and release metadata.",
    href: "https://doi.org/10.5281/zenodo.21969121",
    tag: "Archive",
  },
];

export const datasets = [
  {
    name: "SPARC galaxy dynamics",
    scope: "175 galaxies · 3,391 kinematic points",
    artifact:
      "A0_DISTANCE_CORRECTED_2026-09-16.json · A0_PREDICTION_AUDIT_2026-09-16.md",
    provenance:
      "T1 baseline over all 175 SPARC galaxies; T3 non-flow comparison is 1.16306 × 10⁻¹⁰ m s⁻².",
    color: "#79d7e8",
  },
  {
    name: "Intermediate-redshift test",
    scope: "RC100 · 100 galaxies · two redshift bins",
    artifact:
      "A0_HIGHZ_MEASUREMENT_2026-09-16.md · A0_HIGHZ_COROLLARY_COMPARISON_2026-09-17.md",
    provenance:
      "Horizon corollary is constrained, not excluded; calibration and beam-smearing limits remain explicit.",
    color: "#f1b86a",
  },
  {
    name: "Lean formalization",
    scope: "66 current gate targets",
    artifact: "05_lean_formalization/verify_all_proofs.sh",
    provenance:
      "Pinned modules, target inventory, verification runs, and assumption audit.",
    color: "#82aaff",
  },
];

export const timeline = [
  {
    date: "2026 · 08",
    title: "The corpus becomes an auditable research package",
    body: "Claim ledgers, verification runs, release checklists, and formal inventories become first-class artifacts.",
  },
  {
    date: "2026 · 09 · 12",
    title: "The correction changes the live branch",
    body: "The μdual solar-system failure is documented, the old covariant downstream is retired, and μstd becomes the surviving branch.",
  },
  {
    date: "2026 · 09 · 16",
    title: "The research state is realigned",
    body: "The current-state documents separate derived algebra, empirical measurements, conditional bridges, open problems, and historical results.",
  },
  {
    date: "2026 · 09 · 17",
    title: "The horizon question is sharpened",
    body: "The FLRW apparent horizon becomes the candidate home of the Hubble-form scale, while the RC100 high-z test becomes a constrained two-sided falsifier rather than an exclusion.",
  },
  {
    date: "2026 · 10 · 03",
    title:
      "Out-of-domain extrapolations and the tier-0 comparison are stated up front",
    body: "SPARC tier-0 medians under μ_std (11.08 horizon anchor vs. 9.93 literature a₀) and D7 branch status are stated alongside the archived Saturn extrapolation numbers.",
  },
  {
    date: "2026 · 11 · 21",
    title:
      "Scope realigned, Q⁴ Boltzmann fit closed, and 98 Lean targets green",
    body: "GALAXY_LAW_SCOPE_2026-11-21.md (Erratum E-16) withdraws the joint Cassini × SPARC gate: μ_std is scored on galaxies and ordinary GR holds outside galaxies. Coupled Q⁴ clears Planck + DESI DR2 BAO at 1.35σ; 98/98 Lean targets compile with 0 sorry.",
  },
  {
    date: "Now",
    title: "A public atlas makes the program legible",
    body: "This site is the cold-reading layer: a map from questions to theory to evidence to the next test.",
  },
];

export const statusMeta: Record<
  EvidenceStatus,
  { label: string; tone: StatusTone; description: string }
> = {
  derived: {
    label: "[D] Derived",
    tone: "blue",
    description: "Follows from stated definitions and assumptions.",
  },
  computed: {
    label: "[D] Computed",
    tone: "blue",
    description: "Generated from a declared dataset and analysis procedure.",
  },
  cited: {
    label: "[C] Cited",
    tone: "slate",
    description: "Imported from external literature or public source material.",
  },
  conditional: {
    label: "[C] Conditional",
    tone: "amber",
    description: "Depends on an explicit model choice or unresolved premise.",
  },
  open: {
    label: "[O] Open",
    tone: "amber",
    description: "A live question, pending derivation, data, or simulation.",
  },
  refuted: {
    label: "[X] Refuted",
    tone: "red",
    description: "A contradiction or failed test is preserved in the record.",
  },
  superseded: {
    label: "[X] Superseded",
    tone: "red",
    description: "Historical state retained for provenance, not current use.",
  },
};

export const chartData = [
  { label: "Tier 0 median", value: 11.08, live: 11.08, comparison: 9.93 },
  { label: "Tier 1 median", value: 3.36, live: 3.36, comparison: 3.41 },
  { label: "Tier 1 mean", value: 5.63, live: 5.63, comparison: 5.63 },
];

export const a0Measurement = {
  t1: {
    label: "T1 · all 175 SPARC",
    value: 1.1607e-10,
    lo: 9.72e-11,
    hi: 12.95e-11,
    n: "3,391 points",
  },
  t3: { label: "T3 · non-flow", value: 1.16306e-10 },
} as const;

export function muStd(x: number) {
  return x / Math.sqrt(1 + x * x);
}

export function muDual(x: number) {
  return x / (1 + x);
}

export function horizonScale(z: number, omegaM = 0.3, omegaL = 0.7) {
  return Math.sqrt(omegaM * (1 + z) ** 3 + omegaL);
}

export function gMondStd(gbar: number, a0 = a0Measurement.t1.value) {
  if (gbar <= 0) return 0;
  const y = gbar / a0;
  const u = (y * y + y * Math.sqrt(y * y + 4)) / 2;
  return a0 * Math.sqrt(Math.max(0, u));
}

export function gMondDual(gbar: number, a0 = a0Measurement.t1.value) {
  if (gbar <= 0) return 0;
  return 0.5 * (gbar + Math.sqrt(gbar * gbar + 4 * gbar * a0));
}

export function gDeepMond(gbar: number, a0 = a0Measurement.t1.value) {
  return Math.sqrt(Math.max(0, gbar * a0));
}

export const glossary = [
  {
    term: "AQUAL",
    definition:
      "A nonlinear weak-field formulation used here as the bridge between an effective action and galaxy-scale acceleration.",
  },
  {
    term: "AeST",
    definition:
      "The corrected covariant completion under review in the live research state.",
  },
  {
    term: "SPARC",
    definition:
      "Spitzer Photometry and Accurate Rotation Curves, a public galaxy rotation-curve dataset.",
  },
  {
    term: "Evidence status",
    definition:
      "A label describing how a claim is supported, not a score of how important it sounds.",
  },
];

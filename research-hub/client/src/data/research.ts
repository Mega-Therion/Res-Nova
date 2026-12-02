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
  researchRelease: "Res Nova · scope & audit alignment 2026-12-02",
  commit: "dc164807",
  note: "Aligned under 02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md (Erratum E-16) and OUTSIDE_GALAXIES.md (clarified 287ea4b0): μ_std with measured a₀ (1.1607 × 10⁻¹⁰ m s⁻²) is the galaxy law scored on galaxies, while ordinary Newtonian gravity and GR govern the high-acceleration interior regime (local, solar-system, and intra-galactic interior). The agent-written joint Cassini × SPARC gate and solar-system screening chase (working-C = 0.579, tidal x*, duality screen S, ν_6) are withdrawn; computed Saturn extrapolation values stay archived strictly as out-of-domain extrapolation measurements. In cosmology, a coupled AeST Q^4 + running λ_s(Q) Planck plik_lite + DESI DR2 BAO Boltzmann fit (1.35σ, Δχ² = +1.82) is reported in the corpus but not yet verified with an independent receipt in assurance/claims.json; unscreened hydrostatic AeST dust overshoots X-COP clusters at R_200 [X], tidal-AeST fails X-COP at pre-registered x_H,low = 154 and independent Li et al. (2024) eROSITA clusters at post-hoc x_H,low = 250, single-invariant ℱ(𝒴) K-mouflage screening fails [X], ν_6 Pass-3 fails on SPARC, and D9 scalar-channel profiling (#291) shows finite λ_s does not beat λ_s = 0 on held-out SPARC galaxies. Constitutive-selection audit #289 confirms the live covariant action admits an infinite family μₙ and leaves μ_std as an adopted galaxy axiom [A] (Postulate R, CLM-PR-01). Ω_Λ = ln 2 stays [O] (Zenodo 10.5281/zenodo.24530683); optical map v0 ([O]) passed P-OM-1 v2 on seen KiDS-1000 data (χ² = 17.8/14) but failed the pre-registered KiDS-Legacy DR5 + GAMA DR4 blind run (χ² = 99.77/28, passing within mass systematic only for late types or at Q_ETG = 1.4 under Hartlap); JWST/NIRSpec O4 a₀(z) is CONFOUNDED. The Navier–Stokes lane was archived (archive/navier-stokes-lane-2026-12-01), 16 imported Chyren modules and 6 SM-from-ITT modules sit as adjacent Lean targets (128 target modules in verify_all_proofs.sh), and the retracted-claim list matches assurance/claims.json (24/24).",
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
    value: "128",
    label: "Lean target modules in the current gate",
    detail: "Canon + adjacent targets in verify_all_proofs.sh (NS lane archived 2026-12-01)",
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
    title: "The surviving interpolation branch is μstd(x) = x / √(1 + x²) (adopted axiom)",
    summary:
      "The live branch uses μ_std after the previous μ_dual(x) = x/(1+x) closure and its three uniqueness routes (CLM-12, CLM-13, CLM-D2-00..04) were retired. Under constitutive-selection audit #289 and Postulate R (CLM-PR-01), the covariant action leaves an infinite admissible family μₙ = x/(1+xⁿ)^{1/n} (q3_action_forces_mu.json), so μ_std is adopted empirically on galaxies (CLM-D2-06) rather than derived.",
    source:
      "assurance/claims.json#CLM-PR-01; TARGET_D2_SUPPLEMENT_MU_STD_UNIQUENESS.md; audits/2026-12-01/constitutive-selection-and-scope-audit.md",
    limitation:
      "Adopted galactic axiom [A], not a first-principles uniqueness derivation; MuNDuality.lean confirms duality holds for every n.",
  },
  {
    id: "CLM-AEST-01",
    status: "conditional" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "covariant completion",
    title: "AeST is the live covariant completion under review",
    summary:
      "The corrected program uses a scalar-sector AeST action with minimal matter coupling (CLM-D7-07). In the spherical quasistatic limit, the scalar function whose total law is μ_std is single-valued and meets static ghost conditions for λ_s < 11.28 (CLM-D9-03). However, single-invariant ℱ(𝒴) K-mouflage screening fails [X], ν_6 Pass-3 fails on SPARC, tidal-AeST fails X-COP at pre-registered x_H,low = 154 and Li et al. (2024) eROSITA at post-hoc x_H,low = 250, and D9 SPARC profiling (#291) shows finite λ_s does not beat λ_s = 0 on held-out galaxies.",
    source:
      "assurance/claims.json#CLM-D7-07, CLM-D9-02, CLM-D9-03; 02_galaxy_dynamics/D9_SPARC_PROFILE_2026-12-01.md; exploration/tidal_aest_empirical_blitz/README.md",
    limitation:
      "Downstream calculations from the retired vector/disformal action are excluded. λ_s is profiled rather than derived, second-derivative screening stays [O], and D7 remains open.",
  },
  {
    id: "CLM-LEAN-01",
    status: "derived" as EvidenceStatus,
    tone: "blue" as StatusTone,
    domain: "formal verification",
    title: "Lean checks encoded mathematical statements, not physical adequacy",
    summary:
      "The formalization suite (CLM-08, CLM-D9-02) is a machine-checkable boundary across 128 declared target modules in verify_all_proofs.sh (canon + adjacent Chyren/SM-from-ITT targets; the Navier–Stokes lane was archived 2026-12-01). Modules under imports/ are quarantined and cannot satisfy [P] citations.",
    source: "05_lean_formalization/verify_all_proofs.sh; THEORY_ASSUMPTION_AUDIT.md; IMPORTS_PLACEMENT_MAP.md",
    limitation:
      "Elaboration and standard axiom footprints do not prove that encoded definitions model nature; conditional theorems (e.g. CLM-17, CLM-18) explicitly declare their assumed hypotheses.",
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
    title: "The horizon-tied a₀(z) corollary is constrained and JWST is confounded",
    summary:
      "[O] RC100 (100 galaxies, anchored on non-flow T3) shows a flat shape where H(z) rises (Δχ² = 8.9–19.8 stat-only against the Hubble form; n = −0.28). On 2026-11-26, the resolved JWST/NIRSpec run (MSA-3D + ALPINE-CRISTAL-JWST) returned CONFOUNDED across all 11 variants: shape-only Δχ²_shape = −4.82 (n = +0.15, 4-bin RC100+JWST n = −0.34), governed by radial-normalization vs. a₀(z) degeneracy.",
    source:
      "A0_HIGHZ_MEASUREMENT_2026-09-16.md; A0_HIGHZ_COROLLARY_COMPARISON_2026-09-17.md; 04_cosmology/O4_JWST_A0Z_RECORD_2026-11-26.md",
    limitation:
      "Reconciled O4 remains unseparated / confounded pending geometric cross-method calibration, an independent fDM prior, and breaking the radial-normalization degeneracy.",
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
    title: "High-acceleration domain boundary: ordinary Newtonian gravity and GR hold",
    summary:
      "Under 02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md (Erratum E-16) and OUTSIDE_GALAXIES.md (FRONT.md Blocks 2–3), μ_std(x) = x/√(1+x²) with measured a₀ is the galaxy law scored on galaxies, while ordinary Newtonian gravity and GR govern the high-acceleration interior regime (local, solar-system, and intra-galactic interior). The agent-written joint Cassini × SPARC gate and solar-system screening chase (duality screen S, tidal x*, Oort working-C = 0.579, ν_6) are withdrawn. Extrapolating the galaxy formula into the Milky Way external field at Saturn yields Q₂ = 1.67–1.72 × 10⁻²⁶ s⁻² at anchor a₀ (+8.4 to +8.7σ against Park et al. 2026, or 15.4–19.9 × 10⁻²⁷ s⁻² across anchors); those numbers remain archived strictly as out-of-domain extrapolation measurements marking where Block 3 stops, not as failures of the galaxy law.",
    source:
      "assurance/claims.json#CLM-Z-03; 02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md; OUTSIDE_GALAXIES.md; 02_galaxy_dynamics/CASSINI_EFE_QUADRUPOLE_2026-09-27.md",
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
  {
    id: "CLM-PR-01",
    status: "open" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "postulate ledger",
    title: "Postulate R: μ_std is adopted empirically rather than forced by action",
    summary:
      "[O] Replaces the three retired Padé/Fisher/odds uniqueness routes (CLM-12, CLM-13, CLM-D2-00..04). μ_std(x) = x/√(1+x²) is selected empirically by SPARC within the lⁿ family near n ≈ 2 and by L² quadrature, with no derivation from the covariant action (Q3 admits any μₙ).",
    source:
      "assurance/claims.json#CLM-PR-01; audits/2026-12-01/constitutive-selection-and-scope-audit.md",
    limitation:
      "Open until an independent covariant principle (causal structure, spectral action, or symmetry) selects n = 2 without galactic data.",
  },
  {
    id: "CLM-D5-03",
    status: "conditional" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "cosmological sector",
    title: "Cosmological perturbations and CMB fits remain reported or inconclusive",
    summary:
      "The coupled AeST Q^4 + running λ_s(Q) Boltzmann fit to Planck plik_lite + DESI DR2 BAO (1.35σ, Δχ² = +1.82) is reported in the corpus without a verified claim-registry receipt. In assurance/claims.json, RMOND's non-linear structure check (CLM-D5-03) stays INCONCLUSIVE (3.03% worst bin at k = 1.354 h/Mpc vs. 1% bound), and cluster tests fail X-COP/eROSITA out-of-sample.",
    source:
      "assurance/claims.json#CLM-D5-03; OPEN_PROBLEMS_AND_TESTS.md; exploration/tidal_aest_empirical_blitz/README.md",
    limitation:
      "Reported Boltzmann fit is not tagged verified without a committed independent verification receipt; nonlinear k₀ sensitivity and cluster screening remain open.",
  },
  {
    id: "CLM-POM1-01",
    status: "conditional" as EvidenceStatus,
    tone: "amber" as StatusTone,
    domain: "observation tier",
    title: "Observation-tier optical map v0 passes seen lensing re-test, fails blind run as written",
    summary:
      "Optical map v0 (CLM-09, [O]) failed P-OM-1 v1 as written on KiDS-1000 (χ² = 52.1/7 [X]), passed the kinematic-mass-system re-test on seen data (v2: joint χ² = 17.8/14), and failed the pre-registered KiDS-Legacy DR5 + GAMA DR4 blind test at Q_ETG = 1.0 (χ² = 99.77/28), passing within mass systematic only for late types (6.36–6.74/7) or at Q_ETG = 1.4 under Hartlap (54.59/28).",
    source:
      "03_observer_jwst/OPTICAL_MAP_v0_2026-11-25.md; 03_observer_jwst/POM1V2_BLIND_KIDS_LEGACY_RECORD_2026-11-26.md",
    limitation:
      "Optical map stays [O]; ΛCDM is not separated by these lensing data, and early-type excess remains sensitive to hot-gas/SPS calibration.",
  },
];

export const claimRegistryState = {
  source: "CLAIM_EVIDENCE_LEDGER.md",
  release: releaseState.researchRelease,
  commit: releaseState.commit,
  snapshotDate: "2026-12-02",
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
    scope: "RC100 (100 galaxies) · JWST/NIRSpec (MSA-3D + ALPINE-CRISTAL-JWST)",
    artifact:
      "A0_HIGHZ_MEASUREMENT_2026-09-16.md · 04_cosmology/O4_JWST_A0Z_RECORD_2026-11-26.md",
    provenance:
      "Horizon corollary is constrained on RC100 and CONFOUNDED on JWST/NIRSpec (radial-normalization vs. a₀(z) degeneracy).",
    color: "#f1b86a",
  },
  {
    name: "Lean formalization",
    scope: "128 current gate target modules",
    artifact: "05_lean_formalization/verify_all_proofs.sh",
    provenance:
      "Pinned modules (canon + adjacent), target inventory, verification runs, and assumption audit (NS lane archived 2026-12-01).",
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
    title: "Out-of-domain extrapolations and the tier-0 comparison are stated up front",
    body: "SPARC tier-0 medians under μ_std (11.08 horizon anchor vs. 9.93 literature a₀) and D7 branch status are stated alongside the archived Saturn extrapolation numbers.",
  },
  {
    date: "2026 · 11 · 21",
    title: "Scope realigned, Q⁴ Boltzmann fit reported, and Lean targets updated",
    body: "GALAXY_LAW_SCOPE_2026-11-21.md (Erratum E-16) withdraws the joint Cassini × SPARC gate: μ_std is scored on galaxies and ordinary Newtonian gravity/GR govern high-acceleration regimes. Coupled Q⁴ Planck + DESI DR2 BAO fit (1.35σ) is reported in the corpus (unverified without an independent claim-registry receipt).",
  },
  {
    date: "2026 · 12 · 02",
    title: "Blind lensing run, O4 JWST check, constitutive & D9 audits",
    body: "P-OM-1 v2 blind KiDS-Legacy/GAMA test failed as pre-registered (χ² = 99.77/28; late types pass); JWST O4 a₀(z) returned CONFOUNDED; tidal-AeST failed eROSITA out-of-sample; audit #289 confirmed the covariant action leaves μₙ open; D9 SPARC profiling (#291) did not beat λ_s = 0; Lean suite stands at 128 target modules.",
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

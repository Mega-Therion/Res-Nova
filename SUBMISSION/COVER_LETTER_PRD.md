# Cover Letter — Physical Review D

**To:** The Editors, Physical Review D
**Section:** Gravitation and Cosmology (Modified gravity / alternatives to dark matter)
**Manuscript:** *Dual-Channel Variational Closure, Covariant Completion, and a Reproducible SPARC Benchmark*
**Author:** R.W. Yett (independent researcher; ORCID 0009-0001-1303-7190)

> **REVISION NOTE (2026-12-09, draft for the author's sign-off — not sent).**
> This revision supersedes the 2026-09-20 letter, which predates the
> 2026-11-21 scope ruling (R1/Erratum E-16) and the 2026-12-02 manuscript
> revision. Three structural corrections are applied throughout:
> 1. The scope ruling: μ_std with the measured a₀ is the galaxy law, scored
>    on galaxy catalogs. The solar-system screening chase (the λ_s bounding
>    exercise, the tidal screen, the Oort value, the ν variants) was
>    agent-generated work the author never endorsed, and the Cassini
>    quadrupole is not a gate on μ_std, a₀, or any SPARC fit — in either
>    direction. The earlier letter's second point is therefore removed,
>    not re-argued.
> 2. The constitutive-selection audit (2026-12-01): the covariant action
>    admits μ_std without forcing it. The theory carries exactly two
>    irreducible inputs — the acceleration scale and the functional shape —
>    and nothing in this letter may imply otherwise.
> 3. The cosmological section is restated to the December ledger: the Cosh
>    tracker fails at equality [X]; what survives is the AeST Q⁴ sector at
>    Δχ² = +1.8 against Planck plik_lite + DESI DR2 BAO [D].
> The prior version is preserved as `COVER_LETTER_PRD.pre-r1-revision-2026-09-20.md.bak`.

Dear Editors,

I submit for your consideration the manuscript *Dual-Channel Variational
Closure, Covariant Completion, and a Reproducible SPARC Benchmark*. The
title is kept for the deposit lineage; the content is the μ_std galaxy
law and its evidence. Four results seem to me to warrant the attention
of PRD's readership.

**1. A galaxy law measured, not tuned.** The law
μ_std(x) = x/√(1+x²), in spherical symmetry
g·μ_std(g/a₀) = g_bar, is scored on the full SPARC database. The
acceleration scale is *measured* on all 175 galaxies (3,391 points):
a₀ = 1.1607×10⁻¹⁰ m/s², bootstrap 95% interval [0.972, 1.295]×10⁻¹⁰.
On the 171 galaxies with at least five usable points, the Tier-1
benchmark — identical mass-to-light priors and nuisance structure for
both laws — gives median χ²_data/N_g = 3.36 for this law against 3.41
for empirical MOND with the *same* interpolation function: a near-tie,
reported as one. A constrained-NFW comparison uses 342 more parameters
for a lower median, and the paper says so. I claim no superiority. What
I claim is that a two-input law — one scale, one shape, both stated as
inputs — performs at parity with the fitted standard, and that every
number in the table is reproducible from the deposited JSONs by one
script.

**2. A machine-checked formal core, with its limits stated.** The
constitutive structure behind the law is formalized in Lean 4:
the variational primitive F_std(x) = ½[x√(1+x²) − arsinh x], its strict
convexity, the closed-form spherical root with its correct Newtonian
and deep-limit asymptotics, and the exact embedding of μ_std into the
Skordis–Złośnik relativistic framework as 2J′ = μ — all machine-checked,
29 manuscript modules within 128 gated targets, zero `sorry`, axioms
confined to {propext, Classical.choice, Quot.sound}. Section 11 of the
manuscript states what this verification does *not* do: Lean certifies
that statements follow from their encoded definitions, it does not
certify the physics of the encoding. A per-module grounding ledger
records what each module's symbols are claimed to denote, including the
modules whose honest answer is "nothing physical yet."

**3. A horizon-scale consistency observation, framed as one.** Equating
the Unruh and Gibbons–Hawking temperatures gives a = cH exactly, with
the factors of 2π cancelling — machine-checked algebra. The thermal-period
reading a₀ = cH₀/2π for H₀ between the Planck and SH0ES values yields
1.04–1.13×10⁻¹⁰ m/s², inside the measured bootstrap interval; read the
other way, the measured a₀ implies H₀ = 75.1 km/s/Mpc. I present this
strictly as a consistency observation under mild tension — the 2π factor
is an open theoretical problem, the coincidence itself has been noted in
the MOND literature for decades, and no sweep or dataset selects the
horizon value under the surviving law. Earlier versions of this programme
said otherwise; those statements are withdrawn in the manuscript, not
quietly edited out.

**4. A reproducibility package that includes its own failures.** The
manuscript's evidence tables are generated from result JSONs by script;
the SPARC input tables are hash-sealed; the Lean gate runs from a fresh
clone in CI. The pre-registered intermediate-redshift test of a₀(z) was
withdrawn when its input table could not be traced to primary literature,
and the withdrawal is in the paper. The blind lensing test failed and is
in the paper. The branches that died — the x/(1+x) interpolation,
the tidal-screen family — are fenced with their kill evidence, not
deleted. I would rather the referee find the corpse ledger in the text
than in the literature.

**On scope, exactly.** The law governs the low-acceleration regime — the
outer disk and the rotation-curve scale — and is scored on galaxy
catalogs. Newtonian gravity and general relativity govern the
high-acceleration regime: the solar system, intra-galactic interiors,
and local light cones. The manuscript makes no claim in either direction
about the Cassini quadrupole or solar-system screening; those questions
belong to the covariant completion, which is an open problem (O-series),
not a result of this paper. Non-linear structure formation requires
N-body simulation that has not been run; cluster scales are untested;
the cosmological sector result — an AeST Q⁴ transfer dressing fitting
Planck plik_lite with DESI DR2 BAO at Δχ² = +1.8 relative to ΛCDM — is
carried at its tier as a computation, not a confirmation.

This manuscript is not under consideration elsewhere, and it has not
been published previously in this form; a prior version is archived on
Zenodo (concept DOI 10.5281/zenodo.21969120) and this revision
supersedes it. I have no competing interests and no external funding to
declare. AI tools assisted with drafting and code review under my
direction and audit; this is stated in the manuscript's declarations.

**Suggested referees.** I have no personal or professional connection to
any of the following, and none has seen this work:

1. **Constantinos Skordis** (CEICO, Institute of Physics, Czech Academy
   of Sciences) — co-author of the relativistic framework into which the
   law is embedded; best placed to judge whether the embedding is correct.
2. **Tom Złośnik** (University of Gdańsk) — the other author of that
   framework.
3. **Stacy McGaugh** (Case Western Reserve University) — co-author of the
   SPARC database the benchmark is scored on; best placed to judge whether
   the benchmark is fair.
4. **Indranil Banik** (University of St Andrews) — works on MOND
   cosmology and N-body structure formation; well placed to judge the
   limits claimed for the cosmological sector.

I would understand if the editors prefer referees at greater remove from
the cited work.

Thank you for your consideration.

Sincerely,
R.W. Yett
Independent Theoretical Research
ORCID 0009-0001-1303-7190

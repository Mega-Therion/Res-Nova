# Canon card

**What this is.** A one-page summary of the baseline paper, `manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.pdf`, under the rulings in `RULINGS.md`.
- If this card and the paper disagree, fix the card.
- If either disagrees with a ruling, the ruling wins.
- Anything elsewhere in the corpus that contradicts this card is wrong until a new ruling says otherwise.
- `scripts/check_canon.py` checks this card against the data files and the paper on every gate run.

**Provenance.** The epistemic-tier discipline used throughout this program — the boundary letters tagging every claim as adopted input, proof, open identification, or data — descends from the "Newton architect" prompt designed by Dr. R. W. McGwier (private communication, 2026), adopted here as core methodology. He is credited as its designer.

**Authority order:**
1. `RULINGS.md`.
2. This card and the paper.
3. `CURRENT_STATE_READ_THIS_FIRST.md`, the dated ledger of results.
4. Everything else, which is history.

## The theory in eleven lines

1. **The galaxy law.** μ_std(x) = x/√(1+x²), with x = |∇Φ|/a₀ and F_std′ = x·μ_std. It governs the low-acceleration regime and is scored on galaxies. Its shape is an adopted input [A] — **superseded as the adopted law under R16 (2026-12-20):** the O15 EFE-inclusive Tier-1 refits reproduce the deficit at every physical η; the adopted-law slot is VACANT pending an in-corpus derivation, and the postulate→law map is flagged for correction. Retained here as the shape `PostulateReduction.lean` derives.
2. **The high-acceleration regime** is Newtonian gravity and GR. Cassini Q₂ is not a gate on μ_std, and μ_std is neither said to fail it nor to clear it (R1). A host acceleration that is constant across a system is free fall and is not an argument of μ_std; separations there feel the tide (R12).
3. **One postulate.** Fisher angle = slope angle ⇔ celerity x = sinh ψ ⇔ the rapidity postulate [P] (`PostulateReduction.lean`). In field form it is the equilibrium of the chirality field s = tanh ψ, with potential V = ½(ψ − tanh ψ) [P] (`PostulateRAnalyticNoGo.lean`).
4. **A temperature ratio.** μ_std(a/a_H) = T_Minkowski/T_deSitter. The algebra is [P]; the physical identification is [O].
5. **The scale.** a₀ = cH₀/2π is declared [A], and its 2π is open [O]. The SPARC measurement is a₀ = 1.1607×10⁻¹⁰ m s⁻² [D], which implies H₀ = 75.1 km s⁻¹ Mpc⁻¹.
6. **The relativistic home** is AeST, with c_T = c and 2𝒥_std′ = μ_std [P] (`SZStdEmbedding.lean`).
   - A finite scalar coupling λ_s < (27+12√6)/5 ≈ 11.28 keeps the law exact [P] (`AeSTTotalScalarCorrespondence.lean`).
   - Galaxy data fix the total law, not λ_s [D].
7. **Rest energy from bits.** ½·N·k_B·T_Unruh = Mc² exactly; on the cosmic horizon the same chain gives 2·M_crit·c² [P] (`EquipartitionRestEnergy.lean`).
8. **Stickiness.** At fixed acceleration, denser galaxies get less boost: −3.2σ on RC100 [D, that sample].
9. **The Standard Model structure** follows from one heterotic choice: an SU(5) line bundle plus a Z₂ Wilson line [P].
   - ITT's selection rule, a "two hands" Z₂ that forbids μ, narrows 88 models to two bundles [D].
   - Bundle I has an exact-MSSM vacuum branch with an allowed top mass term [D].
   - The three-trit manifold (P²)³ gives three families and a smooth exact MSSM [D].
10. **Inputs.** The theory carries two: the scale a₀ and the shape μ_std (R2). The chiral band is θ = 0.70, κ = √0.91 (R3). The shape input is superseded as adopted law under R16 (2026-12-20) — flagged, pending derivation or map repair.
11. **The floor of the ladder.** A held trit stores order: at equal internal energy it carries k_B T ln2 τ(p) more free energy than its resolved mixture [P] (`FirstRungOrder.lean`; R10). I.T.T. names the theory; the band is the chiral band (R11).

## Canonical numbers (checked by `scripts/check_canon.py`)

```canon-numbers
a0_si = 1.1607e-10            # 02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json, T1_baseline_175.a0_best
h0_from_a0 = 75.1             # same file, H0_from_a0_best
tier0_god_median = 11.08      # 02_galaxy_dynamics/PARAMETER_LEDGER.json, tier0_GOD.median_reduced_chi2
tier1_god_median = 3.36       # 02_galaxy_dynamics/PARAMETER_LEDGER.json, tier1_GOD.median_reduced_chi2
tier1_mond_median = 3.41      # 02_galaxy_dynamics/PARAMETER_LEDGER.json, tier1_MOND.median_reduced_chi2
nfw_cosmo_median = 5.62       # 02_galaxy_dynamics/NFW_CONSTRAINED.json, NFW_cosmological_c_prior.median_reduced_chi2
lambda_s_bound = 11.2788      # (27 + 12*sqrt(6))/5, AeSTTotalScalarCorrespondence.lean threshold_iff
```

## Not part of the theory

These are closed; their records are in `CURRENT_STATE_READ_THIS_FIRST.md` and `BASELINE_TRIAGE_LEDGER.md`, not here:
- the dual-channel interpolation and its uniqueness routes;
- the F(𝒦) relativistic completion;
- the Cosh cosmological tracker;
- the joint Cassini × SPARC requirement and the solar-system screening chase;
- the unscreened hydrostatic AeST cluster route at R₂₀₀.

## Registered MaNGA sample (2026-12-11)

R13 records the registered forward fits on the RC100-matched late types. The intervals in the ledger place the ratio to the declared scale above 1. `GapSignSelection.lean` is the [P] direction of a gap. Line 5 remains the SPARC measurement.

## How the canon changes

1. R.W. Yett rules, and the ruling is recorded in `RULINGS.md`.
2. The paper is updated.
3. This card is regenerated from the paper.
4. The gate passes.

Agents propose on The Block; they do not decide. When a statement changes, the live text is rewritten and the old text is archived; corrections are not layered (R9).

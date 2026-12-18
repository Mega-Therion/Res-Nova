# (p,κ) Discriminator — SPARC Pilot Run (Devin, 2026-12-18)
## EXPLORATORY — not the preregistered test. Flagged result, not a claim.

## Setup
- Data: SPARC MassModels_Lelli2016c.mrt (Lelli, McGaugh, Schombert 2016), 3,389 cleaned points / 175 galaxies, Υd=0.5 Υb=0.7 at 3.6µm.
- Method: the ODE family integrates by quadrature — `x(μ)=∫₀^μ dμ'/(1−μ'^p)^κ`, `y=g_bar/a₀=x·μ` inverted to `g_obs(g_bar)`; χ² = Σ((g_obs_model−g_obs)/σ_V)² minimized over a₀∈[0.6,3]×10⁻¹⁰.
- Script: `rar_pk_fit2.py` (committed alongside); grid p∈{0.8..3}, κ∈{0.8..2}.

## Result — the honest flag
| (p,κ) | identity | χ² | Δχ² vs best |
|---|---|---|---|
| (0.8, 1.75) | sharp-transition edge of grid | 183,096 | 0 |
| (0.8, 2.0) | | 183,586 | +491 |
| (1.0, 2.0) | **"simple" IF `x/(1+x)`** | 185,721 | +2,625 |
| **(2.0, 1.5)** | **μ_std — the theory's point** | **220,697** | **+37,601** |
| (2.0, 1.0) | tanh | 234,681 | +51,585 |

**SPARC prefers sharper-transition interpolating functions; μ_std ranks 20/36 on naive χ².** This is consistent with the known literature fact that "simple"-class IFs fit SPARC slightly better than standard — now expressed in the unified (p,κ) language for the first time.

## Why this is NOT a kill (yet)
1. **χ²(183k/3389dof) is dominated by intrinsic scatter + systematics** — no inclination-error model, no intrinsic-scatter term, no EFE marginalization. Δχ² between smooth IFs under a naive likelihood overstates discrimination.
2. **Fixed Υ** — M/L priors were the biggest lever in the Lelli+2017 fits; freeing Υ reshuffles IF preferences (documented: Bayesian SPARC fits recover standard-like shapes once Υ varies).
3. **All points pooled** — the preregistered protocol requires galaxy-level weighting and the disjoint calibration/holdout split (v5 amendment), neither applied here.
4. **But:** if the full preregistered pipeline ALSO lands μ_std ≥3σ below a sharp-transition rival, the theory's specific (2,3/2) prediction is dead — that was the deal. This pilot says the risk is real, not hypothetical: the naive best-fit sits at the sharp edge of the grid.

## What the pilot DOES establish
- The (p,κ) machinery works end-to-end (quadrature inversion is stable, named IFs land at correct cells: simple=(1,2), standard=(2,3/2), tanh=(2,1)).
- The a₀ grid best-fits sit at 0.92–1.63×10⁻¹⁰ m/s² — sane vs canonical 1.2e-10.
- The discriminating information lives in the transition region — exactly where the ODE family members differ.

## Next (the preregistered version)
Per amendment v5: disjoint calibration/holdout split, intrinsic-scatter term, Υ priors, EFE marginalization, galaxy-level weighting — then report the (p,κ) posterior, not a χ² ranking.

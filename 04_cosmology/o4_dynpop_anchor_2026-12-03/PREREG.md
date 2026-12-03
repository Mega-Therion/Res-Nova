# PRE-REGISTRATION: O4 same-route z ≈ 0 anchor from MaNGA DynPop

Registered 2026-12-03, before any DynPop model value was read. The protocol, the frozen analysis
script and the source checksums are committed together, and that commit is the registration.
Everything below is fixed. Any change after registration is recorded as a deviation in `RECORD.md`.

## Question

In the O4 high-z test, a0 estimated from the dark-matter fraction f_DM(<R) and the acceleration
g = V_c²/R sits about ×2.4–2.7 above the local value for RC100 (z = 0.6–2.5). Other high-z
surveys sit higher still. This test asks whether the same f_DM route, applied at z ≈ 0 to galaxies
matched to RC100 in acceleration and stellar mass, already gives an elevated a0.

The outcomes are not symmetric:

- **A high local value** means the route itself is offset at z ≈ 0. The high-z normalization is
  then no evidence for a0 evolution, and the a0(z) question rests on within-survey shapes. Those
  already disfavour a0 ∝ H(z) (`O4_HIGHZ_RESULT.json`, shape Δχ² = −16.56).
- **A low local value** shows only that the route is unbiased on these z ≈ 0 data. The high-z
  offset is then one of two things, and this test does not separate them:
  - a change in a0 between z = 0 and z ≈ 0.6;
  - a property of the high-z pipeline: ionised-gas kinematics, the pressure-support correction,
    or the gas-mass prior.

Context: `06_unification_and_spin/two_pi_2026-12-03/LEAD_CARRIED_VS_CLOSED_LOOP.md`
(the normalization paragraph).

## What was seen before registration

- **Data model, structure and flags only.** The JAM data model (`SDSSDR17_MaNGA_JAM_v2_datamodel.pdf`),
  the FITS headers (12 HDUs, 10296 rows each, column names and formats), and these flag counts:
  - Qual: −1: 936, 0: 3295, 1: 4833, 2: 90, 3: 1142.
  - drp3qual: 0: 151, 1: 10145.
  - Qual ≥ 1 with drp3qual = 1: 6001.
  - Redshift range: −0.00065 to 0.167.
- **Stellar-population catalogue: layout only.** Its documentation (Table B1 of Paper II) and
  its reading script, for the HDF5 layout.
- **RC100:** the values already in the repo. g_obs runs 3.6e-11 to 1.76e-9 m s⁻², with 5–95%
  range 8.3e-11 to 7.9e-10 at H0 = 70. log M* runs 9.48–11.50, with 5–95% range 9.82–11.23.
  Cosmology: H0 = 70, Ωm = 0.3, Chabrier IMF, and M_gas from the Tacconi+2020 scaling. This is
  taken from the transcription header.
- **Not read or computed:**
  - no value of fdm_Re, log_Mt_Re, log_ML_dyn_Re, log_Mt_rhalf, or any other model column;
  - no stellar-population M/L or mass;
  - no NSA mass, Sérsic index, Re or DA.
- **The self-test** (below) used synthetic galaxies only.

## Data (CC-BY-4.0, checksum-pinned; `extract_dynpop.py` fetches and verifies them)

| Source | Zenodo | File | md5 |
|---|---|---|---|
| JAM catalogue v2: Zhu et al. 2023, MNRAS 522, 6326 (Paper I); PL models from Lu et al. 2024, MNRAS 530, 4474 (Paper V) | 17518315 | SDSSDR17_MaNGA_JAM_v2.fits | 88f7dc25f6cadb2c5a2de4b190d00329 |
| Stellar populations v2: Lu et al. 2023, MNRAS 526, 1022 (Paper II) | 15742825 | DynPop2_SP_SFH_v2.hdf5.zip (inside it, the .hdf5) | 870368917b3a7c30f2da7598f21bdb2c (.hdf5: 543bc4d28dc5d33e1244a7c33bd631b6) |

The two catalogues share galaxy order, and the extraction asserts that the plateifu lists agree.
DynPop distances are angular-diameter distances from redshift with h = 0.677 and Ωm = 0.307.

## Routes: the same estimator, three ways to get f

For each galaxy the routes give one radius R, one total mass M_t(<R), and g = G M_t(<R)/R².

- **Route B (primary): the SPS route.** This is technique (ii) of Lu et al. 2024. The radius is
  R = R_e (`Re_arcsec_MGE` × DA). The mass M_t(<R_e) and the dynamical M/L come from
  JAM_cyl + PL (HDU 10):

  f = 1 − 10^(ML_obs_Re − 0.24 − log_ML_dyn_Re) · (1 + μ_gas)

  - ML_obs_Re is the observed r-band stellar M/L within R_e, Salpeter IMF.
  - −0.24 dex converts Salpeter to Chabrier, the IMF of the RC100 masses.
  - μ_gas = 0.10 for late types and 0 for early types. RC100 counts molecular gas as baryons,
    while in JAM total mass, gas lands in the "dark" term.
- **Route A (secondary): the SED route.** The radius is the 3D half-light radius r_half
  (HDU 10 `rhalf_arcsec`), and M_t(<r_half) is HDU 10 `log_Mt_rhalf`. The stellar mass is
  M*_NSA, the NSA elliptical-Petrosian mass (Chabrier). It is stored in lg(h⁻² M⊙), so
  log M* = value − 2 log10(0.677). Then:

  f = 1 − 0.5 · M*_NSA · (1 + μ_gas) / M_t(<r_half)

- **Route C (secondary): JAM decomposition.** f = `fdm_Re` of JAM_cyl + NFW (HDU 4), with
  M_t(<R_e) from the same HDU. This matches RC100's NFW halo shape, but the stellar M/L is fitted
  dynamically, with no SED prior.

Late type means NSA r-band Sérsic n < 2.5.

**Error model** (the catalogue gives no per-galaxy errors):

| Route | s_f |
|---|---|
| B | max(0.02, (1 − f) · ln10 · 0.072), from 0.06 dex SPS and 0.04 dex JAM M/L in quadrature |
| A | max(0.02, (1 − f) · ln10 · 0.108), from 0.10 dex SED mass and 0.04 dex JAM |
| C | max(0.05, standard deviation of fdm_Re across the six halo models: NFW, fixedNFW and gNFW, each × cyl and sph) |

For all routes, s_ln g = 0.136: 0.04 dex in M_t, and 0.10 for R and the distance, in quadrature.

The decision rests on the systematic variants below, not on statistical intervals.

## Sample (fixed)

1. **Quality:** Qual ≥ 1, drp3qual = 1, z ≥ 0.01. The redshift floor keeps distances in the
   Hubble flow.
2. **Inputs:** every input of routes A, B and C must be finite, with R_e > 0, r_half > 0 and
   NSA mass > 0. All three routes therefore use the same galaxies.
3. **RC100 window:**
   - g at R_e (route B, HDU 10) lies within the 5–95% range of RC100 g;
   - log M*_NSA lies within the 5–95% range of RC100 log M*.
   - Both RC100 ranges are taken after putting RC100 on h = 0.677:
     g × 67.7/70, and log M* + 2 log10(70/67.7).
4. **Matched sample:** nearest neighbours to RC100 from the late-type window pool.
   - The distance is measured in (ln g, log M*), each axis scaled by RC100's standard deviation.
   - RC100 galaxies are taken in a seeded random order (seed 20261203). Each takes its 5 nearest
     unused pool galaxies, without replacement.
   - This gives N = 500 when the pool allows.
   - The same 500 galaxies are used for every route and variant.
5. **Sanity cut:** galaxies with f outside (−0.5, 0.95) are dropped from a fit, and the counts
   are reported.

## Estimator

- The likelihood is `02_galaxy_dynamics/highz_a0_method.py` JointA0Likelihood, route `fdm`,
  unchanged: forward errors-in-variables, a Gaussian population prior on ln g_bar, and lognormal
  intrinsic scatter.
- The ln a0 grid runs from 0.1 to 20 × A0_REF in steps of 0.03.
- The intrinsic-scatter grid is the pinned default (0 … 0.35). If the best value sits at 0.35,
  the fit is repeated on (0 … 0.35, 0.5, 0.7) and that result is used.

## The high-z level and the reference

- **a0_hz:** the joint RC100 estimate (z ≥ 0.6, N = 100).
  - It is computed with the O4 bins [0.6, 1.2) and [1.2, 2.61), each with its own nuisances, on
    the O4 grid. The per-bin Δχ² curves are summed and minimised.
  - RC100 is first put on h = 0.677:
    - R ∝ D, so g × 67.7/70;
    - M_bar/M_dyn ∝ D, so (1 − f) × 70/67.7.
  - The published-scale value is reported too.
- **Integrity check:** the per-bin estimates on the published table must reproduce 3.01e-10 and
  2.67e-10 within 2%, or the run stops.
- **A0_REF = 1.0352e-10 m s⁻²:** SPARC with all 175 distances on the Planck scale
  (`02_galaxy_dynamics/a0_h0_scale_2026-12-03/ADDENDUM_SCALE_CONSISTENT.json`, run C).
  Its 0.4% H0 difference from h = 0.677 is ignored. The O4 constant 1.116e-10 is reported for
  continuity only.

## Statistic and verdict

φ = ln(a0_loc / A0_REF) / ln(a0_hz / A0_REF) is the fraction of the high-z log offset that the
same route reproduces at z ≈ 0.

**Categories:**

- **HIGH:** φ ≥ 0.6.
- **LOW:** φ ≤ 0.3. This includes φ < 0.
- **INTERMEDIATE:** anything between.

**How the verdict is built:**

- The verdict is route B's category on the matched sample, at the primary settings
  (Salpeter-to-Chabrier offset 0.24, μ_gas = 0.10, JAM_cyl + PL).
- **ROBUST or SENSITIVE.** Route B is refitted on the same 500 galaxies over 18 variants:
  Salpeter-to-Chabrier offset ∈ {0.21, 0.24, 0.27} × μ_gas,late ∈ {0, 0.10, 0.20} × JAM ∈ {cyl, sph}.
  - ROBUST: all 18 are in the primary's category.
  - SENSITIVE: any variant differs. The φ band is reported.
- **ROUTE-DEPENDENT** is appended if route A or route C falls in a different category from
  route B.

**Pre-declared bias directions.** Each of these raises f, and so raises a0_loc toward HIGH:

- gas left out of the baryons (bracketed by the μ_gas variants);
- a true IMF heavier than Chabrier in the more massive galaxies (Lu et al. 2024 find α_IMF rising
  with σ_e). Chabrier is kept for every galaxy because RC100 assumed it, so this bias is part of
  the recipe;
- NSA elliptical-Petrosian masses missing light in high-n galaxies (route A only).

What would push the other way: a stellar M/L that is too heavy, and galaxies mis-assigned between
late and early type.

**Not correctable here:** stellar versus ionised-gas kinematics. This is why the LOW reading
above includes the pipeline option.

## Diagnostics (reported, no verdict attached)

- **D1:** early types (n ≥ 2.5), nearest-neighbour matched in the same way, route B at the
  primary settings.
- **D2:** route B in quartiles of g within the matched sample. This shows whether the route's
  offset depends on acceleration.
- **D3:** the uniform shift in log M_bar that moves route B's a0_loc to a0_hz. It is found by
  bisection on [−0.6, +0.6] dex. This puts a size on the offset in the quantity the route
  actually depends on, since at fixed g, d ln a0 / d ln g_bar = −(1 + x²).

## Self-test (before registration, synthetic only)

`python3 run_dynpop_anchor.py --selftest` injects 500 synthetic galaxies. Their ln g is drawn
from RC100 (h = 0.677). They follow μ_std with intrinsic scatter 0.1 and route-B errors.

- An injected 1.0 × A0_REF is recovered as 1.072 ×.
- An injected 2.7 × A0_REF is recovered as 2.798 ×.
- The RC100 per-bin check reproduces 3.02e-10 and 2.66e-10.
- The joint RC100 level comes out at 2.653 × A0_REF on the published scale and 2.383 × at
  h = 0.677.
- Result: SELFTEST PASS.

## Files

- `PREREG.md`: this protocol.
- `run_dynpop_anchor.py`: the frozen analysis and self-test.
- `extract_dynpop.py`: fetch, verify and extract. It needs h5py for the stellar-population file
  only, and prints counts only.
- `fits_bintable.py`: a numpy FITS reader with a structure-only self-check.
- Written after the run:
  - `dynpop_extract.csv` and `EXTRACT_PROVENANCE.json`;
  - `DYNPOP_ANCHOR_RESULT.json`;
  - `RECORD.md`.

Status of O4's normalization question before the run: [O].

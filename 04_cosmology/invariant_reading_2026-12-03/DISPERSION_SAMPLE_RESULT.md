# Same baryonic acceleration, two dispersions: the table splits

Scored 2026-12-03 from `SAMPLE_DISPERSION.md`. That protocol is unchanged.
Machine record: `DISPERSION_SAMPLE_RESULT.json`, written by `run_dispersion_sample.py`.
Tier of the bin comparison: [D]. The correction-channel reading stays [O]. No tier promotion. Not a SPARC refit. `CANON.md` is not amended.

## How the sample was cut

The protocol names the comparison and does not name a catalog or a numerical error. The cut used here:

- Source: the existing MaNGA DynPop extract, `o4_dynpop_anchor_2026-12-03/dynpop_extract.csv`. Quality window of that extract, not the RC100 nearest-neighbor subset.
- Keep: Qual ≥ 1, drp3qual = 1, z ≥ 0.01, finite Σ_Re > 0, finite positive R_e, route B inside F_KEEP = (−0.5, 0.95).
- g_dyn from route B (SPS stellar mass over JAM PLcyl dynamical mass). Late types, Sérsic n < 2.5, carry μ_gas = 0.10. Early types carry μ_gas = 0.
- g_bar = (1 − f) g_dyn. The residual is the shipped inverse `a0_from_fdm` = g √[f(2−f)] / (1−f), kept for 0 < f < 1.
- Dispersion column: Σ_Re in km/s.
- Four quantile bins of g_bar. Inside each bin, a median split on Σ_Re. Error is the root-sum-square of the Gaussian-consistent MAD / √n on each side. A bin counts as occupied when each side has at least 12 galaxies. Significant means |Δ median a₀| is larger than that error.
- Match: every occupied bin insignificant. Split: every occupied bin significant and every sign the same. Anything else is inconclusive.
- Primary population: the whole quality window. Early and late are reported beside it.

## The registered score

Primary verdict: **SPLIT**. Reading under the protocol's own gloss: the bins disagree in the same direction. High Σ_Re sits at higher inverse a₀.

| Population | n | Verdict | Occupied bins |
|---|---:|---|---|
| all quality | 5599 | SPLIT | 4/4, sign + |
| early | 3113 | SPLIT | 4/4, sign + |
| late | 2486 | SPLIT | 4/4, sign + |

All-quality bins. Accelerations are m s⁻². Σ_cut is km/s. Δ is high-Σ median a₀ minus low-Σ median a₀.

| Bin | median g_bar | Σ cut | a₀ low | a₀ high | Δ | error |
|---|---:|---:|---:|---:|---:|---:|
| 0 | 5.28×10⁻¹¹ | 81.8 | 3.91×10⁻¹⁰ | 5.28×10⁻¹⁰ | 1.37×10⁻¹⁰ | 1.48×10⁻¹¹ |
| 1 | 1.44×10⁻¹⁰ | 116.9 | 3.31×10⁻¹⁰ | 5.29×10⁻¹⁰ | 1.98×10⁻¹⁰ | 1.24×10⁻¹¹ |
| 2 | 2.60×10⁻¹⁰ | 162.2 | 4.11×10⁻¹⁰ | 7.23×10⁻¹⁰ | 3.12×10⁻¹⁰ | 1.81×10⁻¹¹ |
| 3 | 4.78×10⁻¹⁰ | 178.1 | 5.29×10⁻¹⁰ | 9.58×10⁻¹⁰ | 4.29×10⁻¹⁰ | 2.36×10⁻¹¹ |

The ratios Δ/error run from about 9 to about 18. Early-type deltas run from 2.47×10⁻¹⁰ to 4.02×10⁻¹⁰. Late-type deltas run from 1.03×10⁻¹⁰ to 1.74×10⁻¹⁰. Late types split on their own, so this is not only the early-type slope.

The absolute inverse a₀ in these bins is 3×10⁻¹⁰ to 10×10⁻¹⁰. The same route, on the smaller mass-and-acceleration matched late sample, already reads 4.41 times the local SPARC value (`o4_dynpop_anchor_2026-12-03/RECORD.md`). These medians are that offset. They are not a new a₀, and they do not move canon line 5.

## What else moves inside the bins

Σ_Re is not a clean second axis on this route. Across the 5599 galaxies, Spearman(Σ_Re, stellar mass) = 0.88 and Spearman(Σ_Re, JAM dynamical mass) = 0.85. Inside each g_bar bin the stellar-mass correlation is 0.78 to 0.92. The high-Σ half is heavier by 0.56 to 0.75 dex in stars and by a similar amount in dynamical mass, and larger in R_e by 0.26 to 0.39 dex.

A fit of the dynamical mass on the same rows gives

log₁₀ M_dyn = 1.68 log₁₀ Σ_Re + 1.25 log₁₀ R_e + constant,

with R² = 0.92 and a scatter of 0.17 dex. The virial expectation is slope 2 on Σ and slope 1 on R_e. Route B's g and f are built from that dynamical mass. The inverse a₀ is a function of g and f. At fixed g_bar the high-Σ half also has a higher dynamical acceleration, by 0.09 to 0.15 dex. In the lowest bin the dark fraction is slightly lower on the high-Σ side (Δf = −0.010); in the other three bins Δf is +0.08 to +0.13. The a₀ sign stays positive in all four.

An extra check, not part of the protocol: inside each g_bar bin, pair high-Σ and low-Σ galaxies to |Δ log₁₀ M★| < 0.05. The a₀ sign stays positive in every bin (residual 0.17 to 0.40 dex, 129 to 263 pairs). That match does not isolate a new channel. At fixed stellar mass and fixed g_bar the radius is nearly fixed, and M_dyn still tracks Σ_Re.

## The record this had to face

The early-type hot-gas slope remains a failure on its own rule (`03_observer_jwst/PREREG_POM1V2_HOTGAS_SLOPE_2026-12-03.md`). Counted hot gas gained Δχ² = 3.4, short of the required 4, and predicted about a sixth of the early-type slope. This sample does not refit that slope and does not replace it. The dispersion split is present in the early types with that failure left standing, and it is also present in the late types.

KiDS early/late morphology was not scored. No KiDS row here is matched in g_bar and split by dispersion.

## What the split is, and what it leaves open

The registered comparison returns SPLIT. Same sign, every occupied bin, all three populations. That is the table.

The quantity that splits is the inverse a₀ of a route whose dynamical mass is mostly Σ_Re and R_e. The O4 anchor, the same day, already left open whether that route's residual is the stellar-dynamical modelling or a departure from μ_std at R_e. This wider window does not close that question. A second channel would be a residual that remains after the virial piece is removed, or a dispersion that did not enter M_dyn. Until one of those is scored, a₀ stays an acceleration threshold in the canon, and the correction channel stays [O].

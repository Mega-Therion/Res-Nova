# Dispersion residual after the virial mass

Scored 2026-12-03 on the same MaNGA DynPop quality window as `DISPERSION_SAMPLE_RESULT.json`. `SAMPLE_DISPERSION.md` is unchanged. Not a SPARC refit. The early-type hot-gas failure stands. No tier promotion. `CANON.md` is not amended.

## The cut

Route B, the same quality window, four quantile bins of g_bar, median split on Σ_Re, MAD error, at least 12 galaxies on a side. The raw comparison on log₁₀ a₀ reproduces the earlier SPLIT.

The virial piece is one fit on the 5,599 quality rows with a finite route-B a₀:

log₁₀ M_dyn = 1.676 log₁₀ Σ_Re + 1.261 log₁₀ R_e + 6.345,

R² = 0.915, scatter 0.173 dex. M_hat replaces M_dyn at fixed radius and fixed baryonic mass. The residual is log₁₀ a₀(M_dyn) − log₁₀ a₀(M_hat), in dex. 5,314 galaxies keep a predicted a₀ inside 0 < f < 1. The verdict uses those rows. Early and late use the same global coefficients, not a separate fit.

A second column, not the verdict, removes the actual JAM mass inside each g_bar bin and splits what remains on Σ_Re.

## Result

Primary verdict, the residual on the whole quality window: **INCONCLUSIVE**.

| Bin | raw Δ log₁₀ a₀ | virial piece | residual Δ | residual error |
|---|---:|---:|---:|---:|
| 0 | +0.131 | +0.163 | +0.003 | 0.010 |
| 1 | +0.203 | +0.322 | −0.111 | 0.010 |
| 2 | +0.245 | +0.360 | −0.110 | 0.009 |
| 3 | +0.258 | +0.343 | −0.126 | 0.011 |

The positive split is the virial piece. That piece is larger than the raw split. After it is removed, the lowest bin is quiet and the other three point the other way, by about 0.11 dex. The written rule asks for the same direction in every occupied bin. This sample does not give that.

Early types alone, 2,929 galaxies, residual SPLIT, every bin near −0.12 dex. Late types alone, 2,385 galaxies, residual SPLIT and negative, with the lowest late bin only −0.023 ± 0.014 dex. Their own quartile edges are not the edges of the combined sample, so the subsets can agree while the combined lowest bin stays quiet.

At fixed JAM mass the combined window is inconclusive: signs + − − and a quiet top bin, residuals from +0.031 to −0.104 dex. Late types at fixed JAM mass are a same-sign positive split of 0.020 to 0.054 dex against errors of about 0.020. That clears the written threshold. It is a small shift next to the 0.13 to 0.26 dex raw split.

## What this leaves

The reading that higher dispersion means a higher inverse a₀ does not survive the virial mass. The leftover is not a clean second variable on the whole window. a₀ stays an acceleration threshold in the canon. The correction channel stays [O].

Receipt: `run_virial_residual.py`, `VIRIAL_RESIDUAL_RESULT.json`.

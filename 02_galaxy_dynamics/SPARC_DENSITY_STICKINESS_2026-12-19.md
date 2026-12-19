# SPARC density rerun (2026-12-19)

Local SPARC does not reproduce the RC100 stickiness detection.

The RC100 fit in `06_unification_and_spin/sm_from_itt_2026-12-01/TEMPERATURE_BAND_TEST.md` regresses

    ln[g_obs / (g_bar ν_std(g_bar/a₀))]

on ln g_bar, ln E(z), and stellar surface density. On that sample the density coefficient is −0.146 ± 0.046 (−3.2σ). SPARC is the nearby sample, so ln E(z) is not in the fit. a₀ = 1.1607×10⁻¹⁰ m s⁻². Υ_disk = 0.5, Υ_bulge = 0.7. Σ = Υ_disk SBdisk + Υ_bulge SBbul, and the regressor is ln Σ. ν_std is the inverse of μ_std. Script: `sparc_density_stickiness_2026-12-19.py`. Receipt: `sparc_density_stickiness_2026-12-19.json`.

Two of the 171 kinematic galaxies, UGC00891 and UGC05999, have no positive stellar surface brightness on five radii. The density sample is 169 galaxies.

| Estimator | n | coefficient of ln Σ | reading |
|---|---|---|---|
| One point per galaxy, median radius | 169 | −0.057 ± 0.039 (−1.46σ) | same shape as RC100; partial Spearman −0.068 (p = 0.38) |
| One point per galaxy, radius of peak Σ | 169 | +0.037 ± 0.098 (+0.38σ) | no signal |
| Every resolved ring, galaxy bootstrap | 3086 rings, 169 galaxies | −0.037 ± 0.012 (−3.09σ) | 95% interval [−0.060, −0.012]; not the RC100 estimator |

The matched estimator is the first row. It has the same sign as RC100 and is not significant. The ring regression is smaller by about a factor of four and uses a local Σ at each radius, which is tied to the disk part of g_bar. Its ordinary-least-squares error (−7.8σ) counts rings inside one galaxy as independent and is not the uncertainty. No SPARC detection is claimed.

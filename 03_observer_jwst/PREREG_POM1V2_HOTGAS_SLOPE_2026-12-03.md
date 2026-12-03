# Pre-registration: hot-gas radial slope for early types (2026-12-03)

Written and committed before any comparison with data. It tests whether the after-the-fact early-type slope in
`pom1v2_radial_slope_diagnostic.py` (dη/dlog₁₀ g_bar = −0.976 on `DR5_New329_primary`) is what an extended hot gas
halo predicts, with nothing fitted.

**Model (fixed here).**
- Stars: Q_ETG = 1.4 times the KiDS stellar mass (Mistele et al. 2024), point mass, at log M* = 10.61.
- Hot gas: total M_hot = 10^-5.414 (Q M*)^1.47 (Chae et al. 2021, as used on 2026-11-25), spread as a singular isothermal halo,
  M_hot(<R) = M_hot · min(R / R_h, 1), with R_h = 300 kpc.
- Each bin's radius comes from its published g_bar under the original point mass: R = √(G M*/g_bar).
- Prediction: g_obs = the μ_std law (a₀ = 1.1607e-10) applied to the new g_bar(R) = G (Q M* + M_hot(<R)) / R².
- No parameter is fitted.

**Score (fixed here).** Early-type bins of `GAMA_All4_reliable`, which the slope fit did not use. Report χ² for:
(a) the frozen point-mass prediction already in the file, (b) Q only, and (c) Q plus the hot halo. Report also the
predicted dη/dlog₁₀ g_bar, from fitting the diagnostic's linear form to the model ratio.

**Pass rule.** (c) passes if p ≥ 0.01 and its χ² is lower than (b)'s by at least 4. If (c) passes, the after-the-fact slope is
accounted for by counted gas, and it says nothing against the law. If (c) fails, the slope remains open.

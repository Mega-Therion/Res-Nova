# D9 scalar-channel response on the pinned SPARC data (2026-12-01; PR #291; no tier change)

**What was tested.** D9 puts μ_std in the scalar channel with a finite coupling λ_s. In the restricted reduction (spherical, aligned, quasistatic, mass-negligible) the total response is

- y = g_N/a₀ = (1+λ_s)² · u · μ_std(u)
- x = g_tot/a₀ = (1+λ_s) · u · (1 + λ_s μ_std(u))

λ_s = 0 is exactly the total-law benchmark y = x μ_std(x).
- Script: `02_galaxy_dynamics/d9_sparc_profile.py`.
- Machine-readable output: `02_galaxy_dynamics/d9_sparc_profile_2026-12-01.json`.
- CI: `.github/workflows/d9-sparc-profile.yml`, which runs when the script, the fetch script, the manifest or the ledger changes.

**Data and checks.**
- The sample is the `PARAMETER_LEDGER.json` sample: 171 SPARC galaxies and 3,375 points, against the pinned manifest (sha256 `e78c1d68…`).
- λ_s = 0 reproduces the ledger's Tier-0 and Tier-1 numbers to ≤ 3×10⁻¹². The identity error at λ_s = 0 is 2×10⁻¹⁶.
- The split is deterministic (seed 20261201): 134 training galaxies, 37 held out.

**Result [D].** One global λ_s was profiled on the training galaxies at fixed prior-mean M/L:

| a₀ | λ_s selected | Held-out median χ²_red (λ_s = 0 → selected) | Held-out aggregate χ²/point |
|---|---|---|---|
| Horizon anchor cH₀/2π = 1.042×10⁻¹⁰ m/s² | 2.51 | 9.42 → 10.65 | 36.4 → 30.5 |
| Literature 1.2×10⁻¹⁰ m/s² (sensitivity) | 1.58 | 8.30 → 11.34 | 32.0 → 32.4 |

With per-galaxy nuisance fits (374 local parameters), the held-out median reduced χ² is 2.02 at λ_s = 0 against 2.28 at the selected λ_s. The full-sample 3.36 → 2.86 reuses the training choice, so it is a diagnostic only.

**Reading.**
- A finite scalar-channel coupling lowers the training χ². It does not beat λ_s = 0 on held-out galaxies once M/L is fitted, and its held-out median is worse at both anchors.
- So these data do not prefer the finite-λ_s D9 response over the total-law μ_std.
- λ_s is profiled from data here, not derived.
- **Not tested:** nonspherical systems, external-field effects, the finite AeST mass term, lensing and cosmology.

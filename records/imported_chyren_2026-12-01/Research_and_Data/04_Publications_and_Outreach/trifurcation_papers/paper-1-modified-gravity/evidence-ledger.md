# Evidence Ledger: Paper 1 (Modified Gravity)

> **SNAPSHOT & LIVE CANONICAL POINTER (2026-10-18):** This directory is the `2026-10-02` Paper 1 snapshot. For the live, continuously updated Modified Gravity & Cosmology source (including the distance-prior-corrected $a_0 = 1.1607\times 10^{-10}\text{ m/s}^2$, total-law scalar correspondence $\lambda_s < 11.2788$, Cassini EFE $Q_2$ tidal-screening audit, and Oort-cloud $C$ window), see [`/home/mega/Chyren/3_research/Res-Nova/`](file:///home/mega/Chyren/3_research/Res-Nova/) and the single-page ledger [`/home/mega/Chyren/SUBJECT_01_GRAVITY.md`](file:///home/mega/Chyren/SUBJECT_01_GRAVITY.md).

| Claim ID | Proposition / Claim | Epistemic Label | Verification Artifact / Source | Status |
|---|---|---|---|---|
| P1-C1 | Canonical Skordis-Złośnik action quasistatic reduction to AQUAL | `[D]` | Analytical variational calculus; Skordis & Złośnik (2021) | VERIFIED |
| P1-C2 | AQUAL kinetic function derivative $2 J'(\mathcal{Y}) = \mu_{\text{std}}(\sqrt{\mathcal{Y}})$ | `[P]` | Lean 4 proof: `SZStdEmbedding.lean` (`hasDerivAt_Jstd`) | MACHINE-CHECKED |
| P1-C3 | Kinetic positivity / ghost freedom $J'(\mathcal{Y}) > 0$ for $\mathcal{Y} > 0$ | `[P]` | Lean 4 proof: `SZStdEmbedding.lean` (`Jstd_deriv_pos`) | MACHINE-CHECKED |
| P1-C4 | 3D QUMOND solver convergence with Hockney-Eastwood Green's kernel | `[C]` | Executable solver: `qumond_pm.py`, `QUMOND_PM_GATES.json` | NUMERICALLY VERIFIED |
| P1-C5 | Crater II external field velocity dispersion $\sigma_v = 8.1^{+1.2}_{-0.9}\ \text{km/s}$ | `[C]` | 3D grid simulation under host field $g_e \approx 1.8 \times 10^{-11}\ \text{m/s}^2$ | EMPIRICALLY GROUNDED |
| P1-C6 | High-$z$ RAR statistical tension attenuation with $\sigma_{\text{sys}} \approx 0.20\ \text{dex}$ floor | `[C]` | MUSE-DARK III comparison: `o4_muse_dark_iii_compare.py` | COMPUTATIONALLY VERIFIED |

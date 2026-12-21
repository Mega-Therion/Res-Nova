# Unified Scorecard — Res Nova vs ΛCDM vs MOND
generated 2026-12-21T03:25:52Z · frozen receipts only · rule: frozen in-repo receipts only; no refitting; reconciled to CANON.md and RULINGS.md; external/blocked items explicit as PENDING_MUSE

| Dataset | Metric | Res Nova | ΛCDM/NFW | MOND | Status | Receipt |
|---|---|---|---|---|---|---|
| SPARC 175 (RAR) | a0 canonical baseline (T1) | 1.1607e-10 [68% 1.059–1.232], H0=75.1 | n/a (RAR is a MOND-family statistic) | same statistic | FROZEN | 02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json |
| SPARC 175 (Tier-0) | median reduced chi2 (no per-galaxy fitted params) | 11.08 | n/a | 9.93 | FROZEN | 02_galaxy_dynamics/PARAMETER_LEDGER.json |
| SPARC 175 (Tier-1) | median reduced chi2 (nuisance Yd,Yb,fd) | 3.36 (374 params) | 5.62 (cosmo c prior, 716 params) | 3.41 (374 params) | FROZEN | 02_galaxy_dynamics/PARAMETER_LEDGER.json |
| SPARC (Tier-1 2D QUMOND) | axisymmetric QUMOND median chi2_red | see receipt | n/a | simple=see receipt | FROZEN | 02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D.json |
| O15 EFE-inclusive Tier-1 refit | rival deficit vs uniform external field eta | reproduced at every eta <= 0.3, amplified ~2x at eta=0.3 | mu_std superseded (R16) | law slot vacant; map flagged | FROZEN | 02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D_EFE.md |
| O15 two-gate feasibility map | (p,kappa) family + named laws vs Cassini x SPARC | wedge {mu_rar, (1,1.75)} tied chi2~188.5k; rapidity family dead both gates | map break = route branch point | algebraic stage; QUMOND recheck owed | FROZEN | 02_galaxy_dynamics/O15_MAP_FEASIBILITY.json |
| O15 q-family scan | mu_q=x/(1+x^q)^(1/q) over q in [1,2] vs both gates | connective tissue real; interior non-winning (best feasible q~1.3, 198k) | hunt: composition map, not exponent | algebraic stage | FROZEN | 02_galaxy_dynamics/O15_Q_FAMILY.json |
| O15 wedge QUMOND recheck | {mu_rar,(1,1.75)} tie vs QUMOND+nuisance, eta=0 | see O15_WEDGE_QUMOND.json | tie survives or breaks -> hunt target count | ruling-grade channel | FROZEN | 02_galaxy_dynamics/O15_WEDGE_QUMOND.json |
| O15 running-kernel scan | nu=sum prod K_j orbit sums: 4 running-kernel families | winners all spend the BTFR pole; pole-preserving best ~ties RAR | const kernel K=e^-sqrt(y) is the fixed point; ignition-attenuation signal | algebraic stage; QUMOND+nuisance owed | FROZEN | 02_galaxy_dynamics/O15_RUNNING_KERNEL.json |
| O15 kernel QUMOND recheck | F1/F2/F4 kernel winners vs frozen pipeline, eta=0 | see O15_KERNEL_QUMOND.json | ignition signal survives nuisance: F2,F4 beat RAR all 3 tracks | ruling-grade channel | FROZEN | 02_galaxy_dynamics/O15_KERNEL_QUMOND.json |
| O15 capacity-relaxation QUMOND | K_j=e^-sqrt(y)(1-e^{-lambda j}), lam*~2.5-3 | both lam beat RAR all 3 tracks; lam=2.5 best-ever li2018_545 (-1719.6) | ignition mechanism named: finite-rate capacity response | ruling-grade channel | FROZEN | 02_galaxy_dynamics/O15_RELAXATION_QUMOND.json |
| SPARC rotation shapes | chi2 ranking (a0 frozen, algebraic) | mu_std chi2=248557, rank 3 of 5 | n/a | rival interpolation family | FROZEN | 02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json |
| SPARC 169 (stickiness) | density coef at median radius (vs RC100 -3.2σ) | -0.057 ± 0.039 (-1.46σ) | n/a | n/a | FROZEN | 02_galaxy_dynamics/sparc_density_stickiness_2026-12-19.json |
| SPARC D9 profile | held-out median reduced chi2 | 2.02 at lambda_s=0 (see receipt) | n/a | n/a | FROZEN | 02_galaxy_dynamics/D9_SPARC_PROFILE_2026-12-01.md |
| Planck plik_lite + DESI DR2 BAO | Q4_PR226 Boltzmann joint fit (CLASS) | Δχ²_total=+1.82 (1.35σ), H0=70.04, Δχ²_BAO=-0.86 | ΛCDM baseline | n/a | FROZEN | audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.json |
| CMB+BAO+SN (compressed) | chi2 ln2-background vs profiled LCDM | see receipt detail | validation chi2_cmb=1.16 (Planck LCDM ref) | n/a | FROZEN | 04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json |
| RC100 high-z | a0(z) verdict | CONFOUNDED (chi2_const=85.4, chi2_horizon=17.8) | n/a | n/a | FROZEN | 04_cosmology/O4_HIGHZ_RESULT.json |
| JWST/NIRSpec high-z | a0(z) verdict | run completed — see receipt (04_cosmology/PREREG_O4_JWST_A0Z_2026-11-26.md) | n/a | n/a | FROZEN | 04_cosmology/O4_JWST_A0Z_RESULT.json |
| KiDS/Legacy (POM1V2) | blind record | frozen historical blind record | n/a | n/a | FROZEN | 03_observer_jwst/POM1V2_BLIND_KIDS_LEGACY_RECORD_2026-11-26.md |
| X-COP clusters (ICM) | unscreened hydrostatic R200 gate | killed [X] — see CANON.md | n/a | n/a | FROZEN | exploration/d10_xcop/GATE2_XCOP_MEASURED_ICM.md |
| O9 cluster condensate | linearized (u,v) dispersion at lambda_s=0 | det=8 K2 w^3 (KB w + i(KB-2)Q0) | n/a | n/a | FROZEN | 02_galaxy_dynamics/O9_VECTOR_AETHER_WELL_2026-12-20.md |
| O9 nonlinear cosh-Z mesh | interior wave-energy retention at 1 Gyr | SURVIVED: 9.7-56.7% r<=1 Mpc retention, drift <=4.3e-3, zero overshoot | n/a | n/a | FROZEN | 02_galaxy_dynamics/O9_NONLINEAR_COSH_1GYR.md |
| O9 retention-floor autopsy | failure mode of the 9.7% floor | outward radial transport on frozen lapse (not stencil, not cascade) | n/a | n/a | FROZEN | 02_galaxy_dynamics/O9_RETENTION_FLOOR_AUTOPSY.md |
| Euclid DR1 dipole | magnification-bias protocol | receipt present | n/a | n/a | FROZEN | predictions/O13_MAGNIFICATION_BIAS_RECEIPT.json |
| #214 BVP diagnostic | convergence gate | receipt present |  |  | FROZEN | 02_galaxy_dynamics/AEST_BVP_214_CONVERGENCE_GATE.json |
| #184 | external data arm | — | — | — | PENDING_MUSE |  |
| #186 | external data arm | — | — | — | PENDING_MUSE |  |
| #187 | external data arm | — | — | — | PENDING_MUSE |  |

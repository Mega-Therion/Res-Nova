# Pre-Registration: Tidal-AeST Empirical Blitz (`2026-11-24`)

Committed BEFORE running `run_tidal_aest_empirical_blitz.py`.

## Test 1 — X-COP 12-Cluster Measured-ICM Audit ($R_{500}$ and $R_{200}$) under `tidal_aest`
- **Data:** Verbatim 12-cluster `exploration/d10_xcop/xcop_data.tsv` (Ettori+19, Eckert+19) + Ghirardini+19 (A&A 621, A41) Table 3 Vikhlinin density profiles (`M3_per_cluster_exact_vikhlinin`, hitting BOTH $M_{\mathrm{gas}}(R_{500})$ and $M_{\mathrm{gas}}(R_{200})$ exactly + 9% stars).
- **Models Evaluated (no post-hoc tuning):**
  1. `R1_pure_tidal_qumond`: Pure two-field QUMOND + virial screen $S(x_H) = [1 + (x_{H,\mathrm{low}}/x_H)^2]^{-1}$ at derived $x_{H,\mathrm{low}} = 154$, **without** AeST dust ($\mu_0 = 0$).
  2. `R2_tidal_aest_measured_static`: Full `tidal_aest` + AeST dust ($\mu_0 = 1/(0.9895\,\mathrm{Mpc})$) + self-consistent iterated $x_H$ screen ($x_{H,\mathrm{low}} = 154$) on measured `M3_per_cluster_exact_vikhlinin` ICM profiles.
  3. `R3_tidal_aest_measured_capped`: Same with cosmic dust supply cap $M_{\mathrm{dust}}(r_v) \le 5.36\,M_b(r_v)$.
  4. **Diagnostic Sensitivity Scan (clearly labeled post-hoc/diagnostic, NOT primary gate):** $x_{H,\mathrm{low}} \in \{100, 154, 250, 400\}$ within the SPARC-safe data window $[10, 492]$.
- **Pre-Registered Pass Criterion** (identical to `exploration/d10_xcop/PREREG.md`):
  - $R_\Delta \equiv M_{\mathrm{tot},\Delta} / M_{\mathrm{dyn}}(\Delta)$.
  - **CLOSES** iff $0.80 \le \mathrm{median}(R) \le 1.25$ AND $\ge 9/12$ clusters in $[0.7, 1.4]$ at **BOTH** $R_{500}$ AND $R_{200}$ (and $\ge 8/11$ on the 11 direct-$R_{200}$ clusters excluding `A3266`).
  - Otherwise **FAILS** cleanly and honestly.

## Test 2 — Exact $\Lambda$CDM Spherical Collapse & JWST High-$z$ Halo Mass Function
- **Cosmology (Planck 2018):** $H_0 = 67.4\,\mathrm{km\,s^{-1}\,Mpc^{-1}}$, $\Omega_m = 0.315$, $\Omega_b = 0.0493$, $\Omega_\Lambda = 0.685$, $\sigma_8 = 0.811$, $n_s = 0.965$, $a_0 = 1.1607 \times 10^{-10}\,\mathrm{m\,s^{-2}}$, $x_{H,\mathrm{low}} = 154.0$.
- **Exact Linear Growth Calibration:** Compute exact $\Lambda$CDM linear growth factor $D(a) = \frac{5\Omega_m}{2} E(a) \int_0^a \frac{da'}{(a' E(a'))^3}$ (replacing `closeout.py`'s `0.6 * a_target / a_i` matter-era approximation). Verify $\delta_c^{\Lambda\mathrm{CDM}}(z=0) \in [1.66, 1.69]$ and $\delta_c^{\Lambda\mathrm{CDM}}(z \ge 6) \in [1.68, 1.695]$.
- **Grid:** Halo masses $M \in \{10^8, 10^9, 10^{10}, 10^{11}, 10^{12}, 10^{14}\}\,M_\odot$ across redshifts $z \in \{0, 2, 6, 8, 10, 12, 14\}$.
- **Observable:** Sheth–Tormen (1999) halo mass function boost $\mathcal{B}_{\mathrm{ST}}(M, z) = n_{\mathrm{tidal\text{-}AeST}}(M, z) / n_{\Lambda\mathrm{CDM}}(M, z)$ using Eisenstein–Hu (1998) no-wiggle transfer function $\sigma(M)$ normalized to $\sigma_8 = 0.811$.
- **Pre-Registered Interpretation Bands:**
  - $\mathcal{B}_{\mathrm{ST}}(10^{10}\text{–}10^{11}\,M_\odot, z=10) \ge 1.5$: Significant testable JWST high-$z$ excess prediction (`[D]` prediction).
  - $1.05 \le \mathcal{B}_{\mathrm{ST}} < 1.5$: Mild JWST shift (below current UV-to-halo systematic uncertainties).
  - $\mathcal{B}_{\mathrm{ST}} < 1.05$: Null / indistinguishable from $\Lambda$CDM at JWST epochs (high-$z$ $g_N \gg a_0$ self-screens MOND automatically).

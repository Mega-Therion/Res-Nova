# RECORD: O4 same-route z ≈ 0 anchor from MaNGA DynPop (2026-12-03)

## Provenance

- **Protocol:** `PREREG.md`, registered in commit `ed1ca08d` (pushed 2026-12-03 08:23 CST). No
  DynPop model value had been read at that point.
- **Run:** `run_dynpop_anchor.py` → `DYNPOP_ANCHOR_RESULT.json` (1006 s).
- **Inputs:** `extract_dynpop.py` → `dynpop_extract.csv` (10296 rows, md5 `5f1a8471f890ea2336d5c12c4c2154ff`).
  Source checksums are in `EXTRACT_PROVENANCE.json`.
- **Reference:** A0_REF = 1.0352e-10 m s⁻² (SPARC, all distances on the Planck scale).
- **Post-hoc addendum:** `addendum_shift_to_ref.py` → `ADDENDUM_SHIFT_TO_REF.json` (not
  pre-registered; it does not change the verdict).
- **Tier:** [D], no tier change.

## Verdict: HIGH (ROBUST). All three routes are HIGH.

At z ≈ 0, the f_DM(<R) route returns an a0 well above the local value for galaxies matched to RC100.
The primary route's value is higher than RC100's own level. The reading registered for this outcome:

- the route itself is offset at z ≈ 0;
- the high-z normalization is therefore no evidence that a0 changes with z;
- the a0(z) question rests on within-survey shapes.

## Deviation from the protocol

One. The Zenodo archive stores the stellar-population file as `SP_SFH_v2.hdf5` (plus a `__MACOSX`
resource fork), not under the registered name `DynPop2_SP_SFH_v2.hdf5`. The member match in
`extract_dynpop.py` was changed. The extracted file's md5 equals the registered md5 of
`DynPop2_SP_SFH_v2.hdf5` (`543bc4d2…`), so the input is byte-identical. No analysis code changed.

## Sample

| Step | Galaxies |
|---|---|
| Catalogue | 10296 |
| Qual ≥ 1, drp3qual = 1 | 6001 |
| z ≥ 0.01 | 6001 |
| All route inputs finite | 5952 |
| RC100 window, late type (n < 2.5) | 1885 |
| RC100 window, early type (n ≥ 2.5) | 2121 |
| Matched late types (primary) | 500 |
| Matched early types (D1) | 500 |

**The window**, with RC100 put on h = 0.677:

- g from 8.01e-11 to 7.68e-10 m s⁻²;
- log M* from 9.85 to 11.26.

**Match quality:** the nearest-neighbour distance has median 0.087 and maximum 1.41, in units of
RC100's standard deviations. The primary sample's typical g / A0_REF is 2.55. RC100's is close to that.

## The high-z level

- **Integrity check:** the RC100 per-bin estimates on the published table come out at 3.02e-10 and
  2.66e-10, against 3.01 and 2.67 registered. Both are within 2%. Passed.
- **Joint RC100:**
  - 2.746e-10 at H0 = 70 (2.653 × A0_REF);
  - **2.467e-10 at h = 0.677 (2.383 × A0_REF).** This is a0_hz.

## Results

φ = ln(a0_loc/A0_REF) / ln(a0_hz/A0_REF). The categories are HIGH ≥ 0.6 and LOW ≤ 0.3.

| Route | a0_loc / A0_REF | 68% | φ | Category | Notes |
|---|---|---|---|---|---|
| **B, SPS (primary)** | **4.408** | 4.33–4.51 | **1.708** | HIGH | σ_int = 0.2; 1 galaxy outside the f cut |
| A, SED (NSA) | 6.493 | 6.28–6.70 | 2.154 | HIGH | σ_int hit 0.35, so the registered extended grid was used |
| C, JAM_cyl + NFW decomposition | 1.762 | 1.71–1.82 | 0.652 | HIGH, close to the threshold | 21 galaxies outside the f cut |

**Route B variants.** The 18 registered variants were refitted on the same 500 galaxies.
Every one is HIGH, with φ from 1.450 to 1.944. Cells give a0_loc / A0_REF as JAM_cyl / JAM_sph:

| Salpeter → Chabrier (dex) | μ_gas = 0 | μ_gas = 0.10 | μ_gas = 0.20 |
|---|---|---|---|
| 0.21 | 4.56 / 4.52 | 4.03 / 3.99 | 3.57 / 3.52 |
| 0.24 | 4.98 / 4.93 | 4.41 / 4.36 | 3.93 / 3.89 |
| 0.27 | 5.41 / 5.37 | 4.82 / 4.77 | 4.31 / 4.26 |

## Diagnostics (registered; no verdict attached)

**D1, early types.** Matched the same way, route B gives 4.00 × (φ = 1.60). 32 galaxies fall outside
the f cut, and σ_int needed the extended grid.

**D2, quartiles of g within the primary sample.** a0_hat rises steadily with acceleration:

| Quartile | Typical g / A0_REF | a0_hat / A0_REF | 68% |
|---|---|---|---|
| 1 | 1.18 | 2.88 | 2.75–3.01 |
| 2 | 2.15 | 4.15 | 3.97–4.33 |
| 3 | 3.14 | 5.27 | 5.03–5.52 |
| 4 | 4.83 | 7.49 | 7.13–7.85 |

**D3.** Multiplying every route-B baryon mass by 10^0.184 = 1.53 brings the z ≈ 0 value down to
the high-z level. That is about the size of the Salpeter-to-Chabrier IMF difference.

## Reading

1. **The route is offset at z ≈ 0, on every mass route.**
   - For the same galaxies, the same estimator returns 1.8–6.5 × the local value, depending on how
     the baryon mass is obtained. The primary route gives 4.4 ×.
   - RC100 on the same distance scale gives 2.4 ×. Routes A and B exceed that level.
   - Route C fits the stellar M/L dynamically and assumes no IMF. It reaches about two-thirds of the
     high-z offset in log (φ = 0.65), which is still HIGH. Its f ≥ 0.95 cut removes the galaxies with
     the highest implied a0, so the cut biases route C low and its HIGH is conservative.
   - So the high-z normalization offset is not evidence that a0 changes with z.
2. **On these data the route does not measure a0 as a constant.**
   - It moves ×3.7 across mass routes for the same galaxies.
   - It moves ×2.6 across acceleration quartiles.
   - The reason is leverage. At fixed g, d ln a0 / d ln g_bar = −(1 + x²). At x ≈ 2.5, a 0.18 dex
     change in baryon mass moves a0_hat by ×1.85 (D3, 4.4 × down to 2.4 ×). The whole high-z
     offset is ×2.4.
   - The rise with acceleration is what an underestimated baryon mass produces. The leverage grows
     with x, so even a uniform underestimate makes the estimate climb. In early types, Lu et al. 2024
     find the IMF heavier at higher σ_e, running from Chabrier-like to Salpeter. Routes A and B use
     Chabrier-IMF stellar masses; route C fits the stellar M/L dynamically. A departure from μ_std at
     R_e in these galaxies would produce the same pattern. This test does not separate the two. The
     post-hoc addendum below shows that no standard IMF closes the gap.
3. **This does not mean a0 falls with z.**
   - The z ≈ 0 route value (4.4 ×) sits above the high-z value (2.4 ×).
   - But the high-z recipe differs in gas fraction, kinematic tracer and mass estimator. Each of those
     moves the route by factors of about 2.
4. **What stands for a0(z) is the within-survey shape.**
   - RC100 rejects a0 ∝ H(z) at 4.1σ on shape (`O4_HIGHZ_RESULT.json`).
   - In `06_unification_and_spin/two_pi_2026-12-03/LEAD_CARRIED_VS_CLOSED_LOOP.md`, the
     fixed-present-epoch branch no longer faces a normalization step at z ≈ 0.6.
   - Why a constant equals cH0/2π today stays [O].

## Caveats

- **Kinematics:** stellar kinematics at z ≈ 0 against ionised gas at high z.
- **Geometry:** JAM masses are within spheres, while RC100's f_DM is in the disk plane.
- **NSA masses:** route A uses NSA elliptical-Petrosian masses, which miss light in high-n galaxies.
- **Error model:** it is a registered assumption, because the catalogue gives no per-galaxy errors.
  None of these caveats changes the category. The smallest route value, route C, is still above the
  HIGH threshold.

## Post-hoc addendum: what it takes to reach the local value (not pre-registered; verdict unchanged)

**Script:** `addendum_shift_to_ref.py` → `ADDENDUM_SHIFT_TO_REF.json`. It reuses the frozen functions
and the same 500 galaxies. D3 found the uniform shift in route-B baryon mass that reaches the high-z
level. This finds the shift that reaches A0_REF, for the whole sample and for each D2 quartile.

**Results:**

| Sample | Shift that reaches A0_REF | Galaxies outside the f window at that shift |
|---|---|---|
| All 500 | +0.41 dex (× 2.55; overstated, see below) | 203 |
| Quartile 1 (g ≈ 1.18 A0_REF) | +0.39 dex | 19 of 125 |
| Quartile 2 (g ≈ 2.15 A0_REF) | +0.37 dex | 29 of 125 |
| Quartile 3 (g ≈ 3.14 A0_REF) | +0.38 dex | 43 of 125 |
| Quartile 4 (g ≈ 4.83 A0_REF) | not reached; at +0.79 dex the fit gives 0.96 × | 116 of 125 |

**The bisection trace on the whole sample** (a0 / A0_REF, galaxies outside the window):

- +0.15 dex: 2.69 ×, 7 outside;
- +0.325 dex: 1.36 ×, 112 outside;
- +0.41 dex: 1.00 ×, 203 outside.

**The shift values are not clean measurements of an offset.** A positive shift lowers every f, so
the galaxies it pushes out leave through the window's lower edge (all but at most one). Each would
carry more baryon mass than 1.5 × its JAM total mass inside R_e. The fit then runs only on the
galaxies that remain, and those are the ones with the highest implied a0. So each step of the
bisection reads high, and the sample shrinks as the shift grows. +0.41 dex therefore overstates
any uniform offset. The quartile values carry the same effect, more weakly (19–43 galaxies out).

**What this shows:**

1. **No standard IMF closes the gap on route B.** Salpeter masses in place of the registered
   Chabrier + 10% gas mass are +0.24 dex. That lies between the +0.15 and +0.325 dex trace points,
   where route B still reads 2.69 × and 1.36 × the local value. Route C has no IMF assumption and
   reads 1.76 ×. At the sample's typical acceleration, that corresponds to f_DM ≈ 0.18 inside R_e,
   where μ_std with SPARC's a0 implies about 0.07.
2. **The climb with acceleration has the shape of a mass offset, not of a different a0.**
   - Under μ_std with any constant a0′, the estimator inverts exactly. For every galaxy,
     a0_hat = g / x = a0′, so a0_hat would be flat across the D2 quartiles.
   - A baryon mass underestimated by a factor b > 1 instead gives a0_hat / a0′ = √(b² + x²(b² − 1)).
     That climbs with x, as D2 does.
   - A μ that approaches 1 more slowly than μ_std would also climb.
   - Quartiles 1–3 needing similar shifts (0.37–0.39 dex) fits the mass-offset reading. It does not
     prove it, given the selection effect above.
3. **The spread is too wide for the registered errors.** At the shift that matches the local value,
   about 40% of the matched galaxies land above 1.5 × their JAM mass. That is far outside a 0.07 dex
   error on M*/M_JAM. So no single uniform correction puts this sample on μ_std with SPARC's a0 while
   keeping every baryon mass below the dynamical mass.
4. **On this route, then, RC100-matched late types at z ≈ 0 do not follow μ_std with SPARC's a0 at
   R_e.**
   - This is a z ≈ 0 tension, separate from any question about z.
   - **Open [O]:** whether the residual comes from the stellar-dynamical modelling or from the law.
     Candidate modelling sources are JAM total masses for disks, spherical rather than in-plane
     accelerations, and stellar rather than gas kinematics. Otherwise it is a departure from μ_std
     at R_e in these galaxies.

**Not done:** a direct refit of route B with Salpeter masses. It was started and then stopped, because
the machine ran low on memory. The trace above brackets its value.

## Addendum 2026-12-06: the stopped Salpeter refit, completed [D]

Script `salpeter_refit_routeB.py` → `SALPETER_REFIT_ROUTE_B.json`. Post-hoc, not
pre-registered; the verdict is unchanged. Route B enters the observed SPS M/L in
Salpeter minus `dimf = 0.24` dex (Salpeter → Chabrier). The direct refit sets
`dimf = 0.0` on the same 500-galaxy matched sample, same JAM and gas settings,
same estimator and grid. The Chabrier check row reproduces the frozen primary
(â₀ = 4.408 × A0_REF, matching the 4.41 × above).

| Run | â₀ / A0_REF | φ | Category | n_fit / n_dropped_f |
|---|---|---|---|---|
| Salpeter, PLcyl, μ_gas = 0.10 (primary settings) | 1.919 | 0.751 | HIGH | 464 / 36 |
| Salpeter, PLcyl, μ_gas = 0.00 | 2.262 | 0.940 | HIGH | 479 / 21 |
| Salpeter, PLsph, μ_gas = 0.10 | 1.909 | 0.744 | HIGH | 463 / 37 |
| Chabrier check (dimf = 0.24, PLcyl, μ_gas = 0.10) | 4.408 | 1.708 | HIGH | 499 / 1 |

**Reading.** The direct Salpeter refit lands inside the bracket the shift trace
gave (1.36–2.69 ×) and confirms it: the lightest standard IMF still leaves route
B at ~1.9 × the local value, category HIGH. No standard IMF closes the gap; the
"not done" note above is now a measured [D] number rather than an estimate. The
open question is unchanged: whether the residual is the stellar-dynamical
modelling of disks or a departure from μ_std at R_e.

## Sources

- Zhu K. et al. 2023, MNRAS 522, 6326 (MaNGA DynPop I).
- Lu S. et al. 2023, MNRAS 526, 1022 (II).
- Lu S. et al. 2024, MNRAS 530, 4474 (V).
- Data: Zenodo 17518315 and 15742825 (CC-BY-4.0).
- RC100: Nestor Shachar et al. 2023, ApJ 944, 78.

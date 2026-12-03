# Pre-registration: is the 11.4% a0 gap a distance-scale (H0) mismatch?

Date: 2026-12-03. Written and committed before any run.

## Observation
The fitted a0 = 1.1607e-10 [E] is compared with the anchor cH0/2pi = 1.0422e-10 at H0 = 67.4 [D];
the ratio is 1.114. SPARC (Lelli+2016, MRT note 1) gives 97/175 galaxies Hubble-flow distances
"assuming H0=73 km/s/Mpc". At fixed observed velocities, g_obs = V^2/R scales as 1/D while
g_bar = V_bar^2/R is distance-invariant, so the fitted a0 carries the assumed H0 of the distance scale.
Comparing it with an anchor at a different H0 mixes two scales.

## Test
Harness: `sparc_a0_reextract_std.py` (mu_std, same priors and grid; unchanged).
Run A: published distances (control; must reproduce that harness's own baseline).
Run B: the 97 f_D=1 galaxies rescaled D -> D*73/67.4 (R and V_bar^2 scale by k; V_obs fixed).
Other distance methods are unchanged (not tied to H0).

## Pre-registered readings
- Report r_B = a0_B / 1.0422e-10, and r_A = a0_A / 1.0422e-10.
- SUPPORTS "gap is mainly distance-scale": |r_B - 1| <= 0.05 and |r_B - 1| < |r_A - 1| / 2.
- PARTIAL: gap shrinks but |r_B - 1| > 0.05.
- NO: gap shrinks by less than a quarter.
No tier changes from this test alone; it is a diagnostic of the comparison, not a derivation of the 2pi.

# Result: a0 gap vs SPARC distance scale (2026-12-03)

Pre-registration: `PREREG.md`, commit `54a5f08e`, before any run. Output: `RESULT.json`.

| Run | Distances | a0 (1e-10 m/s^2) | 68% bootstrap | ratio to cH0/2pi (H0=67.4) |
|---|---|---|---|---|
| A | published (97 Hubble-flow at H0=73) | 1.1807 | [1.0835, 1.2536] | 1.133 |
| B | 97 Hubble-flow rescaled to H0=67.4 | 1.0796 | [0.9939, 1.1553] | 1.036 |

Verdict (pre-registered rule): **SUPPORTS**. |r_B-1| = 0.036 <= 0.05 and < |r_A-1|/2 = 0.066.

Reading: most of the gap between the fitted a0 and cH0/2pi came from comparing an a0 measured on
an H0=73 distance scale with an anchor computed at H0=67.4. On one consistent scale the residual is
3.6%, with the anchor inside the 68% interval. This does not derive the 2pi; it removes the 11.4%
gap as a separate open item. Caveat: the harness baseline (1.1807) differs from the canonical 1.1607
(known [O] harness gap); the comparison is internal to one harness.

## Addendum (post hoc, same day, NOT pre-registered): scale-consistent pairs

Run B rescaled only the 97 Hubble-flow galaxies. The other 78 SPARC distances (TRGB 45, Cepheids 3,
Ursa Major cluster 28, SNe 2; MRT note 2) sit on the distance-ladder zero point, which is the H0 ~ 73
scale. So run B compares a mixed scale with the H0 = 67.4 anchor. The fully consistent pairs
(`addendum_all_rescaled.py` -> `ADDENDUM_SCALE_CONSISTENT.json`, same harness):

| Scale | Distances | a0 (1e-10) | 68% bootstrap | anchor cH0/2pi | ratio |
|---|---|---|---|---|---|
| Ladder (H0 = 73) | all published (run A) | 1.1807 | [1.0835, 1.2536] | 1.1288 | 1.046 |
| Mixed | run B | 1.0796 | [0.9939, 1.1553] | 1.0422 | 1.036 |
| Planck (H0 = 67.4) | all 175 x 73/67.4 (run C) | 1.0352 | [0.9479, 1.0990] | 1.0422 | 0.993 |

On either fully consistent scale the anchor sits inside the 68% interval and the ratio is within 5%
of 1 (0.7% on the Planck scale). Between the two scales the fitted a0 moves as H0^1.65 (deep-MOND
points scale as H0^2, Newtonian-side points less), so a0/(cH0) itself still depends on H0 as H0^0.65.
Read as a consistency condition, a0 = cH0/2pi on this harness would sit at H0 ~ 68, with an interval
of roughly +/- 8 km/s/Mpc from the bootstrap: compatible with both Planck and SH0ES, decisive for
neither. Run C assumes the ladder is off by the whole tension.

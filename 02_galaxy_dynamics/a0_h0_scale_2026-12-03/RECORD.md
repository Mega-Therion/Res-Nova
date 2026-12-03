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

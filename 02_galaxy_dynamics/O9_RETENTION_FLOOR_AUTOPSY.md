# O9 Retention-Floor Autopsy Receipt [D]

**Date:** 2026-12-20
**Script:** `02_galaxy_dynamics/o9_retention_floor_autopsy.py`
**Data:** `02_galaxy_dynamics/O9_RETENTION_FLOOR_AUTOPSY.json`
**Parent receipt:** `O9_NONLINEAR_COSH_1GYR.md` (PR #544)

## Question (Chyren, 2026-12-20)

Chase the 9.7% end of the retention spread: do the low-retention losses
cluster at the `r = 1 Mpc` measurement boundary (stencil/boundary-interaction
story) or scatter through the interior (nonlinear cascade)? Write the failure
mode into the run receipt.

## Method

Identical frozen mesh and integrator as `o9_nonlinear_cosh_1gyr.py`
(`dr = 0.25`, `r_max = 128`, `t_end = 306.6014`, `λ_s = 1.0`, `K_B = 0.5`,
`depth = 1e-3`), instrumented with per-cell/per-face energy-density profiles
at `t = 0` and `t = 1 Gyr`, shell bookkeeping
`[0,1], (1,2], (2,4], (4,16], (16,128] Mpc`, an `e_in(t)` series, per-inner-cell
loss shares, and loss-vs-radius / loss-vs-amplitude correlations. Three runs:
the floor (`K_2 = 11.84, amp_Z = 0.1`), the floor at high amplitude
(`K_2 = 11.84, amp_Z = 2.5`), and the sweep best (`K_2 = 75, amp_Z = 2.5`).

## Measured

### Floor run (`K_2 = 11.84, amp_Z = 0.1`, ret = 0.0965)

| quantity | value |
|---|---|
| inner cells r ≤ 1 retention | 4.9% / 5.2% / 5.8% / 6.9% (r = 0.125 → 0.875) |
| frac-loss vs radius | Spearman **−1.0**, Pearson −0.96 (n = 4) |
| frac-loss vs `Z_init(r)` | Spearman **+1.0** |
| edge band (r ≥ 0.75) loss share | 0.442 (cells) — volume-weighted |
| inner faces (r = 0.25…1.0) | all **gain** energy (start at ~0; packet is pure `p_u` at `t = 0`) |
| inner loss recovered in outer shells | **194.9%** — outer shells gained more than the interior lost (shells 1–2 also leaked outward) |
| `e_in` upswing/downswing | 0.097 — near-monotone one-way decay |
| final packet | peak at r = 1.625 Mpc, energy centroid 61.1 Mpc, half-energy radius 87.1 Mpc |

Shell deltas: `[0,1]` −2.34e-8, `(1,2]` −2.20e-8, `(2,4]` +5.06e-9,
`(4,16]` +5.47e-10, `(16,128]` +4.00e-8. The escaped energy sits at
r > 16 Mpc: it did not dissipate and did not pile at the r = 1 face —
it propagated outward past the measurement window.

### Floor at high amplitude (`K_2 = 11.84, amp_Z = 2.5`, ret = 0.1250)

Same shape: cell retentions 4.6% → 8.0% rising with r, Spearman −1.0,
transported fraction 146%, half-energy radius 84.4 Mpc. The `cosh Z` gate
raises retention at fixed `K_2` (0.0965 → 0.1250 as `amp_Z` 0.1 → 2.5) but
cannot beat the leak at this `K_2`.

### Sweep best (`K_2 = 75, amp_Z = 2.5`, ret = 0.5673)

Contrast case: cell retentions 47.9–51.1% nearly uniform (Spearman −0.8),
half-energy radius **1.375 Mpc**, peak still at r = 0.875, upswing/downswing
0.764 (strong sloshing — energy returns). Only ~11% of the energy ever
reaches r > 16 Mpc. The packet is genuinely trapped, not slowly leaking.

## Failure mode (what to write on the receipt)

**The 9.7% floor is outward radial transport on the frozen lapse, not a
boundary-stencil artifact and not an unstructured cascade.**

Evidence:
1. Fractional loss is monotone *decreasing* with radius (Spearman −1.0):
   the core cells empty first — a boundary artifact would pin the loss at
   `r ≈ 1`. The r = 1 face and all interior faces gain energy across the run.
2. `e_in(t)` decays nearly monotonically (upswing/downswing ≈ 0.07–0.10) —
   a one-way flux, not sloshing or intermittency.
3. The lost interior energy is fully accounted in outer shells (recovered
   fraction ≥ 113% counting other shells' own leakage), the endpoint is a
   coherent outgoing packet (peak r = 1.6 Mpc; at `K_2 = 11.84` more than
   half the surviving energy sits beyond ~85 Mpc), and global drift stays
   ≤ 4.3e-3 — nothing vanished numerically.

Mechanism: the retention floor is set by the linear dispersion speed
`c_u = sqrt(α / (4 K_2))`. `K_2` 11.84 → 75 cuts `c_u` by √6.33 ≈ 2.52× and
retention rises 0.097 → 0.567. At `K_2 = 11.84` the packet disperses out of
the `r ≤ 1 Mpc` window well inside 1 Gyr regardless of `amp_Z`; the
`cosh Z` sound-speed suppression is a second-order retention enhancer on top
of the linear leak, not the gate itself. The +1.0 loss-vs-`Z_init` rank
correlation is the dispersal signature — the high-amplitude core had the
most to lose and drains first — not evidence against the suppression
mechanism, which bites only where `|Z| ~ O(1)` and `K_2` is large enough to
slow the front.

## Honest scope

- `dr = 0.25` gives only 4 interior cells: the per-cell map is coarse. The
  shell bookkeeping and the monotone-loss ordering are the robust content.
- Verdict is about *this* frozen-lapse staggered mesh; live backreaction or
  merger dynamics could change the transport story.
- Next rung (Chyren's second ask): a `μ`-discriminating observable on this
  proven mesh — the drift spectrum and the outgoing-packet arrival-time
  histogram in the JSON series are the candidate discriminators.

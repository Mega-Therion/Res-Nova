# O15 wedge recheck — {mu_rar, (1,1.75)} through the ruling-grade channel [D]

**Date:** 2026-12-20 · **Instrument:** `o15_wedge_qumond_recheck.py` ·
**Output:** `O15_WEDGE_QUMOND.json` · **Rung:** O15 stage-1.5 — the
algebraic map (stage 1) named the shortlist; this run tests it on the
frozen Tier-1 2D axisymmetric QUMOND pipeline (phantom-halo solve,
(Yd,Yb,fd,inc) nuisance marginalization, galaxy bootstrap CIs, η=0 —
identical gate definitions to `SPARC_TIER1_QUMOND_2D.json`).

## Models

Standard build (`mu_std` control, `mu_simple`, `mu_rar`, `mu_exp`,
`(1,1.75)`) plus wedge members spanning the Gate-1-feasible band:

| member | Gate-1 (algebraic map) |
|---|---|
| (1.0,1.70) | pass, margin ~14× |
| (1.25,1.75) | pass, ~4.2× |
| (0.75,1.75) | pass, ~1.26× |
| (1.5,1.80) | pass, ~1.33× |
| (1.0,1.80) | **FAIL** algebraically — boundary probe |

## The datum that matters

The stage-1 algebraic channel scored `mu_rar` and `(1,1.75)` tied
(188,542 vs 188,508 — Δ≈34, inside noise). **This recheck reports whether
the tie survives the solve or breaks** — and whether any wedge member
beats either of them.

## Results

Pairwise Δχ² vs `mu_std` (total χ², galaxy-bootstrap 95% CI; all wedge
members' CIs strictly exclude zero on every track):

**canon_tier1_374_all_171** (n=171): mu_simple −2367.4;
0.75,1.75 −2291.4; **mu_rar −2247.7**; 1,1.8 −2237.3; 1,1.75 −2198.1;
1,1.7 −2155.7; 1.25,1.75 −1863.4; 1.5,1.8 −1466.9; mu_exp −872.6

**li2018_545_all_171** (n=171): **mu_rar −1640.5**; mu_simple −1617.1;
1,1.8 −1616.9; 1,1.75 −1610.3; 1,1.7 −1600.6; 0.75,1.75 −1550.0;
1.25,1.75 −1429.3; 1.5,1.8 −1138.0; mu_exp −819.0

**li2018_545_clean_Q12_inc30** (n=149): **mu_rar −1601.0**;
mu_simple −1586.0; 1,1.8 −1582.8; 1,1.75 −1575.6; 1,1.7 −1565.3;
0.75,1.75 −1521.6; 1.25,1.75 −1399.1; 1.5,1.8 −1116.6;
mu_exp −783.1 (CI [−1789, +27.8] — not significant on this track)

Win counts: wedge members 91–115 of 149–171; `1.5,1.8` takes the most wins
(110–115) on the smallest total — wins more galaxies by smaller margins;
deep-wedge members win fewer but bigger.

## Verdict

**The algebraic tie breaks — toward `mu_rar`.** mu_rar leads both
independent-photometry tracks (li2018_545: −1640.5 vs −1610.3; clean:
−1601.0 vs −1575.6) and is near-tied on canon (−2247.7 vs −2198.1). The
margin (~15–50 Δχ²) is inside bootstrap CI widths — not individually
resolved — but consistent in direction across tracks.

**The wedge is confirmed ruling-grade:** all five members beat `mu_std`
with CIs excluding zero on all three tracks. The boundary probe (1,1.8) —
Gate-1-dead algebraically — scores essentially the same as (1,1.75) on
Gate-2 (the solve agrees the boundary is attractive on the SPARC side;
Gate-1 still excludes it — the constraint is real, not a map artifact).

**Hunt brief carries one primary target:** the `mu_rar` partition-function
form `ν(y) = 1/(1−e^{−√y})`, with the (p≈1, κ≈1.75–1.8) band as the
algebraic-family endpoint the same composition map should also emit.
Per the stage-1 spec: find the composition map whose iterates emit
q=1 (KK-fiber limit) and q=2 (rapidity limit) as regime endpoints and the
RAR/ensemble form in the full channel space.

## Nonclaims

- η=0 only — this is the SPARC-shape gate, not an EFE statement
  (R16 already tested EFE; the wedge's EFE response is a separate owed run).
- Gate-1 status is inherited from the algebraic map; no ephemeris refit here.
- The wedge is the (p,κ)-family's feasible band; `mu_rar` stands outside
  it — a "survive" verdict leaves two distinct targets, a "break" leaves one.

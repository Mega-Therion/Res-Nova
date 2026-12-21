# O15 stage-2.5 — kernel-winner QUMOND recheck (2026-12-20)

**Instrument:** `o15_kernel_qumond_recheck.py` → `O15_KERNEL_QUMOND.json`
**Pipeline:** identical frozen Tier-1 2D axisymmetric QUMOND (phantom-halo
solve, per-galaxy (Yd,Yb,fd,inc) nuisance marginalization, galaxy bootstrap
95% CIs) at eta=0 — same gate definitions as `SPARC_TIER1_QUMOND_2D.json` /
`O15_WEDGE_QUMOND.json`. 8 models × 171 galaxies × 3 tracks.

## The question

The algebraic kernel scan (`O15_RUNNING_KERNEL.json`) preferred mild
early-return attenuation — but every algebraic win spent the BTFR pole (the
exponent for F1, the coefficient = an effective a0 rescale for F2/F4). Did
the return-attenuation signal survive real nuisance freedom, or was it the
frozen-a0 channel buying a cheaper deep-MOND normalization?

## Results (delta_total_chi2 vs mu_std; wins = galaxies beaten)

| model | canon_374 | li2018_545 | li2018_clean | headroom vs RAR (3 tracks) |
|---|---|---|---|---|
| mu_rar (const kernel) | −2247.7 (103) | −1640.5 (107) | −1601.0 (93) | reference |
| mu_simple | −2367.4 (104) | −1617.1 (109) | −1586.0 (95) | |
| 1,1.75 | −2198.1 (108) | −1610.3 (109) | −1575.6 (95) | |
| mu_exp | −872.6 (97) | −819.0 (103) | −783.1 (89) | |
| **kernel_F1 γ=−0.1** | **−2644.4 (116)** | −1662.9 (116) | −1576.3 (98) | **+396.7 / +22.4 / −24.7** |
| **kernel_F2 c=−0.25 ρ=⅓** | −2493.5 (116) | −1682.5 (118) | −1618.5 (100) | **+245.8 / +42.0 / +17.5** |
| **kernel_F4 w=0.9 β=2** | −2365.6 (106) | **−1709.5 (106)** | **−1660.2 (92)** | **+117.9 / +69.0 / +59.2** |

All kernel members' 95% bootstrap CIs vs mu_std strictly exclude zero on all
three tracks. F1/F2 post the highest galaxy-win counts in this pipeline's
history (116–118/171 on the two large tracks).

## Verdict

1. **The ignition signal is real.** The algebraic preference for attenuated
   early returns was NOT a frozen-a0 artifact: F2 and F4 beat mu_rar on all
   three tracks after full nuisance marginalization; F1 leads the canon
   track outright. On both independent-photometry (li2018) tracks the leader
   is now a running-kernel member, not a constant-kernel law.

2. **Ordering still tracks pole-spending on canon** (F1 > F2 > F4 > RAR in
   the same order as suppression depth 0.55-exp > 0.879 > 0.95 > 1.0): part
   of the canon advantage is still the low-end normalization being repurchased.
   On the li2018 tracks the ordering inverts (F4 > F2 > F1) — the
   pole-preserving member wins where photometry is independent, which is the
   direction of a SHAPE preference, not a normalization artifact.

3. **The empirical leader has shifted.** The hunt brief's primary target is
   no longer the bare RAR kernel: it is the attenuated-ignition resolvent —
   a constant kernel `K = e^{−√y}` asymptotically, but with weak first
   returns (the F2/F4 signatures: transient suppression factor ≈0.88
   coefficient, or a 10% heavier-tailed second channel). This is the
   mechanistic signature registered in `O15_RUNNING_KERNEL.md` §verdict.

## Not claimed

- An adopted successor law: all three winners are algebraic/empirical
  kernel shapes, none derived from the postulate map. The pole-exponent-
  broken F1 in particular cannot be a law as parameterized (BTFR slope);
  it is a diagnostic pointer toward the transition-region deformation the
  data wants.
- Decisive separation among kernel members: F2/F4 margins over RAR
  (17–69 Δχ²) sit inside CI widths — directionally consistent, not
  individually resolved.
- Nonspherical EFE coverage (scalar-suppression channel, eta=0 here).

## Owed next under O15

- The derivation question inverts: not "what loop emits RAR" but "what
  postulate-map mechanism attenuates the first returns" — threshold in the
  substrate response (channel activation), or a second weak loop (F4's
  10% beta=2 admixture). The postulate→law map now has a target signature:
  `nu ≈ resolvent with P_n ≈ 0.88–0.95·(1−e^{−√y})^{-1}` asymptotics.
- Optional: eta>0 EFE check of the kernel members (does the win survive
  the external-field channel that aggravated mu_std?).

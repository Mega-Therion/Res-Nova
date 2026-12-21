# O15 stage-3 — capacity-relaxation mechanism: first corpus-derived kernel (2026-12-20)

**Instruments:** `o15_capacity_relaxation_scan.py` → `O15_CAPACITY_RELAXATION.json`
(algebraic λ-scan); `o15_relaxation_qumond.py` → `O15_RELAXATION_QUMOND.json`
(frozen Tier-1 QUMOND pipeline, η=0, 7 models, 171 galaxies, 3 tracks).

## Provenance — the first mechanism-named candidate [D]

Every prior O15 candidate was a blind functional family. This one is derived
from the corpus's own derivation text: `ars_magna_2026-07-10` technical note
Eq. 18 sets the KK fiber capacity `σ² = (c⁴/a₀²)(a_tot/a_bary)` **algebraically —
the substrate responds instantaneously to its own output**. Chyren's falsifier
localized the postulate→law break to the *coefficient-free return ansatz*; the
instantaneous-capacity assumption is exactly that freeze.

**Mechanism M1:** σ² relaxes over return-orders — the n-th return stroke sees
fraction `1−e^{−λn}` of equilibrium capacity:

    K_j(y) = e^{-√y} (1 − e^{−λj})
    ν_λ(y) = Σ_{n≥0} e^{−n√y} (e^{−λ}; e^{−λ})_n      [q-Pochhammer orbit]

λ→∞ = instantaneous capacity = RAR (control inside both runs).

## Algebraic scan (`O15_CAPACITY_RELAXATION.json`)

λ\* ∈ [2.5, 3.0]: χ² 184,118–184,402 (−4.1…−4.4k vs RAR 188,542), Gate-1 PASS
all λ (exponential tail preserved). Pole coefficient `P∞=(e^{−λ};e^{−λ})_∞`:
0.911 (λ=2.5), 0.948 (λ=3.0) — the suppression depth the blind F2/F4 families
independently landed on. **Physical reading: capacity fills ~95% on the first
return, ~99.9% by the third — near-instant but not instant.**

## QUMOND+nuisance recheck (`O15_RELAXATION_QUMOND.json`)

| model | canon_374 | li2018_545 | li2018_clean | vs mu_rar |
|---|---|---|---|---|
| mu_rar | −2247.7 (103) | −1640.5 (107) | −1601.0 (93) | reference |
| relax_λ=2.5 | −2455.2 (114) | **−1719.6 (113)** | −1662.2 (96) | **+207 / +79 / +61** |
| relax_λ=3.0 | −2401.9 (106) | −1716.6 (106) | **−1666.0 (92)** | **+154 / +76 / +65** |

All CIs vs mu_std strictly exclude zero on all tracks.

- **λ=2.5 scores −1719.6 on li2018_545_all — the best result this pipeline has
  produced on that track** (edges kernel_F4's −1709.5, F1's −1662.9).
- λ=3.0 is best on the clean track (−1666.0 edges F4's −1660.2).
- Both members beat mu_rar on all three tracks — the ignition mechanism is
  not track-dependent.

## Verdict [I]

The attenuated-ignition resolvent now has a **one-parameter, corpus-anchored
mechanism**: finite-rate fiber-capacity response. The derivation question
sharpens to its final form: *what sets the relaxation rate λ\* ≈ 2.5–3?* —
i.e., what microscopic substrate variable relaxes at ~1/3 of the return-cycle
timescale. That is a substrate-sector question, not an interpolation-law one.

## Not claimed

- An adopted successor — the kernel is derived from a mechanism *hypothesis*
  about Eq. 18, not yet derived from the substrate action itself.
- λ\* separation from RAR is decisive-directional but margins sit inside CI
  widths; the consistent win across all three tracks and both λ values is
  the evidence, not any single margin.
- The λ parameter is measured, not derived — its value awaits the
  microscopic relaxation variable.

## Owed next under O15

- Substrate-sector question: what relaxes? (capacity = information capacity
  of the fiber; candidate micro-variables: mode occupation, condensate
  fraction, channel activation count).
- Optional: η>0 EFE check of relax_λ=2.5/3.0 (does the mechanism member
  survive the external-field channel).
- The [P]-pending rung: Möbius-vs-Neumann resummation inequivalence —
  `ITActionOrbitResummation.lean` (the fixed-point closure cannot see
  depth-grading; the orbit sum can).

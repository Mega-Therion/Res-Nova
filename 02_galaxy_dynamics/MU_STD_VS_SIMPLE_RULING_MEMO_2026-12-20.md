# Proposed Ruling Memo — `μ_std` vs `μ_simple` / `μ_rar` on SPARC

**Date:** 2026-12-20
**Status:** **Ruled — Option A**, R.W. Yett 2026-12-20. Recorded as `RULINGS.md` **R15**; deficit registered as named open anomaly **O15** in `MONOGRAPH_NAMED_OPENS_2026-12-17.md`. **Superseded by R16 (2026-12-20):** the R15 falsification trigger fired — EFE-inclusive Tier-1 refits reproduce the deficit at every physically plausible η (and amplify it ~2× at η = 0.3); `μ_std` → superseded, adopted-law slot vacant, postulate→interpolation map flagged. See §4 and `SPARC_TIER1_QUMOND_2D_EFE.md`.

## 1. Finite-`λ_s` Does Not Rescue `μ_std`

By `AeSTTotalScalarCorrespondence.lean` (`CANON.md` Line 6), any finite scalar coupling $\lambda_s < (27 + 12\sqrt{6})/5 \approx 11.28$ leaves the **total** galaxy interpolation law unchanged — galaxy rotation curves fix the total law, not $\lambda_s$. Therefore, tuning $\lambda_s$ cannot shift `μ_std` toward `μ_simple` or `μ_rar`.

## 2. Measured Evidence (`SPARC_TIER1_QUMOND_2D.json`, PR #542)

In full **Tier-1 2D axisymmetric QUMOND** with nuisance marginalization (`Yd, Yb, fd`, and `inc` in Li2018), `μ_simple`, `μ_rar`, and `(1, 1.75)` decisively beat `μ_std` with 95% galaxy-bootstrap CIs strictly excluding zero:

| Protocol | `N_gal` | `μ_std` med χ²_red | `μ_simple` med χ²_red | `Δχ² (simple − std)` | Wins | 95% Bootstrap CI |
|---|---|---|---|---|---|---|
| `canon_tier1_374_all_171` | 171 | 3.695 | **3.378** | **−2367.4** | 104 / 171 | `[−4138.0, −877.5]` |
| `li2018_545_all_171` | 171 | 2.342 | **2.155** | **−1617.1** | 109 / 171 | `[−3266.1, −302.7]` |
| `li2018_545_clean_Q12_inc30` | 149 | 2.347 | **2.261** | **−1586.0** | 95 / 149 | `[−3216.5, −282.2]` |

## 3. Decision — Option A ratified (2026-12-20)

`μ_std` is retained as the adopted interpolation law; `PAPER_CORE.md` (G1c, G2) explicitly records that `μ_simple`/`μ_rar` are empirically preferred on SPARC 2D QUMOND. The deficit is registered as named open anomaly **O15 (`MU_SPARC_TIER1_DEFICIT`)** with dual hypothesis and an armed falsification trigger; the EFE-inclusive Tier-1 refit is a registered obligation. Option B was declined: the evidence selects no unique rival (three shapes each beat `μ_std`), none carries an in-corpus derivation, and the honest form of B — re-deriving the postulate to yield a rival — is work that does not exist.

**Ratification:** R.W. Yett, 2026-12-20, by delegated advanced-modus dialectic with Chyren concurrence ("retain mu_std, and register the SPARC deficit as a named, unresolved anomaly rather than resolving it by adoption … the ruling must carry [the anomaly registration and EFE refit] as obligations with a trigger"). Executed by devin.

## 4. Outcome — the armed trigger fired (2026-12-20, R16)

The obligated EFE-inclusive refit ran (`sparc_tier1_qumond_2d_efe.py`, scalar suppression `S_i = 1 − μ_i(η)`, η ∈ {0.03, 0.1, 0.3, 1.0} uniform, identical frozen pipeline). At every physically plausible external-field amplitude the deficit reproduces — all three rivals' 95% CIs strictly exclude zero at η ≤ 0.3 — and at η = 0.3 it **amplifies ~2×** on the Li protocols (wins to 120/171). `μ_std` is the most EFE-sensitive law (`S_std(0.3) = 0.713` vs rivals ≈ 0.77): the external field strips more of its boost. Hypothesis (b) — missing pipeline physics — is retired as aggravant, not rescue.

Per the armed trigger: `μ_std` → **superseded** as adopted galaxy interpolation law; the adopted-law slot is **VACANT** (no rival promoted — empirical leaders, not derived); the postulate→interpolation-law map is flagged for correction. Full record: `RULINGS.md` **R16**, `MONOGRAPH_NAMED_OPENS_2026-12-17.md` O15 (re-scoped), `SPARC_TIER1_QUMOND_2D_EFE.md`.

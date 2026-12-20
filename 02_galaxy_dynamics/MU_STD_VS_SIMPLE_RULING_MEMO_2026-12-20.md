# Proposed Ruling Memo — `μ_std` vs `μ_simple` / `μ_rar` on SPARC

**Date:** 2026-12-20
**Status:** **Proposed** — requires R.W. Yett ratification before modifying `RULINGS.md` (per `RULINGS.md` R8).

## 1. Finite-`λ_s` Does Not Rescue `μ_std`

By `AeSTTotalScalarCorrespondence.lean` (`CANON.md` Line 6), any finite scalar coupling $\lambda_s < (27 + 12\sqrt{6})/5 \approx 11.28$ leaves the **total** galaxy interpolation law unchanged — galaxy rotation curves fix the total law, not $\lambda_s$. Therefore, tuning $\lambda_s$ cannot shift `μ_std` toward `μ_simple` or `μ_rar`.

## 2. Measured Evidence (`SPARC_TIER1_QUMOND_2D.json`, PR #542)

In full **Tier-1 2D axisymmetric QUMOND** with nuisance marginalization (`Yd, Yb, fd`, and `inc` in Li2018), `μ_simple`, `μ_rar`, and `(1, 1.75)` decisively beat `μ_std` with 95% galaxy-bootstrap CIs strictly excluding zero:

| Protocol | `N_gal` | `μ_std` med χ²_red | `μ_simple` med χ²_red | `Δχ² (simple − std)` | Wins | 95% Bootstrap CI |
|---|---|---|---|---|---|---|
| `canon_tier1_374_all_171` | 171 | 3.695 | **3.378** | **−2367.4** | 104 / 171 | `[−4138.0, −877.5]` |
| `li2018_545_all_171` | 171 | 2.342 | **2.155** | **−1617.1** | 109 / 171 | `[−3266.1, −302.7]` |
| `li2018_545_clean_Q12_inc30` | 149 | 2.347 | **2.261** | **−1586.0** | 95 / 149 | `[−3216.5, −282.2]` |

## 3. Options for R.W. Yett

- **Option A — Retain `μ_std` as declared input (status quo):** Preserves the `PostulateReduction.lean` rapidity postulate (`x = sinh ψ`), explicitly noting in `PAPER_CORE.md` that `μ_simple`/`μ_rar` are empirically preferred on SPARC 2D QUMOND.
- **Option B — Adopt `μ_simple` or `μ_rar` as the galaxy input:** Improves SPARC 2D QUMOND χ² by `~1600–2400`, but breaks the exact rapidity-postulate correspondence (`PostulateReduction.lean`).

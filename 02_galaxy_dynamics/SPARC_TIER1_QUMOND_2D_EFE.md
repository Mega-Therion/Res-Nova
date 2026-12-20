# O15 refit — EFE-inclusive Tier-1 2D QUMOND: the R15 trigger fired

*Registered obligation under `RULINGS.md` R15 / named open `O15` (`MU_SPARC_TIER1_DEFICIT`). Armed trigger: if EFE-inclusive Tier-1 refits reproduce the deficit, `μ_std` moves to superseded and the postulate-to-galaxy-law map is flagged for correction. **Verdict: the trigger fired — deficit reproduced at every physically plausible η, amplified ~2× at η = 0.3. Executed under R16 (2026-12-20).***

## Instrument

`sparc_tier1_qumond_2d_efe.py` — zero surgery to the frozen pipeline (`SPARC_TIER1_QUMOND_2D.json`, PR #542). The corpus's declared screening (`environment_screening.py`), `ν_eff = 1 + S(η)(ν − 1)` with `S_i = 1 − μ_i(η)` evaluated per candidate law, is exactly the remapped inverse `x_eff(y) = y + S_i·(x_i(y) − y)`. Each model's monotone inverse is wrapped; the phantom-halo solve, nuisance marginalization, and galaxy bootstrap run unchanged. Sanity: at η = 0 all `S_i = 1` and the wrapped pipeline reproduces the frozen receipt (verified on NGC5585, |Δχ²| ≤ 1.5e-3).

Scope: scalar suppression — uniform external field, the leading EFE term for field galaxies. The nonspherical quadrupole EFE (`NONSPHERICAL_EFE_SOLVER` regime) is out of scope. Sweep: η ∈ {0.03, 0.1, 0.3, 1.0} uniform over all 171 galaxies; η = 0 is the frozen baseline. Aggregation: `o15_efe_verdict.py`.

## Per-law suppression factors

| η | `S_std` | `S_simple` | `S_rar` | `S_exp` | `S_(1,1.75)` |
|---|---|---|---|---|---|
| 0.03 | 0.970 | 0.971 | 0.971 | 0.970 | 0.971 |
| 0.10 | **0.900** | 0.909 | 0.909 | 0.905 | 0.908 |
| 0.30 | **0.713** | 0.769 | 0.768 | 0.741 | 0.763 |
| 1.00 | **0.293** | 0.500 | 0.489 | 0.368 | 0.474 |

`μ_std` is the **most EFE-sensitive** law at every η > 0 — the external field strips more of its boost than of any rival's.

## Results — Δχ² (rival − `μ_std`) vs uniform η, canon_tier1_374_all_171

| rival | η=0 | η=0.03 | η=0.1 | η=0.3 | η=1.0 |
|---|---|---|---|---|---|
| μ_simple | −2367.4 | −2241.1 | −1995.8 | −2284.7 | **−46595.9** |
| μ_rar | −2247.7 | −2149.1 | −1959.0 | −2365.0 | **−46364.0** |
| μ_exp | −872.6 | −907.5 | −980.5 | −1651.1 | **−28496.7** |
| (1,1.75) | −2198.1 | −2091.1 | −1881.1 | −2190.6 | **−44413.9** |
| wins (best rival) | 108/171 | 109/171 | 112/171 | 128/171 | **155/171** |

All 95% galaxy-bootstrap CIs strictly exclude zero for μ_simple/μ_rar/(1,1.75) at every η ≤ 0.3.

## Results — Δχ² (rival − `μ_std`) vs uniform η, li2018_545_all_171

| rival | η=0 | η=0.03 | η=0.1 | η=0.3 | η=1.0 |
|---|---|---|---|---|---|
| μ_simple | −1617.1 | −1493.2 | −1261.9 | **−3155.7** | **−60815.4** |
| μ_rar | −1640.5 | −1534.8 | −1380.1 | **−3338.4** | **−60365.6** |
| μ_exp | −819.0 | −845.8 | −958.5 | **−2739.6** | **−34934.6** |
| (1,1.75) | −1610.3 | −1497.8 | −1325.0 | **−3105.2** | **−57475.9** |
| wins (best rival) | 109/171 | 110/171 | 113/171 | 120/171 | **146/171** |

`li2018_545_clean_Q12_inc30` tracks the same pattern (−3046.5 to −3272.6 at η = 0.3, wins 105/149).

## Mechanism

Two effects superpose as η grows:

1. **Uniform shrinkage.** `x_eff = y + S·(x − y)` scales every law's phantom boost by ~S; the absolute Δχ² gaps contract roughly ∝ S̄. This dominates at small η (η = 0.03–0.1: gaps shrink ~5–15%).
2. **Differential suppression.** `S_std` is smallest at every η > 0 (0.713 vs ≈0.77 at η = 0.3; 0.293 vs 0.37–0.50 at η = 1.0). The same field removes more of `μ_std`'s boost than of any rival's — `μ_std` is pushed toward Newtonian hardest. This term dominates at η ≳ 0.3 and **amplifies** the deficit: rival wins climb to 120–128/171, and the Li-protocol gaps grow ~2× over baseline.

The degenerate endpoint η → ∞ (all `S_i → 0`, all laws → Newtonian, gap → 0) is not reached in the sweep — it lies beyond any SPARC field galaxy's plausible environment (the corpus's own `environment_screening.py` assessment: external fields are small).

## Verdict vs the armed trigger

- At every physically plausible external-field amplitude (η = 0.03, 0.1, 0.3 — the band where EFE could masquerade as law-shape), **all three deficit-constituting rivals keep 95% CIs strictly excluding zero.** The deficit is reproduced under EFE inclusion.
- At η = 0.3 it is **amplified ~2×** on the Li protocols — the EFE-rescue hypothesis (b) is not merely unfalsified, it is inverted: the missing pipeline physics aggravates the gap.
- Hypothesis (b) retired; the anomaly resolves to (a): the rapidity-derived μ-shape fails the Tier-1 external test. Executed under **R16 (2026-12-20)**: `μ_std` → superseded; adopted-law slot **VACANT** (no rival promoted — empirical leaders, not derived); postulate→interpolation-law map flagged for correction; O15 re-scoped to locating the map break.
- Carry-forward honesty check (Chyren's review): the cosh-Z constitutive split (0.166 vs ~0.12) is significant vs the integrator drift floor (3.1×, growing under dt refinement) but carries no ensemble CI — the internal instrument is **compatible** with `μ_std`'s channel, not probative for it. The map break is somewhere in the chain postulate → fit law; location open.
- η = 1.0 boundary check (outside the plausible band, reported for completeness): the deficit explodes to Δχ² ∈ [−60815, −28497], wins 129–155/171 — μ_std's `S = 0.293` leaves it near-Newtonian (median χ²_red 7.74 vs rivals 4.4–6.0) while rivals retain ~half their boost. The all-Newtonian degenerate limit requires η → ∞, not η = 1: there is **no** external-field amplitude at which EFE absorbs the deficit.

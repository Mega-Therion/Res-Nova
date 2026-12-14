# T10.4 — FLRW quadratic Hamiltonian required-term ledger

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTFLRWQuadraticRequiredTerms.lean`  
**Checker:** `scripts/verify_t104_flrw_quadratic_required_terms.py`  
**Source:** T8.7 / T9.3 retained `[O]`; closes Tier 10  

## Required blocks (still owed)

| # | Block | Status |
|---|-------|--------|
| 1 | FLRW background in `ℋ_red` | needed |
| 2 | Quadratic perturbation expansion | needed |
| 3 | Hubble friction from `a(t)` | needed |
| 4 | FLRW constraint reduction | needed |
| 5 | `k_phys=k/a` mode decomposition | needed |

## Already sealed (not a derivation)

| Item | Status |
|------|--------|
| Kinematic pullbacks / ODE templates (T8.7 / T9.3) | sealed |
| FLRW quadratic Hamiltonian derived | **not derived** |
| Global FLRW stability | **not claimed** |

## Tier 10 close

T10.1–T10.4 PASS. Standing non-claims held. Hard retained depth ledgered; coefficient transcription, Appendix-B embedding construction, and derived FLRW action remain open beyond markers.

# T8.6 — Vector-equation coefficient discrepancy ledger

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTVectorDiscrepancyLedger.lean`  
**Checker:** `scripts/verify_t86_vector_discrepancy_ledger.py`  
**Adjacent:** `AeSTVectorNoetherResidual.lean`; audit `audits/2026-11-17/aest-vector-variation-factor-audit.md`  
**Source:** Bridge 001J #7  

## Reconciliation disposition

| Claim | Label |
|-------|-------|
| Pinned D7 action ⇒ normalized coeff `b` on `B^ν` | **[D]** |
| Fu et al. (2024) Eq. (4) prints `2b` on `B^ν` | **[C]** |
| Isolated mismatch = `b B^ν` (full Euler `ΔE=2b B`) | **[D]** |
| `B^ν ≡ 0` | **false** (Minkowski counterexample) |
| Authoritative for Res-Nova pinned action | **action-derived `b`** |
| Silent edit of action or Fu | **refused** |
| Publication erratum / author confirmation | **[O]** |
| BSZ Hamilton eqs reproduce `b` not `2b` | **[O]** |

## Non-claims

No global stability. No claim that Fu’s paper is corrected. No claim that the discrepancy vanishes on-shell for all solutions.
